// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
// VesperTV's own file: GNU GPL v3 with the App Store exception, not BSD (see
// LICENSE-VESPERTV.md in the video_player_android folder).
package io.flutter.plugins.videoplayer;

import static org.junit.Assert.*;

import androidx.media3.common.C;
import androidx.media3.common.MediaItem;
import androidx.media3.common.Timeline;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.exoplayer.DefaultLoadControl;
import androidx.media3.exoplayer.LoadControl.Parameters;
import androidx.media3.exoplayer.analytics.PlayerId;
import androidx.media3.exoplayer.source.MediaSource.MediaPeriodId;
import androidx.media3.exoplayer.source.SinglePeriodTimeline;
import androidx.media3.exoplayer.source.TrackGroupArray;
import androidx.media3.exoplayer.trackselection.ExoTrackSelection;
import androidx.media3.exoplayer.upstream.Allocation;
import androidx.media3.exoplayer.upstream.PlayerIdAwareAllocator;
import java.util.ArrayList;
import java.util.List;
import java.util.function.LongSupplier;
import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.annotation.Config;

@UnstableApi
@RunWith(RobolectricTestRunner.class)
@Config(sdk = 30)
public final class OnDemandLoadControlTest {
  private final PlayerId id = new PlayerId("test");
  private final Timeline timeline = new SinglePeriodTimeline(
      3_600_000_000L, true, false, false, null,
      MediaItem.fromUri("https://example.test/movie.mkv"));
  private final List<Allocation> allocations = new ArrayList<>();
  private OnDemandLoadControl control;
  private PlayerIdAwareAllocator allocator;

  @Before public void setUp() {
    control = new OnDemandLoadControl(new DefaultLoadControl.Builder()
        .setBufferDurationsMs(90_000, 120_000, 500, 500)
        .setTargetBufferBytes(2 * C.DEFAULT_BUFFER_SEGMENT_SIZE).build());
    control.onPrepared(id);
    control.onTracksSelected(parameters(0, false, 1), TrackGroupArray.EMPTY,
        new ExoTrackSelection[0]);
    allocator = (PlayerIdAwareAllocator) control.getAllocator(id);
    allocator.setPlayerId(id);
  }

  /** The load control's clock, ms. */
  private final long[] now = {100_000};
  private LongSupplier realClock;

  @Before public void fakeClock() {
    realClock = OnDemandLoadControl.clockMs;
    OnDemandLoadControl.clockMs = () -> now[0];
  }

  @After public void realClock() {
    OnDemandLoadControl.clockMs = realClock;
  }

  private Parameters at(long positionUs, long bufferUs, boolean rebuffering) {
    return new Parameters(id, timeline, new MediaPeriodId(timeline.getUidOfPeriod(0)),
        positionUs, bufferUs, 1, true, rebuffering, C.TIME_UNSET, C.TIME_UNSET);
  }

  /** Started at 0 s, played to [positionUs], then the buffer ran out: true once it may play. */
  private boolean stopAt(long positionUs, long bufferUs) {
    return control.shouldStartPlayback(at(positionUs, bufferUs, true));
  }

  private void startedAtZero() {
    control.setOnDemand(true);
    assertTrue(control.shouldStartPlayback(at(0, 5_000_000, false)));
  }

  @Test public void aSmallFilmOnAFastLineStartsAtTwoSeconds() {
    control.setOnDemand(true);
    // 1.5 s of film a second: 2 s buffered is enough at the start.
    assertFalse(control.shouldStartPlayback(at(0, 300_000, false)));
    now[0] += 1_000;
    assertFalse(control.shouldStartPlayback(at(0, 1_800_000, false)));
    now[0] += 500;
    assertTrue(control.shouldStartPlayback(at(0, 2_550_000, false)));
  }

  @Test public void aDownloadThatKeepsUpStartsAtTwoSecondsAfterOneSecondOfSamples() {
    // Emulator 2026-12-14: a 70 Mbit/s film served at 1.3x waited for 5 s (4.95 s to the picture,
    // 1298: 1.50 s, no stop either way).
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(at(0, 300_000, false)));
    now[0] += 500;
    // Not measured yet (0.5 s of samples): 5 s.
    assertFalse(control.shouldStartPlayback(at(0, 950_000, false)));
    now[0] += 500;
    assertFalse(control.shouldStartPlayback(at(0, 1_600_000, false)));
    now[0] += 400;
    // 1.3 s of film a second: 2 s is enough.
    assertTrue(control.shouldStartPlayback(at(0, 2_120_000, false)));
  }

  @Test public void aDownloadSlowerThanTheFilmStartsAtFiveSeconds() {
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(at(0, 300_000, false)));
    for (int i = 1; i <= 4; i++) {
      now[0] += 1_000;
      assertFalse("at " + i + " s", control.shouldStartPlayback(at(0, 300_000 + i * 1_050_000L, false)));
    }
    now[0] += 500;
    assertTrue(control.shouldStartPlayback(at(0, 5_100_000, false)));
  }

  @Test public void aSeekWhileWaitingMeasuresAgain() {
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(at(0, 300_000, false)));
    now[0] += 1_000;
    assertFalse(control.shouldStartPlayback(at(0, 1_800_000, false)));
    // The viewer seeks before it started: the fast samples at 0:00 don't count there.
    now[0] += 500;
    assertFalse(control.shouldStartPlayback(at(600_000_000, 2_550_000, false)));
  }

  @Test public void aDownloadAsFastAsTheFilmStartsAgainAfterTwoSeconds() {
    startedAtZero();
    // Until the speed is known (1 s of a stop): the old 10 s rule.
    assertFalse(stopAt(60_000_000, 500_000));
    now[0] += 500;
    assertFalse(stopAt(60_000_000, 1_000_000));
    now[0] += 500;
    assertFalse(stopAt(60_000_000, 1_500_000));
    now[0] += 500;
    // 1.5 s of film in 1.5 s: 1x = 2 s buffered is enough.
    assertTrue(stopAt(60_000_000, 2_000_000));
  }

  @Test public void ninetyPercentOfTheFilmsSpeedNeedsFourSeconds() {
    startedAtZero();
    // 0.9 s of film a second = 0.9x: 40 s of play needs 4 s.
    assertFalse(stopAt(60_000_000, 1_000_000));
    for (int i = 1; i <= 3; i++) {
      now[0] += 1_000;
      assertFalse("at " + i + " s", stopAt(60_000_000, 1_000_000 + i * 900_000L));
    }
    now[0] += 400;
    assertTrue(stopAt(60_000_000, 4_060_000));
  }

  @Test public void aSlowDownloadWaitsTheFullTenSeconds() {
    startedAtZero();
    assertFalse(stopAt(60_000_000, 0));
    for (int i = 1; i <= 19; i++) {
      now[0] += 1_000;
      assertFalse("at " + i + " s", stopAt(60_000_000, i * 500_000L));
    }
    now[0] += 1_000;
    assertTrue(stopAt(60_000_000, 10_000_000));
  }

  @Test public void aStopRightAfterTheStartWaitsAtMostTheStartReserve() {
    // Owner's Homatics, 2026-12-13: 1.8 s ahead, the decoder still warming up, then 10 s.
    startedAtZero();
    assertFalse(stopAt(146_000, 1_800_000));
    assertTrue(stopAt(146_000, 5_000_000));
    // And after a seek: the same, counted from where it started.
    assertTrue(control.shouldStartPlayback(at(600_000_000, 5_000_000, false)));
    assertTrue(stopAt(603_000_000, 5_000_000));
    assertFalse(stopAt(615_000_000, 5_000_000));
  }

  @Test public void aStopRightAfterTheStartOnAFastLineWaitsTwoSeconds() {
    startedAtZero();
    // Owner's Homatics: the stop came with 1.8 s buffered, the decoder warming up. With the
    // download keeping up (1.2x here), it plays again at 2 s, not 5.
    assertFalse(stopAt(146_000, 1_000_000));
    now[0] += 600;
    // Not measured yet: the start reserve.
    assertFalse(stopAt(146_000, 1_720_000));
    now[0] += 400;
    assertTrue(stopAt(146_000, 2_200_000));
  }

  @Test public void aNewStopMeasuresAgain() {
    startedAtZero();
    assertFalse(stopAt(60_000_000, 500_000));
    now[0] += 1_500;
    assertTrue(stopAt(60_000_000, 2_000_000));
    // Played 30 s, stopped again on a slow download: measured on its own, 0.4x = 10 s.
    now[0] += 30_000;
    assertFalse(stopAt(90_000_000, 0));
    now[0] += 1_500;
    assertFalse(stopAt(90_000_000, 600_000));
    now[0] += 1_500;
    assertFalse(stopAt(90_000_000, 2_100_000));
  }

  @After public void tearDown() {
    for (Allocation allocation : allocations) allocator.release(allocation);
    control.onStopped(id);
    control.onReleased(id);
  }

  private Parameters parameters(long bufferUs, boolean rebuffering, float speed) {
    return new Parameters(id, timeline, new MediaPeriodId(timeline.getUidOfPeriod(0)),
        300_000_000L, bufferUs, speed, true, rebuffering, C.TIME_UNSET, C.TIME_UNSET);
  }

  @Test public void finiteDurationDoesNotOptLivePlaybackIntoVodPolicy() {
    assertFalse(control.shouldStartPlayback(parameters(499_999, false, 1)));
    assertTrue(control.shouldStartPlayback(parameters(500_000, false, 1)));
    assertTrue(control.shouldStartPlayback(parameters(500_000, true, 1)));
  }

  @Test public void postSeekWaitsForFiveSecondsInsteadOfRepeatedHalfSecondRestarts() {
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(parameters(500_000, false, 1)));
    assertFalse(control.shouldStartPlayback(parameters(4_999_999, false, 1)));
    assertTrue(control.shouldStartPlayback(parameters(5_000_000, false, 1)));
  }

  @Test public void depletionRequiresTenSecondsBeforeRestarting() {
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(parameters(5_000_000, true, 1)));
    assertFalse(control.shouldStartPlayback(parameters(9_999_999, true, 1)));
    assertTrue(control.shouldStartPlayback(parameters(10_000_000, true, 1)));
  }

  @Test public void explicitVodReserveCannotBeBypassedByAStaleLiveOffset() {
    control.setOnDemand(true);
    Parameters p = parameters(500_000, false, 1);
    assertFalse(control.shouldStartPlayback(new Parameters(
        p.playerId, p.timeline, p.mediaPeriodId, p.playbackPositionUs,
        p.bufferedDurationUs, p.playbackSpeed, p.playWhenReady, p.rebuffering,
        0, p.lastRebufferRealtimeMs)));
  }

  @Test public void reserveUsesPlaybackTimeAtFasterSpeeds() {
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(parameters(5_000_000, false, 2)));
    assertTrue(control.shouldStartPlayback(parameters(10_000_000, false, 2)));
  }

  @Test public void unchangedByteCapCanStartHighBitrateFilesWithoutDeadlock() {
    control.setOnDemand(true);
    allocations.add(allocator.allocate());
    allocations.add(allocator.allocate());
    assertFalse(control.shouldContinueLoading(parameters(500_000, false, 1)));
    assertTrue(control.shouldStartPlayback(parameters(500_000, false, 1)));
    assertTrue(control.shouldStartPlayback(parameters(500_000, true, 1)));
  }

  /** A main player whose movies may use 4 segments where the delegate's cap is 2. */
  private OnDemandLoadControl biggerMovieCap(PlayerId player) {
    OnDemandLoadControl bigger = new OnDemandLoadControl(new DefaultLoadControl.Builder()
        .setBufferDurationsMs(90_000, 120_000, 500, 500)
        .setTargetBufferBytes(2 * C.DEFAULT_BUFFER_SEGMENT_SIZE).build(),
        4 * C.DEFAULT_BUFFER_SEGMENT_SIZE, 90_000_000L);
    bigger.onPrepared(player);
    bigger.onTracksSelected(new Parameters(player, timeline,
        new MediaPeriodId(timeline.getUidOfPeriod(0)), 0, 0, 1, true, false,
        C.TIME_UNSET, C.TIME_UNSET), TrackGroupArray.EMPTY, new ExoTrackSelection[0]);
    return bigger;
  }

  @Test public void moviesKeepLoadingPastTheDelegatesByteCapUpToTheirOwn() {
    OnDemandLoadControl bigger = biggerMovieCap(id);
    PlayerIdAwareAllocator a = (PlayerIdAwareAllocator) bigger.getAllocator(id);
    a.setPlayerId(id);
    List<Allocation> held = new ArrayList<>();
    try {
      bigger.setOnDemand(true);
      assertEquals(4L * C.DEFAULT_BUFFER_SEGMENT_SIZE, bigger.onDemandBytesInUse());
      held.add(a.allocate());
      held.add(a.allocate());
      // The delegate's cap is reached, the movie's isn't.
      assertTrue(bigger.shouldContinueLoading(parameters(11_000_000, false, 1)));
      held.add(a.allocate());
      held.add(a.allocate());
      assertFalse(bigger.shouldContinueLoading(parameters(11_000_000, false, 1)));
      // Live keeps the delegate's cap.
      a.release(held.remove(held.size() - 1));
      a.release(held.remove(held.size() - 1));
      bigger.setOnDemand(false);
      assertEquals(0, bigger.onDemandBytesInUse());
      assertFalse(bigger.shouldContinueLoading(parameters(11_000_000, false, 1)));
    } finally {
      for (Allocation allocation : held) a.release(allocation);
      bigger.onStopped(id);
      bigger.onReleased(id);
    }
  }

  @Test public void clearingVodModeRestoresTheLiveThreshold() {
    control.setOnDemand(true);
    assertFalse(control.shouldStartPlayback(parameters(500_000, false, 1)));
    control.setOnDemand(false);
    assertTrue(control.shouldStartPlayback(parameters(500_000, false, 1)));
  }
}
