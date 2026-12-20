// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.work.Constraints
import androidx.work.Data
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequest
import androidx.work.WorkManager
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.TimeUnit

/**
 * Playlist Manager > Update content at a set time (Android, off by default; Critical's Discord
 * suggestion: "update my content at 04:30 every morning", after his Tuliprox refreshes at 04:00).
 *
 * The time is one household setting (synced: `flutter.vesper_content_update_time`, "HH:mm");
 * each device adds its own 0-10 minutes (`flutter.vesper_content_time_offset`, never synced) so
 * four devices of one sync don't ask the provider at once. An exact alarm (the recorder's
 * USE_EXACT_ALARM) fires [ContentTimeReceiver], which arms the next day's alarm and starts
 * [ContentUpdateWorker] once with [EXTRA_SET_TIME]: every playlist that updates on a schedule
 * and the guide, due or not. The box in use (on screen, someone watching) = tried again every
 * [RETRY_MINUTES] for [WINDOW_HOURS], then left for the next day. Armed again at every launch,
 * when the setting changes, after a boot and when the clock is set.
 */
object ContentTimeAlarm {
    private const val TAG = "ContentTime"
    const val WORK = "vespertv-content-time"
    const val EXTRA_SET_TIME = "setTime"
    private const val ACTION = "com.nox.nox_iptv.CONTENT_TIME"
    private const val STATUS = "vespertv-content-time"
    const val RETRY_MINUTES = 15L
    const val WINDOW_HOURS = 3L
    const val MAX_OFFSET = 10

    private fun flutterPrefs(context: Context) =
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

    private fun status(context: Context) =
        context.getSharedPreferences(STATUS, Context.MODE_PRIVATE)

    /** "04:30" -> (4, 30); anything else (off, missing) -> null. */
    fun parse(raw: String?): Pair<Int, Int>? {
        val m = Regex("""^(\d{1,2}):(\d{2})$""").find(raw?.trim() ?: return null) ?: return null
        val h = m.groupValues[1].toInt()
        val min = m.groupValues[2].toInt()
        if (h !in 0..23 || min !in 0..59) return null
        return h to min
    }

    fun time(context: Context): Pair<Int, Int>? =
        parse(flutterPrefs(context).getString("flutter.vesper_content_update_time", null))

    fun offset(context: Context): Int = try {
        flutterPrefs(context).getLong("flutter.vesper_content_time_offset", 0L)
            .toInt().coerceIn(0, MAX_OFFSET)
    } catch (_: ClassCastException) {
        0
    }

    private fun musicOnly(context: Context) =
        flutterPrefs(context).getBoolean("flutter.vesper_music_only", false)

    /**
     * The next alarm after [nowMs]: today's [hour]:[minute] + [offsetMinutes] when that is still
     * ahead (30 s of slack), else the next day's. The wall time is worked out for each date, so a
     * DST change in between keeps 04:30 at 04:30 (a time the clock skips moves on by the gap).
     */
    fun nextAt(hour: Int, minute: Int, offsetMinutes: Int, nowMs: Long, zone: TimeZone): Long {
        fun on(dayShift: Int): Long {
            val c = Calendar.getInstance(zone)
            c.timeInMillis = nowMs
            c.add(Calendar.DAY_OF_YEAR, dayShift)
            c.set(Calendar.HOUR_OF_DAY, hour)
            c.set(Calendar.MINUTE, minute)
            c.set(Calendar.SECOND, 0)
            c.set(Calendar.MILLISECOND, 0)
            c.add(Calendar.MINUTE, offsetMinutes)
            return c.timeInMillis
        }
        for (shift in -1..2) {
            val at = on(shift)
            if (at > nowMs + 30_000) return at
        }
        return on(1)
    }

    private fun pending(context: Context, flags: Int): PendingIntent? =
        PendingIntent.getBroadcast(context, 47_630,
            Intent(context, ContentTimeReceiver::class.java).setAction(ACTION),
            flags or PendingIntent.FLAG_IMMUTABLE)

    /** Sets (or cancels, when off) the next alarm from the saved time. */
    fun arm(context: Context) {
        val app = context.applicationContext
        try {
            val am = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val t = time(app)
            if (t == null || musicOnly(app)) {
                pending(app, PendingIntent.FLAG_NO_CREATE)?.let { am.cancel(it); it.cancel() }
                status(app).edit().remove("next").apply()
                return
            }
            val at = nextAt(t.first, t.second, offset(app), System.currentTimeMillis(),
                TimeZone.getDefault())
            val pi = pending(app, PendingIntent.FLAG_UPDATE_CURRENT)!!
            if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            }
            status(app).edit().putLong("next", at).apply()
        } catch (e: Exception) {
            Log.w(TAG, "alarm not set: ${e.javaClass.simpleName}")
        }
    }

    /** The alarm went off: tomorrow's is armed, today's run starts. */
    fun fired(context: Context) {
        val app = context.applicationContext
        status(app).edit().putLong("firedAt", System.currentTimeMillis()).apply()
        arm(app)
        if (time(app) == null) return
        enqueue(app, 0)
    }

    private fun enqueue(context: Context, delayMinutes: Long) {
        try {
            val request = OneTimeWorkRequest.Builder(ContentUpdateWorker::class.java)
                .setInputData(Data.Builder().putBoolean(EXTRA_SET_TIME, true).build())
                .setConstraints(Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.CONNECTED).build())
                .setInitialDelay(delayMinutes, TimeUnit.MINUTES)
                .build()
            WorkManager.getInstance(context)
                .enqueueUniqueWork(WORK, ExistingWorkPolicy.REPLACE, request)
        } catch (e: Exception) {
            Log.w(TAG, "run not started: ${e.javaClass.simpleName}")
        }
    }

    /** The box was in use (or the app opened mid-run): again later, inside the window. */
    fun retryLater(context: Context): Boolean {
        val app = context.applicationContext
        val firedAt = status(app).getLong("firedAt", 0L)
        val left = shouldRetry(firedAt, System.currentTimeMillis())
        if (left) enqueue(app, RETRY_MINUTES) else done(app, "skipped(in_use)")
        return left
    }

    /** The box was in use, or the app opened over a closed-app run: try again later. */
    fun shouldWait(result: String): Boolean =
        result.startsWith("busy") || result == "stopped(in_use)" ||
            result == "stopped(app_opened)"

    /** Another try still fits in the [WINDOW_HOURS] after the alarm. */
    fun shouldRetry(firedAt: Long, nowMs: Long): Boolean =
        firedAt > 0 && nowMs + TimeUnit.MINUTES.toMillis(RETRY_MINUTES) <
            firedAt + TimeUnit.HOURS.toMillis(WINDOW_HOURS)

    fun done(context: Context, outcome: String) {
        status(context.applicationContext).edit()
            .putLong("lastRun", System.currentTimeMillis())
            .putString("lastOutcome", outcome)
            .remove("firedAt").apply()
    }

    private fun stamp(ms: Long) = SimpleDateFormat("MM-dd HH:mm", Locale.US).format(Date(ms))

    /** Send log: `ContentUpdates: set time 04:30 (+3m this device), next alarm ..., last run ...`. */
    fun diagnostics(context: Context): String {
        val t = time(context) ?: return "ContentUpdates: set time off"
        val s = status(context)
        val next = s.getLong("next", 0L)
        val last = s.getLong("lastRun", 0L)
        return "ContentUpdates: set time %02d:%02d (+%dm this device), next alarm %s, last run %s"
            .format(Locale.US, t.first, t.second, offset(context),
                if (next == 0L) "none" else stamp(next),
                if (last == 0L) "never"
                else "${stamp(last)} ${s.getString("lastOutcome", "?")}") +
            (if (musicOnly(context)) " (off: Music only)" else "")
    }
}

/** [ContentTimeAlarm]'s alarm. */
class ContentTimeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Log.i("ContentTime", "alarm")
        ContentTimeAlarm.fired(context)
    }
}
