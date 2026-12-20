// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv.sportshelper

import java.net.URI

/**
 * What the VPN helper (was "Sports helper") will fetch: HTTPS GETs to the score sites Sports Trak
 * reads, and V-Musik's song lookups (version 2, 2026-12-19: the music service's player API, a
 * POST, its visitor id and the song's HLS manifests; never the song's audio pieces, which stay on
 * VesperTV's own connection). Nothing else. Kept apart from [FetchProvider] (no Android types) so
 * the JVM tests can check it.
 */
object HelperRules {
    /** Sports Trak's score sources: ESPN, TheSportsDB, the CFL. */
    val ALLOWED = setOf(
        "site.api.espn.com",
        "site.web.api.espn.com",
        "www.thesportsdb.com",
        "cflscoreboard.cfl.ca",
        "api.stats.cfl.ca",
    )

    /** V-Musik's lookups: these hosts, and on www.youtube.com these paths only. */
    val MUSIC_GET_HOSTS = setOf("manifest.googlevideo.com")
    val MUSIC_PATHS = mapOf(
        "/youtubei/v1/player" to "POST",
        "/sw.js_data" to "GET",
    )
    const val MUSIC_HOST = "www.youtube.com"

    /** Request headers passed on (anything else is dropped: no cookies, no auth). */
    val HEADERS = setOf(
        "content-type", "origin", "referer", "user-agent", "accept-language",
        "x-youtube-client-name", "x-youtube-client-version", "x-goog-visitor-id",
    )

    /** A POST body bigger than this is refused (the player request is ~1 KB). */
    const val MAX_POST_BYTES = 64 * 1024

    /** A [FetchProvider.call] answer bigger than this is refused (Binder's limit is ~1 MB). */
    const val MAX_CALL_BYTES = 900 * 1024

    /** [url] with [method] when it is one of V-Musik's lookups, else null. */
    fun allowedMusic(url: String?, method: String?): URI? {
        val uri = https(url) ?: return null
        val host = uri.host.lowercase()
        if (host == MUSIC_HOST) {
            return if (MUSIC_PATHS[uri.rawPath] == method) uri else null
        }
        return if (host in MUSIC_GET_HOSTS && method == "GET") uri else null
    }

    /** The [HEADERS] of [headers] (names lower-cased, values without line breaks). */
    fun headersToPass(headers: Map<String, String>): Map<String, String> = buildMap {
        for ((k, v) in headers) {
            val name = k.lowercase()
            if (name in HEADERS && !v.contains('\n') && !v.contains('\r') && v.length <= 4096) {
                put(name, v)
            }
        }
    }

    /** VesperTV's package: the only app the helper answers (also signature-checked). */
    const val VESPERTV = "com.nox.nox_iptv"

    /** Bodies bigger than this are cut off (a busy NFL Sunday is a few hundred KB). */
    const val MAX_BYTES = 8 * 1024 * 1024

    /** [url] when it is an https link to an allowed host (no user info, no other port), else null. */
    fun allowed(url: String?): URI? {
        val uri = https(url) ?: return null
        return if (uri.host.lowercase() in ALLOWED) uri else null
    }

    private fun https(url: String?): URI? {
        if (url == null || url.length > 4096) return null
        val uri = try {
            URI(url)
        } catch (_: Exception) {
            return null
        }
        if (uri.scheme != "https" || uri.rawUserInfo != null) return null
        if (uri.port != -1 && uri.port != 443) return null
        if (uri.host == null) return null
        return uri
    }
}
