// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
// VesperTV's own file: GNU GPL v3 with the App Store exception, not BSD (see
// LICENSE-VESPERTV.md in the video_player_android folder).

package io.flutter.plugins.videoplayer;

import android.os.Looper;
import android.util.Base64;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.OptIn;
import androidx.media3.common.C;
import androidx.media3.common.DrmInitData;
import androidx.media3.common.Format;
import androidx.media3.common.MimeTypes;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.exoplayer.analytics.PlayerId;
import androidx.media3.exoplayer.drm.DrmSession;
import androidx.media3.exoplayer.drm.DrmSessionEventListener;
import androidx.media3.exoplayer.drm.DrmSessionManager;
import androidx.media3.extractor.mp4.PsshAtomUtil;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * VesperTV patch: ClearKey with the playlist's own keys, whatever schemes the manifest names.
 *
 * <p>A Reddit user's "ESPN (CLARO TV+)" (LOG-SWFYNR, moto g(60), {@code #KODIPROP} ClearKey keys)
 * opened as DASH but every video track was unsupported ("[UNSUPPORTED_VIDEO: video/avc avc1.64000d
 * 320x240]"): its MPD lists only Widevine / PlayReady protection, so ClearKey's {@link
 * androidx.media3.exoplayer.drm.DefaultDrmSessionManager} found no scheme data it could use
 * ({@code canAcquireSession} false = {@code FORMAT_UNSUPPORTED_DRM}). Kodi, TiviMate and OTT
 * Navigator just use the given keys. Here a protected format whose DRM data has no ClearKey /
 * common-PSSH data gets one common PSSH built from the playlist's key ids added before the inner
 * manager sees it; the CDM then asks for those ids and {@link
 * androidx.media3.exoplayer.drm.LocalMediaDrmCallback} answers with the playlist's keys. Key ids and
 * keys are never logged.
 */
@OptIn(markerClass = UnstableApi.class)
final class ClearKeyAnyScheme implements DrmSessionManager {
  @NonNull private final DrmSessionManager inner;
  @NonNull private final UUID[] keyIds;

  ClearKeyAnyScheme(@NonNull DrmSessionManager inner, @NonNull UUID[] keyIds) {
    this.inner = inner;
    this.keyIds = keyIds;
  }

  /** The key ids of a ClearKey JWK set ({"keys":[{"kid": base64url, …}]}); empty if none. */
  @NonNull
  static UUID[] keyIdsOf(@NonNull byte[] license) {
    List<UUID> ids = new ArrayList<>();
    try {
      JSONArray keys =
          new JSONObject(new String(license, StandardCharsets.UTF_8)).optJSONArray("keys");
      for (int i = 0; keys != null && i < keys.length(); i++) {
        String kid = keys.getJSONObject(i).optString("kid", "");
        if (kid.isEmpty()) continue;
        byte[] bytes;
        try {
          bytes = Base64.decode(kid, Base64.URL_SAFE | Base64.NO_PADDING | Base64.NO_WRAP);
        } catch (IllegalArgumentException e) {
          continue;
        }
        if (bytes.length != 16) continue;
        ByteBuffer b = ByteBuffer.wrap(bytes);
        ids.add(new UUID(b.getLong(), b.getLong()));
      }
    } catch (JSONException e) {
      // No ids: the manifest's own data is all there is.
    }
    return ids.toArray(new UUID[0]);
  }

  /** Whether [data] already has scheme data ClearKey can use. */
  static boolean hasClearKeyData(@NonNull DrmInitData data) {
    for (int i = 0; i < data.schemeDataCount; i++) {
      DrmInitData.SchemeData s = data.get(i);
      if (s.hasData() && (s.matches(C.CLEARKEY_UUID) || s.matches(C.COMMON_PSSH_UUID))) {
        return true;
      }
    }
    return false;
  }

  /** [format] with the playlist's common PSSH added when its DRM data has no ClearKey data. */
  @NonNull
  Format withKeys(@NonNull Format format) {
    DrmInitData data = format.drmInitData;
    if (data == null || keyIds.length == 0 || hasClearKeyData(data)) return format;
    DrmInitData.SchemeData[] all = new DrmInitData.SchemeData[data.schemeDataCount + 1];
    for (int i = 0; i < data.schemeDataCount; i++) all[i] = data.get(i);
    all[data.schemeDataCount] =
        new DrmInitData.SchemeData(
            C.COMMON_PSSH_UUID,
            MimeTypes.VIDEO_MP4,
            PsshAtomUtil.buildPsshAtom(C.COMMON_PSSH_UUID, keyIds, null));
    return format.buildUpon().setDrmInitData(new DrmInitData(data.schemeType, all)).build();
  }

  @Override
  public void prepare() {
    inner.prepare();
  }

  @Override
  public void release() {
    inner.release();
  }

  @Override
  public void setPlayer(@NonNull Looper playbackLooper, @NonNull PlayerId playerId) {
    inner.setPlayer(playbackLooper, playerId);
  }

  @NonNull
  @Override
  public DrmSessionReference preacquireSession(
      @Nullable DrmSessionEventListener.EventDispatcher eventDispatcher, @NonNull Format format) {
    return inner.preacquireSession(eventDispatcher, withKeys(format));
  }

  @Nullable
  @Override
  public DrmSession acquireSession(
      @Nullable DrmSessionEventListener.EventDispatcher eventDispatcher, @NonNull Format format) {
    return inner.acquireSession(eventDispatcher, withKeys(format));
  }

  @Override
  public int getCryptoType(@NonNull Format format) {
    return inner.getCryptoType(withKeys(format));
  }
}
