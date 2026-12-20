// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
// Changed by VesperTV contributors (2026): those changes are under the GNU GPL v3
// (see LICENSE-VESPERTV.md); Flutter's original code here stays under the BSD LICENSE.

package io.flutter.plugins.videoplayer;

import android.content.Context;
import android.net.Uri;
import androidx.media3.common.C;
import androidx.media3.common.util.Util;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.OptIn;
import androidx.annotation.VisibleForTesting;
import androidx.media3.common.Format;
import androidx.media3.common.MediaItem;
import androidx.media3.common.MimeTypes;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.datasource.DataSource;
import androidx.media3.datasource.DefaultDataSource;
import androidx.media3.datasource.DefaultHttpDataSource;
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory;
import androidx.media3.exoplayer.source.MediaSource;
import androidx.media3.extractor.DefaultExtractorsFactory;
import androidx.media3.extractor.ExtractorsFactory;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Map;

final class HttpVideoAsset extends VideoAsset {
  static final int LIVE_READ_TIMEOUT_MS = 30_000;
  // VesperTV patch: a movie / episode (onDemand) gives up on a silent connection after 10 s and
  // ExoPlayer's retry opens it again. With the live 30 s a dead reopen after a provider drop
  // held the player 30 s while the buffer ran out (owner's Homatics, blcktv.com, 2026-12-18:
  // Vimu reconnected the same file by itself). Files don't come in live's 8-9 s bursts.
  static final int VOD_READ_TIMEOUT_MS = 10_000;
  @NonNull private final StreamingFormat streamingFormat;
  @NonNull private final Map<String, String> httpHeaders;
  @Nullable private final String userAgent;
  // VesperTV patch: Data pool measured bitrate, see StatsBridge.
  private final StreamStats stats;
  // VesperTV patch: the playlist's DRM (StreamDrm), taken out of the headers.
  @Nullable private final StreamDrm drm;
  // VesperTV patch: the playlist's DNS (StreamDns), taken out of the headers.
  @Nullable private final StreamDns dns;
  // VesperTV patch: the playlist's WireGuard tunnel (StreamTunnel), taken out of the headers.
  @Nullable private final StreamTunnel tunnel;
  // VesperTV patch: a movie / episode, said by Dart before the player was built.
  static final String ON_DEMAND_HEADER = "X-VesperTV-OnDemand";
  private final boolean onDemand;
  // Where it starts (a resume), from the same header: one load there, not one at 0:00 first.
  private final long startMs;

  /** The header's value: the start position in ms ("0" = the beginning); else 0. */
  static long startOf(@Nullable String hint) {
    if (hint == null) return 0;
    try {
      return Math.max(0, Long.parseLong(hint.trim()));
    } catch (NumberFormatException e) {
      return 0;
    }
  }

  @Override
  public boolean isOnDemand() {
    return onDemand;
  }

  @Nullable
  @Override
  StreamStats streamStats() {
    return stats;
  }

  @OptIn(markerClass = UnstableApi.class)
  HttpVideoAsset(
      @Nullable String assetUrl,
      @NonNull StreamingFormat streamingFormat,
      @NonNull Map<String, String> httpHeaders,
      @Nullable String userAgent) {
    super(assetUrl);
    this.streamingFormat = streamingFormat;
    // Before anything uses the headers: the DRM header is ours, never sent,
    // and neither is the request-lineage tag.
    this.drm = StreamDrm.take(httpHeaders);
    this.dns = StreamDns.take(httpHeaders);
    this.tunnel = StreamTunnel.take(httpHeaders);
    httpHeaders.remove("X-Rq-Lineage-7Kq2Vd");
    String onDemandHint = httpHeaders.remove(ON_DEMAND_HEADER);
    this.onDemand = onDemandHint != null;
    this.startMs = startOf(onDemandHint);
    if (drm != null) android.util.Log.i("VesperDrm", "stream DRM: " + drm);
    this.httpHeaders = httpHeaders;
    this.userAgent = takeUserAgent(httpHeaders, userAgent);
    // Only a progressive file has one resource whose Content-Length is its size.
    // Never expose an HLS/DASH manifest, segment, subtitle or encryption key size.
    Uri fileUri = assetUrl == null ? null : Uri.parse(assetUrl);
    stats = new StreamStats(streamingFormat == StreamingFormat.UNKNOWN && fileUri != null
        && Util.inferContentType(fileUri) == C.CONTENT_TYPE_OTHER ? fileUri : null);
  }

  /**
   * VesperTV patch: a User-Agent among the headers (a channel's own from its M3U, a playlist's
   * choice) is the stream's agent, taken out of them. OkHttp (StreamDns / StreamTunnel) adds the
   * agent beside the headers, so it went out twice, and a native zap's default agent replaced it
   * on media3's default source (DefaultHttpDataSource sets the agent last).
   */
  @Nullable
  @VisibleForTesting
  static String takeUserAgent(
      @NonNull Map<String, String> httpHeaders, @Nullable String userAgent) {
    String fromHeaders = null;
    for (String name : new ArrayList<>(httpHeaders.keySet())) {
      if (name.equalsIgnoreCase("User-Agent")) fromHeaders = httpHeaders.remove(name);
    }
    return fromHeaders != null && !fromHeaders.isEmpty() ? fromHeaders : userAgent;
  }

  @NonNull
  @Override
  public MediaItem getMediaItem() {
    MediaItem.Builder builder = new MediaItem.Builder().setUri(assetUrl);
    String mimeType = null;
    switch (streamingFormat) {
      case SMOOTH:
        mimeType = MimeTypes.APPLICATION_SS;
        break;
      case DYNAMIC_ADAPTIVE:
        mimeType = MimeTypes.APPLICATION_MPD;
        break;
      case HTTP_LIVE:
        mimeType = MimeTypes.APPLICATION_M3U8;
        break;
    }
    if (mimeType != null) {
      builder.setMimeType(mimeType);
    }
    if (drm != null) builder.setDrmConfiguration(drm.configuration());
    if (startMs > 0) {
      android.os.Bundle extras = new android.os.Bundle();
      extras.putLong(START_MS_EXTRA, startMs);
      builder.setRequestMetadata(
          new MediaItem.RequestMetadata.Builder().setExtras(extras).build());
    }
    return builder.build();
  }

  @NonNull
  @Override
  public MediaSource.Factory getMediaSourceFactory(@NonNull Context context) {
    return getMediaSourceFactory(context, new DefaultHttpDataSource.Factory());
  }

  /**
   * Returns a configured media source factory, starting at the provided factory.
   *
   * <p>This method is provided for ease of testing without making real HTTP calls.
   *
   * @param context application context.
   * @param initialFactory initial factory, to be configured.
   * @return configured factory, or {@code null} if not needed for this asset type.
   */
  @OptIn(markerClass = UnstableApi.class) // VesperTV patch: setTransferListener
  @VisibleForTesting
  MediaSource.Factory getMediaSourceFactory(
      Context context, DefaultHttpDataSource.Factory initialFactory) {
    unstableUpdateDataSourceFactory(initialFactory, httpHeaders, userAgent,
        onDemand ? VOD_READ_TIMEOUT_MS : LIVE_READ_TIMEOUT_MS);
    // The playlist's DNS (StreamDns): OkHttp with the same agent, headers and timeouts; every
    // other stream keeps media3's default source.
    final DataSource.Factory base;
    if (tunnel != null) {
      // The playlist's WireGuard tunnel (StreamTunnel): every connection through it, never direct.
      final androidx.media3.datasource.okhttp.OkHttpDataSource.Factory ok =
          tunnel.dataSourceFactory(userAgent, httpHeaders);
      ok.setTransferListener(stats);
      base = ok;
    } else if (dns != null) {
      final androidx.media3.datasource.okhttp.OkHttpDataSource.Factory ok =
          dns.dataSourceFactory(userAgent, httpHeaders);
      ok.setTransferListener(stats);
      base = ok;
    } else {
      initialFactory.setTransferListener(stats);
      base = initialFactory;
    }
    DataSource.Factory http = base;
    if (stats.isProgressive()) {
      // Big movie files can download over several connections (ReadAhead, off until Dart arms
      // it). Its connections come from the same factory: same headers, counted in the stats.
      if (stats.readAhead == null) {
        stats.readAhead = new ReadAhead(base, stats.fileUri());
      }
      final ReadAhead readAhead = stats.readAhead;
      final DataSource.Factory connection = readAhead == null
          ? () -> new LiveReconnectDataSource(base.createDataSource(), stats)
          : () -> new ReadAheadDataSource(
              () -> new LiveReconnectDataSource(base.createDataSource(), stats),
              readAhead);
      // MKVs whose seek index is only named by a second SeekHead (Lavf 60): one small range
      // request makes them seekable (MkvSeekHeadFix). Files only; live streams pass through.
      final DataSource.Factory network =
          () -> new MkvSeekHeadFix(connection.createDataSource(), base);
      // Live pause & rewind: off until Dart arms it for a live channel (then the player reads a
      // rolling copy that this stream's one connection fills). Same network chain underneath.
      if (stats.timeshift == null) {
        stats.timeshift = new Timeshift(context.getCacheDir(), network, stats);
      }
      final Timeshift timeshift = stats.timeshift;
      http = () -> new TimeshiftDataSource(network, timeshift);
    }
    DataSource.Factory dataSourceFactory = new DefaultDataSource.Factory(context, http);
    DefaultMediaSourceFactory factory =
        new DefaultMediaSourceFactory(
            dataSourceFactory,
            // Live MPEG-TS through a splicing server: continuous times, a new program's PIDs.
            TsSplice.wrap(MatroskaAtmos.wrap(liveCaptionExtractors()), stats));
    if (drm != null) factory.setDrmSessionManagerProvider(drm.sessionManagers(base));
    return factory;
  }

  /**
   * VesperTV patch: CEA-608 closed captions ride inside the video stream of a live MPEG-TS
   * channel, and TsExtractor only looks for them when the stream declares them, which IPTV
   * streams almost never do. Always expecting them gives every .ts stream a "CC" text track
   * (empty on channels without captions — accepted by the owner, 2026-10-19). HLS already
   * exposes undeclared CEA-608 by default.
   */
  @OptIn(markerClass = UnstableApi.class)
  private static ExtractorsFactory liveCaptionExtractors() {
    return new DefaultExtractorsFactory()
        .setTsSubtitleFormats(
            Collections.singletonList(
                new Format.Builder().setSampleMimeType(MimeTypes.APPLICATION_CEA608).build()));
  }

  // TODO: Migrate to stable API, see https://github.com/flutter/flutter/issues/147039.
  @OptIn(markerClass = UnstableApi.class)
  private static void unstableUpdateDataSourceFactory(
      @NonNull DefaultHttpDataSource.Factory factory,
      @NonNull Map<String, String> httpHeaders,
      @Nullable String userAgent,
      int readTimeoutMs) {
    factory.setUserAgent(userAgent).setAllowCrossProtocolRedirects(true);
    // VesperTV patch: wait up to 30 s for data, not media3's 8 s. Some IPTV servers send live
    // .ts in bursts with 8-9.5 s of silence between them (Blcktv, measured 2026-11-03: 48
    // such gaps in 30 min on one healthy connection). At 8 s the player timed out, reconnected
    // and the server replayed seconds already shown: the "skips back 5-10 s" repeat. Opening
    // still fails fast (connect timeout unchanged), so channel changes are not slower.
    // Movies / episodes: VOD_READ_TIMEOUT_MS.
    factory.setReadTimeoutMs(readTimeoutMs);
    if (!httpHeaders.isEmpty()) {
      factory.setDefaultRequestProperties(httpHeaders);
    }
  }
}
