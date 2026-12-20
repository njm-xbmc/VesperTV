// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import android.app.Activity
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Vesper Remote's shortcuts on a phone (dev-notes/vesper-remote.md), channel `vespertv/remote_shortcut`:
 *  - `publish`: the app icon's long-press shortcut "Vesper Remote" (a dynamic shortcut: the same on the
 *    launcher as a static one, and it names this build's own package, alpha / debug too).
 *  - `pin`: "Add to Home screen" (ShortcutManager.requestPinShortcut, Android 8+); false when the launcher
 *    doesn't take pinned shortcuts.
 *  - `takeLaunch`: the activity was started by one of them (read once per activity): Dart opens the remote
 *    alone, Open on untouched.
 * A tap while the app runs comes through [onIntent]: Dart pushes the remote page over what's open.
 */
class RemoteShortcut(private val activity: Activity, private val channel: MethodChannel) {
    companion object {
        const val ID = "vesper_remote"
        const val EXTRA = "vesper_remote"

        /** A remote shortcut's intent, or `<scheme>://remote` from adb / another app. */
        fun isRemote(intent: Intent?): Boolean {
            if (intent == null) return false
            if (intent.getBooleanExtra(EXTRA, false)) return true
            val data = intent.data ?: return false
            return intent.action == Intent.ACTION_VIEW &&
                data.scheme?.startsWith("vespertv") == true && data.host == "remote"
        }
    }

    private var launchTaken = false

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeLaunch" -> {
                val was = !launchTaken && isRemote(activity.intent)
                launchTaken = true
                result.success(was)
            }
            "publish" -> result.success(publish())
            "canPin" -> result.success(canPin())
            "pin" -> result.success(pin())
            else -> result.notImplemented()
        }
    }

    /** A new intent for the running activity: a remote shortcut tapped. */
    fun onIntent(intent: Intent) {
        if (isRemote(intent)) channel.invokeMethod("open", null)
    }

    private fun intent(): Intent {
        val scheme = if (activity.packageName.contains(".alpha")) "vespertv-alpha" else "vespertv"
        return Intent(Intent.ACTION_VIEW, Uri.parse("$scheme://remote"), activity, MainActivity::class.java)
            .putExtra(EXTRA, true)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
    }

    private fun info(): ShortcutInfo? {
        if (Build.VERSION.SDK_INT < 25) return null
        return ShortcutInfo.Builder(activity, ID)
            .setShortLabel("Vesper Remote")
            .setLongLabel("Vesper Remote")
            .setIcon(Icon.createWithResource(activity, R.drawable.ic_shortcut_remote))
            .setIntent(intent())
            .build()
    }

    private fun manager(): ShortcutManager? =
        if (Build.VERSION.SDK_INT < 25) null else activity.getSystemService(ShortcutManager::class.java)

    private fun publish(): Boolean {
        return try {
            val m = manager() ?: return false
            val info = info() ?: return false
            // Added or updated by id; other shortcuts stay as they are.
            m.addDynamicShortcuts(listOf(info))
        } catch (_: Throwable) {
            false
        }
    }

    private fun canPin(): Boolean = try {
        Build.VERSION.SDK_INT >= 26 && manager()?.isRequestPinShortcutSupported == true
    } catch (_: Throwable) {
        false
    }

    private fun pin(): Boolean {
        if (Build.VERSION.SDK_INT < 26) return false
        return try {
            val m = manager() ?: return false
            if (!m.isRequestPinShortcutSupported) return false
            val info = info() ?: return false
            // The launcher asks the viewer (its own dialog), then puts it on the Home screen.
            m.requestPinShortcut(info, null)
        } catch (_: Throwable) {
            false
        }
    }
}
