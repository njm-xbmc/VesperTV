// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.app.ActivityManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import androidx.tvprovider.media.tv.TvContractCompat

/**
 * Settings > Help > Reset VesperTV (lib/services/app_reset.dart): erases everything the app keeps
 * on this device, like Android's own Clear storage, then the process ends. Backups in
 * Download/VesperTV are MediaStore files outside the app's data and stay.
 */
object AppReset {
    private const val TAG = "VesperReset"

    /** False when Android refused; the process ends when it worked. */
    fun run(context: Context): Boolean {
        removeLauncherRows(context)
        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        val ok = try {
            am?.clearApplicationUserData() == true
        } catch (e: Exception) {
            Log.w(TAG, "clearApplicationUserData failed: ${e.javaClass.simpleName}")
            false
        }
        Log.i(TAG, "clearApplicationUserData: $ok")
        return ok
    }

    /**
     * Our preview channels (their programmes go with them) and Watch Next rows: the TV provider
     * may keep them after the app's data is gone. An app only sees its own rows. Best effort.
     */
    private fun removeLauncherRows(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val pm = context.packageManager
        if (!pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK) &&
            !pm.hasSystemFeature(PackageManager.FEATURE_TELEVISION)
        ) {
            return
        }
        val resolver = context.contentResolver
        try {
            val n = resolver.delete(TvContractCompat.Channels.CONTENT_URI, null, null)
            Log.i(TAG, "launcher channels removed: $n")
        } catch (e: Exception) {
            Log.w(TAG, "launcher channels not removed: ${e.javaClass.simpleName}")
        }
        try {
            val n = resolver.delete(TvContractCompat.WatchNextPrograms.CONTENT_URI, null, null)
            Log.i(TAG, "Watch Next rows removed: $n")
        } catch (e: Exception) {
            Log.w(TAG, "Watch Next rows not removed: ${e.javaClass.simpleName}")
        }
    }
}
