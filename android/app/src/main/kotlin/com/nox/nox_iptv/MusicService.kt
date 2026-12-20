// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package com.nox.nox_iptv

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.net.Uri
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.audio.AudioProcessor
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DataSpec
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.datasource.ResolvingDataSource
import androidx.media3.exoplayer.DefaultRenderersFactory
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.audio.AudioSink
import androidx.media3.exoplayer.audio.DefaultAudioSink
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.session.MediaLibraryService
import androidx.media3.session.MediaSession
import java.io.IOException
import java.util.concurrent.ConcurrentHashMap

/**
 * V-Musik's player (owner, 2026-12-04): a media session with its own ExoPlayer, so songs go on
 * with the screen off or another app in front, with the phone's notification, lock screen,
 * headset / Bluetooth buttons and audio focus (a call pauses it). Video channels keep their own
 * player in the vendored plugin; the app never plays both (Dart's MusicPlayer stops one for the
 * other).
 *
 * Dart owns the queue and mirrors it here ([MusicLink]). Each song is a `vmusik://<videoId>`
 * link with the HLS type; the player asks Dart for the real address when it opens that song
 * ([resolve], YouTubeStreams.resolveAudio: YouTube's audio-only HLS rendition), so a radio of 50
 * songs costs nothing until each one comes up (the next one resolves while the current plays:
 * ExoPlayer prepares it ahead).
 *
 * Android Auto (2026-12-06): the session is a media library the car browses ([MusicCarLibrary]),
 * Dart's lists and requests through MusicLink; with the app closed, V-Musik's own Dart answers
 * ([MusicBrain]).
 */
@OptIn(UnstableApi::class)
class MusicService : MediaLibraryService() {
    private var session: MediaLibraryService.MediaLibrarySession? = null
    lateinit var player: ExoPlayer
        private set
    private val main = Handler(Looper.getMainLooper())

    /** Each song's loudness levelling (player volume 0-1), from its lookup. */
    private val gains = ConcurrentHashMap<String, Float>()

    /** Settings: level the loudness between songs (YouTube Music's -14 LKFS). */
    var levelling = true
        set(value) {
            field = value
            applyGain()
        }

    override fun onCreate() {
        super.onCreate()
        val http = DefaultHttpDataSource.Factory()
            .setUserAgent(USER_AGENT)
            .setConnectTimeoutMs(10_000)
            .setReadTimeoutMs(15_000)
            .setAllowCrossProtocolRedirects(true)
        val songs = ResolvingDataSource.Factory(http) { spec -> resolve(spec) }
        // V-Musik settings > Sound > Equalizer: in this player's audio sink only (MusicEqualizer.kt).
        player = ExoPlayer.Builder(this, MusicRenderers(this, MusicEqualizerProcessor()))
            .setMediaSourceFactory(DefaultMediaSourceFactory(this).setDataSourceFactory(songs))
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                    .build(),
                /* handleAudioFocus= */ true,
            )
            .setHandleAudioBecomingNoisy(true)
            .setWakeMode(C.WAKE_MODE_NETWORK)
            .build()
        player.addListener(events)
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
                .putExtra(EXTRA_OPEN, "music")
                .putExtra(AppFront.EXTRA, "music"),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        session = MediaLibraryService.MediaLibrarySession.Builder(this, player, MusicCarLibrary(this))
            .setId("vmusik")
            .setSessionActivity(open)
            .build()
            // Media3 shows the notification (and keeps the service in the foreground while it
            // plays) only for sessions added to the service; a controller connecting would add it,
            // but Dart drives the player directly (emulator, 2026-12-04: no notification).
            .also { addSession(it) }
        applyOutput()
        (getSystemService(Context.AUDIO_SERVICE) as? AudioManager)
            ?.registerAudioDeviceCallback(devices, main)
        MusicLink.serviceReady(this)
    }

    /**
     * V-Musik settings > Sound > Output: the device the viewer picked while it's connected, else
     * the system's choice (null). Again on every device change: a device that comes back has a new
     * id, and the old one routes nowhere.
     */
    fun applyOutput() {
        if (!::player.isInitialized) return
        player.setPreferredAudioDevice(MusicOutputs.find(this, MusicLink.outputKey))
    }

    private val devices = object : AudioDeviceCallback() {
        override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>?) = applyOutput()

        override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>?) = applyOutput()
    }

    override fun onGetSession(
        controllerInfo: MediaSession.ControllerInfo,
    ): MediaLibraryService.MediaLibrarySession? = session

    /**
     * A car's media browser (Android Auto) binds with the browser action and unbinds when it leaves:
     * the one sure sign media3 doesn't give for such browsers. Rebinding comes through [onRebind].
     */
    override fun onBind(intent: Intent?): IBinder? {
        if (intent?.action == BROWSER) MusicBrain.bound(true)
        return super.onBind(intent)
    }

    override fun onRebind(intent: Intent?) {
        super.onRebind(intent)
        if (intent?.action == BROWSER) MusicBrain.bound(true)
    }

    override fun onUnbind(intent: Intent?): Boolean {
        val again = super.onUnbind(intent)
        if (intent?.action != BROWSER) return again
        MusicBrain.bound(false)
        return true
    }

    /**
     * Not restarted by Android after its process died: the queue and Dart (which finds each
     * song's address) are gone with it.
     */
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        return START_NOT_STICKY
    }

    /**
     * The app swiped away from Recents: its Flutter engine (the queue, the song lookups) goes
     * with it, so the music stops too. Not with a car browsing V-Musik: V-Musik's own Dart takes
     * over when the app's goes (MusicLink.disconnect).
     */
    override fun onTaskRemoved(rootIntent: Intent?) {
        if (MusicBrain.browsing) return
        stopMusic()
    }

    override fun onDestroy() {
        main.removeCallbacksAndMessages(null)
        MusicBrain.serviceGone()
        (getSystemService(Context.AUDIO_SERVICE) as? AudioManager)?.unregisterAudioDeviceCallback(devices)
        MusicLink.serviceGone(this)
        session?.let {
            it.player.release()
            it.release()
        }
        session = null
        super.onDestroy()
    }

    fun stopMusic() {
        player.stop()
        player.clearMediaItems()
        stopSelf()
    }

    /** A `vmusik://` song: Dart finds its address (blocks this loading thread, never the main one). */
    private fun resolve(spec: DataSpec): DataSpec {
        if (spec.uri.scheme != SCHEME) return spec
        val id = spec.uri.host ?: throw IOException("V-Musik: no song id in ${spec.uri}")
        val answer = MusicLink.resolve(id)
            ?: throw IOException("V-Musik: no address for $id")
        gains[id] = answer.volume
        main.post { applyGain() }
        return spec.withUri(Uri.parse(answer.url))
    }

    private fun applyGain() {
        if (!::player.isInitialized) return
        val id = player.currentMediaItem?.mediaId
        player.volume = if (levelling && id != null) gains[id] ?: 1f else 1f
    }

    private val ticker = object : Runnable {
        override fun run() {
            MusicLink.send(state("tick"))
            if (player.isPlaying) main.postDelayed(this, 1000)
        }
    }

    private val events = object : Player.Listener {
        override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) {
            applyGain()
            MusicLink.send(state("song"))
        }

        override fun onIsPlayingChanged(isPlaying: Boolean) {
            main.removeCallbacks(ticker)
            if (isPlaying) main.postDelayed(ticker, 1000)
            MusicLink.send(state("playing"))
            MusicBrain.playing(isPlaying)
        }

        override fun onPlaybackStateChanged(playbackState: Int) {
            MusicLink.send(state("state"))
        }

        override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
            MusicLink.send(state("playWhenReady"))
        }

        override fun onPlayerError(error: PlaybackException) {
            Log.w(TAG, "song ${player.currentMediaItem?.mediaId} failed: ${error.errorCodeName}", error)
            MusicLink.send(state("error") + mapOf(
                "error" to "${error.errorCodeName}: ${error.cause?.message ?: error.message}",
            ))
        }

        override fun onRepeatModeChanged(repeatMode: Int) {
            MusicLink.send(state("repeat"))
        }
    }

    fun state(kind: String): Map<String, Any?> = mapOf(
        "kind" to kind,
        "index" to player.currentMediaItemIndex,
        "id" to player.currentMediaItem?.mediaId,
        "count" to player.mediaItemCount,
        "playing" to player.isPlaying,
        "playWhenReady" to player.playWhenReady,
        "state" to player.playbackState,
        "positionMs" to player.currentPosition,
        "durationMs" to player.duration.takeIf { it != C.TIME_UNSET },
        "bufferedMs" to player.bufferedPosition,
        "repeat" to player.repeatMode,
    )

    /**
     * The queue as this player holds it, for a Dart taking V-Musik over while it plays (the app
     * opening after the car started music, or V-Musik's own Dart after the app closed).
     */
    fun queueState(): Map<String, Any?> = state("queue") + mapOf(
        "songs" to (0 until player.mediaItemCount).map { i ->
            val item = player.getMediaItemAt(i)
            val meta = item.mediaMetadata
            mapOf(
                "id" to item.mediaId,
                "title" to meta.title?.toString(),
                "artist" to meta.artist?.toString(),
                "album" to meta.albumTitle?.toString(),
                "art" to meta.artworkUri?.toString(),
            )
        },
    )

    companion object {
        const val TAG = "VMusik"

        /** A media browser's bind action (Android Auto's). */
        const val BROWSER = android.service.media.MediaBrowserService.SERVICE_INTERFACE
        const val SCHEME = "vmusik"
        const val EXTRA_OPEN = "vespertv_open"
        const val USER_AGENT = "VesperTV V-Musik"
    }
}

/**
 * MusicService's renderers: media3's own, with the equalizer among the audio sink's processors
 * (the same sink DefaultRenderersFactory builds otherwise).
 */
@OptIn(UnstableApi::class)
private class MusicRenderers(context: Context, private val equalizer: AudioProcessor) :
    DefaultRenderersFactory(context) {
    override fun buildAudioSink(
        context: Context,
        enableFloatOutput: Boolean,
        enableAudioOutputPlaybackParameters: Boolean,
    ): AudioSink = DefaultAudioSink.Builder(context)
        .setEnableFloatOutput(enableFloatOutput)
        .setEnableAudioOutputPlaybackParameters(enableAudioOutputPlaybackParameters)
        .setAudioProcessors(arrayOf(equalizer))
        .build()
}
