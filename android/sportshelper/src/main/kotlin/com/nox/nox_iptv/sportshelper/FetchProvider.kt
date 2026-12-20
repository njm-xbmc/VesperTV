// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv.sportshelper

import android.content.ContentProvider
import android.content.ContentValues
import android.content.pm.PackageManager
import android.database.Cursor
import android.net.Uri
import android.os.Bundle
import android.os.ParcelFileDescriptor
import android.util.Log
import java.io.FileNotFoundException
import java.io.InputStream
import java.net.HttpURLConnection

/**
 * VesperTV opens `content://com.nox.nox_iptv.sportshelper.fetch/get?u=<https link>` for reading and
 * gets a pipe: first line `<HTTP status> <Retry-After or ->`, then the body. The request runs in
 * this app, which the viewer leaves out of the VPN, so ESPN sees the viewer's own connection (the
 * same as turning the VPN off for Sports Trak alone). Only VesperTV, only [HelperRules.ALLOWED].
 */
class FetchProvider : ContentProvider() {
    override fun onCreate(): Boolean = true

    private fun checkCaller() {
        val context = context ?: throw SecurityException("no context")
        val caller = callingPackage
        val pm = context.packageManager
        if (caller != HelperRules.VESPERTV ||
            pm.checkSignatures(context.packageName, caller) != PackageManager.SIGNATURE_MATCH
        ) {
            throw SecurityException("VesperTV only")
        }
    }

    /**
     * Version 2: V-Musik's lookups ([HelperRules.allowedMusic]): `call("music", null, extras)` with
     * `url`, `method` (GET / POST), `headers` (a Bundle of strings, [HelperRules.HEADERS] only) and
     * `body` (bytes, POST). Answers `status`, `body` (bytes, at most [HelperRules.MAX_CALL_BYTES]).
     * Runs on the caller's Binder thread (VesperTV calls it off its main thread).
     */
    override fun call(method: String, arg: String?, extras: Bundle?): Bundle? {
        if (method != "music" || extras == null) return null
        checkCaller()
        val verb = extras.getString("method") ?: "GET"
        val target = HelperRules.allowedMusic(extras.getString("url"), verb)
            ?: throw SecurityException("not a lookup this helper does")
        val given = extras.getBundle("headers")
        val headers = HelperRules.headersToPass(buildMap {
            given?.keySet()?.forEach { k -> given.getString(k)?.let { put(k, it) } }
        })
        val body = extras.getByteArray("body")
        if (body != null && body.size > HelperRules.MAX_POST_BYTES) {
            throw SecurityException("too big")
        }
        var connection: HttpURLConnection? = null
        try {
            connection = (java.net.URL(target.toString()).openConnection() as HttpURLConnection).apply {
                requestMethod = verb
                connectTimeout = 8_000
                readTimeout = 10_000
                instanceFollowRedirects = true
                for ((k, v) in headers) setRequestProperty(k, v)
                if (verb == "POST") {
                    doOutput = true
                    outputStream.use { it.write(body ?: ByteArray(0)) }
                }
            }
            val status = connection.responseCode
            val input: InputStream? =
                if (status >= 400) connection.errorStream else connection.inputStream
            val out = java.io.ByteArrayOutputStream()
            input?.use {
                val buffer = ByteArray(16 * 1024)
                while (true) {
                    val n = it.read(buffer)
                    if (n < 0) break
                    if (out.size() + n > HelperRules.MAX_CALL_BYTES) {
                        throw IllegalStateException("answer too big")
                    }
                    out.write(buffer, 0, n)
                }
            }
            return Bundle().apply {
                putInt("status", status)
                putByteArray("body", out.toByteArray())
            }
        } catch (e: SecurityException) {
            throw e
        } catch (e: Exception) {
            Log.w("VesperVpnHelper", "music lookup failed: ${e.javaClass.simpleName}")
            return Bundle().apply { putString("error", e.javaClass.simpleName) }
        } finally {
            connection?.disconnect()
        }
    }

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") throw SecurityException("read only")
        checkCaller()
        val target = HelperRules.allowed(uri.getQueryParameter("u"))
            ?: throw FileNotFoundException("not a score site")
        val pipe = ParcelFileDescriptor.createReliablePipe()
        val out = pipe[1]
        Thread({ fetch(target.toString(), out) }, "sports-helper-fetch").start()
        return pipe[0]
    }

    private fun fetch(url: String, out: ParcelFileDescriptor) {
        var connection: HttpURLConnection? = null
        try {
            connection = (java.net.URL(url).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 10_000
                readTimeout = 15_000
                instanceFollowRedirects = true
                setRequestProperty("Accept", "application/json")
                setRequestProperty("User-Agent", "VesperTV-SportsHelper/1.0")
            }
            val status = connection.responseCode
            val retryAfter = connection.getHeaderField("Retry-After")?.trim()
                ?.takeIf { it.isNotEmpty() && it.all(Char::isDigit) } ?: "-"
            val body: InputStream? = if (status >= 400) connection.errorStream else connection.inputStream
            ParcelFileDescriptor.AutoCloseOutputStream(out).use { stream ->
                stream.write("$status $retryAfter\n".toByteArray(Charsets.US_ASCII))
                if (body != null) {
                    val buffer = ByteArray(16 * 1024)
                    var total = 0
                    body.use {
                        while (true) {
                            val n = it.read(buffer)
                            if (n < 0) break
                            total += n
                            if (total > HelperRules.MAX_BYTES) break
                            stream.write(buffer, 0, n)
                        }
                    }
                }
            }
        } catch (e: Exception) {
            Log.w("SportsHelper", "fetch failed: ${e.javaClass.simpleName}")
            try {
                out.closeWithError(e.javaClass.simpleName)
            } catch (_: Exception) {
            }
        } finally {
            connection?.disconnect()
        }
    }

    override fun query(
        uri: Uri, projection: Array<out String>?, selection: String?,
        selectionArgs: Array<out String>?, sortOrder: String?,
    ): Cursor? = null

    override fun getType(uri: Uri): String? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int = 0
    override fun update(
        uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?,
    ): Int = 0
}
