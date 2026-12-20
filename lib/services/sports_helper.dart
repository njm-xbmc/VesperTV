// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../b2b/b2b_panel.dart';
import '../utils/app_store.dart';
import 'remote_buttons.dart' show AddonInstall, RemoteKeys;

/// The "VesperTV VPN helper" add-on (android/sportshelper, 2026-12-03; was
/// "VesperTV Sports helper" until version 2 also did V-Musik's lookups,
/// 2026-12-19; same package, so installed copies update).
///
/// Sports Trak's scores come from ESPN (and TheSportsDB / the CFL), and ESPN
/// refuses most VPN servers (Reddit: vpnify; Discord: NordVPN). VPN apps split
/// traffic per app, so the viewer installs this small add-on and leaves it out
/// of the VPN: Sports Trak's score requests go through it ([SportsHelperClient])
/// while VesperTV and its streams stay in the VPN. To ESPN that is the viewer's
/// own connection, the same as turning the VPN off for Sports Trak alone (no
/// server of ours in between: owner, "bypassing ESPN protection ... would break
/// their TOS"). Android only.
class SportsHelper {
  SportsHelper._();

  static const _channel = MethodChannel('vespertv/sports_helper');

  /// Where Settings downloads it (docs/addons on vespertv.app; never a
  /// GitHub release asset: the updater installs a release's first .apk).
  static String get addonUrl => B2BPanel.site('addons/VesperTV-sports-helper.apk',
      'https://vespertv.app/addons/VesperTV-sports-helper.apk');

  /// The hosts the add-on fetches (its HelperRules.ALLOWED): change both.
  static const hosts = {
    'site.api.espn.com',
    'site.web.api.espn.com',
    'www.thesportsdb.com',
    'cflscoreboard.cfl.ca',
    'api.stats.cfl.ca',
  };

  /// Tests: act as if on Android with the add-on [installed] or not.
  @visibleForTesting
  static bool? debugSupported;

  static bool get supported => debugSupported ?? Platform.isAndroid;

  static bool _installed = false;
  static int _version = 0;
  static Future<bool>? _checking;

  /// The add-on's version that also does V-Musik's lookups ("VesperTV VPN
  /// helper", 2026-12-19: [musicRoutes]).
  static const musicVersion = 2;

  /// Installed and new enough for V-Musik ([musicVersion]).
  static bool get installedForMusic => installed && _version >= musicVersion;

  @visibleForTesting
  static set debugVersion(int value) => _version = value;

  /// Whether the last V-Musik lookup went through the add-on (a song piece
  /// refused after one is logged: the pieces stay on VesperTV's own
  /// connection, owner-approved plan 2026-12-19).
  static bool lastMusicViaHelper = false;

  /// Whether the active network is a VPN (wording: a refusal without one is
  /// not a VPN block). False off Android.
  static Future<bool> vpnOn() async {
    if (!supported) return false;
    final fake = debugVpn;
    if (fake != null) return fake;
    try {
      return await _channel.invokeMethod<bool>('vpn') ?? false;
    } catch (_) {
      return false;
    }
  }

  @visibleForTesting
  static bool? debugVpn;

  /// Android's VPN settings; false when the device has no such page.
  static Future<bool> openVpnSettings() async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('openVpnSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// V-Musik's lookups the add-on does (its HelperRules.allowedMusic):
  /// change both.
  /// None in App Store builds (V-Musik isn't there; check_binary bans the
  /// path).
  static const _musicPaths = {
    if (!kAppStoreBinary) '/youtubei/v1/player': 'POST',
    if (!kAppStoreBinary) '/sw.js_data': 'GET',
  };

  /// Whether [method] [url] goes through the add-on (V-Musik's lookups).
  static bool routesMusic(Uri url, String method) {
    if (kAppStoreBinary) return false;
    if (!installedForMusic || url.scheme != 'https') return false;
    if (url.host == 'www.youtube.com') return _musicPaths[url.path] == method;
    return url.host == 'manifest.googlevideo.com' && method == 'GET';
  }

  @visibleForTesting
  static Future<http.Response> Function(http.BaseRequest request, List<int> body)?
      debugMusicFetch;

  /// [request] (its [body]) made by the add-on.
  static Future<http.Response> fetchMusic(
      http.BaseRequest request, List<int> body) async {
    final fake = debugMusicFetch;
    if (fake != null) return fake(request, body);
    final reply = await _channel.invokeMapMethod<String, Object?>('music', {
      'url': request.url.toString(),
      'method': request.method,
      'headers': request.headers,
      if (body.isNotEmpty) 'body': Uint8List.fromList(body),
    });
    if (reply == null) throw StateError('no reply');
    return http.Response.bytes(
        reply['body'] as Uint8List? ?? Uint8List(0), reply['status'] as int);
  }

  /// Installed, as of the last [refresh] (Sports Trak's opening, app start).
  static bool get installed => supported && _installed;

  /// Whether the last score request went through the add-on (Sports Trak
  /// says which connection ESPN refused).
  static bool lastViaHelper = false;

  @visibleForTesting
  static set debugInstalled(bool value) => _installed = value;

  /// Asks Android whether the add-on is there.
  static Future<bool> refresh() {
    if (!supported) return Future.value(false);
    return _checking ??= () async {
      try {
        final status =
            await _channel.invokeMapMethod<String, Object?>('status');
        _installed = status?['installed'] == true;
        _version = (status?['version'] as int?) ?? 0;
      } catch (_) {
        _installed = false;
        _version = 0;
      } finally {
        _checking = null;
      }
      return _installed;
    }();
  }

  /// Whether [url] goes through the add-on.
  static bool routes(Uri url) =>
      installed && url.scheme == 'https' && hosts.contains(url.host);

  /// Tests: stands in for the add-on.
  @visibleForTesting
  static Future<http.Response> Function(Uri url)? debugFetch;

  /// [url] fetched by the add-on.
  static Future<http.Response> fetch(Uri url) async {
    final fake = debugFetch;
    if (fake != null) return fake(url);
    final reply = await _channel
        .invokeMapMethod<String, Object?>('fetch', {'url': url.toString()});
    if (reply == null) throw StateError('no reply');
    final status = reply['status'] as int;
    final retryAfter = reply['retryAfter'] as String? ?? '';
    final body = reply['body'] as Uint8List? ?? Uint8List(0);
    return http.Response.bytes(body, status, headers: {
      'content-type': 'application/json; charset=utf-8',
      if (retryAfter.isNotEmpty) 'retry-after': retryAfter,
    });
  }

  /// Downloads the add-on and hands it to Android's installer (the remote
  /// buttons add-on's path).
  static Future<AddonInstall> install() =>
      RemoteKeys.installAddonFrom(addonUrl);
}

/// V-Musik's (and trailers') YouTubeStreams client: the player API, the
/// visitor id and the HLS manifests through the VPN helper when it is
/// installed (version 2+), else (or when the add-on fails) straight from
/// VesperTV. The song's audio pieces always go straight (they are fetched by
/// the player, not here).
class VpnHelperMusicClient extends http.BaseClient {
  VpnHelperMusicClient(this._inner);
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (SportsHelper.routesMusic(request.url, request.method)) {
      final body = await request.finalize().toBytes();
      try {
        final reply = await SportsHelper.fetchMusic(request, body);
        SportsHelper.lastMusicViaHelper = true;
        return http.StreamedResponse(
          Stream.value(reply.bodyBytes),
          reply.statusCode,
          contentLength: reply.bodyBytes.length,
          request: request,
        );
      } catch (e) {
        debugPrint('VpnHelper: ${request.url.host} through the add-on '
            'failed ($e), asking directly');
        SportsHelper.lastMusicViaHelper = false;
        final again = http.Request(request.method, request.url)
          ..headers.addAll(request.headers)
          ..bodyBytes = body;
        return _inner.send(again);
      }
    }
    if (request.url.host == 'www.youtube.com') {
      SportsHelper.lastMusicViaHelper = false;
    }
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

/// Sports Trak's HTTP client: the score sites through the Sports helper when
/// it is installed, else (or when the add-on fails) straight from VesperTV.
class SportsHelperClient extends http.BaseClient {
  SportsHelperClient(this._inner);
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.method == 'GET' && SportsHelper.routes(request.url)) {
      try {
        final reply = await SportsHelper.fetch(request.url);
        SportsHelper.lastViaHelper = true;
        return http.StreamedResponse(
          Stream.value(reply.bodyBytes),
          reply.statusCode,
          contentLength: reply.bodyBytes.length,
          headers: reply.headers,
          request: request,
        );
      } catch (e) {
        debugPrint('SportsHelper: ${request.url.host} through the add-on '
            'failed ($e), asking directly');
      }
    }
    SportsHelper.lastViaHelper = false;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
