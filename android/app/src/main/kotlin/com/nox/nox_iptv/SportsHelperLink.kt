// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/**
 * Sports Trak through the "VesperTV Sports helper" add-on (android/sportshelper, 2026-12-03): ESPN
 * refuses most VPN servers, and VPN apps split traffic per app, so the viewer leaves the helper out
 * of the VPN and Sports Trak's score requests go through it (Dart `SportsHelperClient`). The
 * helper's FetchProvider answers only VesperTV (signature permission + caller check) and only for
 * the score sites.
 *
 * Channel `vespertv/sports_helper`: `status` -> {installed, version}; `fetch` {url} ->
 * {status, retryAfter, body} or an error (Dart then asks the site itself). Since the helper's
 * version 2 ("VesperTV VPN helper", 2026-12-19) also V-Musik's lookups: `music` {url, method,
 * headers, body} -> {status, body} (the provider's `call`, not a pipe: the player API is a POST).
 * `vpn` -> whether the active network is a VPN; `openVpnSettings` -> Android's VPN settings
 * (false when the device has no such page).
 */
object SportsHelperLink {
    private const val TAG = "VesperSportsHelper"
    const val ADDON = "com.nox.nox_iptv.sportshelper"
    private const val AUTHORITY = "$ADDON.fetch"
    private val io = Executors.newFixedThreadPool(4)
    private val main = Handler(Looper.getMainLooper())

    fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(status(context))
            "vpn" -> result.success(vpnOn(context))
            "openVpnSettings" -> result.success(openVpnSettings(context))
            "music" -> {
                val url = call.argument<String>("url")
                val method = call.argument<String>("method") ?: "GET"
                val headers = call.argument<Map<String, String>>("headers") ?: emptyMap()
                val body = call.argument<ByteArray>("body")
                if (url == null) {
                    result.error("NO_URL", "url missing", null)
                    return
                }
                val app = context.applicationContext
                io.execute {
                    try {
                        val reply = music(app, url, method, headers, body)
                        main.post { result.success(reply) }
                    } catch (e: Exception) {
                        Log.w(TAG, "music lookup through the helper failed: ${e.javaClass.simpleName}")
                        main.post { result.error("FETCH_FAILED", e.javaClass.simpleName, null) }
                    }
                }
            }
            "fetch" -> {
                val url = call.argument<String>("url")
                if (url == null) {
                    result.error("NO_URL", "url missing", null)
                    return
                }
                val app = context.applicationContext
                io.execute {
                    try {
                        val reply = fetch(app, url)
                        main.post { result.success(reply) }
                    } catch (e: Exception) {
                        Log.w(TAG, "fetch through the helper failed: ${e.javaClass.simpleName}")
                        main.post { result.error("FETCH_FAILED", e.javaClass.simpleName, null) }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    /** Whether the active network goes through a VPN (wording only: Dart says which fix). */
    private fun vpnOn(context: Context): Boolean = try {
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val caps = cm.getNetworkCapabilities(cm.activeNetwork)
        caps?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true
    } catch (_: Exception) {
        false
    }

    private fun openVpnSettings(context: Context): Boolean = try {
        val intent = Intent(Settings.ACTION_VPN_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (intent.resolveActivity(context.packageManager) == null) {
            false
        } else {
            context.startActivity(intent)
            true
        }
    } catch (_: Exception) {
        false
    }

    private fun music(
        context: Context, url: String, method: String, headers: Map<String, String>, body: ByteArray?,
    ): Map<String, Any> {
        val extras = Bundle().apply {
            putString("url", url)
            putString("method", method)
            putBundle("headers", Bundle().apply { headers.forEach { (k, v) -> putString(k, v) } })
            if (body != null) putByteArray("body", body)
        }
        val reply = context.contentResolver.call(
            Uri.parse("content://$AUTHORITY"), "music", null, extras)
            ?: throw IllegalStateException("an older helper")
        reply.getString("error")?.let { throw IllegalStateException(it) }
        return mapOf(
            "status" to reply.getInt("status"),
            "body" to (reply.getByteArray("body") ?: ByteArray(0)),
        )
    }

    private fun status(context: Context): Map<String, Any> = try {
        val info = context.packageManager.getPackageInfo(ADDON, 0)
        @Suppress("DEPRECATION")
        val version = if (android.os.Build.VERSION.SDK_INT >= 28) {
            info.longVersionCode.toInt()
        } else {
            info.versionCode
        }
        mapOf("installed" to true, "version" to version)
    } catch (_: Exception) {
        mapOf("installed" to false, "version" to 0)
    }

    private fun fetch(context: Context, url: String): Map<String, Any> {
        val uri = Uri.Builder().scheme("content").authority(AUTHORITY).appendPath("get")
            .appendQueryParameter("u", url).build()
        val input = context.contentResolver.openInputStream(uri)
            ?: throw IllegalStateException("no stream")
        input.use { stream ->
            // First line: "<status> <Retry-After or ->".
            val head = StringBuilder()
            while (true) {
                val b = stream.read()
                if (b < 0) throw IllegalStateException("cut short")
                if (b == '\n'.code) break
                head.append(b.toChar())
                if (head.length > 64) throw IllegalStateException("bad head")
            }
            val parts = head.toString().trim().split(' ')
            val status = parts[0].toInt()
            val retryAfter = parts.getOrNull(1)?.takeIf { it != "-" } ?: ""
            val body = ByteArrayOutputStream()
            stream.copyTo(body)
            return mapOf("status" to status, "retryAfter" to retryAfter, "body" to body.toByteArray())
        }
    }
}
