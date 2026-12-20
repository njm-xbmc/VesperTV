// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../b2b/b2b_panel.dart';
import 'remote_buttons.dart' show AddonInstall, RemoteKeys;

/// The "VesperTV Sports helper" add-on (android/sportshelper, 2026-12-03).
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
  static Future<bool>? _checking;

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
      } catch (_) {
        _installed = false;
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
