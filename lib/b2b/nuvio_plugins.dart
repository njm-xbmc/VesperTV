// B2B VESPER TV: Nuvio plugins as one more Media Hub source.
//
// The plugins are JavaScript. They run in a hidden web page from the panel
// (nuvio-runner.php, the same runtime as B2B FORGE TV's B2B Vod page). Their
// web requests come back here and leave from the app (window.ForgeTV
// .httpAsync), so sites see the viewer's own connection, any headers the
// plugin sets are sent, and browser rules (CORS) don't block them.
// The panel decides which plugins (Stremio & Discover > Nuvio plugins, VIP
// ones for VIP logins) and turns IMDb numbers into TMDB ones for them.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../models/archive_models.dart';
import '../services/archive_service.dart';
import 'b2b_panel.dart';

class NuvioPlugins {
  NuvioPlugins._();
  static final instance = NuvioPlugins._();

  /// Android only for now (the hidden web page).
  static bool get supported => !kIsWeb && Platform.isAndroid;

  HeadlessInAppWebView? _view;
  InAppWebViewController? _controller;
  Completer<bool>? _ready;
  String _initedWith = '';
  Map<String, dynamic>? _config;
  DateTime? _configAt;
  final _pending = <String, Completer<List<dynamic>>>{};
  int _seq = 0;
  final _tmdb = <String, int>{};

  /// The plugins' streams for a movie or an episode. Empty when the panel
  /// has no plugins on, or the title has no IMDb number.
  Future<List<ArchiveStream>> streams(
      ArchiveMeta meta, ArchiveVideo? episode, bool Function() active) async {
    final panel = B2BPanel.instance;
    if (!supported || !panel.configured) return const [];
    final imdb = meta.imdb;
    if (imdb == null || imdb.isEmpty) return const [];
    final tv = meta.type == ArchiveType.series;
    final cfg = await _loadConfig();
    if (cfg == null || cfg['on'] != true) return const [];
    final type = tv ? 'tv' : 'movie';
    final tmdb = await _tmdbOf(imdb, type);
    debugPrint('Nuvio: $imdb -> tmdb ${tmdb ?? 'none'}');
    if (tmdb == null || tmdb <= 0) {
      debugPrint('Nuvio: no TMDB number for $imdb');
      return const [];
    }
    if (!active()) return const [];
    if (!await _start(cfg)) return const [];
    final id = 'q${++_seq}';
    final done = Completer<List<dynamic>>();
    _pending[id] = done;
    final season = tv ? (episode?.season ?? 1) : 0;
    final ep = tv ? (episode?.episode ?? 1) : 0;
    final watch = Stopwatch()..start();
    try {
      await _controller!.evaluateJavascript(
          source: 'vesperNuvio(${jsonEncode(id)},${jsonEncode(type)},'
              '$tmdb,$season,$ep)');
      final limit = ((cfg['timeout'] as num?)?.toInt() ?? 30) + 15;
      final list = await done.future.timeout(Duration(seconds: limit),
          onTimeout: () => const []);
      final out = <ArchiveStream>[];
      for (final o in list.whereType<Map>()) {
        final url = '${o['url'] ?? ''}'.trim();
        if (!url.startsWith('http')) continue;
        final headers = <String, String>{
          if (o['headers'] is Map)
            for (final e in (o['headers'] as Map).entries)
              '${e.key}': '${e.value}'
        };
        final addon = '${o['addon'] ?? 'Nuvio'}';
        out.add(ArchiveStream(
          url: url,
          name: '${o['vip'] == 1 ? '★ VIP · ' : ''}${o['name'] ?? addon}',
          title: '${o['title'] ?? ''}'.trim().isEmpty ? null : '${o['title']}',
          requestHeaders: headers,
          bingeGroup: 'nuvio-$addon',
        ));
      }
      debugPrint('Nuvio: tmdb $tmdb $type -> ${out.length} stream(s) in '
          '${watch.elapsedMilliseconds} ms');
      return out;
    } catch (e) {
      debugPrint('Nuvio: failed (${e.runtimeType})');
      return const [];
    } finally {
      _pending.remove(id);
    }
  }

  /// Puts the plugins in the Media Hub's sources when the panel has any on
  /// (checked after each sign-in / check with the panel).
  Future<void> attach(ArchiveService hub) async {
    if (!supported || !B2BPanel.instance.configured) {
      hub.nuvioStreams = null;
      return;
    }
    _configAt = null;
    final cfg = await _loadConfig();
    final on = cfg != null && cfg['on'] == true;
    hub.nuvioStreams = on ? streams : null;
    debugPrint('Nuvio: plugins ${on ? 'on' : 'off'} in the Media Hub');
  }

  Future<Map<String, dynamic>?> _loadConfig() async {
    final at = _configAt;
    if (_config != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 10)) {
      return _config;
    }
    final j = await B2BPanel.instance.nuvioApi({'action': 'config'});
    if (j != null) {
      _config = j;
      _configAt = DateTime.now();
    }
    return _config;
  }

  Future<int?> _tmdbOf(String imdb, String type) async {
    final key = '$type|$imdb';
    final known = _tmdb[key];
    if (known != null) return known;
    final j = await B2BPanel.instance
        .nuvioApi({'action': 'tmdb', 'type': type, 'imdb': imdb});
    final n = (j?['tmdb'] as num?)?.toInt();
    if (n != null && n > 0) _tmdb[key] = n;
    return n;
  }

  /// Starts the hidden page once, and hands it the current plugin list.
  Future<bool> _start(Map<String, dynamic> cfg) async {
    var ready = _ready;
    if (ready == null) {
      ready = _ready = Completer<bool>();
      final page = '${B2BPanel.instance.panelUrl}/nuvio-runner.php';
      _view = HeadlessInAppWebView(
        initialUrlRequest: URLRequest(url: WebUri(page)),
        initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            domStorageEnabled: true,
            cacheEnabled: true,
            isInspectable: false),
        initialUserScripts: UnmodifiableListView([
          UserScript(
              source: _bridge,
              injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START),
        ]),
        onWebViewCreated: (c) {
          _controller = c;
          c.addJavaScriptHandler(
              handlerName: 'forgeHttp',
              callback: (args) async =>
                  args.isEmpty ? '{}' : await _http('${args.first}'));
          c.addJavaScriptHandler(
              handlerName: 'nuvioDone',
              callback: (args) {
                if (args.length < 2) return null;
                final p = _pending['${args[0]}'];
                if (args.length > 2 && '${args[2]}'.isNotEmpty) {
                  debugPrint('Nuvio: ${args[2]}');
                }
                List<dynamic> list = const [];
                try {
                  final v = jsonDecode('${args[1]}');
                  if (v is List) list = v;
                } catch (_) {}
                if (p != null && !p.isCompleted) p.complete(list);
                return null;
              });
        },
        onConsoleMessage: (c, m) {
          final t = m.message;
          if (t.contains('nuvio')) debugPrint('Nuvio page: ${t.length > 300 ? t.substring(0, 300) : t}');
        },
        onLoadStop: (c, url) {
          if (!ready!.isCompleted) ready.complete(true);
        },
        onReceivedError: (c, request, error) {
          if (request.isForMainFrame == true && !ready!.isCompleted) {
            debugPrint('Nuvio: plugin page failed (${error.type})');
            ready.complete(false);
          }
        },
      );
      try {
        await _view!.run();
      } catch (e) {
        debugPrint('Nuvio: could not start (${e.runtimeType})');
        if (!ready.isCompleted) ready.complete(false);
      }
    }
    final ok = await ready.future
        .timeout(const Duration(seconds: 20), onTimeout: () => false);
    if (!ok) {
      // Try again from scratch next time.
      _ready = null;
      _initedWith = '';
      try {
        await _view?.dispose();
      } catch (_) {}
      _view = null;
      _controller = null;
      return false;
    }
    final text = jsonEncode(cfg);
    if (text != _initedWith) {
      final r = await _controller!
          .evaluateJavascript(source: 'vesperNuvioInit(${jsonEncode(text)})');
      // The page answers 1 (a number: 1, 1.0 or "1" depending on the box).
      final on = r == true || (r is num && r > 0) || '$r'.trim() == '1';
      debugPrint('Nuvio: plugin page ready, plugins ${on ? 'on' : 'off ($r)'}');
      if (!on) return false;
      _initedWith = text;
    }
    return true;
  }

  /// What the page sees as the B2B FORGE TV app: its requests come here.
  static const _bridge = '''
window.ForgeTV = {
  nativeFetch: function () { return 1; },
  httpAsync: function (id, req) {
    function back(r) { try { window.__forgeHttp(id, typeof r === 'string' ? r : JSON.stringify(r)); } catch (e) {} }
    function go() {
      window.flutter_inappwebview.callHandler('forgeHttp', req).then(back, function (e) { back({status: 0, error: String(e)}); });
    }
    if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) go();
    else window.addEventListener('flutterInAppWebViewPlatformReady', go, {once: true});
  }
};
''';

  static final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..idleTimeout = const Duration(seconds: 20);

  static const _maxBody = 8 * 1024 * 1024;

  /// One plugin request: {url, method, headers, body, peek} -> {status,
  /// statusText, url, headers, body} (the B2B FORGE TV app's answer).
  static Future<String> _http(String reqJson) async {
    try {
      final r = jsonDecode(reqJson) as Map;
      final method = '${r['method'] ?? 'GET'}'.toUpperCase();
      final uri = Uri.parse('${r['url']}');
      final req = await _client.openUrl(method, uri);
      req.followRedirects = true;
      req.maxRedirects = 10;
      final h = r['headers'];
      if (h is Map) {
        for (final e in h.entries) {
          try {
            req.headers.set('${e.key}', '${e.value}', preserveHeaderCase: true);
          } catch (_) {}
        }
      }
      final body = r['body'];
      if (body != null && method != 'GET' && method != 'HEAD') {
        req.add(utf8.encode('$body'));
      }
      final res = await req.close().timeout(const Duration(seconds: 25));
      final peek = (r['peek'] as num?)?.toInt() ?? 0;
      final max = peek > 0 ? peek : _maxBody;
      final bytes = <int>[];
      if (method != 'HEAD') {
        await for (final chunk in res.timeout(const Duration(seconds: 25))) {
          final room = max - bytes.length;
          if (chunk.length >= room) {
            bytes.addAll(chunk.sublist(0, room));
            break;
          }
          bytes.addAll(chunk);
        }
      }
      final headers = <String, String>{};
      res.headers.forEach((k, v) => headers[k.toLowerCase()] = v.join(', '));
      final finalUrl = res.redirects.isEmpty
          ? uri.toString()
          : res.redirects.last.location.isAbsolute
              ? res.redirects.last.location.toString()
              : uri.resolveUri(res.redirects.last.location).toString();
      return jsonEncode({
        'status': res.statusCode,
        'statusText': res.reasonPhrase,
        'url': finalUrl,
        'headers': headers,
        'body': peek > 0
            ? latin1.decode(bytes, allowInvalid: true)
            : utf8.decode(bytes, allowMalformed: true),
      });
    } catch (e) {
      return jsonEncode({'status': 0, 'error': '$e'});
    }
  }
}
