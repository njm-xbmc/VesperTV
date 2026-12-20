// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
// Changed by VesperTV contributors (2026): those changes are under the GNU GPL v3
// (see LICENSE-VESPERTV.md); Flutter's original code here stays under the BSD LICENSE.

package io.flutter.plugins.videoplayer;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertThrows;
import static org.junit.Assert.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import android.net.Uri;
import androidx.media3.common.MediaItem;
import androidx.media3.datasource.DefaultHttpDataSource;
import androidx.media3.exoplayer.source.MediaSource;
import androidx.test.core.app.ApplicationProvider;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.RobolectricTestRunner;

/**
 * Unit tests for {@link VideoAsset}.
 *
 * <p>This test suite <em>narrowly verifies</em> that the {@link VideoAsset} factory methods, {@link
 * VideoAsset#fromRemoteUrl(String, VideoAsset.StreamingFormat, Map)} and {@link
 * VideoAsset#fromAssetUrl(String)} follow the contract they have documented.
 *
 * <p>In other tests of the player, a fake asset is likely to be used.
 */
@RunWith(RobolectricTestRunner.class)
public final class VideoAssetTest {
  @Test
  public void localVideoRequiresAssetUrl() {
    assertThrows(
        IllegalArgumentException.class,
        () -> VideoAsset.fromAssetUrl("https://not.local/video.mp4"));
  }

  @Test
  public void localVideoCreatesMediaItem() {
    VideoAsset asset = VideoAsset.fromAssetUrl("asset:///asset-key");
    MediaItem mediaItem = asset.getMediaItem();

    assert mediaItem.localConfiguration != null;
    assertEquals(mediaItem.localConfiguration.uri, Uri.parse("asset:///asset-key"));
  }

  private static DefaultHttpDataSource.Factory mockHttpFactory() {
    DefaultHttpDataSource.Factory httpFactory = mock(DefaultHttpDataSource.Factory.class);
    when(httpFactory.setUserAgent(any())).thenReturn(httpFactory);
    when(httpFactory.setAllowCrossProtocolRedirects(anyBoolean())).thenReturn(httpFactory);
    when(httpFactory.setDefaultRequestProperties(anyMap())).thenReturn(httpFactory);
    return httpFactory;
  }

  @Test
  public void remoteVideoSetsUserAgentAndCrossProtocolRedirects() {
    final String userAgent = "A User Agent";
    VideoAsset asset =
        VideoAsset.fromRemoteUrl(
            "https://flutter.dev/video.mp4",
            VideoAsset.StreamingFormat.UNKNOWN,
            new HashMap<>(),
            userAgent);

    DefaultHttpDataSource.Factory mockFactory = mockHttpFactory();

    // Cast to HttpVideoAsset to call a testing-only method to intercept calls.
    ((HttpVideoAsset) asset)
        .getMediaSourceFactory(ApplicationProvider.getApplicationContext(), mockFactory);

    verify(mockFactory).setUserAgent(userAgent);
    verify(mockFactory).setAllowCrossProtocolRedirects(true);
    verify(mockFactory).setReadTimeoutMs(HttpVideoAsset.LIVE_READ_TIMEOUT_MS);
    verify(mockFactory, never()).setDefaultRequestProperties(anyMap());
  }

  // VesperTV: a movie / episode (the OnDemand header) gives up on a silent connection after
  // 10 s so ExoPlayer's retry reopens it before the buffer runs out (2026-12-18).
  @Test
  public void aMovieWaitsLessForDataThanALiveChannel() {
    Map<String, String> headers = new HashMap<>();
    headers.put(HttpVideoAsset.ON_DEMAND_HEADER, "0");
    VideoAsset asset =
        VideoAsset.fromRemoteUrl(
            "https://flutter.dev/movie.mkv", VideoAsset.StreamingFormat.UNKNOWN, headers, null);

    DefaultHttpDataSource.Factory mockFactory = mockHttpFactory();
    ((HttpVideoAsset) asset)
        .getMediaSourceFactory(ApplicationProvider.getApplicationContext(), mockFactory);

    verify(mockFactory).setReadTimeoutMs(HttpVideoAsset.VOD_READ_TIMEOUT_MS);
    verify(mockFactory, never()).setDefaultRequestProperties(anyMap());
  }

  // VesperTV: a User-Agent among the headers (a channel's own, a playlist's choice) is the
  // stream's agent, taken out of the headers (OkHttp would send it twice; a native zap's default
  // agent would replace it on media3's default source).
  @Test
  public void aUserAgentAmongTheHeadersIsTheAgent() {
    Map<String, String> headers = new HashMap<>();
    headers.put("user-agent", "TiviMate/5.3.3 (Android 12)");
    headers.put("Referer", "https://example.com/");

    VideoAsset asset =
        VideoAsset.fromRemoteUrl(
            "https://flutter.dev/video.mp4",
            VideoAsset.StreamingFormat.UNKNOWN,
            headers,
            "VesperTV/1.0.76 (Linux; Android) ExoPlayerLib/1.9.2");

    DefaultHttpDataSource.Factory mockFactory = mockHttpFactory();
    ((HttpVideoAsset) asset)
        .getMediaSourceFactory(ApplicationProvider.getApplicationContext(), mockFactory);

    verify(mockFactory).setUserAgent("TiviMate/5.3.3 (Android 12)");
    Map<String, String> rest = new HashMap<>();
    rest.put("Referer", "https://example.com/");
    verify(mockFactory).setDefaultRequestProperties(rest);
  }

  @Test
  public void theOnDemandHintIsOursAndNeverSent() {
    Map<String, String> headers = new HashMap<>();
    headers.put("Referer", "https://example.com/");
    headers.put(HttpVideoAsset.ON_DEMAND_HEADER, "1");
    VideoAsset asset =
        VideoAsset.fromRemoteUrl(
            "https://example.com/movie.mkv", VideoAsset.StreamingFormat.UNKNOWN, headers, null);
    assertTrue(asset.isOnDemand());
    DefaultHttpDataSource.Factory mockFactory = mockHttpFactory();
    ((HttpVideoAsset) asset)
        .getMediaSourceFactory(ApplicationProvider.getApplicationContext(), mockFactory);
    Map<String, String> rest = new HashMap<>();
    rest.put("Referer", "https://example.com/");
    verify(mockFactory).setDefaultRequestProperties(rest);

    Map<String, String> live = new HashMap<>();
    assertFalse(
        VideoAsset.fromRemoteUrl(
                "https://example.com/live.ts", VideoAsset.StreamingFormat.UNKNOWN, live, null)
            .isOnDemand());
  }

  @Test
  public void withoutOneTheGivenAgentStays() {
    Map<String, String> headers = new HashMap<>();
    headers.put("Referer", "https://example.com/");
    assertEquals("App/1", HttpVideoAsset.takeUserAgent(headers, "App/1"));
    assertEquals(1, headers.size());
    headers.put("User-Agent", "");
    assertEquals("App/1", HttpVideoAsset.takeUserAgent(headers, "App/1"));
    assertEquals(1, headers.size());
  }

  // This tests that without using the overrides we get a working, non-mocked object.
  //
  // I guess you could also start a local HTTP server, and try fetching with it, YMMV.
  @Test
  public void remoteVideoGetMediaSourceFactoryInProductionReturnsRealMediaSource() {
    VideoAsset asset =
        VideoAsset.fromRemoteUrl(
            "https://flutter.dev/video.mp4",
            VideoAsset.StreamingFormat.UNKNOWN,
            new HashMap<>(),
            null);

    MediaSource source =
        asset
            .getMediaSourceFactory(ApplicationProvider.getApplicationContext())
            .createMediaSource(asset.getMediaItem());
    assertEquals(
        Uri.parse("https://flutter.dev/video.mp4"),
        Objects.requireNonNull(source.getMediaItem().localConfiguration).uri);
  }

  @Test
  public void remoteVideoSetsAdditionalHttpHeadersIfProvided() {
    Map<String, String> headers = new HashMap<>();
    headers.put("X-Cache-Forever", "true");

    VideoAsset asset =
        VideoAsset.fromRemoteUrl(
            "https://flutter.dev/video.mp4", VideoAsset.StreamingFormat.UNKNOWN, headers, null);

    DefaultHttpDataSource.Factory mockFactory = mockHttpFactory();

    // Cast to HttpVideoAsset to call a testing-only method to intercept calls.
    ((HttpVideoAsset) asset)
        .getMediaSourceFactory(ApplicationProvider.getApplicationContext(), mockFactory);

    verify(mockFactory).setAllowCrossProtocolRedirects(true);
    verify(mockFactory).setDefaultRequestProperties(headers);
  }

  @Test
  public void rtspVideoRequiresRtspUrl() {
    assertThrows(
        IllegalArgumentException.class, () -> VideoAsset.fromRtspUrl("https://not.rtsp/video.mp4"));
  }

  @Test
  public void rtspVideoCreatesMediaItem() {
    VideoAsset asset = VideoAsset.fromRtspUrl("rtsp://test:pass@flutter.dev/stream");
    MediaItem mediaItem = asset.getMediaItem();

    assert mediaItem.localConfiguration != null;
    assertEquals(
        mediaItem.localConfiguration.uri, Uri.parse("rtsp://test:pass@flutter.dev/stream"));
  }
}
