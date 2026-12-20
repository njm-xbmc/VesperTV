// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
// VesperTV's own file: GNU GPL v3 with the App Store exception, not BSD (see
// LICENSE-VESPERTV.md in the video_player_android folder).
package io.flutter.plugins.videoplayer;

import android.os.SystemClock;
import android.util.Log;
import androidx.media3.common.C;
import androidx.media3.common.Timeline;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.exoplayer.DefaultLoadControl;
import androidx.media3.exoplayer.LoadControl;
import androidx.media3.exoplayer.analytics.PlayerId;
import androidx.media3.exoplayer.source.MediaSource.MediaPeriodId;
import androidx.media3.exoplayer.source.TrackGroupArray;
import androidx.media3.exoplayer.trackselection.ExoTrackSelection;
import androidx.media3.exoplayer.upstream.Allocator;
import java.util.ArrayDeque;
import java.util.Locale;
import java.util.function.LongSupplier;

/**
 * Extra VOD reserve over the main player's existing 500ms live policy.
 *
 * <p>The speed: the buffer's growth while waiting, in seconds of film per second, known after 1 s
 * of samples. Movies / episodes start (and start again after a seek) with 2 s buffered once the
 * download keeps up with the film (1.1x; emulator 2026-12-14: 5 s at 1.3x cost 3.4 s more than
 * 1298 to the picture, for no stop), 5 s below that or while the speed isn't known yet. After
 * the buffer ran out, they start again once it holds what ~40 s of play needs at that speed: 2 s
 * at or above the film's own speed, at most 10 s (the old fixed rule; owner's box 2026-12-13: a
 * stop waited 10 s at any speed). A stop within 10 s of a start never waits longer than the
 * start reserve (a decoder still warming up stopped a Dolby Vision film 7.5 s at 0:00).
 */
@UnstableApi
public final class OnDemandLoadControl implements LoadControl {
  private static final String TAG = "VesperBuffer";
  static final long START_RESERVE_US = 5_000_000L;
  /** At least this fast (x the film) at a start: 2 s is enough. */
  static final double FAST_START_RATIO = 1.1;
  static final long MIN_RESTART_US = 2_000_000L;
  static final long MAX_RESTART_US = 10_000_000L;
  /** The restart reserve covers this much play at the measured speed. */
  static final double PLAY_AHEAD_S = 40;
  /** A stop this soon after a start (film time) waits at most the start reserve. */
  static final long EARLY_US = 10_000_000L;
  /** The speed: the buffer's growth over the last [SPEED_WINDOW_MS], once [SPEED_MIN_SPAN_MS]. */
  static final long SPEED_WINDOW_MS = 3_000;
  static final long SPEED_MIN_SPAN_MS = 1_000;
  /**
   * A new wait, new samples: a start became a stop (or the other way), ExoPlayer's own "last
   * rebuffer" time changed, the position moved (a seek), the buffer was emptied, or no sample for
   * this long (it only asks while the renderers are ready, every ~10 ms; it played in between).
   */
  private static final long SAMPLE_GAP_MS = 2_500;

  /** Elapsed-time clock; tests replace it. */
  static volatile LongSupplier clockMs = SystemClock::elapsedRealtime;

  private final DefaultLoadControl delegate;
  private volatile boolean onDemand;

  // The playback thread only (shouldStartPlayback).
  private long startedAtUs = C.TIME_UNSET;
  private final ArrayDeque<long[]> samples = new ArrayDeque<>();
  private double lastRatio = Double.NaN;
  private long stoppedSinceMs = -1;
  private long stopRealtimeMs = C.TIME_UNSET;
  private boolean sampledRebuffering;

  /**
   * Live buffer (VesperTV Settings > Playback > Live buffer): live playback
   * starts, and restarts after a stall, only once this much is buffered,
   * so short server dropouts play out of the cushion. 0 = the existing
   * 500 ms start.
   */
  private volatile long liveReserveUs = -1;

  /**
   * The app's setting, applied from the very first start of every new main
   * player (the per-player value only arrives after it is ready, too late
   * to build a cushion). -1 per player = use this.
   */
  private static volatile long defaultLiveReserveUs;

  public static void setDefaultLiveReserveMs(long ms) {
    defaultLiveReserveUs = Math.max(0, ms) * 1000L;
  }

  /**
   * Movies / episodes: a bigger byte cap than the delegate's on a box with memory to spare
   * (BufferBudget.onDemandBytes; 0 = the delegate's). Media3's default (~140 MB) is 11 s of a
   * 100 Mbit/s 4K remux; the 90 s time target is never reached at that bitrate, so bytes decide
   * (owner, 2026-11-17: remux buffering). Only applies under [minBufferUs].
   */
  private final long onDemandBytes;
  private final long minBufferUs;

  public OnDemandLoadControl(DefaultLoadControl delegate) {
    this(delegate, 0, 0);
  }

  public OnDemandLoadControl(DefaultLoadControl delegate, long onDemandBytes, long minBufferUs) {
    this.delegate = delegate;
    this.onDemandBytes = onDemandBytes;
    this.minBufferUs = minBufferUs;
  }

  /** Send log: the movie byte cap in use, 0 when the delegate's applies. */
  public long onDemandBytesInUse() {
    return onDemand ? onDemandBytes : 0;
  }

  /** Dart supplies Channel.isLive classification; never guess from URL or duration. */
  public void setOnDemand(boolean on) {
    onDemand = on;
  }

  public void setLiveReserveMs(long ms) {
    liveReserveUs = Math.max(0, ms) * 1000L;
  }

  @Override
  public boolean shouldStartPlayback(Parameters p) {
    boolean vod = onDemand;
    long reserveUs = vod
        ? onDemandReserveUs(p)
        : (liveReserveUs >= 0 ? liveReserveUs : defaultLiveReserveUs);
    boolean start;
    if (reserveUs <= 0 || p.bufferedDurationUs / p.playbackSpeed >= reserveUs) {
      start = delegate.shouldStartPlayback(p);
    } else {
      // Zero time asks the existing non-zero-threshold delegate whether its
      // byte budget permits starting anyway. Preserve that escape hatch: a
      // high-bitrate file must not deadlock at the unchanged small-device cap.
      start = delegate.shouldStartPlayback(new Parameters(
          p.playerId, p.timeline, p.mediaPeriodId, p.playbackPositionUs,
          0, p.playbackSpeed, p.playWhenReady, p.rebuffering,
          C.TIME_UNSET, p.lastRebufferRealtimeMs));
    }
    if (start && !p.rebuffering) startedAtUs = p.playbackPositionUs;
    if (start && vod && p.rebuffering && stoppedSinceMs >= 0) {
      Log.i(TAG, String.format(Locale.US,
          "start again after %.1f s with %.1f s buffered (reserve %.1f s, download %s)",
          (clockMs.getAsLong() - stoppedSinceMs) / 1000.0,
          p.bufferedDurationUs / p.playbackSpeed / 1e6, reserveUs / 1e6,
          Double.isNaN(lastRatio) ? "not measured yet"
              : String.format(Locale.US, "%.2fx the film", lastRatio)));
      stoppedSinceMs = -1;
    }
    return start;
  }

  /** A movie's reserve now: see the class comment. */
  private long onDemandReserveUs(Parameters p) {
    long now = clockMs.getAsLong();
    long playUs = (long) (p.bufferedDurationUs / p.playbackSpeed);
    long[] last = samples.peekLast();
    boolean newWait = last == null
        || p.rebuffering != sampledRebuffering
        || p.lastRebufferRealtimeMs != stopRealtimeMs
        || p.playbackPositionUs != last[2]
        || playUs < last[1] - 500_000
        || now - last[0] > SAMPLE_GAP_MS;
    sampledRebuffering = p.rebuffering;
    stopRealtimeMs = p.lastRebufferRealtimeMs;
    if (newWait) {
      samples.clear();
      lastRatio = Double.NaN;
      stoppedSinceMs = p.rebuffering ? now : -1;
    }
    samples.addLast(new long[] {now, playUs, p.playbackPositionUs});
    while (samples.size() > 2 && now - samples.peekFirst()[0] > SPEED_WINDOW_MS) {
      samples.pollFirst();
    }
    long[] first = samples.peekFirst();
    long spanMs = now - first[0];
    if (spanMs >= SPEED_MIN_SPAN_MS) lastRatio = (playUs - first[1]) / 1000.0 / spanMs;
    boolean known = !Double.isNaN(lastRatio);
    long startUs =
        known && lastRatio >= FAST_START_RATIO ? MIN_RESTART_US : START_RESERVE_US;
    if (!p.rebuffering) return startUs;
    long restartUs = MAX_RESTART_US;
    if (known) {
      long needUs = (long) (PLAY_AHEAD_S * 1_000_000L * (1 - lastRatio));
      restartUs = Math.max(MIN_RESTART_US, Math.min(MAX_RESTART_US, needUs));
    }
    boolean early = startedAtUs != C.TIME_UNSET
        && p.playbackPositionUs - startedAtUs < EARLY_US;
    return early ? Math.min(startUs, restartUs) : restartUs;
  }

  @Override public void onPrepared(PlayerId id) {
    forgetStarts();
    delegate.onPrepared(id);
  }

  private void forgetStarts() {
    startedAtUs = C.TIME_UNSET;
    stopRealtimeMs = C.TIME_UNSET;
    sampledRebuffering = false;
    samples.clear();
    lastRatio = Double.NaN;
    stoppedSinceMs = -1;
  }
  @Override public void onTracksSelected(Parameters p, TrackGroupArray groups,
      ExoTrackSelection[] selections) { delegate.onTracksSelected(p, groups, selections); }
  @Override public void onStopped(PlayerId id) {
    forgetStarts();
    delegate.onStopped(id);
  }
  @Override public void onReleased(PlayerId id) { delegate.onReleased(id); }
  @Override public Allocator getAllocator(PlayerId id) { return delegate.getAllocator(id); }
  @Override public long getBackBufferDurationUs(PlayerId id) {
    return delegate.getBackBufferDurationUs(id);
  }
  @Override public boolean retainBackBufferFromKeyframe(PlayerId id) {
    return delegate.retainBackBufferFromKeyframe(id);
  }
  @Override public boolean shouldContinueLoading(Parameters p) {
    boolean go = delegate.shouldContinueLoading(p);
    if (go || !onDemand || onDemandBytes <= 0 || p.bufferedDurationUs >= minBufferUs) return go;
    // Under the time target, so the delegate stopped on its byte cap: a movie keeps loading
    // up to its own, bigger one.
    return delegate.getAllocator(p.playerId).getTotalBytesAllocated() < onDemandBytes;
  }
  @Override public boolean shouldContinuePreloading(PlayerId id, Timeline timeline,
      MediaPeriodId period, long bufferedUs) {
    return delegate.shouldContinuePreloading(id, timeline, period, bufferedUs);
  }
}
