package com.nox.nox_iptv

import android.app.ActivityManager
import android.app.UiModeManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.StatFs
import androidx.core.content.FileProvider
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Exposes ActivityManager's real device memory info to Dart — Flutter has
 * no built-in way to ask "how much RAM does this specific device have",
 * and the app's image cache ceiling needs that to scale itself per device
 * instead of using one fixed number for every Firestick regardless of how
 * much headroom it actually has (see main.dart's _configureImageCache).
 * Mirrors how Glide, the standard Android image-loading library, sizes
 * its own cache via ActivityManager.isLowRamDevice()/getMemoryInfo().
 *
 * Also exposes the "install a downloaded update APK" flow for
 * AppUpdateService's in-app "Check for Updates" — no Flutter plugin
 * covers this on its own, since it involves both a permission check only
 * meaningful on Android 8+ and handing another app (the system installer)
 * a content:// URI via FileProvider, which needs the provider declared in
 * AndroidManifest.xml/res/xml/file_paths.xml.
 */
class MainActivity : FlutterActivity() {
    private var assistBridge: RemoteAssistBridge? = null
    private var remoteShortcut: RemoteShortcut? = null
    companion object {
        // Activity recreation must not delete an APK downloaded in this
        // process while the system installer may still be reading it.
        private var cleanedUpdateApk = false
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        if (!cleanedUpdateApk) {
            cleanedUpdateApk = true
            JavaCrashNote.install(applicationContext)
            UpdateAttempts(this).checkAtStart()
            try {
                val leftover = File(cacheDir, "noxplayer_update.apk")
                if (leftover.isFile && !leftover.delete()) {
                    Log.w("VesperUpdater", "Could not remove the previous update APK")
                }
            } catch (_: Exception) {
                // Cache cleanup must never prevent the app from starting.
                Log.w("VesperUpdater", "Could not clean the previous update APK")
            }
        }
        super.onCreate(savedInstanceState)
        semanticsGate.start()
        // Settings > Startup > Open by itself: Send log says so (AutoStart.kt).
        if (savedInstanceState == null) AutoStart.noteStart(intent)
    }

    /** The last arrow this window got, for Send log's KeyFlood lines (key_flood_log.dart). */
    private var lastArrow: String? = null
    private var lastArrowDevice = -1
    private var lastArrowLate = 0L

    override fun dispatchKeyEvent(event: android.view.KeyEvent): Boolean {
        if (event.action == android.view.KeyEvent.ACTION_DOWN &&
            event.keyCode in android.view.KeyEvent.KEYCODE_DPAD_UP..android.view.KeyEvent.KEYCODE_DPAD_RIGHT) {
            lastArrowLate = android.os.SystemClock.uptimeMillis() - event.eventTime
            if (lastArrow == null || event.deviceId != lastArrowDevice) {
                lastArrowDevice = event.deviceId
                // Null = made by software (an app, a virtual keyboard), no device behind it.
                lastArrow = event.device?.let { "\"${it.name}\"${if (it.isVirtual) " (virtual)" else ""}" }
                    ?: "no input device (id ${event.deviceId})"
            }
        }
        return super.dispatchKeyEvent(event)
    }

    /** No accessibility tree for services that only filter keys (SemanticsGate). */
    private val semanticsGate by lazy { SemanticsGate(this) { flutterEngine } }

    private val MEMORY_CHANNEL = "com.nox.nox_iptv/device_memory"
    private val UPDATE_CHANNEL = "com.nox.nox_iptv/app_update"
    private val DEVICE_CHANNEL = "com.nox.nox_iptv/device_type"
    private val BACKUP_CHANNEL = "com.nox.nox_iptv/backup"
    private val backupStore by lazy { BackupStore(this) }
    private val localImportStore by lazy { LocalImportStore(this) }
    private val recorderBridge by lazy { RecorderBridge(this) }
    private val displayModes by lazy { DisplayModes(this) }
    private val overlayProbe by lazy { OverlayProbeBridge(this) }
    private val voiceBridge by lazy { VoiceBridge(this) }
    private val launcherChannels by lazy { LauncherChannels(this) }
    private val syncLinks = SyncLinkBridge()
    private val ytmLinks = YtmLinkBridge()
    private val externalPlayer by lazy { ExternalPlayerBridge(this) }

    /**
     * Native video surface (beta, Settings > Interface > Background video): Flutter starts
     * transparent so the vendored player's SurfaceView behind it shows through the video
     * hole (see NativeVideoSurface in third_party/video_player_android). Read once at
     * launch from Flutter's SharedPreferences file, so the switch applies after a restart.
     * getBackgroundMode, not getTransparencyMode: FlutterActivity derives the transparent
     * window, the render mode (texture) and the transparency all from it (Flutter 3.47);
     * overriding only getTransparencyMode left the window opaque (+423).
     */
    override fun getBackgroundMode(): BackgroundMode {
        val on = nativeVideoSurfaceOn()
        Log.i("VesperNativeSurface", "startup: native video surface ${if (on) "ON (transparent Flutter view)" else "off"}, " +
            "${Build.MANUFACTURER} ${Build.MODEL} SDK ${Build.VERSION.SDK_INT}")
        return if (on) BackgroundMode.transparent else super.getBackgroundMode()
    }

    /**
     * The switch, or when it was never touched: on for a TV box, off for a phone or tablet.
     * It is for TV boxes (washed-out HDR, green flashes under the guide); on phones the
     * surface moved under every scrolled frame made a scrolling page jump back to the top
     * (Sports Trak with a game in the small player, 2026-12-05; off fixed it). Dart's
     * AppPreferences.nativeVideoSurface uses the same default (isTelevision).
     */
    private fun nativeVideoSurfaceOn(): Boolean =
        getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getBoolean("flutter.vesper_native_video_surface", isTelevisionDevice())

    /** TV UI mode, or the leanback / television feature (Fire TV reports its UI mode unevenly). */
    private fun isTelevisionDevice(): Boolean {
        val uiModeManager = getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
        val isTvUiMode = uiModeManager.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION
        // Leanback is what a TV launcher requires of an app, and is present on Fire TV even
        // where the UI mode is reported inconsistently, so either signal is enough.
        val hasLeanback =
            packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK) ||
                packageManager.hasSystemFeature(PackageManager.FEATURE_TELEVISION)
        return isTvUiMode || hasLeanback
    }

    /**
     * A SurfaceView even when transparent (Flutter's default for a transparent background is a
     * TextureView): a TextureView sends every UI frame through Android's own renderer a second
     * time, blended over the window. On the Homatics (Mali-G31) Android's frames took 61 ms
     * (median, 69 % janky) on top of Flutter's ~30 ms and the groups column scrolled choppily
     * (owner, 2026-11-12). A transparent FlutterSurfaceView goes on top (setZOrderOnTop) and the
     * compositor stacks it over the video SurfaceView.
     */
    override fun getRenderMode(): RenderMode {
        // Advanced > Device fixes > Draw the menus inside the app window (on by default since
        // +789, as until +745): a TextureView. With the menus on their own SurfaceView layer the
        // Homatics' GPU blended that layer on top of drawing it (dumpsys SurfaceFlinger: CLIENT)
        // and at 4K HDR10 output frames showed half-drawn while a channel played (owner photos,
        // 2026-11-14; 8-bit SDR output hid it). As a TextureView: video + window, both DEVICE,
        // Flutter raster 17-26 ms instead of 32-52 ms, Android frames 23 ms median.
        //
        // Only with the native video surface (the switch is only shown then): with it off the
        // window is opaque and Flutter's own default is a SurfaceView, as before +789. +789..1014
        // forced the TextureView there too, and the guide preview (a Hybrid Composition platform
        // view without the native surface) crashed the Google TV Streamer's PowerVR driver
        // (glDrawArrays null pointer on the main thread, GitHub #23, LOG-FHGWYY).
        val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val texture = nativeVideoSurfaceOn() &&
            prefs.getBoolean("flutter.vesper_ui_texture", true)
        Log.i("VesperNativeSurface", "startup: menus drawn on a ${if (texture) "TextureView" else "SurfaceView"}")
        return if (texture) RenderMode.texture else RenderMode.surface
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (!voiceBridge.onPermissionResult(requestCode, grantResults) &&
            !backupStore.onPermissionResult(requestCode, grantResults)) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }

    @Deprecated("Activity result API; FlutterActivity still routes through this")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!localImportStore.onActivityResult(requestCode, resultCode, data) &&
            !backupStore.onActivityResult(requestCode, resultCode, data) &&
            !externalPlayer.onActivityResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    private val phonePip by lazy { PhonePictureInPicture(this) }
    private val tvSystemPip by lazy { TvSystemPip(this) { isTelevisionDevice() } }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        phonePip.onUserLeaveHint()
        // TV PiP: Home / another app = coming back means full screen; a system panel doesn't.
        io.flutter.plugins.videoplayer.FloatingPlayer.noteUserLeft()
    }

    override fun onPictureInPictureModeChanged(active: Boolean, config: Configuration) {
        super.onPictureInPictureModeChanged(active, config)
        phonePip.onModeChanged(active)
        tvSystemPip.onModeChanged(active)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        AutoStart.noteStart(intent)
        setIntent(intent)
        AppFront.onNewIntent(this, intent)
        voiceBridge.onIntent(intent)
        launcherChannels.onIntent(intent)
        syncLinks.onIntent(intent)
        ytmLinks.onIntent(intent)
        // Vesper Remote's shortcut while the app runs: the remote page over what's open.
        remoteShortcut?.onIntent(intent)
        // V-Musik's notification tapped: Dart opens what's playing.
        if (intent.getStringExtra(MusicService.EXTRA_OPEN) == "music") {
            MusicLink.send(mapOf("kind" to "open"))
        }
    }

    override fun onResume() {
        super.onResume()
        AppFront.onResume(this)
        // After any onActivityResult: a hand-off still open came back without one.
        externalPlayer.onResume()
        RemoteKeysLink.onResume(this)
        semanticsGate.schedule()
    }

    override fun onPause() {
        RemoteKeysLink.onPause(this)
        super.onPause()
    }

    override fun onStart() {
        super.onStart()
        tvSystemPip.onStart()
        EpisodeAlertsWork.gate.setVisible(true)
        ContentUpdateWork.gate.setVisible(true)
        SportsNotifications.onVisible(applicationContext, true)
    }

    override fun onStop() {
        EpisodeAlertsWork.gate.setVisible(false)
        ContentUpdateWork.gate.setVisible(false)
        SportsNotifications.onVisible(applicationContext, false)
        super.onStop()
        phonePip.onStop()
        AppFront.onStop()
        tvSystemPip.onStop()
    }

    override fun onDestroy() {
        // The player is gone with the activity: downloads mustn't keep
        // waiting for a connection it no longer holds (a full exit while
        // a one-connection account was playing).
        DownloadPolicy.clearStreams()
        assistBridge?.release()
        localImportStore.close()
        externalPlayer.close()
        voiceBridge.dispose()
        semanticsGate.stop()
        super.onDestroy()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        ContentUpdateWork.disconnect(flutterEngine)
        MusicLink.disconnect()
        // The app's Dart side is gone: so are its WireGuard tunnels (the next start makes them again).
        WireGuardEngine.channel = null
        WireGuardEngine.stopAll()
        // ...and its V-Musik server: no wake / Wi-Fi locks with nothing serving (the next start
        // turns them on again with the server).
        MusicServerService.stop(applicationContext)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Android 11+ keeps why each recent process ended (low memory kill,
     * native crash, not responding…), which the next launch's logcat
     * can't show. Newest first, one line each, for Send log.
     */
    private fun lastExits(): List<String> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
        return try {
            val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val stamp = java.text.SimpleDateFormat("MM-dd HH:mm:ss", java.util.Locale.US)
            am.getHistoricalProcessExitReasons(packageName, 0, 5).flatMap { e ->
                val reason = when (e.reason) {
                    android.app.ApplicationExitInfo.REASON_ANR -> "not responding"
                    android.app.ApplicationExitInfo.REASON_CRASH -> "crash (java)"
                    android.app.ApplicationExitInfo.REASON_CRASH_NATIVE -> "crash (native)"
                    android.app.ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "too many resources"
                    android.app.ApplicationExitInfo.REASON_EXIT_SELF -> "exited itself"
                    android.app.ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "start failed"
                    android.app.ApplicationExitInfo.REASON_LOW_MEMORY -> "low memory"
                    android.app.ApplicationExitInfo.REASON_OTHER -> "other"
                    android.app.ApplicationExitInfo.REASON_PERMISSION_CHANGE -> "permission change"
                    android.app.ApplicationExitInfo.REASON_SIGNALED -> "signal ${e.status}"
                    android.app.ApplicationExitInfo.REASON_USER_REQUESTED -> "user stopped it"
                    android.app.ApplicationExitInfo.REASON_USER_STOPPED -> "user stopped it"
                    android.app.ApplicationExitInfo.REASON_DEPENDENCY_DIED -> "dependency died"
                    else -> "unknown ${e.reason}"
                }
                val process = if (e.processName == packageName) "" else " ${e.processName}"
                listOf(
                    "${stamp.format(java.util.Date(e.timestamp))}$process $reason" +
                        " importance=${e.importance}" +
                        " pss=${e.pss / 1024}MB rss=${e.rss / 1024}MB" +
                        (e.description?.let { " ($it)" } ?: "")
                ) + nativeCrashLines(e) +
                    if (e.reason == android.app.ApplicationExitInfo.REASON_CRASH) {
                        JavaCrashNote.linesFor(this, e.timestamp)
                    } else {
                        emptyList()
                    }
            }
        } catch (e: Exception) {
            listOf("unavailable: ${e.javaClass.simpleName}")
        }
    }

    /**
     * Android 12+: where a native crash happened ([TombstoneSummary]), from the crash report
     * Android keeps for this app. Nothing on older versions or when the report is gone.
     */
    private fun nativeCrashLines(e: android.app.ApplicationExitInfo): List<String> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            e.reason != android.app.ApplicationExitInfo.REASON_CRASH_NATIVE
        ) return emptyList()
        return try {
            val bytes = e.traceInputStream?.use { input ->
                val out = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(64 * 1024)
                while (out.size() < 4 * 1024 * 1024) {
                    val n = input.read(buffer)
                    if (n < 0) break
                    out.write(buffer, 0, n)
                }
                out.toByteArray()
            } ?: return listOf("  (no crash report kept)")
            TombstoneSummary.summarize(bytes)
        } catch (x: Exception) {
            listOf("  (crash report unreadable: ${x.javaClass.simpleName})")
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.nox.nox_iptv/storage_import")
            .setMethodCallHandler(localImportStore::handle)

        phonePip.connect(flutterEngine.dartExecutor.binaryMessenger)
        tvSystemPip.connect(flutterEngine.dartExecutor.binaryMessenger)

        // V-Musik's player (MusicService) and the song lookups it asks Dart for.
        MusicLink.connect(flutterEngine.dartExecutor.binaryMessenger, applicationContext)

        // Vesper AI: speech recognizer, text-to-speech, assistant launch.
        voiceBridge.connect(flutterEngine.dartExecutor.binaryMessenger)
        voiceBridge.onIntent(intent)

        // TV launcher rows (Watch Next, Favourites) and their cards' links.
        launcherChannels.connect(flutterEngine.dartExecutor.binaryMessenger)
        launcherChannels.onIntent(intent)

        // Sync > Link a device's QR scanned with this phone's camera.
        syncLinks.connect(flutterEngine.dartExecutor.binaryMessenger)
        syncLinks.onIntent(intent)

        // V-Musik > YouTube Music account: a TV's "Use your phone" link, and the
        // sign-in's own sealed file (never in a backup).
        ytmLinks.connect(flutterEngine.dartExecutor.binaryMessenger)
        ytmLinks.onIntent(intent)
        SecretBox.connect(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        // Sign in on this TV: Google's page takes the remote (WebViewFocus.kt).
        WebViewFocus.connect(this, flutterEngine.dartExecutor.binaryMessenger)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/goal_overlay_probe")
            .setMethodCallHandler(overlayProbe::handle)

        // Settings > Remote buttons: buttons the box keeps — see RemoteKeysLink (the add-on).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/remote_keys")
            .setMethodCallHandler { call, result -> RemoteKeysLink.handle(this, call, result) }

        // The full-screen player's left / right swipes on a phone: the media volume (MediaVolume.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/media_volume")
            .setMethodCallHandler { call, result -> MediaVolume.handle(this, call, result) }

        // Sports Trak through the "VesperTV Sports helper" add-on (SportsHelperLink.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/sports_helper")
            .setMethodCallHandler { call, result -> SportsHelperLink.handle(this, call, result) }

        // Settings > Help > Remote assistance: a helper's presses + screen frames (RemoteAssistBridge.kt).
        // Vesper Remote's shortcuts (the app icon's long press, Add to Home screen, the remote-only start).
        val remoteChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/remote_shortcut")
        val remote = RemoteShortcut(this, remoteChannel)
        remoteShortcut = remote
        remoteChannel.setMethodCallHandler(remote::handle)

        // Vesper Remote's keys (keyDown / keyUp) and its low-latency Wi-Fi go through it too.
        val remoteAssist = RemoteAssistBridge(this)
        assistBridge = remoteAssist
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/assist")
            .setMethodCallHandler(remoteAssist::handle)

        // Settings > Help > Speed test: the internet download with native TLS (SpeedTestDownload.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/speedtest")
            .setMethodCallHandler { call, result -> SpeedTestDownload.handle(call, result) }

        // Settings > Startup > Open by itself (AutoStart.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/auto_start")
            .setMethodCallHandler { call, result -> AutoStart.handle(this, call, result) }
        // Settings > Playback > Play in another app (ExternalPlayerBridge.kt, Dart ExternalPlayer).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/external_player")
            .setMethodCallHandler(externalPlayer::handle)
        // Media Hub usenet streams (UsenetEngine.kt, Dart UsenetStreams).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/usenet")
            .setMethodCallHandler { call, result -> UsenetEngine.handle(applicationContext, call, result) }
        // WireGuard per playlist (WireGuardEngine.kt, Dart PlaylistWireGuard).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/wireguard").also { ch ->
            WireGuardEngine.channel = ch
            ch.setMethodCallHandler { call, result -> WireGuardEngine.handle(applicationContext, call, result) }
        }
        // V-Musik server's keep-awake (MusicServerService.kt, Dart MusicServerKeepAwake).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/music_server")
            .setMethodCallHandler { call, result -> MusicServerService.handle(applicationContext, call, result) }

        // Settings > Backup & restore — see BackupStore.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_CHANNEL)
            .setMethodCallHandler { call, result -> backupStore.handle(call, result) }

        // Sports Trak recording — see RecorderService / RecorderScheduler.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/recorder")
            .setMethodCallHandler { call, result -> recorderBridge.handle(call, result) }

        SportsNotifications.connect(this, flutterEngine)
        EpisodeAlertsWork.connect(applicationContext, flutterEngine,
            { intent?.getBooleanExtra("vespertv_episode_alert", false) == true },
            { intent?.removeExtra("vespertv_episode_alert") })

        // Settings > Startup > Update while VesperTV is closed — see ContentUpdateWorker.
        ContentUpdateWork.connect(applicationContext, flutterEngine)

        // "Notify me" new-episode alerts — see EpisodeNotifier.
        val episodeNotifier = EpisodeNotifier(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/notify")
            .setMethodCallHandler { call, result -> episodeNotifier.handle(call, result) }

        // Settings > Interface > Display: Match frame rate / resolution — see DisplayModes.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vespertv/display")
            .setMethodCallHandler { call, result -> displayModes.handle(call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MEMORY_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getMemoryInfo") {
                val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                val memoryInfo = ActivityManager.MemoryInfo()
                activityManager.getMemoryInfo(memoryInfo)
                result.success(
                    mapOf(
                        "totalMemBytes" to memoryInfo.totalMem,
                        "isLowRamDevice" to activityManager.isLowRamDevice,
                        "availMemBytes" to memoryInfo.availMem,
                        "lowMemory" to memoryInfo.lowMemory
                    )
                )
            } else if (call.method == "lastExits") {
                // Send log: why the previous processes ended. A low-memory
                // kill leaves no line in the app's own log (Fire TV Stick,
                // Media Hub show page right after a 4K episode, 2026-11-16).
                // Off the main thread: a native crash's report is read too.
                Thread {
                    val lines = lastExits()
                    runOnUiThread { result.success(lines) }
                }.start()
            } else {
                result.notImplemented()
            }
        }

        // Is this actually a television? Asked because the previous
        // "auto" layout heuristic compared MediaQuery width against a
        // fixed logical-pixel threshold, and a 1080p TV running at 2x
        // density reports 960dp — under the threshold — so every Android
        // TV box and Fire Stick silently got the phone layout on first
        // launch. Screen size cannot distinguish a TV from a tablet;
        // Android's own UI mode can.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "isTelevision") {
                result.success(isTelevisionDevice())
            } else if (call.method == "sdkInt") {
                result.success(Build.VERSION.SDK_INT)
            } else if (call.method == "deviceName") {
                // The name the owner gave this device in Android's settings
                // (Settings.Global.DEVICE_NAME, API 25+). Null = none / can't
                // read; Dart then falls back to the model.
                result.success(
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N_MR1) {
                            android.provider.Settings.Global.getString(
                                contentResolver,
                                android.provider.Settings.Global.DEVICE_NAME
                            )?.trim()?.takeIf { it.isNotEmpty() }
                        } else {
                            null
                        }
                    } catch (e: Exception) {
                        null
                    }
                )
            } else if (call.method == "takeFrontNote") {
                // Who brought VesperTV back to the front (AppFront).
                result.success(AppFront.take())
            } else if (call.method == "lastArrow") {
                result.success(lastArrow?.let { "$it, $lastArrowLate ms late" })
            } else if (call.method == "keyboardShown") {
                // Whether the on-screen keyboard is up (TvTextFieldGate). A
                // floating TV keyboard (Google TV's Gboard) never reports a
                // size, and Back closes it without a word to the app, so the
                // field stayed "typing" and Down only moved its cursor
                // (V-Musik search, onn box, 2026-12-05). Its window's IME
                // source still says visible / not visible (checked on the
                // Android TV emulator). Null = can't tell (before Android 11).
                result.success(
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                        window.decorView.rootWindowInsets
                            ?.isVisible(android.view.WindowInsets.Type.ime())
                    } else {
                        null
                    }
                )
            } else if (call.method == "timeZoneId") {
                // IANA name (Tuliprox weekly server recordings keep the
                // device's wall-clock time across daylight saving).
                result.success(java.util.TimeZone.getDefault().id)
            } else if (call.method == "moveTaskToBack") {
                // Warm exit (AppExit.warm): like the remote's Home key, the
                // process and engine stay, so the next launch is instant.
                result.success(moveTaskToBack(true))
            } else if (call.method == "resetApp") {
                // Settings > Help > Reset VesperTV: the process ends when it
                // worked (AppReset.kt).
                val ok = AppReset.run(applicationContext)
                result.success(ok)
            } else if (call.method == "restartApp") {
                // Sync's Restart now: a cold start loads the settings held for
                // the next launch. Fire TV only has the Leanback launch intent.
                val launch = packageManager.getLaunchIntentForPackage(packageName)
                    ?: packageManager.getLeanbackLaunchIntentForPackage(packageName)
                val component = launch?.component
                if (component == null) {
                    result.success(false)
                } else {
                    startActivity(Intent.makeRestartActivityTask(component))
                    result.success(true)
                    Runtime.getRuntime().exit(0)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAvailableStorageBytes" -> {
                    try {
                        result.success(StatFs(cacheDir.absolutePath).availableBytes)
                    } catch (_: Exception) {
                        result.error("STORAGE_CHECK_FAILED", "Storage check failed", null)
                    }
                }
                "lastInstallFailure" -> result.success(UpdateAttempts.lastFailure)
                "canRequestInstalls" -> {
                    // Only a real gate on Android 8 (API 26)+ — earlier
                    // versions have no per-app "unknown sources" toggle at
                    // all, installing from any source just works.
                    val canInstall = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        packageManager.canRequestPackageInstalls()
                    } else {
                        true
                    }
                    result.success(canInstall)
                }
                "requestInstallPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val intent = Intent(android.provider.Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES)
                        intent.data = Uri.parse("package:$packageName")
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                    }
                    result.success(null)
                }
                // Add-ons: an install session, so Android 13+ doesn't lock their
                // accessibility service as a restricted setting (SessionInstall.kt).
                "installApkSession" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath == null) {
                        result.error("NO_PATH", "filePath argument missing", null)
                        return@setMethodCallHandler
                    }
                    val context = applicationContext
                    Thread {
                        try {
                            SessionInstall.install(context, File(filePath))
                            runOnUiThread { result.success(null) }
                        } catch (e: Exception) {
                            runOnUiThread { result.error("INSTALL_FAILED", e.message, null) }
                        }
                    }.start()
                }
                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath == null) {
                        result.error("NO_PATH", "filePath argument missing", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val file = File(filePath)
                        val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, "application/vnd.android.package-archive")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        UpdateAttempts(this).record(
                            file, intent.resolveActivity(packageManager)?.packageName)
                        startActivity(intent)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("INSTALL_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
