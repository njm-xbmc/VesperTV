// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.util.Log

/**
 * Send-log diagnostics: who brought VesperTV back to the front (HVACMike, onn 4K Pro, LOG-RGYBPY:
 * Home with the TV PiP window up, and 2-5 s later VesperTV was in front again by itself). Every
 * intent of ours that opens VesperTV names itself in [EXTRA] (`pip_click`, `pip_notification`,
 * `music`, `autostart:<why>`, ...); an intent without one is told by its referrer (the launcher,
 * another app). A return with no new intent at all = the task came back without one (the
 * system's recents, a REORDER_TO_FRONT of an existing task that delivered none). Dart reads the
 * note when the app is on screen again (device channel `takeFrontNote`). Never changes anything.
 */
object AppFront {
    const val EXTRA = "vesper_from"
    private const val TAG = "VesperFront"

    private var stopped = false
    private var pendingIntent: String? = null

    @Volatile private var note: String? = null

    fun onStop() {
        stopped = true
        pendingIntent = null
    }

    fun onNewIntent(activity: Activity, intent: Intent) {
        if (!stopped) return
        pendingIntent = describe(activity, intent)
    }

    fun onResume(activity: Activity) {
        if (!stopped) return
        stopped = false
        val why = pendingIntent ?: "no new intent (the task came back by itself: recents, or a " +
            "reorder that delivered none)"
        pendingIntent = null
        note = why
        Log.i(TAG, "back in front from $why")
    }

    /** The last return's note, once. */
    fun take(): String? = note.also { note = null }

    private fun describe(activity: Activity, intent: Intent): String {
        val ours = intent.getStringExtra(EXTRA)
            ?: intent.getStringExtra(AutoStart.EXTRA)?.let { "autostart:$it" }
        val referrer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
            activity.referrer?.let { if (it.scheme == "android-app") it.host else it.toString() }
        } else {
            null
        }
        val launcher = intent.hasCategory(Intent.CATEGORY_LAUNCHER) ||
            intent.hasCategory(Intent.CATEGORY_LEANBACK_LAUNCHER)
        val from = ours ?: referrer?.let { "referrer $it${if (launcher) " (launcher intent)" else ""}" }
            ?: if (launcher) "the launcher intent (no referrer)" else "an intent with no sender"
        val flags = "0x" + Integer.toHexString(intent.flags)
        return "$from action=${intent.action ?: "none"} flags=$flags" +
            if (ours != null && referrer != null) " referrer=$referrer" else ""
    }
}
