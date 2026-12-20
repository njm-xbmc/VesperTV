// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
//
// B2B VESPER TV: the app signs in through the B2B panel instead of asking for
// a playlist. The panel answers with the provider's server for that login
// (never shown in the app), the account's state and the branding.
//
// The panel's address and app key come from assets/b2b/panel.json. The copy in
// the repository is empty on purpose (this fork is public): the real one is put
// into the APK before it is signed.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'nuvio_plugins.dart';
import 'source_priority.dart';
import 'sports_policy.dart';
import 'panel_flags.dart';
import '../services/playlist_dns.dart';
import '../models/archive_models.dart';
import '../models/playlist_profile.dart';
import '../services/app_preferences.dart';
import '../services/archive_api_service.dart';
import '../utils/constants.dart';
import '../services/archive_service.dart';
import '../services/device_defaults.dart';
import '../services/stream_badges.dart';
import '../services/app_log.dart';
import '../services/storage_service.dart';
import '../services/playlist_manager.dart';
import '../utils/xtream.dart';

/// The panel's answer to a sign-in.
class B2BSignIn {
  const B2BSignIn.ok(this.data)
      : ok = true,
        code = '',
        message = '';
  const B2BSignIn.failed(this.code, this.message)
      : ok = false,
        data = const {};

  final bool ok;
  final String code;
  final String message;
  final Map<String, dynamic> data;
}

/// What the start-up check found.
enum B2BState { ok, expired, blocked, signedOut, offline }

class B2BCheck {
  const B2BCheck(this.state,
      {this.title = '', this.message = '', this.support = '', this.data = const {}});
  final B2BState state;
  /// The panel's full answer when [state] is ok (server, branding...).
  final Map<String, dynamic> data;
  final String title;
  final String message;
  final String support;
}

/// The panel's branding (name, colour, logo, support text).
class B2BBrand {
  const B2BBrand({this.name = '', this.color, this.logo = '', this.support = ''});
  final String name;
  final Color? color;
  final String logo;
  final String support;

  static B2BBrand from(Object? json) {
    if (json is! Map) return const B2BBrand();
    Color? color;
    final hex = '${json['color'] ?? ''}'.replaceAll('#', '').trim();
    if (hex.length == 6) {
      final v = int.tryParse(hex, radix: 16);
      if (v != null) color = Color(0xFF000000 | v);
    }
    return B2BBrand(
      name: '${json['name'] ?? ''}'.trim(),
      color: color,
      logo: '${json['logo'] ?? ''}'.trim(),
      support: '${json['support'] ?? ''}'.trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'color': color == null
            ? ''
            : '#${(color!.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
        'logo': logo,
        'support': support,
      };
}

class B2BPanel {
  B2BPanel._();
  static final B2BPanel instance = B2BPanel._();

  /// The panel's playlist in the app. Never shown with its server.
  static const playlistId = 'b2b_panel';
  static bool isPanelPlaylist(PlaylistProfile p) => p.id == playlistId;

  // Device-only keys (StorageService keeps 'b2b_' out of Transfer and sync).
  static const _kDevice = 'b2b_device_id';
  static const _kUser = 'b2b_user';
  static const _kPass = 'b2b_pass';
  static const _kBrand = 'b2b_brand';
  static const _kServers = 'b2b_dns_servers';
  static const _kAddons = 'b2b_vod_addons';
  static const _kBadges = 'b2b_badges_from_panel';
  static const _kTheme = 'b2b_theme_from_panel';
  static const _kTmdb = 'b2b_tmdb_from_panel';

  String _url = '';
  String _key = '';
  bool _loaded = false;
  SharedPreferences? _prefs;
  String _deviceId = '';
  String _model = '';
  String _version = '';

  /// False in a build without the panel's address: the app then works as
  /// plain VesperTV (Add Playlist).
  bool get configured => _url.isNotEmpty && _key.isNotEmpty;

  /// A file on the panel's site folder (b2b_vesper/site/...), else
  /// [fallback] (a build without a panel).
  static String site(String path, String fallback) {
    final p = instance;
    return p.configured ? '${p._url}/site/$path' : fallback;
  }

  // Links and accounts from the panel (VESPER TV app page > Links &
  // accounts); null = not set there.
  static const _kLinks = 'b2b_links';
  Map<String, String> _links = {};
  String? link(String key) {
    final v = _links[key]?.trim() ?? '';
    return v.isEmpty ? null : v;
  }

  Future<void> applyLinks(Map<String, dynamic> data) async {
    final l = data['links'];
    if (l is! Map) return;
    _links = {for (final e in l.entries) '${e.key}': '${e.value ?? ''}'};
    await _prefs?.setString(_kLinks, jsonEncode(_links));
  }
  String get panelUrl => _url;

  String get user => _prefs?.getString(_kUser) ?? '';
  String get _pass => _prefs?.getString(_kPass) ?? '';
  bool get signedIn => user.isNotEmpty && _pass.isNotEmpty;

  B2BBrand get brand {
    final raw = _prefs?.getString(_kBrand);
    if (raw == null) return const B2BBrand();
    try {
      return B2BBrand.from(jsonDecode(raw));
    } catch (_) {
      return const B2BBrand();
    }
  }

  /// The panel's releases (same layout as GitHub's) for the app's updater.
  String get releasesUrl => '$_url/api/releases.php';

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final raw = await rootBundle.loadString('assets/b2b/panel.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _url = '${json['url'] ?? ''}'.trim().replaceAll(RegExp(r'/+$'), '');
      _key = '${json['key'] ?? ''}'.trim();
    } catch (_) {}
    _prefs = await SharedPreferences.getInstance();
    try {
      final l = jsonDecode(_prefs!.getString(_kLinks) ?? '{}');
      if (l is Map) _links = {for (final e in l.entries) '${e.key}': '${e.value}'};
    } catch (_) {}
    unawaited(SourcePriority.instance.load());
    unawaited(B2BSports.load());
    B2BPanelFlags.hideOnDemand =
        _prefs?.getBool(B2BPanelFlags.kHideOnDemand) ?? false;
    var id = _prefs!.getString(_kDevice) ?? '';
    if (id.isEmpty) {
      final r = Random.secure();
      id = List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      await _prefs!.setString(_kDevice, id);
    }
    _deviceId = id;
    try {
      _version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}
    try {
      var f = DeviceDefaults.fingerprint;
      if (f.model.isEmpty && Platform.isAndroid) f = await DeviceFingerprint.read();
      _model = [f.manufacturer, f.model].where((s) => s.isNotEmpty).join(' ');
    } catch (_) {}
    if (_model.isEmpty) _model = Platform.operatingSystem;
    debugPrint('B2BPanel: ${configured ? 'panel set' : 'no panel in this build'}, '
        '${signedIn ? 'signed in' : 'not signed in'}');
  }

  Future<Map<String, dynamic>?> _post(String path, Map<String, String> body,
      {Duration timeout = const Duration(seconds: 20)}) async {
    try {
      final r = await http
          .post(Uri.parse('$_url/api/$path'),
              headers: {'X-Forge-Key': _key}, body: body)
          .timeout(timeout);
      if (r.statusCode != 200) return null;
      final json = jsonDecode(utf8.decode(r.bodyBytes));
      return json is Map<String, dynamic> ? json : null;
    } catch (e) {
      debugPrint('B2BPanel: $path failed (${e.runtimeType})');
      return null;
    }
  }

  /// Send log goes to this panel (VESPER TV app page > App logs), not to
  /// the VesperTV developer. Throws on failure, like [AppLog.send].
  Future<void> sendLog(String code, List<int> body) async {
    final r = await http
        .post(Uri.parse('$_url/api/applog.php'),
            headers: {
              'X-Forge-Key': _key,
              // packed: web hosts' firewalls (ModSecurity) refuse a log's
              // plain text (addresses, code) as an attack
              'Content-Type': 'application/octet-stream',
              'X-Log-Gzip': '1',
              'X-Log-Code': code,
              if (user.isNotEmpty) 'X-Log-User': user,
            },
            body: gzip.encode(body))
        .timeout(const Duration(seconds: 30));
    if (r.statusCode == 429) throw const TooManyLogsException();
    if (r.statusCode != 200 && r.statusCode != 204) {
      throw HttpException('panel answered HTTP ${r.statusCode}');
    }
  }

  /// The panel's Nuvio plugin API (api/nuvio.php), as the signed-in login
  /// (VIP plugins for VIP logins).
  Future<Map<String, dynamic>?> nuvioApi(Map<String, String> query) async {
    if (!configured) return null;
    try {
      final uri = Uri.parse('$_url/api/nuvio.php').replace(queryParameters: {
        ...query,
        if (user.isNotEmpty) 'login': user,
        if (_pass.isNotEmpty) 'lpass': _pass,
      });
      final r = await http
          .get(uri, headers: {'X-Forge-Key': _key})
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return null;
      final json = jsonDecode(utf8.decode(r.bodyBytes));
      return json is Map<String, dynamic> ? json : null;
    } catch (e) {
      debugPrint('B2BPanel: nuvio ${query['action']} failed (${e.runtimeType})');
      return null;
    }
  }

  Map<String, String> _who(String user, String pass) => {
        'user': user,
        'pass': pass,
        'device': _deviceId,
        'model': _model,
        'version': _version,
      };

  /// The brand shown on the sign-in screen and the DNS list when the panel
  /// lets the viewer pick one. Remembered for the next start.
  Future<({B2BBrand brand, List<({int id, String name})> servers})> preSignIn() async {
    final results = await Future.wait([
      _post('brand.php', const {}, timeout: const Duration(seconds: 8)),
      _post('servers.php', const {}, timeout: const Duration(seconds: 8)),
    ]);
    if (results[0] != null) {
      await _prefs?.setString(_kBrand, jsonEncode(B2BBrand.from(results[0]).toJson()));
    }
    final servers = <({int id, String name})>[];
    final s = results[1];
    if (s != null && s['mode'] != 'auto' && s['servers'] is List) {
      for (final e in (s['servers'] as List).whereType<Map>()) {
        final id = int.tryParse('${e['id']}');
        if (id != null) servers.add((id: id, name: '${e['name'] ?? ''}'));
      }
      await _prefs?.setString(_kServers, jsonEncode(s));
    }
    return (brand: brand, servers: servers);
  }

  Future<B2BSignIn> signIn(String user, String pass, {int? serverId}) async {
    final json = await _post('login.php', {
      ..._who(user, pass),
      if (serverId != null) 'server_id': '$serverId',
    });
    if (json == null) {
      return const B2BSignIn.failed(
          'offline', "Can't reach the service. Check the internet connection and try again.");
    }
    if (json['ok'] != true) {
      return B2BSignIn.failed('${json['code'] ?? ''}',
          '${json['message'] ?? 'Sign-in failed. Try again.'}');
    }
    await _prefs?.setString(_kUser, user);
    await _prefs?.setString(_kPass, pass);
    if (json['brand'] != null) {
      await _prefs?.setString(_kBrand, jsonEncode(B2BBrand.from(json['brand']).toJson()));
    }
    return B2BSignIn.ok(json);
  }

  /// Start-up check: still allowed, the panel's current server for this login.
  Future<B2BCheck> check() async {
    if (!signedIn) return const B2BCheck(B2BState.signedOut);
    final json = await _post('check.php', _who(user, _pass),
        timeout: const Duration(seconds: 8));
    if (json == null) return const B2BCheck(B2BState.offline);
    if (json['brand'] != null) {
      await _prefs?.setString(_kBrand, jsonEncode(B2BBrand.from(json['brand']).toJson()));
    }
    final status = '${json['status'] ?? ''}';
    switch (status) {
      case 'blocked':
        return B2BCheck(B2BState.blocked, message: '${json['message'] ?? ''}');
      case 'signed_out':
        return B2BCheck(B2BState.signedOut, message: '${json['message'] ?? ''}');
      case 'expired':
        return B2BCheck(B2BState.expired,
            title: '${json['title'] ?? ''}',
            message: '${json['message'] ?? ''}',
            support: '${json['support'] ?? ''}');
      default:
        return B2BCheck(B2BState.ok, data: json);
    }
  }

  Future<void> forget() async {
    await _prefs?.remove(_kUser);
    await _prefs?.remove(_kPass);
  }

  /// The panel's playlist made from a sign-in / check answer, or null when the
  /// answer has no server (a check that couldn't name one keeps the playlist).
  PlaylistProfile? playlistFrom(Map<String, dynamic> data, PlaylistProfile? old,
      {required int sortOrder}) {
    final server = '${data['server'] ?? ''}'.trim();
    if (server.isEmpty) return null;
    final name = '${data['name'] ?? ''}'.trim().isNotEmpty
        ? '${data['name']}'.trim()
        : (brand.name.isNotEmpty ? brand.name : 'B2B VESPER TV');
    final panelEpg = '${data['epg'] ?? ''}'.trim();
    final base = old ??
        PlaylistProfile(
          id: playlistId,
          name: name,
          mode: 'xtream',
          sortOrder: sortOrder,
          createdAt: DateTime.now(),
          autoSync: true,
        );
    final ua = _panelUserAgent(data);
    final withUa = ua == null
        ? base
        : ua.preset == null
            ? base.copyWith(clearUserAgent: true)
            : base.copyWith(
                userAgentPreset: ua.preset, userAgentCustom: ua.custom ?? '');
    if ('${data['type'] ?? 'xtream'}' == 'm3u') {
      return withUa.withLogin(
          name: name, mode: 'm3u', m3uUrl: server, epgUrl: panelEpg);
    }
    final s = XtreamHelper.normalizeServer(server);
    return withUa.withLogin(
      name: name,
      mode: 'xtream',
      xtreamServer: s,
      xtreamUsername: user,
      xtreamPassword: _pass,
      epgUrl: panelEpg.isNotEmpty
          ? panelEpg
          : XtreamHelper.buildEpgUrl(server: s, username: user, password: _pass),
    );
  }

  /// Adds or updates the panel's playlist from [data]. Returns true when the
  /// login or server changed (or the playlist is new).
  Future<bool> applyPlaylist(PlaylistManager manager, Map<String, dynamic> data) async {
    final old = manager.profiles.where(isPanelPlaylist).firstOrNull;
    final next = playlistFrom(data, old, sortOrder: 0);
    if (next == null) return false;
    if (old == null) {
      await manager.addPlaylist(next);
      return true;
    }
    final changed = old.mode != next.mode ||
        old.xtreamServer != next.xtreamServer ||
        old.xtreamUsername != next.xtreamUsername ||
        old.xtreamPassword != next.xtreamPassword ||
        old.m3uUrl != next.m3uUrl ||
        old.epgUrl != next.epgUrl ||
        old.name != next.name ||
        old.userAgentPreset != next.userAgentPreset ||
        old.userAgentCustom != next.userAgentCustom ||
        !old.enabled;
    if (changed) await manager.updatePlaylist(next.copyWith(enabled: true));
    return changed;
  }

  // --- B2B Vod in the Media Hub ---------------------------------------------

  /// A Media Hub source that is this panel's B2B Vod add-on (any login).
  bool _isVodSource(ArchiveSource s) =>
      s.manifestUrl.startsWith('$_url/vod/index.php/');

  /// Adds the panel's B2B Vod add-on for this login to the Media Hub (its
  /// lists, VIP lists and sources follow the login), or takes it away when
  /// the panel turned B2B Vod off. An answer without 'vod' changes nothing.
  Future<void> syncVod(ArchiveService hub, Map<String, dynamic> data) async {
    unawaited(applyLinks(data));
    unawaited(_applySports(data));
    unawaited(_applyDns(data));
    unawaited(NuvioPlugins.instance.attach(hub));
    if (data.containsKey('score')) {
      unawaited(SourcePriority.instance.setRules(data['score']));
    }
    if (data.containsKey('score_show')) {
      unawaited(SourcePriority.instance.setShowPoints(data['score_show'] != false));
    }
    final vod = data['vod'];
    if (vod is Map && vod.containsKey('badges')) {
      unawaited(_syncBadges('${vod['badges'] ?? ''}'.trim()));
    }
    if (vod is! Map) {
      unawaited(_report('no B2B Vod in the panel answer', ''));
      return;
    }
    try {
      final url = vod['on'] == true ? '${vod['url'] ?? ''}'.trim() : '';
      final mine = hub.sources.where(_isVodSource).toList();
      for (final s in mine) {
        if (url.isEmpty || s.manifestUrl != url) await hub.removeSource(s);
      }
      if (url.isEmpty) {
        debugPrint('B2BPanel: B2B Vod off');
        unawaited(_report('B2B Vod off', ''));
        return;
      }
      await _syncDeviceAddons(hub, vod['addons']);
      if (mine.any((s) => s.manifestUrl == url)) {
        // Its lists may have changed (VIP lists, new catalogs in the panel).
        unawaited(hub.refresh(force: true, manifests: true));
        debugPrint('B2BPanel: B2B Vod in the Media Hub');
        unawaited(_report('already in the Media Hub', ''));
        return;
      }
      final added = await hub.addSource(url);
      debugPrint('B2BPanel: B2B Vod added to the Media Hub');
      unawaited(_report('added to the Media Hub',
          '${added.catalogs.length} lists${added.streamOnly ? ', sources only' : ''}'));
    } catch (e) {
      debugPrint('B2BPanel: B2B Vod not added (${e.runtimeType})');
      final text = '$e';
      unawaited(_report('could not add it',
          text.length > 300 ? text.substring(0, 300) : text));
    }
  }

  // --- Sports and the playlist's DNS from the panel ------------------------

  static const _kSportsCat = 'b2b_sports_catalog_sent';

  /// The panel's Sports page choice, and the app's league list for that page
  /// (sent when the panel has none or this build knows other leagues).
  Future<void> _applySports(Map<String, dynamic> data) async {
    if (data.containsKey('sports')) await B2BSports.apply(data['sports']);
    final ver = B2BSports.catalogVersion();
    if (data['sports_catalog_needed'] != true &&
        _prefs?.getString(_kSportsCat) == ver) {
      return;
    }
    final r = await _post('sports.php', {
      'catalog': jsonEncode(B2BSports.catalog()),
      'version': ver,
    });
    if (r?['ok'] == true) await _prefs?.setString(_kSportsCat, ver);
  }

  /// VESPER TV app page > Playlist settings: the DNS lookup of the panel's
  /// playlist ('' = left to the viewer).
  Future<void> _applyDns(Map<String, dynamic> data) async {
    final p = data['playlist'];
    if (p is! Map) return;
    // A listed service id, 'system', or a typed DoH link / address.
    final choice = PlaylistDnsChoice.parse('${p['dns'] ?? ''}');
    if (choice == null || !PlaylistDns.supported) return;
    if (PlaylistDns.instance.choiceFor(playlistId) == choice) return;
    await PlaylistDns.instance.setChoice(playlistId, choice);
  }

  /// The panel's User agent for its playlist: null = left to the viewer.
  ({String? preset, String? custom})? _panelUserAgent(Map<String, dynamic> data) {
    final p = data['playlist'];
    if (p is! Map) return null;
    final ua = '${p['ua'] ?? ''}'.trim();
    if (ua.isEmpty) return null;
    if (ua == 'default') return (preset: null, custom: null);
    if (ua == 'custom') {
      final c = '${p['ua_custom'] ?? ''}'.trim();
      return c.isEmpty ? null : (preset: 'custom', custom: c);
    }
    return (preset: ua, custom: null);
  }

  /// VESPER TV app page > On Demand: hide the provider's Movies / TV Shows
  /// (the On Demand tab) for everyone; off = each viewer's own Tabs choice.
  Future<void> applyOnDemand(AppPreferences prefs, Map<String, dynamic> data) async {
    if (!data.containsKey('hide_on_demand')) return;
    final hide = data['hide_on_demand'] == true;
    if (hide == B2BPanelFlags.hideOnDemand) return;
    B2BPanelFlags.hideOnDemand = hide;
    await _prefs?.setBool(B2BPanelFlags.kHideOnDemand, hide);
    prefs.refreshOnDemand();
  }

  /// The panel's default theme (App settings > Default theme). Applied when
  /// the panel's choice changes, so a viewer who picks another theme keeps
  /// it until the panel's default changes again.
  Future<void> applyTheme(AppPreferences prefs, Map<String, dynamic> data) async {
    final id = '${data['theme'] ?? ''}'.trim();
    if (id.isEmpty) return;
    if ((_prefs?.getString(_kTheme) ?? '') == id) return;
    final palette =
        AppConstants.cyberpunkPalettes.where((p) => p.id == id).firstOrNull;
    if (palette == null) return;
    prefs.setPalette(palette);
    await _prefs?.setString(_kTheme, id);
    debugPrint('B2BPanel: theme $id from the panel');
  }

  /// The panel's TMDB key (VESPER TV app page). Set when the viewer has
  /// none or has the panel's earlier one; a key the viewer typed stays.
  Future<void> applyTmdbKey(StorageService storage, Map<String, dynamic> data) async {
    if (!data.containsKey('tmdb')) return;
    final key = '${data['tmdb'] ?? ''}'.trim();
    final current = (storage.getTmdbApiKey() ?? '').trim();
    final fromPanel = _prefs?.getString(_kTmdb) ?? '';
    final ours = current.isEmpty || current == fromPanel;
    if (!ours || current == key) {
      if (ours && key.isNotEmpty) await _prefs?.setString(_kTmdb, key);
      return;
    }
    await storage.setTmdbApiKey(key);
    if (key.isEmpty) {
      await _prefs?.remove(_kTmdb);
    } else {
      await _prefs?.setString(_kTmdb, key);
    }
    debugPrint('B2BPanel: TMDB key ${key.isEmpty ? 'removed' : 'set'} from the panel');
  }

  /// The panel's badge pack (Media Hub check > Stream badges) for the
  /// Media Hub sources. Empty in the panel: a pack the panel set is taken
  /// away, one the viewer chose stays.
  Future<void> _syncBadges(String address) async {
    final badges = StreamBadges.instance;
    final fromPanel = _prefs?.getString(_kBadges) ?? '';
    if (address.isEmpty) {
      if (fromPanel.isNotEmpty && badges.url.isNotEmpty) await badges.remove();
      await _prefs?.remove(_kBadges);
      return;
    }
    if (fromPanel == address && badges.url.isNotEmpty) return;
    final n = await badges.useIfPack(address);
    if (n != null) {
      await _prefs?.setString(_kBadges, address);
      unawaited(_report('badge pack set', '$n badges'));
    } else {
      unawaited(_report('badge pack not used', 'not a badge pack, or it would not download'));
    }
  }

  /// Tells the panel what happened (its Media Hub check page).
  Future<void> _report(String result, String detail) async {
    await _post('vod_report.php', {
      'user': user,
      'device': _deviceId,
      'result': result,
      'detail': '$detail · app $_version · $_model',
    }, timeout: const Duration(seconds: 8));
  }

  Future<void> removeVod(ArchiveService hub) async {
    hub.nuvioStreams = null;
    for (final s in hub.sources.where(_isVodSource).toList()) {
      await hub.removeSource(s);
    }
    await _syncDeviceAddons(hub, const []);
  }

  /// Stream add-ons this device asks itself: many add-ons give links that
  /// only play on the device that asked for them. They join the Media Hub as
  /// sources without rows of their own ([isPanelAddon]); the panel decides
  /// which (VIP ones only for VIP logins).
  bool isPanelAddon(String manifestUrl) =>
      (_prefs?.getStringList(_kAddons) ?? const []).contains(manifestUrl);

  Future<void> _syncDeviceAddons(ArchiveService hub, Object? list) async {
    final wanted = <String, String>{};
    final low = <String>{};
    if (list is List) {
      for (final a in list.whereType<Map>()) {
        final raw = '${a['url'] ?? ''}'.trim();
        if (raw.isEmpty) continue;
        final url = ArchiveApiService.normalizeManifestUrl(raw);
        wanted[url] = '${a['name'] ?? ''}'.trim();
        if (a['low'] == true) low.add(url);
      }
    }
    await SourcePriority.instance.setLowAddons(low);
    final had = (_prefs?.getStringList(_kAddons) ?? const []).toSet();
    for (final s in hub.sources.toList()) {
      if (had.contains(s.manifestUrl) && !wanted.containsKey(s.manifestUrl)) {
        await hub.removeSource(s);
      }
    }
    final have = {for (final s in hub.sources) s.manifestUrl};
    final keep = <String>{
      for (final u in wanted.keys)
        if (had.contains(u) && have.contains(u)) u
    };
    final add = <ArchiveSource>[];
    final failed = <String>[];
    for (final e in wanted.entries) {
      if (have.contains(e.key)) continue;
      try {
        final f = await hub.checkSource(e.key);
        add.add(ArchiveSource.fromJson({
          ...f.toJson(),
          if (e.value.isNotEmpty) 'name': e.value,
          'catalogs': const [],
        }));
      } catch (err) {
        failed.add('${e.value}: $err');
      }
    }
    if (add.isNotEmpty) {
      await hub.addCheckedSources(add);
      keep.addAll(add.map((s) => s.manifestUrl));
    }
    await _prefs?.setStringList(_kAddons, keep.toList());
    if (wanted.isNotEmpty || failed.isNotEmpty) {
      unawaited(_report('stream add-ons on this device',
          '${keep.length} of ${wanted.length}${failed.isEmpty ? '' : ' · failed: ${failed.join('; ')}'}'));
    }
  }

  Future<void> removePlaylist(PlaylistManager manager) async {
    if (manager.profiles.any(isPanelPlaylist)) {
      await manager.removePlaylist(playlistId);
    }
  }
}
