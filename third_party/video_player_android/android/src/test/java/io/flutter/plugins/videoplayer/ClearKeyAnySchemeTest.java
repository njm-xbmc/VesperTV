// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
// VesperTV's own file: GNU GPL v3 with the App Store exception, not BSD (see
// LICENSE-VESPERTV.md in the video_player_android folder).

package io.flutter.plugins.videoplayer;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotEquals;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import android.os.Looper;
import androidx.media3.common.C;
import androidx.media3.common.DrmInitData;
import androidx.media3.common.Format;
import androidx.media3.common.MimeTypes;
import androidx.media3.common.Player;
import androidx.media3.common.TrackGroup;
import androidx.media3.common.Tracks;
import androidx.media3.exoplayer.ExoPlayer;
import androidx.media3.exoplayer.analytics.PlayerId;
import androidx.media3.exoplayer.drm.DefaultDrmSessionManager;
import androidx.media3.exoplayer.drm.DrmSessionManager;
import androidx.media3.exoplayer.drm.ExoMediaDrm;
import androidx.media3.exoplayer.drm.LocalMediaDrmCallback;
import androidx.media3.test.utils.FakeExoMediaDrm;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.UUID;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.RobolectricTestRunner;

/**
 * VesperTV patch: ClearKey with the playlist's keys plays a DASH stream whose manifest names only
 * Widevine / PlayReady (LOG-SWFYNR, "ESPN (CLARO TV+)"), and a stream it still can't open says it
 * is the protection, not the codec.
 */
@RunWith(RobolectricTestRunner.class)
public final class ClearKeyAnySchemeTest {
  // Test values only (not a real channel's).
  private static final byte[] LICENSE =
      ("{\"keys\":[{\"kty\":\"oct\",\"kid\":\"-ANRoRe6Pxeibg6M1NwAxA\","
              + "\"k\":\"oiJt70vI8kneLa82t8ErHg\"}],\"type\":\"temporary\"}")
          .getBytes(StandardCharsets.UTF_8);

  /** The MPD's protection as media3 reads it: Widevine and PlayReady PSSH, nothing else. */
  private static Format widevineOnlyVideo() {
    return new Format.Builder()
        .setSampleMimeType(MimeTypes.VIDEO_H264)
        .setCodecs("avc1.64000d")
        .setWidth(320)
        .setHeight(240)
        .setDrmInitData(
            new DrmInitData(
                C.CENC_TYPE_cenc,
                new DrmInitData.SchemeData(C.WIDEVINE_UUID, MimeTypes.VIDEO_MP4, new byte[] {1, 2}),
                new DrmInitData.SchemeData(
                    C.PLAYREADY_UUID, MimeTypes.VIDEO_MP4, new byte[] {3, 4})))
        .build();
  }

  private static DrmSessionManager clearKeyManager() {
    FakeExoMediaDrm drm = new FakeExoMediaDrm.Builder().build();
    DefaultDrmSessionManager manager =
        new DefaultDrmSessionManager.Builder()
            .setUuidAndExoMediaDrmProvider(
                C.CLEARKEY_UUID, new ExoMediaDrm.AppManagedProvider(drm))
            .build(new LocalMediaDrmCallback(LICENSE));
    manager.setPlayer(Looper.getMainLooper(), PlayerId.UNSET);
    manager.prepare();
    return manager;
  }

  @Test
  public void keyIdsComeFromThePlaylistsJwkSet() {
    UUID[] ids = ClearKeyAnyScheme.keyIdsOf(LICENSE);
    assertEquals(1, ids.length);
    assertEquals(0, ClearKeyAnyScheme.keyIdsOf("{}".getBytes(StandardCharsets.UTF_8)).length);
    assertEquals(0, ClearKeyAnyScheme.keyIdsOf("x".getBytes(StandardCharsets.UTF_8)).length);
  }

  @Test
  public void aWidevineOnlyFormatGetsACommonPssh_oneWithItKeepsItsOwn() {
    ClearKeyAnyScheme wrapper =
        new ClearKeyAnyScheme(clearKeyManager(), ClearKeyAnyScheme.keyIdsOf(LICENSE));
    Format format = widevineOnlyVideo();
    assertFalse(ClearKeyAnyScheme.hasClearKeyData(format.drmInitData));
    Format keyed = wrapper.withKeys(format);
    assertEquals(3, keyed.drmInitData.schemeDataCount);
    assertTrue(ClearKeyAnyScheme.hasClearKeyData(keyed.drmInitData));
    assertSame(keyed, wrapper.withKeys(keyed));
    // A clear format is left alone.
    Format clear = new Format.Builder().setSampleMimeType(MimeTypes.VIDEO_H264).build();
    assertSame(clear, wrapper.withKeys(clear));
  }

  @Test
  public void withThePlaylistsKeysTheVideoTrackIsSupported_withoutItIsNot() {
    Format format = widevineOnlyVideo();
    // media3 alone: no scheme data ClearKey can use = FORMAT_UNSUPPORTED_DRM.
    assertEquals(C.CRYPTO_TYPE_UNSUPPORTED, clearKeyManager().getCryptoType(format));
    DrmSessionManager wrapped =
        new ClearKeyAnyScheme(clearKeyManager(), ClearKeyAnyScheme.keyIdsOf(LICENSE));
    assertNotEquals(C.CRYPTO_TYPE_UNSUPPORTED, wrapped.getCryptoType(format));
  }

  @Test
  public void aVideoTrackUnsupportedForItsDrmSaysUnsupportedDrm() {
    ExoPlayer player = mock(ExoPlayer.class);
    VideoPlayerCallbacks callbacks = mock(VideoPlayerCallbacks.class);
    Format format = widevineOnlyVideo();
    Tracks tracks =
        new Tracks(
            Collections.singletonList(
                new Tracks.Group(
                    new TrackGroup(format),
                    false,
                    new int[] {C.FORMAT_UNSUPPORTED_DRM},
                    new boolean[] {false})));
    when(player.getCurrentTracks()).thenReturn(tracks);
    ExoPlayerEventListener listener =
        new ExoPlayerEventListener(player, callbacks) {
          @Override
          protected void sendInitialized() {}
        };
    listener.onPlaybackStateChanged(Player.STATE_READY);
    verify(callbacks)
        .onError(
            eq("VideoError"),
            contains("[UNSUPPORTED_DRM: video/avc avc1.64000d 320x240 schemes=playready,widevine]"),
            isNull());
    verify(callbacks, never()).onError(eq("VideoError"), contains("UNSUPPORTED_VIDEO"), isNull());
  }
}
