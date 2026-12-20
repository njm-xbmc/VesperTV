// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * V-Musik server (owner, 2026-12-06): while its switch is on, the box stays awake (partial wake
 * lock) and keeps its Wi-Fi at full power (Wi-Fi locks), with an ongoing notification, so phones
 * and Apple TVs keep playing from it with the screen off.
 *
 * The server itself is Dart (lib/services/music_server/) in the app's Flutter engine. A warm exit
 * (Back, moveTaskToBack) keeps the engine and this service; a full exit destroys the engine, and
 * MainActivity.cleanUpFlutterEngine stops this too (no locks held with nothing serving). Not
 * sticky: if the process dies, the Dart side starts it again at the next launch.
 *
 * MethodChannel `vespertv/music_server` (Dart MusicServerKeepAwake): `start` {title, text,
 * channel?} -> Boolean (false = Android refused, e.g. Android 12+ while the app is not on screen),
 * `stop`, `running` -> Boolean, `standbyHint` -> String? ([MusicServerStandby]),
 * `openStandbySettings` -> Boolean (the warning's Open energy modes button).
 */
class MusicServerService : Service() {
    companion object {
        private const val TAG = "VesperMusicServer"
        private const val ACTION_STOP = "com.nox.nox_iptv.MUSIC_SERVER_STOP"
        private const val CHANNEL_ID = "vespertv_music_server"
        private const val NOTIFICATION_ID = 4716
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_TEXT = "text"
        private const val EXTRA_CHANNEL = "channel"

        /**
         * Asked to start and not stopped since: a stop has something to stop. Cleared only where a
         * stop takes effect, never in onDestroy: a start asked between a stop and the old service's
         * onDestroy would be forgotten, and the next stop skipped (locks held, nothing serving).
         */
        @Volatile
        private var started = false

        /** In the foreground with its locks held. */
        @Volatile
        var running = false
            private set

        fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
            when (call.method) {
                "start" -> result.success(
                    start(
                        context,
                        call.argument<String>("title") ?: "V-Musik server",
                        call.argument<String>("text") ?: "",
                        call.argument<String>("channel"),
                    )
                )
                "stop" -> {
                    stop(context)
                    result.success(null)
                }
                "running" -> result.success(running)
                "standbyHint" -> result.success(MusicServerStandby.of(context))
                "openStandbySettings" -> result.success(MusicServerStandby.openSettings(context))
                else -> result.notImplemented()
            }
        }

        /** Starts it, or updates its notification when it already runs. */
        fun start(context: Context, title: String, text: String, channel: String?): Boolean {
            val intent = Intent(context, MusicServerService::class.java)
                .putExtra(EXTRA_TITLE, title)
                .putExtra(EXTRA_TEXT, text)
                .putExtra(EXTRA_CHANNEL, channel)
            return try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
                started = true
                true
            } catch (e: Exception) {
                // Android 12+ refuses it from the background
                // (ForegroundServiceStartNotAllowedException); the Dart side can ask again on screen.
                Log.w(TAG, "not started: ${e.javaClass.simpleName}")
                false
            }
        }

        /**
         * Stops it. Through a stop command queued after any pending start, never stopService: a
         * service stopped before it answered startForegroundService with startForeground crashes
         * the app ("did not then call Service.startForeground").
         */
        fun stop(context: Context) {
            if (!started) return
            val intent = Intent(context, MusicServerService::class.java).setAction(ACTION_STOP)
            try {
                context.startService(intent)
            } catch (e: Exception) {
                Log.w(TAG, "stop command refused (${e.javaClass.simpleName}), stopping directly")
                try {
                    context.stopService(Intent(context, MusicServerService::class.java))
                    started = false
                } catch (_: Exception) {
                }
            }
        }
    }

    private var wakeLock: PowerManager.WakeLock? = null
    private val wifiLocks = mutableListOf<WifiManager.WifiLock>()

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            releaseLocks()
            running = false
            leaveForeground()
            // Only when no start came after this stop (one still to come must find the service).
            if (stopSelfResult(startId)) {
                started = false
                Log.i(TAG, "off")
            }
            return START_NOT_STICKY
        }
        // Foreground first: every startForegroundService must be answered within seconds.
        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "V-Musik server"
        val text = intent?.getStringExtra(EXTRA_TEXT) ?: ""
        if (!goForeground(notification(title, text, intent?.getStringExtra(EXTRA_CHANNEL)))) {
            if (stopSelfResult(startId)) started = false
            return START_NOT_STICKY
        }
        val wasRunning = running
        acquireLocks()
        running = true
        if (!wasRunning) {
            val standby = MusicServerStandby.of(this)
            Log.i(TAG, "on: wake lock + ${wifiLocks.size} Wi-Fi lock(s)" +
                (standby?.let { ", standby: $it" } ?: ""))
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        releaseLocks()
        running = false
        super.onDestroy()
    }

    private fun goForeground(n: Notification): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(NOTIFICATION_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(NOTIFICATION_ID, n)
            }
            true
        } catch (e: Exception) {
            Log.e(TAG, "no foreground: $e")
            false
        }
    }

    private fun leaveForeground() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION") stopForeground(true)
        }
    }

    private fun notification(title: String, text: String, channelName: String?): Notification {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            // Again each time: an existing channel only takes the (translated) new name.
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    channelName?.takeIf { it.isNotBlank() } ?: "V-Musik server",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply { setShowBadge(false) }
            )
        }
        val open = packageManager.getLaunchIntentForPackage(packageName)?.let {
            it.putExtra(AppFront.EXTRA, "music_server_notification")
            PendingIntent.getActivity(
                this, 0, it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
        @Suppress("DEPRECATION")
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, CHANNEL_ID) else Notification.Builder(this)
        b.setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setContentIntent(open)
        if (Build.VERSION.SDK_INT >= 31) {
            b.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return b.build()
    }

    /** Held until the switch goes off: a server has no end time to put on them. */
    @SuppressLint("WakelockTimeout")
    private fun acquireLocks() {
        if (wakeLock == null) {
            try {
                val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "VesperTV:music-server")
                    .apply { setReferenceCounted(false); acquire() }
            } catch (e: Exception) {
                Log.w(TAG, "no wake lock: $e")
            }
        }
        if (wifiLocks.isEmpty()) {
            try {
                val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
                // Low latency only works with the screen on and VesperTV in front; Android uses
                // the high-performance lock the rest of the time (screen off, another app).
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    wifiLocks += wm.createWifiLock(
                        WifiManager.WIFI_MODE_FULL_LOW_LATENCY, "VesperTV:music-server-low-latency"
                    )
                }
                @Suppress("DEPRECATION")
                wifiLocks += wm.createWifiLock(
                    WifiManager.WIFI_MODE_FULL_HIGH_PERF, "VesperTV:music-server"
                )
                for (lock in wifiLocks) {
                    lock.setReferenceCounted(false)
                    lock.acquire()
                }
            } catch (e: Exception) {
                // Ethernet-only boxes may have no Wi-Fi service at all.
                Log.w(TAG, "no Wi-Fi lock: $e")
            }
        }
    }

    private fun releaseLocks() {
        try {
            wakeLock?.takeIf { it.isHeld }?.release()
        } catch (_: Exception) {
        }
        wakeLock = null
        for (lock in wifiLocks) {
            try {
                if (lock.isHeld) lock.release()
            } catch (_: Exception) {
            }
        }
        wifiLocks.clear()
    }
}

/**
 * Why the box may stop answering the V-Musik server while it is in standby, for the server's
 * settings page; a code the Dart side translates, or null.
 */
object MusicServerStandby {
    /**
     * Android 13+ Low Power Standby is on (Google TV's energy modes below Increased): in standby
     * Android cuts the network and wake locks of every app it doesn't exempt, foreground services
     * included.
     */
    const val LOW_POWER_STANDBY = "low_power_standby"

    /**
     * A Fire TV: Amazon's Low Power Mode starts whenever it sleeps and can't be turned off; what it
     * leaves running for apps isn't documented.
     */
    const val FIRE_TV = "fire_tv"

    /** Google TV's Energy modes screen (TvSettings' EnergyModesActivity, exported). */
    private const val GOOGLE_TV_ENERGY_MODES = "com.google.android.tv.settings.energymodes"

    /**
     * The box's energy modes (Google TV), else its Settings: where Low Power Standby is turned
     * down. False = neither opened.
     */
    fun openSettings(context: Context): Boolean {
        for (action in arrayOf(GOOGLE_TV_ENERGY_MODES, Settings.ACTION_SETTINGS)) {
            try {
                context.startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (_: Exception) {
                // Not on this box (ActivityNotFoundException): the next one.
            }
        }
        return false
    }

    fun hint(lowPowerStandby: Boolean, exempt: Boolean, fireTv: Boolean): String? = when {
        lowPowerStandby && !exempt -> LOW_POWER_STANDBY
        fireTv -> FIRE_TV
        else -> null
    }

    fun of(context: Context): String? {
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val lowPowerStandby = Build.VERSION.SDK_INT >= 33 &&
            try { pm.isLowPowerStandbyEnabled } catch (_: Exception) { false }
        val exempt = Build.VERSION.SDK_INT >= 34 &&
            try { pm.isExemptFromLowPowerStandby } catch (_: Exception) { false }
        val fireTv = context.packageManager.hasSystemFeature("amazon.hardware.fire_tv")
        return hint(lowPowerStandby, exempt, fireTv)
    }
}
