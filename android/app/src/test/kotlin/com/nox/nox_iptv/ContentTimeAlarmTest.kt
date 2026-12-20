// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import java.util.Calendar
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ContentTimeAlarmTest {
    private val montreal = TimeZone.getTimeZone("America/Montreal")

    private fun at(y: Int, mo: Int, d: Int, h: Int, mi: Int, zone: TimeZone = montreal): Long {
        val c = Calendar.getInstance(zone)
        c.clear()
        c.set(y, mo - 1, d, h, mi, 0)
        return c.timeInMillis
    }

    private fun wall(ms: Long, zone: TimeZone = montreal): String {
        val c = Calendar.getInstance(zone)
        c.timeInMillis = ms
        return "%04d-%02d-%02d %02d:%02d".format(c.get(Calendar.YEAR),
            c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH),
            c.get(Calendar.HOUR_OF_DAY), c.get(Calendar.MINUTE))
    }

    @Test fun parse_takesHoursAndMinutesOnly() {
        assertEquals(4 to 30, ContentTimeAlarm.parse("04:30"))
        assertEquals(4 to 5, ContentTimeAlarm.parse("4:05"))
        assertNull(ContentTimeAlarm.parse("off"))
        assertNull(ContentTimeAlarm.parse("24:00"))
        assertNull(ContentTimeAlarm.parse(null))
    }

    @Test fun today_whenStillAhead() {
        val next = ContentTimeAlarm.nextAt(4, 30, 0, at(2026, 12, 17, 1, 0), montreal)
        assertEquals("2026-12-17 04:30", wall(next))
    }

    @Test fun tomorrow_whenPassed() {
        val next = ContentTimeAlarm.nextAt(4, 30, 0, at(2026, 12, 17, 4, 30), montreal)
        assertEquals("2026-12-18 04:30", wall(next))
    }

    @Test fun thisDevicesMinutesAreAdded() {
        val next = ContentTimeAlarm.nextAt(4, 30, 7, at(2026, 12, 17, 4, 32), montreal)
        assertEquals("2026-12-17 04:37", wall(next))
    }

    @Test fun anOffsetPastMidnight_isTodaysRun() {
        // 23:58 + 10 min = 00:08: yesterday's run is the one still ahead.
        val next = ContentTimeAlarm.nextAt(23, 58, 10, at(2026, 12, 17, 0, 2), montreal)
        assertEquals("2026-12-17 00:08", wall(next))
    }

    @Test fun dstSpringForward_keepsTheWallTime() {
        // Montreal moves 02:00 -> 03:00 on 2027-03-14.
        val next = ContentTimeAlarm.nextAt(4, 30, 0, at(2027, 3, 13, 12, 0), montreal)
        assertEquals("2027-03-14 04:30", wall(next))
        // 16.5 h on the wall, 15.5 h of real time.
        assertEquals(15L * 3600_000 + 30 * 60_000, next - at(2027, 3, 13, 12, 0))
    }

    @Test fun dstFallBack_keepsTheWallTime() {
        // Montreal moves 02:00 -> 01:00 on 2026-11-01.
        val next = ContentTimeAlarm.nextAt(4, 30, 0, at(2026, 10, 31, 12, 0), montreal)
        assertEquals("2026-11-01 04:30", wall(next))
    }

    @Test fun retries_stayInsideTheWindow() {
        val fired = 1_000_000_000L
        assertTrue(ContentTimeAlarm.shouldRetry(fired, fired))
        assertTrue(ContentTimeAlarm.shouldRetry(fired, fired + 2 * 3600_000L))
        assertFalse(ContentTimeAlarm.shouldRetry(fired, fired + 3 * 3600_000L - 10 * 60_000L))
        assertFalse(ContentTimeAlarm.shouldRetry(0, fired))
    }

    @Test fun waits_onlyWhenTheBoxWasInUse() {
        assertTrue(ContentTimeAlarm.shouldWait("busy(in_use)"))
        assertTrue(ContentTimeAlarm.shouldWait("stopped(in_use)"))
        assertTrue(ContentTimeAlarm.shouldWait("stopped(app_opened)"))
        assertFalse(ContentTimeAlarm.shouldWait("ok"))
        assertFalse(ContentTimeAlarm.shouldWait("partial"))
        assertFalse(ContentTimeAlarm.shouldWait("stopped(time)"))
    }
}
