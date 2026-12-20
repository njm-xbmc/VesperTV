// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.content.Context
import android.media.AudioManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The phone's media volume for the player's left / right swipes (Dart MediaVolume, channel
 * vespertv/media_volume): "get" = 0..1, "set" level 0..1 with no system bar (the player draws its own).
 */
object MediaVolume {
    fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        val am = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        if (am == null) {
            result.success(null)
            return
        }
        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
        when (call.method) {
            "get" -> result.success(am.getStreamVolume(AudioManager.STREAM_MUSIC).toDouble() / max)
            "set" -> {
                val level = (call.argument<Double>("level") ?: 0.0).coerceIn(0.0, 1.0)
                try {
                    am.setStreamVolume(AudioManager.STREAM_MUSIC, Math.round(level * max).toInt(), 0)
                } catch (_: SecurityException) {
                    // Do Not Disturb refuses some volume changes.
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
