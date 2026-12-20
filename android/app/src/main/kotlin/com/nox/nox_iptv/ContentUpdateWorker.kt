package com.nox.nox_iptv

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequest
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import com.github.dart_lang.jni.JniPlugin
import com.github.dart_lang.jni_flutter.JniFlutterPlugin
import com.tekartik.sqflite.SqflitePlugin
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Settings > Profiles & startup > Startup > Update while VesperTV is closed: an hourly job
 * that refreshes the guide and the playlists due for a full sync while the app isn't on
 * screen. lib/services/content_updates.dart decides what's due.
 *  - The app's own engine still exists (Back > Exit only hides the app): it updates itself
 *    (`runInApp`), no second copy of the catalog in memory.
 *  - On screen (the app in front): `runInApp` with onScreen; the Dart side answers
 *    `busy(in_use)` while someone uses the box (player open, Multiview, V-Musik, a recording,
 *    the remote in the last 30 min) and runs behind the UI otherwise (owner, 2026-12-10: his
 *    box keeps VesperTV on screen all day, so this job skipped every hour and the next launch
 *    asked "Update content now?"). Never a headless engine while on screen.
 *  - Otherwise a headless engine runs `contentUpdateBackgroundMain` with only the plugins the
 *    update needs. It stops when the app comes on screen (the gate), and the app waits for it
 *    at launch (`isRunning`). Both engines share sqflite's native connection (static, one per
 *    database file), so neither may close it.
 * All methods that touch an engine run on the main thread.
 */
object ContentUpdateWork {
    const val CHANNEL = "vespertv/content_updates"
    const val NAME = "vespertv-content-updates"
    private const val STATUS = "vespertv-content-updates"
    val gate = EpisodeWorkGate()

    /** A headless run's engine exists: the app waits for it at launch. */
    @Volatile var headlessRunning = false

    /** The app's own engine's channel, while that engine exists. */
    var app: MethodChannel? = null
    private var appEngine: FlutterEngine? = null

    private fun flutterPrefs(context: Context) =
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

    fun enabled(context: Context) =
        flutterPrefs(context).getBoolean("flutter.vesper_content_updates", false)

    /** When something is next due (ms), written by the Dart side; 0 = check now. */
    fun nextDue(context: Context): Long = try {
        flutterPrefs(context).getLong("flutter.vesper_content_next_due", 0L)
    } catch (_: ClassCastException) {
        0L
    }

    /**
     * [again]: replaces a scheduled job (a new wait from the current clock): [WorkClock.repair]
     * after a boot left it waiting months.
     */
    fun schedule(context: Context, on: Boolean, again: Boolean = false) {
        try {
            val work = WorkManager.getInstance(context)
            if (!on) {
                work.cancelUniqueWork(NAME)
                return
            }
            val request = PeriodicWorkRequest.Builder(
                ContentUpdateWorker::class.java, 1, TimeUnit.HOURS
            ).setConstraints(Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .setRequiresStorageNotLow(true)
                .setRequiresBatteryNotLow(true).build())
                .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 30, TimeUnit.MINUTES).build()
            work.enqueueUniquePeriodicWork(NAME,
                if (again) ExistingPeriodicWorkPolicy.CANCEL_AND_REENQUEUE
                else ExistingPeriodicWorkPolicy.KEEP, request)
        } catch (e: Exception) {
            Log.w("ContentUpdateBg", "schedule failed: ${e.javaClass.simpleName}")
        }
    }

    private fun stamp(ms: Long) = SimpleDateFormat("MM-dd HH:mm", Locale.US).format(Date(ms))

    /** A job firing, even when nothing was due (Send log: is it running at all?). */
    fun checked(context: Context) {
        context.getSharedPreferences(STATUS, Context.MODE_PRIVATE).edit()
            .putLong("lastCheck", System.currentTimeMillis()).apply()
    }

    /**
     * An on-screen check that found the box in use (`busy(in_use)`, every hour while someone
     * watches) isn't kept: the Dart side logs it and Send log shows the last one.
     */
    fun shouldRecord(outcome: Map<*, *>?): Boolean =
        (outcome?.get("result") as? String)?.startsWith("busy") != true

    /** One run that did something: kept with the 5 before it. */
    fun record(context: Context, outcome: Map<*, *>?, path: String, startedAt: Long) {
        val result = outcome?.get("result") as? String ?: "error"
        val line = "${stamp(startedAt)} $path result=$result" +
            " guide=${outcome?.get("guide") ?: "-"}" +
            " playlists=${outcome?.get("synced") ?: 0}/${outcome?.get("due") ?: 0}" +
            " took=${(System.currentTimeMillis() - startedAt) / 1000}s"
        val prefs = context.getSharedPreferences(STATUS, Context.MODE_PRIVATE)
        val runs = (listOf(line) + (prefs.getString("runs", "") ?: "").lines())
            .filter { it.isNotBlank() }.take(6)
        prefs.edit().putString("runs", runs.joinToString("\n")).apply()
        Log.i("ContentUpdateBg", line)
    }

    /**
     * Off the main thread (WorkManager's query blocks). `jobWait` = the wait Android's job
     * scheduler was given: an hour or less; months = the boot clock problem ([WorkClock]).
     */
    fun diagnostics(context: Context): String {
        val prefs = context.getSharedPreferences(STATUS, Context.MODE_PRIVATE)
        val last = prefs.getLong("lastCheck", 0L)
        val next = nextDue(context)
        val on = enabled(context)
        val wait = if (on) WorkClock.waitOf(context, NAME) else null
        val head = "ContentUpdateBg: on=$on" +
            " lastCheck=${if (last == 0L) "never" else stamp(last)}" +
            " nextDue=${if (next == 0L) "now" else stamp(next)}" +
            (if (on) " jobWait=${wait?.let { WorkClock.describe(it) } ?: "none"}" else "")
        val lines = mutableListOf(head, ContentTimeAlarm.diagnostics(context))
        WorkClock.lastRepair(context)?.let { lines += "  repaired: $it" }
        val runs = prefs.getString("runs", "") ?: ""
        if (runs.isNotBlank()) lines += runs.lines().map { "  $it" }
        return lines.joinToString("\n")
    }

    fun connect(context: Context, engine: FlutterEngine) {
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "schedule" -> {
                    schedule(context, call.argument<Boolean>("on") == true)
                    // Update content at a set time: from the saved time (off / Music only = none).
                    ContentTimeAlarm.arm(context)
                    result.success(null)
                    // Every launch: a job a boot left waiting months is scheduled again.
                    Thread { WorkClock.repair(context, "launch") }.start()
                }
                "isRunning" -> result.success(headlessRunning)
                "diagnostics" -> {
                    val main = Handler(Looper.getMainLooper())
                    Thread {
                        val text = try {
                            diagnostics(context)
                        } catch (e: Exception) {
                            "ContentUpdateBg: status unavailable (${e.javaClass.simpleName})"
                        }
                        main.post { result.success(text) }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }
        app = channel
        appEngine = engine
    }

    fun disconnect(engine: FlutterEngine) {
        if (appEngine !== engine) return
        app = null
        appEngine = null
    }
}

class ContentUpdateWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    private val main = Handler(Looper.getMainLooper())
    private val finished = CountDownLatch(1)
    private val closed = AtomicBoolean(false)
    private val startedAt = System.currentTimeMillis()
    private var engine: FlutterEngine? = null
    private var lease: Long? = null
    /** "app" (the app's own engine, hidden), "screen" (on screen) or "closed" (a headless
     *  one), for the record. */
    @Volatile private var path = "app"
    /** Last call from the headless engine's Dart side (it asks every second). */
    @Volatile private var lastHeard = 0L
    /** Update content at a set time ([ContentTimeAlarm]): every scheduled playlist + the guide,
     *  due or not, even with "Update while VesperTV is closed" off. */
    private val setTime = params.inputData.getBoolean(ContentTimeAlarm.EXTRA_SET_TIME, false)
    /** What the run answered (null = it never ran: the app's engine still starting). */
    @Volatile private var outcome: Map<*, *>? = null

    override fun doWork(): Result {
        val context = applicationContext
        if (setTime) {
            if (ContentTimeAlarm.time(context) == null) return Result.success()
        } else {
            if (!ContentUpdateWork.enabled(context)) {
                ContentUpdateWork.schedule(context, false)
                return Result.success()
            }
            ContentUpdateWork.checked(context)
            if (System.currentTimeMillis() < ContentUpdateWork.nextDue(context)) {
                return Result.success()
            }
        }
        // On screen: only through the app's own engine, which decides whether the box is in use.
        val onScreen = ContentUpdateWork.gate.foreground
        if (onScreen) path = "screen"
        main.post { start(onScreen) }
        try {
            // Android stops a job after 10 minutes; the Dart side stops at 8.
            val deadline = startedAt + TimeUnit.MINUTES.toMillis(9)
            while (!finished.await(15, TimeUnit.SECONDS)) {
                val now = System.currentTimeMillis()
                val silent = lastHeard != 0L && now - lastHeard > 60_000
                if (now < deadline && !silent) continue
                // A headless engine that never runs its Dart side (or stops answering) isn't
                // kept for the whole 9 minutes.
                val failed = mapOf("result" to if (silent) "error(no_answer)" else "error(timeout)")
                outcome = failed
                ContentUpdateWork.record(context, failed, path, startedAt)
                break
            }
        } catch (_: InterruptedException) {
            Thread.currentThread().interrupt()
        } finally {
            closed.set(true)
            main.post { cleanup() }
        }
        if (setTime && !isStopped) settleSetTime()
        return Result.success()
    }

    /** A set-time run: done, or again in a while when the box was in use. */
    private fun settleSetTime() {
        val result = outcome?.get("result") as? String
        if (result == null || ContentTimeAlarm.shouldWait(result)) {
            ContentTimeAlarm.retryLater(applicationContext)
        } else {
            ContentTimeAlarm.done(applicationContext, result)
        }
    }

    private fun start(onScreen: Boolean) {
        if (closed.get() || isStopped) {
            finished.countDown()
            return
        }
        val app = ContentUpdateWork.app
        when {
            app != null -> runInApp(app, onScreen)
            // On screen without the app's engine (still starting): its launch sync runs.
            onScreen || ContentUpdateWork.gate.foreground -> finished.countDown()
            else -> startEngine()
        }
    }

    private fun runInApp(app: MethodChannel, onScreen: Boolean) {
        val where = if (onScreen) "screen" else "app"
        val args = mapOf("onScreen" to onScreen, "setTime" to setTime)
        app.invokeMethod("runInApp", args, object : MethodChannel.Result {
            override fun success(result: Any?) {
                val answer = result as? Map<*, *>
                outcome = answer
                if (!closed.get() && ContentUpdateWork.shouldRecord(answer)) {
                    ContentUpdateWork.record(applicationContext, answer,
                        if (setTime) "$where-time" else where, startedAt)
                }
                finished.countDown()
            }

            override fun error(code: String, message: String?, details: Any?) {
                outcome = mapOf("result" to "error(app)")
                if (!closed.get()) {
                    ContentUpdateWork.record(applicationContext, mapOf("result" to "error(app)"),
                        where, startedAt)
                }
                finished.countDown()
            }

            // The app's engine hasn't finished starting (warm exit during the splash).
            override fun notImplemented() {
                finished.countDown()
            }
        })
    }

    private fun startEngine() {
        path = "closed"
        lease = ContentUpdateWork.gate.acquire()
        if (lease == null) {
            finished.countDown()
            return
        }
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(applicationContext)
            loader.ensureInitializationComplete(applicationContext, null)
            val headless = FlutterEngine(applicationContext, null, false)
            engine = headless
            ContentUpdateWork.headlessRunning = true
            lastHeard = System.currentTimeMillis()
            // Only what the update needs. No GeneratedPluginRegistrant: that would register the
            // native player. JNI = path_provider.
            headless.plugins.add(SharedPreferencesPlugin())
            headless.plugins.add(SqflitePlugin())
            headless.plugins.add(JniPlugin())
            headless.plugins.add(JniFlutterPlugin())
            MethodChannel(headless.dartExecutor.binaryMessenger, ContentUpdateWork.CHANNEL)
                .setMethodCallHandler { call, result ->
                    lastHeard = System.currentTimeMillis()
                    when (call.method) {
                        "stopReason" -> result.success(when {
                            isStopped -> "android"
                            !ContentUpdateWork.gate.allowed(lease) -> "app_opened"
                            else -> null
                        })
                        "finish" -> {
                            result.success(null)
                            outcome = call.arguments as? Map<*, *>
                            if (!closed.get()) {
                                ContentUpdateWork.record(applicationContext,
                                    call.arguments as? Map<*, *>, "closed", startedAt)
                            }
                            finished.countDown()
                        }
                        else -> result.notImplemented()
                    }
                }
            headless.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:nox_iptv/services/content_updates.dart",
                "contentUpdateBackgroundMain"
            ), if (setTime) listOf("setTime") else emptyList())
        } catch (e: Exception) {
            ContentUpdateWork.record(applicationContext,
                mapOf("result" to "error(engine ${e.javaClass.simpleName})"), "closed", startedAt)
            finished.countDown()
        }
    }

    private fun cleanup() {
        engine?.destroy()
        engine = null
        ContentUpdateWork.headlessRunning = false
        ContentUpdateWork.gate.release(lease)
        lease = null
    }

    override fun onStopped() {
        closed.set(true)
        finished.countDown()
        main.post { cleanup() }
    }
}
