package com.nox.nox_iptv

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.job.JobScheduler
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.util.Log
import androidx.work.WorkManager
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.TimeUnit

/**
 * Background jobs after a restart on boxes without a clock battery.
 *
 * Such a box boots at its firmware's date and takes the real time from the network a little
 * later. WorkManager schedules its jobs again when the app's process first starts after a boot
 * (BootReceiver starts it at once), and JobScheduler's wait = next run (stored: the real date) -
 * now (the firmware's date). On the owner's Homatics (firmware of May 22 2026) the hourly content
 * update and the 3-hourly episode alerts both waited 186 days after its 2026-11-27 reboot
 * (`dumpsys jobscheduler`: Delay=+185d20h): neither ran again.
 *
 * [repair] finds our WorkManager jobs that wait far longer than any wait we ask for and enqueues
 * them again, which computes a new wait. It runs when the clock is set ([WorkClockReceiver] on
 * TIME_SET: the network time arriving after boot), 3 minutes after a boot, and at every launch.
 */
object WorkClock {
    private const val TAG = "VesperWorkClock"
    private const val ACTION_CHECK = "com.nox.nox_iptv.WORK_CLOCK_CHECK"

    /** Our longest wait is 3 h (episode alerts' period and first delay). */
    val MAX_WAIT_MS: Long = TimeUnit.HOURS.toMillis(12)

    /** WorkManager's JobInfo extra naming the work (SystemJobInfoConverter). */
    private const val EXTRA_WORK_SPEC_ID = "EXTRA_WORK_SPEC_ID"

    private const val STATUS = "vespertv-work-clock"

    /** Our pending WorkManager jobs: work id -> the wait JobScheduler was given (ms). */
    fun pendingWaits(context: Context): Map<String, Long> {
        val scheduler = context.getSystemService(JobScheduler::class.java) ?: return emptyMap()
        val jobs = try {
            // WorkManager 2.10 schedules in its own namespace on Android 14+.
            if (Build.VERSION.SDK_INT >= 34) {
                scheduler.pendingJobsInAllNamespaces.values.flatten()
            } else {
                scheduler.allPendingJobs
            }
        } catch (e: Exception) {
            Log.w(TAG, "pending jobs unavailable: ${e.javaClass.simpleName}")
            return emptyMap()
        }
        val waits = HashMap<String, Long>()
        for (job in jobs) {
            val id = job.extras.getString(EXTRA_WORK_SPEC_ID) ?: continue
            waits[id] = job.minLatencyMillis
        }
        return waits
    }

    /** The wait JobScheduler was given for unique work [name], or null when none is pending. */
    fun waitOf(context: Context, name: String, waits: Map<String, Long> = pendingWaits(context)): Long? {
        val infos = try {
            WorkManager.getInstance(context).getWorkInfosForUniqueWork(name).get()
        } catch (_: Exception) {
            return null
        }
        val live = infos.firstOrNull { !it.state.isFinished } ?: return null
        return waits[live.id.toString()]
    }

    /** Off the main thread (WorkManager's queries block). True when a job was scheduled again. */
    fun repair(context: Context, why: String): Boolean {
        val app = context.applicationContext
        val waits = pendingWaits(app)
        var repaired = false
        val works = listOf<Pair<String, () -> Unit>>(
            ContentUpdateWork.NAME to { ContentUpdateWork.schedule(app, true, again = true) },
            EpisodeAlertsWork.NAME to { EpisodeAlertsWork.enqueue(app, again = true) },
        )
        for ((name, enqueueAgain) in works) {
            val wait = waitOf(app, name, waits) ?: continue
            if (!isBroken(wait)) continue
            enqueueAgain()
            repaired = true
            val line = "${stamp(System.currentTimeMillis())} $name waited ${describe(wait)}, " +
                "scheduled again ($why)"
            Log.i(TAG, line)
            app.getSharedPreferences(STATUS, Context.MODE_PRIVATE).edit()
                .putString("last", line).apply()
        }
        return repaired
    }

    fun isBroken(waitMs: Long) = waitMs > MAX_WAIT_MS

    /** Send log: the last repair, if any. */
    fun lastRepair(context: Context): String? =
        context.getSharedPreferences(STATUS, Context.MODE_PRIVATE).getString("last", null)

    /**
     * After a boot: once more 3 minutes later, in case the network time came while WorkManager
     * was still scheduling (TIME_SET first, then a wait from the firmware's date).
     */
    fun checkAfterBoot(context: Context) {
        try {
            val alarms = context.getSystemService(AlarmManager::class.java) ?: return
            val intent = Intent(context, WorkClockReceiver::class.java).setAction(ACTION_CHECK)
            val pending = PendingIntent.getBroadcast(context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            alarms.set(AlarmManager.ELAPSED_REALTIME,
                SystemClock.elapsedRealtime() + TimeUnit.MINUTES.toMillis(3), pending)
        } catch (e: Exception) {
            Log.w(TAG, "boot check not set: ${e.javaClass.simpleName}")
        }
    }

    /** "59m", "2h58m", "186d". */
    fun describe(ms: Long): String {
        val minutes = ms / 60_000
        return when {
            minutes < 60 -> "${minutes}m"
            minutes < 48 * 60 -> "${minutes / 60}h${minutes % 60}m"
            else -> "${minutes / (24 * 60)}d"
        }
    }

    private fun stamp(ms: Long) = SimpleDateFormat("MM-dd HH:mm", Locale.US).format(Date(ms))
}

/** The clock was set (network time after a boot), or [WorkClock.checkAfterBoot]'s alarm. */
class WorkClockReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val why = when (intent.action) {
            Intent.ACTION_TIME_CHANGED -> "clock set"
            Intent.ACTION_TIMEZONE_CHANGED -> "time zone set"
            else -> "after boot"
        }
        // The set-time alarm is wall-clock: worked out again from the new time.
        ContentTimeAlarm.arm(context)
        val pending = goAsync()
        Thread {
            try {
                // WorkManager may still be scheduling after the boot: let it finish first.
                if (why == "clock set") Thread.sleep(4_000)
                WorkClock.repair(context, why)
            } catch (_: Exception) {
            } finally {
                pending.finish()
            }
        }.start()
    }
}
