// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import android.app.Activity
import android.content.Context
import android.media.AudioManager
import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.InputDevice
import android.view.KeyCharacterMap
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import io.flutter.embedding.android.FlutterView
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger

/**
 * Remote assistance (dev-notes/remote-assist.md), channel `vespertv/assist`:
 *  - `encodeJpeg {rgba, w, h, q}`: a captured screen (Flutter's raw RGBA) as JPEG, off the main thread.
 *  - `key {code, hold}`: a helper's press, dispatched to this activity like the remote's own (same path:
 *    RemoteKeyService aside, Flutter and every key handler see it as a real press). [hold] > 0 = a long
 *    press with the usual repeats (400 ms, then every 50 ms), so hold menus open.
 *  - `tap {x, y, hold}`: a helper's click on the picture, as a finger on this window ([x], [y] = fractions
 *    of the Flutter view, which is what the picture shows; [hold] > 0 = a long press).
 *  - `scroll {x, y, dy}`: the helper's mouse wheel there ([dy] notches, up negative).
 * Only VesperTV's own window: no permission, never another app.
 */
class RemoteAssistBridge(private val activity: Activity) {
    private val main = Handler(Looper.getMainLooper())

    // One thread each for the app's life (an activity made again must not
    // add threads), and at most [MAX_PENDING] presses / clicks waiting: a flood of
    // long holds is dropped instead of playing out for minutes.
    companion object {
        private val encoder = Executors.newSingleThreadExecutor()
        private val injector = Executors.newSingleThreadExecutor()
        private val pending = AtomicInteger(0)
        private const val MAX_PENDING = 12
    }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "encodeJpeg" -> encode(call, result)
            "key" -> {
                val code = call.argument<Int>("code") ?: return result.error("bad", null, null)
                val hold = (call.argument<Int>("hold") ?: 0).coerceIn(0, 5000)
                press(code, hold.toLong())
                result.success(null)
            }
            "tap" -> {
                val x = call.argument<Double>("x") ?: return result.error("bad", null, null)
                val y = call.argument<Double>("y") ?: return result.error("bad", null, null)
                tap(x, y, (call.argument<Int>("hold") ?: 0).toLong())
                result.success(null)
            }
            "scroll" -> {
                val x = call.argument<Double>("x") ?: return result.error("bad", null, null)
                val y = call.argument<Double>("y") ?: return result.error("bad", null, null)
                scroll(x, y, call.argument<Int>("dy") ?: 0)
                result.success(null)
            }
            // Vesper Remote (dev-notes/vesper-remote.md): a phone's key going down / up, dispatched here
            // and now on the main thread (this handler runs there: no queue, no extra hop), the TV making
            // the repeats while it is held, as the remote's own key does.
            "keyDown" -> {
                val code = call.argument<Int>("code") ?: return result.error("bad", null, null)
                keyDown(code)
                result.success(null)
            }
            "keyUp" -> {
                val code = call.argument<Int>("code") ?: return result.error("bad", null, null)
                keyUp(code)
                result.success(null)
            }
            "keysUp" -> {
                for (code in held.keys.toList()) keyUp(code)
                result.success(null)
            }
            "lowLatency" -> {
                lowLatency(call.argument<Boolean>("on") ?: false)
                result.success(null)
            }
            // Vesper Remote's Volume - / + / Mute (owner, 2026-12-16): the box's own media volume (and,
            // on boxes that pass it on, the TV's over HDMI-CEC), with the system's volume bar. A key
            // dispatched to the activity would only reach VesperTV, never the system.
            "volume" -> result.success(volume(call.argument<String>("dir") ?: ""))
            "volumeLevel" -> result.success(volumeLevel())
            else -> result.notImplemented()
        }
    }

    private val audio: AudioManager?
        get() = activity.getSystemService(Context.AUDIO_SERVICE) as? AudioManager

    /** [dir] up / down / mute on STREAM_MUSIC; the level after it ([volumeLevel]). */
    private fun volume(dir: String): Map<String, Any>? {
        val am = audio ?: return null
        val how = when (dir) {
            "up" -> AudioManager.ADJUST_RAISE
            "down" -> AudioManager.ADJUST_LOWER
            "mute" -> AudioManager.ADJUST_TOGGLE_MUTE
            else -> return volumeLevel()
        }
        try {
            am.adjustStreamVolume(AudioManager.STREAM_MUSIC, how, AudioManager.FLAG_SHOW_UI)
        } catch (_: SecurityException) {
            // Do Not Disturb refuses a mute change on some systems.
        }
        return volumeLevel()
    }

    /** The media volume as 0-100 and whether it is muted. */
    private fun volumeLevel(): Map<String, Any>? {
        val am = audio ?: return null
        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
        val now = am.getStreamVolume(AudioManager.STREAM_MUSIC)
        val muted = am.isStreamMute(AudioManager.STREAM_MUSIC)
        return mapOf("level" to (now * 100 / max), "muted" to muted)
    }

    /** A key held by a remote: its down time and its next repeat. */
    private class Held(val down: Long, val repeat: Runnable) {
        var count = 0
    }

    private val held = HashMap<Int, Held>()

    /**
     * A phone's key down: dispatched at once, then the remote's repeats while held (400 ms, then every 50 ms:
     * HoldToActivate wants repeats as proof of a hold). A second down of a held key (a lost up) lets go first.
     * Back = the activity's back handling, on the down: its key events dispatched straight to the activity
     * never reach the back callbacks (see [press]).
     */
    private fun keyDown(code: Int) {
        if (code == KeyEvent.KEYCODE_BACK) {
            @Suppress("DEPRECATION")
            activity.onBackPressed()
            return
        }
        if (held.containsKey(code)) keyUp(code)
        val down = SystemClock.uptimeMillis()
        lateinit var repeat: Runnable
        repeat = Runnable {
            val h = held[code] ?: return@Runnable
            h.count++
            activity.dispatchKeyEvent(event(h.down, SystemClock.uptimeMillis(), KeyEvent.ACTION_DOWN, code, h.count))
            main.postDelayed(repeat, 50)
        }
        held[code] = Held(down, repeat)
        activity.dispatchKeyEvent(event(down, down, KeyEvent.ACTION_DOWN, code, 0))
        main.postDelayed(repeat, 400)
    }

    private fun keyUp(code: Int) {
        val h = held.remove(code) ?: return
        main.removeCallbacks(h.repeat)
        activity.dispatchKeyEvent(event(h.down, SystemClock.uptimeMillis(), KeyEvent.ACTION_UP, code, 0))
    }

    private var wifiLock: android.net.wifi.WifiManager.WifiLock? = null

    /**
     * While a remote is connected: Android's low-latency Wi-Fi (Android 10+: no power save on the radio, the
     * 100-300 ms a packet waits after a quiet moment), else high-performance Wi-Fi. Released with the last
     * session (and when the activity goes: [release]).
     */
    private fun lowLatency(on: Boolean) {
        if (!on) {
            try {
                wifiLock?.let { if (it.isHeld) it.release() }
            } catch (_: Throwable) {
            }
            wifiLock = null
            return
        }
        if (wifiLock?.isHeld == true) return
        try {
            val wm = activity.applicationContext.getSystemService(android.content.Context.WIFI_SERVICE)
                as? android.net.wifi.WifiManager ?: return
            val mode = if (android.os.Build.VERSION.SDK_INT >= 29) {
                android.net.wifi.WifiManager.WIFI_MODE_FULL_LOW_LATENCY
            } else {
                @Suppress("DEPRECATION")
                android.net.wifi.WifiManager.WIFI_MODE_FULL_HIGH_PERF
            }
            wifiLock = wm.createWifiLock(mode, "VesperTV:remote").apply {
                setReferenceCounted(false)
                acquire()
            }
        } catch (_: Throwable) {
            wifiLock = null
        }
    }

    /** The activity is going: nothing stays held. */
    fun release() {
        for (code in held.keys.toList()) {
            held.remove(code)?.let { main.removeCallbacks(it.repeat) }
        }
        lowLatency(false)
    }

    private fun encode(call: MethodCall, result: MethodChannel.Result) {
        val rgba = call.argument<ByteArray>("rgba")
        val w = call.argument<Int>("w") ?: 0
        val h = call.argument<Int>("h") ?: 0
        val q = (call.argument<Int>("q") ?: 60).coerceIn(20, 95)
        if (rgba == null || w <= 0 || h <= 0 || rgba.size < w * h * 4) {
            return result.error("bad", "frame", null)
        }
        encoder.execute {
            try {
                val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
                // Bitmap's ARGB_8888 memory order is R, G, B, A: Flutter's rawRgba as is.
                bmp.copyPixelsFromBuffer(ByteBuffer.wrap(rgba, 0, w * h * 4))
                val out = ByteArrayOutputStream(64 * 1024)
                bmp.compress(Bitmap.CompressFormat.JPEG, q, out)
                bmp.recycle()
                val bytes = out.toByteArray()
                main.post { result.success(bytes) }
            } catch (e: Throwable) {
                main.post { result.error("encode", e.javaClass.simpleName, null) }
            }
        }
    }

    private fun event(down: Long, at: Long, action: Int, code: Int, repeat: Int): KeyEvent {
        val dpad = code in 19..23
        return KeyEvent(
            down, at, action, code, repeat, 0, KeyCharacterMap.VIRTUAL_KEYBOARD, 0, 0,
            if (dpad) InputDevice.SOURCE_DPAD else InputDevice.SOURCE_KEYBOARD,
        )
    }

    /**
     * A press goes to this activity like the remote's own: key down, the remote's repeats while held (400 ms,
     * then every 50 ms: HoldToActivate wants repeats as proof of a hold), key up. Only VesperTV's window, no
     * permission. (Android's input injection needs INJECT_EVENTS even for an app's own window on Android 14:
     * "Permission Denial: injectInputEvent()", so it isn't used.)
     * Back = the activity's back handling only (Flutter's route pops, PopScope): its key events dispatched
     * straight to the activity never reached the back callbacks (Android TV 14 emulator).
     */
    private fun press(code: Int, hold: Long) = queued {
        if (code == KeyEvent.KEYCODE_BACK) {
            onMain {
                @Suppress("DEPRECATION")
                activity.onBackPressed()
            }
            if (hold > 0) Thread.sleep(hold)
            return@queued
        }
        val down = SystemClock.uptimeMillis()
        onMain { activity.dispatchKeyEvent(event(down, down, KeyEvent.ACTION_DOWN, code, 0)) }
        if (hold > 0) {
            val end = down + hold
            var next = down + 400
            var repeat = 0
            while (next < end) {
                sleepUntil(next)
                val n = ++repeat
                onMain {
                    activity.dispatchKeyEvent(
                        event(down, SystemClock.uptimeMillis(), KeyEvent.ACTION_DOWN, code, n))
                }
                next += 50
            }
            sleepUntil(end)
        }
        onMain { activity.dispatchKeyEvent(event(down, SystemClock.uptimeMillis(), KeyEvent.ACTION_UP, code, 0)) }
    }

    /** One press or click at a time, in the order they came. */
    private fun queued(block: () -> Unit) {
        if (pending.incrementAndGet() > MAX_PENDING) {
            pending.decrementAndGet()
            return
        }
        injector.execute {
            try {
                block()
            } finally {
                pending.decrementAndGet()
            }
        }
    }

    /** A finger down and up (or held) on this window, where the helper clicked. */
    private fun tap(fx: Double, fy: Double, hold: Long) = queued {
        val down = SystemClock.uptimeMillis()
        // Set and read on the main thread only, in posting order: even if it stalls past [onMain]'s
        // wait, a finger that went down always comes up again.
        var at: Pair<Float, Float>? = null
        onMain {
            at = point(fx, fy)
            at?.let { touch(down, down, MotionEvent.ACTION_DOWN, it) }
        }
        sleepUntil(down + AssistPointerMap.pressMs(hold))
        onMain { at?.let { touch(down, SystemClock.uptimeMillis(), MotionEvent.ACTION_UP, it) } }
    }

    /** The helper's wheel there: a mouse's scroll, which Flutter turns into real scrolling. */
    private fun scroll(fx: Double, fy: Double, dy: Int) = queued {
        if (dy == 0) return@queued
        onMain {
            val at = point(fx, fy) ?: return@onMain
            val now = SystemClock.uptimeMillis()
            val event = motion(
                now, now, MotionEvent.ACTION_SCROLL, at, MotionEvent.TOOL_TYPE_MOUSE,
                InputDevice.SOURCE_MOUSE, AssistPointerMap.vscroll(dy),
            )
            activity.dispatchGenericMotionEvent(event)
            event.recycle()
        }
    }

    private fun touch(down: Long, now: Long, action: Int, at: Pair<Float, Float>) {
        val event = motion(
            down, now, action, at, MotionEvent.TOOL_TYPE_FINGER, InputDevice.SOURCE_TOUCHSCREEN, 0f)
        activity.dispatchTouchEvent(event)
        event.recycle()
    }

    private fun motion(
        down: Long, now: Long, action: Int, at: Pair<Float, Float>, tool: Int, source: Int, vscroll: Float,
    ): MotionEvent {
        val pointer = MotionEvent.PointerProperties().apply {
            id = 0
            toolType = tool
        }
        val coords = MotionEvent.PointerCoords().apply {
            x = at.first
            y = at.second
            pressure = if (action == MotionEvent.ACTION_DOWN) 1f else 0f
            size = 1f
            setAxisValue(MotionEvent.AXIS_VSCROLL, vscroll)
        }
        return MotionEvent.obtain(
            down, now, action, 1, arrayOf(pointer), arrayOf(coords), 0, 0, 1f, 1f, 0, 0, source, 0)
    }

    /** Window pixels of a fraction of the Flutter view (the picture the helper sees). */
    private fun point(fx: Double, fy: Double): Pair<Float, Float>? {
        val root = activity.window?.decorView ?: return null
        val view = flutterView(root) ?: root
        val origin = IntArray(2)
        view.getLocationInWindow(origin)
        return AssistPointerMap.toWindow(fx, fy, origin[0], origin[1], view.width, view.height)
    }

    private fun flutterView(view: View): View? {
        if (view is FlutterView) return view
        if (view is ViewGroup) {
            for (i in 0 until view.childCount) {
                flutterView(view.getChildAt(i))?.let { return it }
            }
        }
        return null
    }

    /** Runs [block] on the main thread and waits for it (keeps down / repeats / up in order). */
    private fun onMain(block: () -> Unit) {
        val done = java.util.concurrent.CountDownLatch(1)
        main.post {
            try {
                block()
            } finally {
                done.countDown()
            }
        }
        done.await(2, java.util.concurrent.TimeUnit.SECONDS)
    }

    private fun sleepUntil(at: Long) {
        val wait = at - SystemClock.uptimeMillis()
        if (wait > 0) Thread.sleep(wait)
    }
}
