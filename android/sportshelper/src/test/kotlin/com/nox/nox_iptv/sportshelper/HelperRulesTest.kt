// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv.sportshelper

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

/** The helper fetches Sports Trak's score sites over https and nothing else: never an open proxy. */
class HelperRulesTest {
    @Test
    fun scoreSitesOverHttps_areAllowed() {
        val espn = HelperRules.allowed(
            "https://site.api.espn.com/apis/site/v2/sports/hockey/nhl/scoreboard?dates=20261203")
        assertNotNull(espn)
        assertEquals("site.api.espn.com", espn!!.host)
        assertNotNull(HelperRules.allowed("https://www.thesportsdb.com/api/v1/json/123/eventsday.php?d=2026-12-03"))
        assertNotNull(HelperRules.allowed("https://SITE.WEB.API.ESPN.COM/apis/site/v2/sports/cricket/scorepanel"))
        assertNotNull(HelperRules.allowed("https://api.stats.cfl.ca:443/teams"))
    }

    @Test
    fun anythingElse_isRefused() {
        assertNull(HelperRules.allowed(null))
        assertNull(HelperRules.allowed("http://site.api.espn.com/apis/x"))
        assertNull(HelperRules.allowed("https://example.com/"))
        assertNull(HelperRules.allowed("https://site.api.espn.com.evil.test/"))
        assertNull(HelperRules.allowed("https://user:pw@site.api.espn.com/"))
        assertNull(HelperRules.allowed("https://site.api.espn.com:8443/"))
        assertNull(HelperRules.allowed("https://provider.example:8080/live/u/p/1.ts"))
        assertNull(HelperRules.allowed("file:///data/data/com.nox.nox_iptv/x"))
        assertNull(HelperRules.allowed("not a url"))
    }

    @Test
    fun musicLookups_onlyThePlayerApiAndManifests() {
        assertNotNull(HelperRules.allowedMusic(
            "https://www.youtube.com/youtubei/v1/player?prettyPrint=false", "POST"))
        assertNotNull(HelperRules.allowedMusic("https://www.youtube.com/sw.js_data?hl=en", "GET"))
        assertNotNull(HelperRules.allowedMusic(
            "https://manifest.googlevideo.com/api/manifest/hls_variant/expire/1/id/x", "GET"))
        // The wrong verb, another path, the audio pieces, other hosts: refused.
        assertNull(HelperRules.allowedMusic("https://www.youtube.com/youtubei/v1/player", "GET"))
        assertNull(HelperRules.allowedMusic("https://www.youtube.com/youtubei/v1/browse", "POST"))
        assertNull(HelperRules.allowedMusic("https://www.youtube.com/watch?v=x", "GET"))
        assertNull(HelperRules.allowedMusic(
            "https://rr2---sn-abc.googlevideo.com/videoplayback?itag=234", "GET"))
        assertNull(HelperRules.allowedMusic("https://manifest.googlevideo.com/x", "POST"))
        assertNull(HelperRules.allowedMusic("http://www.youtube.com/sw.js_data", "GET"))
        assertNull(HelperRules.allowedMusic("https://www.youtube.com.evil.test/sw.js_data", "GET"))
        // The score sites never take a lookup, and lookups never take the score path.
        assertNull(HelperRules.allowedMusic("https://site.api.espn.com/apis/x", "GET"))
        assertNull(HelperRules.allowed("https://www.youtube.com/sw.js_data"))
    }

    @Test
    fun headers_onlyTheListedOnes() {
        val passed = HelperRules.headersToPass(mapOf(
            "Content-Type" to "application/json",
            "X-Goog-Visitor-Id" to "abc",
            "Cookie" to "SID=secret",
            "Authorization" to "SAPISIDHASH x",
            "User-Agent" to "bad\r\nInjected: 1",
        ))
        assertEquals(mapOf("content-type" to "application/json", "x-goog-visitor-id" to "abc"), passed)
    }
}
