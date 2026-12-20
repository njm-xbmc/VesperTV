// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.net.Uri
import android.os.Build
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Settings > Playback > Play in another app (Dart: ExternalPlayer): a full-screen play goes to
 * another player app installed here (VLC, MX Player, Just Player...) instead of VesperTV's own.
 *
 * Intent extras sent (all on one ACTION_VIEW, `setDataAndType(link, VIDEO)`, any video type):
 * - `title` (String): VLC (`PLAY_EXTRA_ITEM_TITLE`), MX Player and Just Player (`API_TITLE`).
 * - `position` (ms): Int for MX Player / Just Player (`bundle.getInt`; a Long reads 0 there), Long
 *   for VLC (`getLong`). Only sent when there is a place to resume.
 * - VLC is opened at its VideoPlayerActivity, not its link handler (see [vlcPlayer]).
 * - `headers` (String[] key, value, key, value...): MX Player. VLC and Just Player don't read
 *   headers from an intent (their sources have no such extra), so they send their own User-Agent.
 * - `return_result` (Boolean): MX Player / Just Player only send their result when asked.
 * - `forcename` (String) and `startfrom` (Int ms): Vimu's title and start (ExternalPlayerExtras).
 * Results read back (onActivityResult): MX Player / Just Player `position` / `duration` (Int ms,
 * left out when playback completed) + `end_by` ("user" / "playback_completion"). Vimu `position` /
 * `duration` (Int ms) with result code 0 = stopped, 1 = played to the end, 4 = failed. VLC (opened in
 * its own task, no result): its media session's place, followed while it plays
 * ([VlcProgressWatch]), answered when VesperTV is back on screen.
 * Sources: VLC https://wiki.videolan.org/Android_Player_Intents/ and vlc-android
 * VideoPlayerActivity.kt (`loadMedia`, `exit`) + resources Constants.kt (`PLAY_EXTRA_*`);
 * MX Player https://sites.google.com/site/mxvpen/api ("result will not be returned unless directly
 * specifying activity class name" for http(s) links: a picked app is launched by its activity);
 * Just Player github.com/moneytoo/Player PlayerActivity.java (`API_*` constants, `finish()`).
 */
class ExternalPlayerBridge(private val activity: Activity) {
    companion object {
        const val PLAY_REQUEST = 4714
        private const val TAG = "VesperExternalPlayer"
        private const val VIDEO = "video/*"
        private const val VLC = ExternalPlayerExtras.VLC
        private const val VLC_PLAYER = "org.videolan.vlc.gui.video.VideoPlayerActivity"
    }

    /** The open hand-off: answered when the other app closes (or VesperTV comes back without it). */
    private var pending: MethodChannel.Result? = null

    /** The app picked in Settings for it; null = Android's chooser. */
    private var pendingPackage: String? = null

    /**
     * The other app's answer when VesperTV's process was gone while it played (Shield: Vimu, a
     * big film, Android took VesperTV's memory): Android starts VesperTV again and hands the
     * answer to the new activity, before Dart is up. Dart asks for it once ("coldResult") with
     * its own note of the hand-off (which app, which title). Kal-el23 (Discord, Shield + Vimu):
     * "it always goes back to who's watching" and nothing was marked watched.
     */
    private var cold: Triple<Int, String?, Map<String, Any?>>? = null

    /** VLC's place, read from its media session while it plays (VLC sends no result). */
    private var vlcWatch: VlcProgressWatch? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "apps" -> result.success(apps())
            "check" -> {
                val target = target(call.argument<String>("url"), call.argument<String>("package"))
                if (target.error != null) result.error(target.error, target.detail, null)
                else result.success(null)
            }
            "open" -> open(call, result)
            "coldResult" -> {
                val answer = cold
                cold = null
                result.success(answer?.let { (code, action, extras) ->
                    ExternalPlayerExtras.result(code, action, extras, call.argument<String>("package"))
                })
            }
            else -> result.notImplemented()
        }
    }

    private fun viewIntent(uri: Uri) = Intent(Intent.ACTION_VIEW).setDataAndType(uri, VIDEO)

    /** Activities (other than VesperTV's) that open [intent]'s link as a video. */
    private fun handlers(intent: Intent): List<ResolveInfo> =
        try {
            activity.packageManager.queryIntentActivities(intent, PackageManager.MATCH_DEFAULT_ONLY)
                .filter { it.activityInfo?.packageName != activity.packageName }
        } catch (e: Exception) {
            Log.w(TAG, "query failed: ${e.javaClass.simpleName}")
            emptyList()
        }

    /** Settings' Player app list: one entry per app, by its name. */
    private fun apps(): List<Map<String, String>> {
        val pm = activity.packageManager
        val byPackage = LinkedHashMap<String, String>()
        for (sample in listOf("http://example.invalid/video.mp4", "https://example.invalid/video.ts")) {
            for (info in handlers(viewIntent(Uri.parse(sample)))) {
                val app = info.activityInfo ?: continue
                if (app.packageName in byPackage) continue
                val label = try {
                    app.applicationInfo.loadLabel(pm).toString()
                } catch (_: Exception) {
                    info.loadLabel(pm).toString()
                }
                byPackage[app.packageName] = label.ifBlank { app.packageName }
            }
        }
        return byPackage.entries.sortedBy { it.value.lowercase() }
            .map { mapOf("package" to it.key, "label" to it.value) }
    }

    private class Target(
        val intent: Intent? = null,
        val activityName: String? = null,
        val error: String? = null,
        val detail: String? = null,
    )

    /**
     * Who opens [url]: the picked app's own activity (APP_GONE when it isn't installed any more,
     * CANT_OPEN when it doesn't take this kind of link), or any app for Ask each time (NO_APP).
     */
    private fun target(url: String?, pkg: String?): Target {
        if (url.isNullOrEmpty()) return Target(error = "NO_URL", detail = "no link")
        val intent = viewIntent(Uri.parse(url))
        if (pkg.isNullOrEmpty()) {
            return if (handlers(intent).isEmpty()) Target(error = "NO_APP", detail = "no player app")
            else Target(intent = intent)
        }
        val installed = try {
            activity.packageManager.getApplicationInfo(pkg, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
        if (!installed) return Target(error = "APP_GONE", detail = pkg)
        intent.setPackage(pkg)
        val match = handlers(intent).firstOrNull()
            ?: return Target(error = "CANT_OPEN", detail = pkg)
        return Target(intent = intent, activityName = vlcPlayer(pkg) ?: match.activityInfo.name)
    }

    /**
     * VLC's own video player (singleTask, exported), opened directly in VLC's task (see [open]).
     * Through its link handler (StartActivity) for a result, VLC relaunched its player twice and
     * closed it within a second, before the stream answered (Homatics, VLC 3.7.2, 2026-12-03:
     * "the app flashed but VLC doesn't play it"); `am start` of the same link with NEW_TASK +
     * CLEAR_TASK played, also with VLC already open. Null when this VLC has no such activity.
     */
    private fun vlcPlayer(pkg: String): String? {
        if (pkg != VLC) return null
        return try {
            val info = activity.packageManager.getActivityInfo(ComponentName(pkg, VLC_PLAYER), 0)
            if (info.exported) VLC_PLAYER else null
        } catch (_: Exception) {
            null
        }
    }

    private fun open(call: MethodCall, result: MethodChannel.Result) {
        val pkg = call.argument<String>("package")
        val target = target(call.argument<String>("url"), pkg)
        val intent = target.intent
        if (intent == null) {
            result.error(target.error ?: "NO_APP", target.detail, null)
            return
        }
        val position = call.argument<Number>("position")?.toLong() ?: 0L
        val extras = ExternalPlayerExtras.launch(
            pkg, call.argument<String>("title"), call.argument<Map<String, String>>("headers"), position)
        for ((name, value) in extras) {
            when (value) {
                is String -> intent.putExtra(name, value)
                is Int -> intent.putExtra(name, value)
                is Long -> intent.putExtra(name, value)
                is Boolean -> intent.putExtra(name, value)
                is Array<*> -> intent.putExtra(name, value.map { it.toString() }.toTypedArray())
            }
        }
        // Leaving for the other app is VesperTV's doing, not the user's Home: no phone
        // picture-in-picture (PhonePictureInPicture.onUserLeaveHint).
        intent.addFlags(Intent.FLAG_ACTIVITY_NO_USER_ACTION)
        val launch = if (target.activityName != null) {
            intent.setClassName(pkg!!, target.activityName)
        } else {
            Intent.createChooser(intent, call.argument<String>("chooserTitle")).apply {
                addFlags(Intent.FLAG_ACTIVITY_NO_USER_ACTION)
                // VesperTV opens no video links today; never offer it if it ever does.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    val own = try {
                        activity.packageManager.queryIntentActivities(intent, 0)
                            .filter { it.activityInfo?.packageName == activity.packageName }
                            .map { ComponentName(it.activityInfo.packageName, it.activityInfo.name) }
                    } catch (_: Exception) {
                        emptyList()
                    }
                    if (own.isNotEmpty()) putExtra(Intent.EXTRA_EXCLUDE_COMPONENTS, own.toTypedArray())
                }
            }
        }
        // VLC's player runs in VLC's own task, cleared first, and is not opened for a result:
        // opened for a result it landed in a second task beside VLC's (VLC already open), VLC's
        // service reopened it in its own task and the two players stopped each other (Homatics,
        // 1157). A new task never sends a result anyway; onResume closes the hand-off.
        val ownTask = target.activityName == VLC_PLAYER
        if (ownTask) launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        // An older hand-off that never came back.
        pending?.success(null)
        pending = result
        pendingPackage = pkg
        vlcWatch?.cancel()
        vlcWatch = null
        try {
            if (ownTask) {
                activity.startActivity(launch)
                vlcWatch = VlcProgressWatch(activity.applicationContext,
                    call.argument<String>("title")).also { it.start() }
            } else {
                activity.startActivityForResult(launch, PLAY_REQUEST)
            }
            Log.i(TAG, "opened ${pkg ?: "the chooser"}${if (position > 0) " from ${position / 1000} s" else ""}")
        } catch (e: Exception) {
            // ActivityNotFoundException, SecurityException (a non-exported activity)...
            pending = null
            result.error("CANT_OPEN", e.javaClass.simpleName, null)
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PLAY_REQUEST) return false
        // Another app's bundle: one it can't give us must not end VesperTV.
        @Suppress("DEPRECATION")
        val extras = try {
            data?.extras?.let { b -> b.keySet().associateWith { b.get(it) } }
        } catch (e: RuntimeException) {
            Log.w(TAG, "answer unreadable: ${e.javaClass.simpleName}")
            null
        } ?: emptyMap()
        val result = pending
        if (result == null) {
            // No hand-off open in this process: it died while the other app played.
            Log.i(TAG, "answer after a cold start (code $resultCode)")
            cold = Triple(resultCode, data?.action, extras)
            return true
        }
        pending = null
        result.success(ExternalPlayerExtras.result(resultCode, data?.action, extras, pendingPackage))
        return true
    }

    /**
     * Back on screen with the hand-off still open: the other app finished without a result (one
     * that started in its own task, for example). onActivityResult comes before onResume.
     */
    fun onResume() {
        val result = pending ?: return
        pending = null
        val watch = vlcWatch
        vlcWatch = null
        result.success(watch?.finish())
    }

    fun close() {
        vlcWatch?.cancel()
        vlcWatch = null
        pending?.success(null)
        pending = null
    }
}
