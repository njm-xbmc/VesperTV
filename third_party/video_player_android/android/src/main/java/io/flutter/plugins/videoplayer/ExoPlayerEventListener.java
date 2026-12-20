// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
// Changed by VesperTV contributors (2026): those changes are under the GNU GPL v3
// (see LICENSE-VESPERTV.md); Flutter's original code here stays under the BSD LICENSE.

package io.flutter.plugins.videoplayer;

import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.util.Log;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.media3.common.C;
import androidx.media3.common.Format;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.common.Timeline;
import androidx.media3.common.Tracks;
import androidx.media3.datasource.HttpDataSource;
import androidx.media3.exoplayer.ExoPlayer;
import java.util.ArrayDeque;
import java.util.LinkedHashMap;
import java.util.Map;

public abstract class ExoPlayerEventListener implements Player.Listener {
  static final long DURATION_UNSET_INITIALIZATION_TIMEOUT_MS = 2000;
  // A live IPTV relay occasionally hands ExoPlayer a corrupted/reordered
  // segment, which media3 (as of ~1.9) now surfaces as a fatal
  // PlaybackException (an audio AudioSink$UnexpectedDiscontinuityException,
  // or a video MediaCodecRenderer IndexOutOfBoundsException from garbled
  // buffer offsets — confirmed on real hardware, both happening ~20-40s
  // into playback regardless of channel, bitrate, or device) instead of
  // recovering silently like older versions did. Nothing upstream of this
  // listener ever retried on a fatal error, so every one of these
  // permanently froze the affected player until a manual reload. The
  // ERROR_CODE_BEHIND_LIVE_WINDOW case below already re-prepares the same
  // ExoPlayer instance in place (no Surface/texture is touched, so there's
  // no reload-style flash) — this generalizes that same recovery to any
  // fatal error, capped so a genuinely broken stream (bad URL, auth
  // failure) still gives up and surfaces to Dart instead of retry-looping
  // forever.
  private static final long ERROR_RETRY_WINDOW_MS = 10_000;
  private static final int MAX_ERRORS_IN_WINDOW = 3;
  private long errorWindowStartMs = 0;
  private int errorsInWindow = 0;

  // VesperTV: failures since playback last reached READY. The window above
  // alone never gave up on a link whose every attempt took longer than
  // ~3 s to fail: a dead Media Hub link (HTTP 404 behind a slow debrid
  // redirect) failed every ~6.5 s, each window reset first, and the user
  // got an endless spinner for minutes (Shield log, 2026-10-21). Reset on
  // READY, so a live stream that recovers keeps recovering.
  private static final int MAX_CONSECUTIVE_ERRORS = 3;
  private int consecutiveErrors = 0;

  // VesperTV: every in-place restart in the last minute (time + reason), for
  // [restartLooping]. The caps above reset each time playback reaches READY,
  // so a stream that plays for a moment and fails again (or keeps falling
  // behind its live window, which was never counted) restarted forever: the
  // preview box flashed until the viewer changed channel (Discord video,
  // 2026-10-22, after Back from full screen).
  private static final long RESTART_LOOP_WINDOW_MS = 60_000;
  private static final int MAX_RESTARTS_PER_WINDOW = 6;
  private static final String TAG = "VesperPlayer";
  private final ArrayDeque<Long> restartTimes = new ArrayDeque<>();
  private final ArrayDeque<String> restartReasons = new ArrayDeque<>();
  private boolean isInitialized = false;
  // A live source change keeps the Dart controller initialized, but must not
  // inherit the previous channel's recovery budget or delayed recovery task.
  void resetForNewSource() {
    mainHandler.removeCallbacks(recover);
    errorWindowStartMs = 0;
    errorsInWindow = 0;
    consecutiveErrors = 0;
    restartTimes.clear();
    restartReasons.clear();
    resumeAtMs = C.TIME_UNSET;
  }
  private boolean isWaitingForValidDuration = false;

  // Catch-up (a finite programme from the provider's archive, set from Dart
  // over vespertv/stats setFiniteMode). Every live recovery is wrong for it:
  // seekToDefaultPosition restarts the programme from 0, and reconnecting on
  // ENDED replays it forever (texture players). In finite mode a network
  // error resumes at the position it failed at when the source is seekable,
  // and ENDED / other errors go to Dart, which continues the programme.
  private boolean finiteMode = false;
  private long resumeAtMs = C.TIME_UNSET;

  // Movie / episode (set from Dart with setOnDemandBuffering). Live recoveries
  // restart at the default position, which for a movie or episode is 0: a
  // dropped connection or a server closing the stream restarted the episode.
  private boolean onDemand = false;

  public void setOnDemand(boolean on) {
    onDemand = on;
  }

  /**
   * A movie / episode that reached ENDED before its end: seekable, and either its length is
   * unknown or the position is more than 10 s short of it. An unknown length that really ended
   * gets HTTP 416 on the resume request, which onPlayerError reports as ENDED.
   */
  private boolean cutShort() {
    if (exoPlayer.isCurrentMediaItemLive() || !exoPlayer.isCurrentMediaItemSeekable()) {
      return false;
    }
    long duration = exoPlayer.getDuration();
    return duration == C.TIME_UNSET || exoPlayer.getCurrentPosition() < duration - 10_000;
  }

  /** HTTP 416: a resume request asked for bytes past the end of the file. */
  static boolean isPastEndError(@NonNull PlaybackException error) {
    for (Throwable t = error.getCause(); t != null; t = t.getCause()) {
      if (t instanceof HttpDataSource.InvalidResponseCodeException
          && ((HttpDataSource.InvalidResponseCodeException) t).responseCode == 416) {
        return true;
      }
      if (t.getCause() == t) break;
    }
    return false;
  }

  /** Remembers where to resume an in-place recovery of a seekable, non-live item. */
  private void markResumePoint() {
    if (finiteMode) return;
    resumeAtMs = C.TIME_UNSET;
    boolean knownLength = exoPlayer.getDuration() != C.TIME_UNSET;
    if (!exoPlayer.isCurrentMediaItemLive()
        && exoPlayer.isCurrentMediaItemSeekable()
        && (knownLength || onDemand)) {
      resumeAtMs = exoPlayer.getCurrentPosition();
    }
  }

  public void setFiniteMode(boolean on) {
    finiteMode = on;
    resumeAtMs = C.TIME_UNSET;
    mainHandler.removeCallbacks(frozenVideoCheck);
    if (!on && recoverFrozenVideo()) {
      mainHandler.postDelayed(frozenVideoCheck, FROZEN_CHECK_INTERVAL_MS);
    }
  }

  private final Handler mainHandler = new Handler(Looper.getMainLooper());
  private final Runnable initializationFallback =
      () -> {
        if (!isInitialized && isWaitingForValidDuration) {
          isWaitingForValidDuration = false;
          isInitialized = true;
          sendInitializedOrReportUnplayable();
        }
      };
  private final Runnable recover;
  protected final ExoPlayer exoPlayer;
  protected final VideoPlayerCallbacks events;

  /**
   * Whether in-place restarts are capped per minute (see [restartLooping]). The main player only:
   * Multiview tiles keep recovering on their own (a shared 1-connection account splices streams
   * there, see CLAUDE.md §10).
   */
  protected boolean capRestartLoops() {
    return false;
  }

  /**
   * Counts an in-place restart for [reason]. True when the player restarted more than
   * MAX_RESTARTS_PER_WINDOW times in RESTART_LOOP_WINDOW_MS: the player is stopped (its connection
   * closed) and Dart gets one error tagged [RESTART_LOOP …], which reloads the channel from scratch
   * (PlaybackService._watchRestartLoop) — the same thing that cured it by hand.
   */
  private boolean restartLooping(@NonNull String reason) {
    Log.w(TAG, "in-place restart: " + reason);
    if (!capRestartLoops()) {
      return false;
    }
    long now = SystemClock.elapsedRealtime();
    while (!restartTimes.isEmpty() && now - restartTimes.peekFirst() > RESTART_LOOP_WINDOW_MS) {
      restartTimes.pollFirst();
      restartReasons.pollFirst();
    }
    restartTimes.addLast(now);
    restartReasons.addLast(reason);
    if (restartTimes.size() <= MAX_RESTARTS_PER_WINDOW) {
      return false;
    }
    Map<String, Integer> tally = new LinkedHashMap<>();
    for (String r : restartReasons) {
      Integer n = tally.get(r);
      tally.put(r, n == null ? 1 : n + 1);
    }
    StringBuilder what = new StringBuilder();
    for (Map.Entry<String, Integer> e : tally.entrySet()) {
      if (what.length() > 0) what.append(", ");
      what.append(e.getKey()).append(" x").append(e.getValue());
    }
    int count = restartTimes.size();
    restartTimes.clear();
    restartReasons.clear();
    mainHandler.removeCallbacks(recover);
    exoPlayer.stop();
    events.onError(
        "VideoError",
        "The player kept restarting [RESTART_LOOP " + count + " in 60 s: " + what + "]",
        null);
    return true;
  }

  /** Delay before an in-place error recovery; 0 = immediately. */
  protected long errorRetryDelayMs() {
    return 0;
  }

  /**
   * Whether a live stream reaching STATE_ENDED (the server closed a progressive stream) should be
   * reconnected in place instead of reported as ended.
   */
  protected boolean reconnectWhenLiveEnds() {
    return false;
  }

  /**
   * Whether a playing stream whose video output stops (no new frames for ~4 s while the clock
   * keeps moving) should be reconnected in place. Seen on a Fire Stick's hardware decoder in
   * Multiview: the picture froze, audio played on, and ~2 min later the undecoded video filled the
   * load budget, audio starved and the player flipped BUFFERING/READY forever. media3's own
   * stuck-player check never fires for this because the (audio) clock is still advancing.
   */
  protected boolean recoverFrozenVideo() {
    return false;
  }

  /** Counts a failure in the retry window; true if another in-place recovery is allowed. */
  private boolean allowRetry() {
    long now = SystemClock.elapsedRealtime();
    if (now - errorWindowStartMs > ERROR_RETRY_WINDOW_MS) {
      errorWindowStartMs = now;
      errorsInWindow = 0;
    }
    errorsInWindow++;
    consecutiveErrors++;
    return errorsInWindow <= MAX_ERRORS_IN_WINDOW
        && consecutiveErrors <= MAX_CONSECUTIVE_ERRORS;
  }

  /**
   * VesperTV: the server said the file isn't there (HTTP 404 Not Found / 410 Gone). Retrying in
   * place can't bring it back, so the error goes straight to Dart (its error screen, backup
   * servers).
   */
  static boolean isGoneError(@NonNull PlaybackException error) {
    for (Throwable t = error.getCause(); t != null; t = t.getCause()) {
      if (t instanceof HttpDataSource.InvalidResponseCodeException) {
        int code = ((HttpDataSource.InvalidResponseCodeException) t).responseCode;
        if (code == 404 || code == 410) return true;
      }
      if (t.getCause() == t) break;
    }
    return false;
  }

  private void scheduleRecovery() {
    mainHandler.removeCallbacks(recover);
    long delay = errorRetryDelayMs();
    if (delay <= 0) {
      recover.run();
    } else {
      mainHandler.postDelayed(recover, delay);
    }
  }

  protected enum RotationDegrees {
    ROTATE_0(0),
    ROTATE_90(90),
    ROTATE_180(180),
    ROTATE_270(270);

    private final int degrees;

    RotationDegrees(int degrees) {
      this.degrees = degrees;
    }

    public static RotationDegrees fromDegrees(int degrees) {
      for (RotationDegrees rotationDegrees : RotationDegrees.values()) {
        if (rotationDegrees.degrees == degrees) {
          return rotationDegrees;
        }
      }
      throw new IllegalArgumentException("Invalid rotation degrees specified: " + degrees);
    }

    public int getDegrees() {
      return this.degrees;
    }
  }

  public ExoPlayerEventListener(
      @NonNull ExoPlayer exoPlayer, @NonNull VideoPlayerCallbacks events) {
    this.exoPlayer = exoPlayer;
    this.events = events;
    this.recover =
        () -> {
          if (resumeAtMs != C.TIME_UNSET) {
            exoPlayer.seekTo(resumeAtMs);
          } else {
            exoPlayer.seekToDefaultPosition();
          }
          exoPlayer.prepare();
        };
    if (recoverFrozenVideo()) {
      mainHandler.postDelayed(frozenVideoCheck, FROZEN_CHECK_INTERVAL_MS);
    }
  }

  // Frozen-video watchdog (see recoverFrozenVideo): rendered video frames and position, sampled
  // every 2 s; frozen = no new frame across two samples (~4 s) while the position moved >= 3 s.
  private static final long FROZEN_CHECK_INTERVAL_MS = 2000;
  private long[] olderSample;
  private long[] lastSample;
  private final Runnable frozenVideoCheck =
      new Runnable() {
        @Override
        public void run() {
          androidx.media3.exoplayer.DecoderCounters counters = exoPlayer.getVideoDecoderCounters();
          long frames = -1;
          if (counters != null) {
            counters.ensureUpdated();
            frames = counters.renderedOutputBufferCount;
          }
          long[] now = {frames, exoPlayer.getCurrentPosition()};
          if (finiteMode) {
            return;
          }
          if (olderSample != null
              && exoPlayer.isPlaying()
              && frames >= 0
              && now[0] == olderSample[0]
              && now[1] - olderSample[1] >= 3000
              && allowRetry()
              && !restartLooping("FROZEN_VIDEO")) {
            // stop() closes the connection first, so the retry delay keeps the provider's
            // connection count honest (see TextureExoPlayerEventListener.errorRetryDelayMs).
            markResumePoint();
            exoPlayer.stop();
            scheduleRecovery();
            olderSample = null;
            lastSample = null;
          } else {
            olderSample = lastSample;
            lastSample = now;
          }
          mainHandler.postDelayed(this, FROZEN_CHECK_INTERVAL_MS);
        }
      };

  protected abstract void sendInitialized();

  /** Cancels pending initialization callbacks when the player is disposed. */
  public void dispose() {
    isWaitingForValidDuration = false;
    mainHandler.removeCallbacks(initializationFallback);
    mainHandler.removeCallbacks(recover);
    mainHandler.removeCallbacks(frozenVideoCheck);
  }

  private boolean hasValidDuration() {
    return exoPlayer.getDuration() != C.TIME_UNSET;
  }

  private boolean shouldWaitForValidDuration() {
    return !exoPlayer.isCurrentMediaItemLive() && !exoPlayer.isCurrentMediaItemDynamic();
  }

  private void maybeSendInitialized() {
    if (isInitialized) {
      return;
    }

    if (!hasValidDuration() && shouldWaitForValidDuration()) {
      if (!isWaitingForValidDuration) {
        isWaitingForValidDuration = true;
        mainHandler.postDelayed(initializationFallback, DURATION_UNSET_INITIALIZATION_TIMEOUT_MS);
      }
      return;
    }

    isWaitingForValidDuration = false;
    isInitialized = true;
    mainHandler.removeCallbacks(initializationFallback);
    sendInitializedOrReportUnplayable();
  }

  // VesperTV: a stream whose video no decoder on this device can play (Dolby
  // Vision profile 5/7 on a box without a DV decoder: a 4K DV episode from
  // the Media Hub on a Formuler Z11 Pro MAX, 2026-10-21) still goes READY on
  // its audio alone, with no video format. The platform view's
  // sendInitialized() then crashed the whole app on that null. Report it as
  // a playback error instead (the tag is read by isDecoderPlaybackError on
  // the Dart side), and stop the audio playing behind the error screen.
  private void sendInitializedOrReportUnplayable() {
    String unplayable = unplayableVideoTrack();
    if (unplayable == null) {
      sendInitialized();
      return;
    }
    exoPlayer.setPlayWhenReady(false);
    // Its protection, not the codec (a ClearKey stream whose manifest names
    // other schemes, before ClearKeyAnyScheme): say so.
    if (unplayable.startsWith(DRM_PREFIX)) {
      events.onError(
          "VideoError",
          "This video's protection can't be opened on this device [UNSUPPORTED_DRM: "
              + unplayable.substring(DRM_PREFIX.length())
              + "]",
          null);
      return;
    }
    events.onError(
        "VideoError",
        "No decoder on this device can play this video [UNSUPPORTED_VIDEO: " + unplayable + "]",
        null);
  }

  private static final String DRM_PREFIX = "drm:";

  /** "wv pr ck cenc" for the schemes [data] names, or "none". */
  static String schemeNames(@Nullable androidx.media3.common.DrmInitData data) {
    if (data == null || data.schemeDataCount == 0) return "none";
    StringBuilder out = new StringBuilder();
    for (int i = 0; i < data.schemeDataCount; i++) {
      java.util.UUID uuid = data.get(i).uuid;
      String name =
          C.WIDEVINE_UUID.equals(uuid)
              ? "widevine"
              : C.PLAYREADY_UUID.equals(uuid)
                  ? "playready"
                  : C.CLEARKEY_UUID.equals(uuid)
                      ? "clearkey"
                      : C.COMMON_PSSH_UUID.equals(uuid)
                          ? "common"
                          : C.UUID_NIL.equals(uuid) ? "cenc" : uuid.toString().substring(0, 8);
      if (out.indexOf(name) >= 0) continue;
      if (out.length() > 0) out.append(',');
      out.append(name);
    }
    return out.toString();
  }

  /** The stream's video track when it has one but none of its tracks can be decoded here. */
  @Nullable
  private String unplayableVideoTrack() {
    if (exoPlayer.getVideoFormat() != null) {
      return null;
    }
    String unplayable = null;
    for (Tracks.Group group : exoPlayer.getCurrentTracks().getGroups()) {
      if (group.getType() != C.TRACK_TYPE_VIDEO) {
        continue;
      }
      if (group.isSupported()) {
        return null;
      }
      Format format = group.getTrackFormat(0);
      boolean drm = true;
      for (int i = 0; i < group.length; i++) {
        if (group.getTrackSupport(i) != C.FORMAT_UNSUPPORTED_DRM) drm = false;
      }
      unplayable =
          (drm ? DRM_PREFIX : "")
              + format.sampleMimeType
              + (format.codecs == null ? "" : " " + format.codecs)
              + (format.width > 0 ? " " + format.width + "x" + format.height : "")
              + (drm ? " schemes=" + schemeNames(format.drmInitData) : "");
    }
    return unplayable;
  }

  @Override
  public void onPlaybackStateChanged(final int playbackState) {
    PlatformPlaybackState platformState = PlatformPlaybackState.UNKNOWN;
    switch (playbackState) {
      case Player.STATE_BUFFERING:
        platformState = PlatformPlaybackState.BUFFERING;
        break;
      case Player.STATE_READY:
        platformState = PlatformPlaybackState.READY;
        consecutiveErrors = 0;
        maybeSendInitialized();
        break;
      case Player.STATE_ENDED:
        if (!finiteMode && onDemand && cutShort() && allowRetry()) {
          if (restartLooping("VOD_STREAM_CUT")) {
            return;
          }
          // The server closed a movie / episode mid-file: ExoPlayer reads the
          // early EOF as the end. Reconnect where it stopped (a new range
          // request), reported to Dart as buffering, not ENDED.
          Log.w(TAG, "vod: stream cut at " + exoPlayer.getCurrentPosition() + " ms, resuming");
          resumeAtMs = exoPlayer.getCurrentPosition();
          platformState = PlatformPlaybackState.BUFFERING;
          scheduleRecovery();
        } else if (!finiteMode
            && !onDemand
            && reconnectWhenLiveEnds()
            && (exoPlayer.isCurrentMediaItemLive() || exoPlayer.getDuration() == C.TIME_UNSET)
            && allowRetry()) {
          if (restartLooping("LIVE_STREAM_ENDED")) {
            return;
          }
          // Reported to Dart as buffering, not ENDED — ENDED would mark the
          // controller completed/paused on the Dart side.
          platformState = PlatformPlaybackState.BUFFERING;
          resumeAtMs = C.TIME_UNSET;
          scheduleRecovery();
        } else {
          platformState = PlatformPlaybackState.ENDED;
        }
        break;
      case Player.STATE_IDLE:
        platformState = PlatformPlaybackState.IDLE;
        break;
    }
    events.onPlaybackStateChanged(platformState);
  }

  @Override
  public void onTimelineChanged(@NonNull Timeline timeline, int reason) {
    if (isWaitingForValidDuration && exoPlayer.getPlaybackState() == Player.STATE_READY) {
      maybeSendInitialized();
    }
  }

  @Override
  public void onPlayerError(@NonNull final PlaybackException error) {
    if (finiteMode) {
      long at = exoPlayer.getCurrentPosition();
      if (!isGoneError(error) && exoPlayer.isCurrentMediaItemSeekable() && allowRetry()) {
        Log.w(TAG, "catch-up: resuming at " + at + " ms after " + error.getErrorCodeName());
        resumeAtMs = at;
        scheduleRecovery();
      } else {
        events.onError("VideoError", "Video player had error " + error + describeCause(error), null);
      }
      return;
    }
    if (onDemand && isPastEndError(error)) {
      // The file really ended (see cutShort): finish the title normally.
      events.onPlaybackStateChanged(PlatformPlaybackState.ENDED);
      return;
    }
    if (error.errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW) {
      if (restartLooping(error.getErrorCodeName())) {
        return;
      }
      // See
      // https://exoplayer.dev/live-streaming.html#behindlivewindowexception-and-error_code_behind_live_window
      resumeAtMs = C.TIME_UNSET;
      exoPlayer.seekToDefaultPosition();
      exoPlayer.prepare();
      return;
    }

    if (!isGoneError(error) && allowRetry()) {
      if (restartLooping(error.getErrorCodeName())) {
        return;
      }
      // In-place recovery: re-preparing the same ExoPlayer instance resets
      // its internal renderers (including recreating the MediaCodec
      // decoders) without releasing the Surface/texture, so playback just
      // briefly blanks and resumes near the live edge instead of a full
      // widget-level reload. Delayed for Multiview — see
      // TextureExoPlayerEventListener.errorRetryDelayMs.
      markResumePoint();
      scheduleRecovery();
    } else {
      events.onError("VideoError", "Video player had error " + error + describeCause(error), null);
    }
  }

  // PlaybackException.toString() is just "ExoPlaybackException: Source error"
  // — the HTTP status a provider answered with (the usual reason a stream
  // won't start) and the root cause sit several causes deep. Appended as
  // " [HTTP 404 Not Found] [ERROR_CODE_IO_BAD_HTTP_STATUS] cause: ..." so
  // the Dart side (httpStatusFromPlaybackError, the player's error screen)
  // can show what actually failed, for diagnosing user reports from a photo.
  @NonNull
  static String describeCause(@NonNull PlaybackException error) {
    StringBuilder out = new StringBuilder();
    Throwable root = null;
    for (Throwable t = error.getCause(); t != null; t = t.getCause()) {
      if (t instanceof HttpDataSource.InvalidResponseCodeException) {
        HttpDataSource.InvalidResponseCodeException http =
            (HttpDataSource.InvalidResponseCodeException) t;
        String message = http.responseMessage == null ? "" : " " + http.responseMessage;
        out.append(" [HTTP ").append(http.responseCode).append(message).append("]");
        // Tuliprox says why it refused (Player API, 2026-11-23): Dart turns it into words.
        String fallback = StreamStats.headerValue(http.headerFields, "x-tuliprox-fallback");
        if (fallback != null) out.append(" [Tuliprox ").append(fallback).append("]");
      }
      root = t;
      if (t.getCause() == t) break;
    }
    out.append(" [").append(error.getErrorCodeName()).append("]");
    if (root != null) out.append(" cause: ").append(root);
    return out.toString();
  }

  @Override
  public void onIsPlayingChanged(boolean isPlaying) {
    events.onIsPlayingStateUpdate(isPlaying);
  }

  @Override
  public void onTracksChanged(@NonNull Tracks tracks) {
    // Find the currently selected audio track and notify
    String selectedAudioTrackId = findSelectedAudioTrackId(tracks);
    events.onAudioTrackChanged(selectedAudioTrackId);

    // Find the currently selected video track and notify
    String selectedVideoTrackId = findSelectedVideoTrackId(tracks);
    events.onVideoTrackChanged(selectedVideoTrackId);
  }

  /**
   * Finds the ID of the currently selected audio track.
   *
   * @param tracks The current tracks
   * @return The track ID in format "groupIndex_trackIndex", or null if no audio track is selected
   */
  @Nullable
  private String findSelectedAudioTrackId(@NonNull Tracks tracks) {
    // Keep this ID format in sync with android_video_player.dart::_parseAndroidTrackId.
    int groupIndex = 0;
    for (Tracks.Group group : tracks.getGroups()) {
      if (group.getType() == C.TRACK_TYPE_AUDIO && group.isSelected()) {
        // Find the selected track within this group
        for (int i = 0; i < group.length; i++) {
          if (group.isTrackSelected(i)) {
            return groupIndex + "_" + i;
          }
        }
      }
      groupIndex++;
    }
    return null;
  }

  /**
   * Finds the ID of the currently selected video track.
   *
   * @param tracks The current tracks
   * @return The track ID in format "groupIndex_trackIndex", or null if no video track is selected
   */
  @Nullable
  private String findSelectedVideoTrackId(@NonNull Tracks tracks) {
    // Keep this ID format in sync with android_video_player.dart::_parseAndroidTrackId.
    int groupIndex = 0;
    for (Tracks.Group group : tracks.getGroups()) {
      if (group.getType() == C.TRACK_TYPE_VIDEO && group.isSelected()) {
        // Find the selected track within this group
        for (int i = 0; i < group.length; i++) {
          if (group.isTrackSelected(i)) {
            return groupIndex + "_" + i;
          }
        }
      }
      groupIndex++;
    }
    return null;
  }
}
