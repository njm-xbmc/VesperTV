// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.app.Activity
import android.app.PictureInPictureParams
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import android.util.Rational
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * TV boxes: Android's own picture in picture, the fallback for VesperTV's window over other apps
 * (TvPip / FloatingPlayer). Google TV's own home screen hides other apps' overlay windows
 * (HVACMike, onn 4K Pro, 2026-12-16: the window kept playing but wasn't drawn there), and some
 * Fire TVs have no Display over other apps at all. Android TV's system PiP works on Android 14+
 * boxes and on Fire OS (TiviMate uses it).
 *
 * Dart (lib/services/tv_system_pip.dart) asks [enter] from the player's PiP tile: the whole
 * activity goes into PiP and Dart shows only the video. Android tells us back to full size
 * (`modeChanged` false while started) or closed (the PiP window dismissed: the activity stops
 * while in PiP, or leaves PiP stopped): `closed`. The phone's PiP (PhonePictureInPicture) is a
 * separate path and stays off on TV boxes.
 */
class TvSystemPip(private val activity: Activity, private val television: () -> Boolean) {
    private var channel: MethodChannel? = null
    private var inPip = false
    private var stopped = false
    private var entered = false

    private val fireOs: Boolean
        get() = Build.MANUFACTURER.equals("Amazon", ignoreCase = true)

    /** Why system PiP can't be used here, or null when it can. */
    private fun unavailable(): String? {
        val pm = activity.packageManager
        return when {
            !television() -> "not a TV box"
            Build.VERSION.SDK_INT < Build.VERSION_CODES.N -> "Android ${Build.VERSION.SDK_INT} is too old"
            !pm.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE) ->
                "the box has no picture in picture"
            !fireOs && Build.VERSION.SDK_INT < 34 ->
                "Android TV before 14 (API ${Build.VERSION.SDK_INT})"
            else -> null
        }
    }

    fun connect(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "vespertv/tv_system_pip").also { bridge ->
            bridge.setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> {
                        val why = unavailable()
                        result.success(
                            mapOf(
                                "possible" to (why == null),
                                "why" to why,
                                "sdk" to Build.VERSION.SDK_INT,
                                "fireOs" to fireOs,
                            )
                        )
                    }
                    "enter" -> result.success(enter(call.argument<Number>("aspect")?.toDouble()))
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun enter(ratio: Double?): String {
        unavailable()?.let { return it }
        // Android rejects ratios outside [1/2.39, 2.39].
        val safe = if (ratio != null && ratio.isFinite()) ratio.coerceIn(1.0 / 2.39, 2.39) else 16.0 / 9
        return try {
            entered = true
            val ok = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                activity.enterPictureInPictureMode(
                    PictureInPictureParams.Builder()
                        .setAspectRatio(Rational((safe * 10000).toInt(), 10000))
                        .build()
                )
            } else {
                // Fire OS 6 (Android 7.1): no params before Android 8.
                @Suppress("DEPRECATION")
                activity.enterPictureInPictureMode()
                true
            }
            if (!ok) entered = false
            Log.i(TAG, if (ok) "entered (aspect $safe)" else "Android refused")
            if (ok) "ok" else "Android refused"
        } catch (e: IllegalStateException) {
            entered = false
            Log.w(TAG, "refused: $e")
            "refused: ${e.message}"
        } catch (e: IllegalArgumentException) {
            entered = false
            Log.w(TAG, "bad params: $e")
            "refused: ${e.message}"
        }
    }

    fun onModeChanged(active: Boolean) {
        inPip = active
        if (!entered) return
        if (!active && stopped) {
            closed()
            return
        }
        Log.i(TAG, if (active) "in picture in picture" else "back to full screen")
        channel?.invokeMethod("modeChanged", active)
        if (!active) entered = false
    }

    fun onStart() {
        stopped = false
    }

    fun onStop() {
        stopped = true
        if (entered && inPip) closed()
    }

    private fun closed() {
        if (!entered) return
        entered = false
        Log.i(TAG, "closed")
        channel?.invokeMethod("closed", null)
    }

    private companion object {
        const val TAG = "VesperSysPip"
    }
}
