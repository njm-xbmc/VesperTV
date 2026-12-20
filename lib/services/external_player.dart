// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/stream_drm.dart';
import '../widgets/top_notice_overlay.dart';
import 'archive_ready_watch.dart';
import 'live_stream_format.dart';
import 'playback_service.dart';
import 'player_user_agent.dart';
import 'playlist_user_agent.dart';
import 'storage_service.dart';
import 'tracker_sync.dart';
import 'tuliprox.dart';
import 'watch_tracker.dart';

/// Settings > Playback > Player > Open in the external player automatically
/// (stored by name, see `StorageService.getExternalPlayerMode`). Off = only
/// the streams the viewer picks.
enum ExternalPlayerMode {
  off,
  live,
  vod,
  all;

  static ExternalPlayerMode fromName(String? name) =>
      values.where((m) => m.name == name).firstOrNull ?? off;

  bool takes(ExternalPlayKind kind) => switch (this) {
        off => false,
        live => kind == ExternalPlayKind.live,
        vod => kind == ExternalPlayKind.vod,
        all => true,
      };
}

/// What a full-screen play is, for [ExternalPlayerMode]: a live channel
/// (catch-up included) or a movie / episode.
enum ExternalPlayKind { live, vod }

/// A player app installed on this device (Android's answer to "who opens
/// a video link"), VesperTV itself left out.
class ExternalPlayerApp {
  const ExternalPlayerApp(this.package, this.label);

  final String package;
  final String label;
}

/// What the other app said when it closed (the Kotlin side reads VLC's
/// and MX Player's extras into one shape, see ExternalPlayerBridge.kt).
class ExternalPlayResult {
  const ExternalPlayResult(
      {this.code,
      this.position,
      this.duration,
      this.endBy,
      this.answer,
      this.vlcRefused = false});

  factory ExternalPlayResult.from(Map<String, Object?>? map) {
    Duration? ms(Object? v) =>
        v is num && v > 0 ? Duration(milliseconds: v.toInt()) : null;
    return ExternalPlayResult(
      code: map?['code'] as int?,
      position: ms(map?['position']),
      duration: ms(map?['duration']),
      endBy: map?['endBy'] as String?,
      answer: map?['answer'] as String?,
      vlcRefused: map?['vlc'] == 'refused',
    );
  }

  /// VLC refused VesperTV at its playback service (no storage access): its
  /// place couldn't be read (`VlcProgressWatch`).
  final bool vlcRefused;

  /// The Activity result code; null = VesperTV came back without one.
  final int? code;
  final Duration? position;
  final Duration? duration;

  /// MX Player / Just Player: `user` or `playback_completion`; Vimu's
  /// result codes read the same (`error` = it couldn't play the stream).
  final String? endBy;

  /// Send log: the answer's action and the names of what it held.
  final String? answer;

  bool get completed => endBy == 'playback_completion';
  bool get failed => endBy == 'error';
}

/// Hands a full-screen play to another player app (VLC, MX Player, Just
/// Player...) instead of VesperTV's own player. Android only. Two ways:
/// - every stream of a kind, when Settings > Playback > Player > Open in the
///   external player automatically covers it (off by default): the
///   full-screen entry points call [handOff];
/// - one stream the viewer picks (owner, 2026-12-03: "per stream - open in
///   external player"): Open in external player in the hold menus and the
///   player's External player tile call [handOff] with `force`.
///
/// Why (owner, 2026-12-03): a viewer on a VPN with ESPN blocking it wanted
/// VesperTV out of the VPN (Sports Trak) while the video still goes through
/// it in another app.
///
/// Never: the guide's preview / Home's mini player, Multiview, trailers,
/// Sports Trak's preview, recordings and downloads (files on the device),
/// DRM streams (only VesperTV's player has the keys), VesperTV's own local
/// links (usenet engine), anything off Android ([kindOf]).
class ExternalPlayer {
  ExternalPlayer._();

  static final instance = ExternalPlayer._();

  static const methodChannel = MethodChannel('vespertv/external_player');

  /// VLC's package: Settings' note on its storage access.
  static const vlcPackage = 'org.videolan.vlc';

  /// The one gate for every part of this (Settings rows, hold menus, the
  /// player tile, the arrows' choice); tests replace it.
  static bool Function() onAndroid = () => Platform.isAndroid;

  StorageService? _storage;
  PlaybackService? _playback;

  /// Set by the app (main.dart) once its services exist.
  void attach(StorageService storage, PlaybackService? playback) {
    _storage = storage;
    _playback = playback;
  }

  @visibleForTesting
  void reset() {
    _storage = null;
    _playback = null;
    _apps = null;
    _opening = false;
    _askOnce = false;
    away = false;
    clock = Stopwatch.new;
    now = DateTime.now;
  }

  /// A play is in the other app right now (from just before it opens until
  /// its answer is recorded). Leaving VesperTV for it is VesperTV's doing:
  /// the profile lock's "Lock profiles again" doesn't count it as the viewer
  /// leaving (main.dart `_lockLifecycle`; Kal-el23, Shield + Vimu: back to
  /// Who's watching after every film).
  static bool away = false;

  /// Tests: the clock for the hand-off's note.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  /// A note older than this at a cold start is forgotten (nothing applied,
  /// Who's watching as usual).
  static const coldReturnWithin = Duration(hours: 6);

  Future<void> _noteAway(StorageService storage, Channel ch,
      ExternalPlayKind kind, bool catchup, Duration from, String? app) async {
    try {
      await storage.setExternalPlayerAway(jsonEncode({
        'viewer': storage.getActiveViewerId(),
        'channel': ch.toJson(),
        'kind': kind.name,
        'catchup': catchup,
        'from': from.inMilliseconds,
        'package': app,
        'at': now().millisecondsSinceEpoch,
      }));
    } catch (e) {
      debugPrint('ExternalPlayer: note not saved: $e');
    }
  }

  /// Cold start: the play VesperTV handed to another app before its
  /// process was killed (the box needed the memory), with the other app's
  /// answer when Android brought it back through it. Null = none, or older
  /// than [coldReturnWithin] (then forgotten). The note is taken: a second
  /// call says null.
  Future<ExternalColdReturn?> takeColdReturn(StorageService storage) async {
    final raw = storage.getExternalPlayerAway();
    if (raw == null) return null;
    await storage.setExternalPlayerAway(null);
    final ExternalColdReturn note;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      note = ExternalColdReturn(
        viewer: j['viewer'] as String? ?? '',
        channel: Channel.fromJson(j['channel'] as Map<String, dynamic>),
        kind: ExternalPlayKind.values.byName(j['kind'] as String),
        catchup: j['catchup'] == true,
        from: Duration(milliseconds: (j['from'] as num?)?.toInt() ?? 0),
        package: j['package'] as String?,
        at: DateTime.fromMillisecondsSinceEpoch((j['at'] as num).toInt()),
      );
    } catch (e) {
      debugPrint('ExternalPlayer: note unreadable: $e');
      return null;
    }
    final age = now().difference(note.at);
    if (age.isNegative || age > coldReturnWithin) {
      debugPrint('ExternalPlayer: a hand-off ${age.inMinutes} min old never '
          'came back: forgotten');
      return null;
    }
    Map<String, Object?>? answer;
    try {
      answer = await methodChannel.invokeMapMethod<String, Object?>(
          'coldResult', {'package': note.package});
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
    note.result = ExternalPlayResult.from(answer);
    note.answered = answer != null;
    return note;
  }

  /// Records [back] as a play that came back warm would have been.
  Future<void> applyColdReturn(
      ExternalColdReturn back, StorageService storage) async {
    final result = back.result ?? const ExternalPlayResult();
    _logBack(back.package, result, now().difference(back.at),
        cold: true, answered: back.answered);
    await _afterPlay(back.channel, back.kind, back.catchup, result,
        now().difference(back.at), storage, _playback);
  }

  void _logBack(String? app, ExternalPlayResult result, Duration away,
      {required bool cold, bool answered = true}) {
    debugPrint('ExternalPlayer: back from ${app ?? 'the chosen app'} '
        'code=${result.code} pos=${result.position?.inSeconds} '
        'dur=${result.duration?.inSeconds} endBy=${result.endBy} '
        'after ${away.inSeconds} s (cold start: ${cold ? 'yes' : 'no'}'
        '${cold && !answered ? ', no answer' : ''})'
        '${result.answer == null ? '' : ', answer ${result.answer}'}');
  }

  /// Whether [storage]'s setting sends live channels elsewhere: the startup
  /// resume then shows its pill instead of opening another app by itself.
  static bool takesLiveTv(StorageService storage) =>
      onAndroid() &&
      ExternalPlayerMode.fromName(storage.getExternalPlayerMode())
          .takes(ExternalPlayKind.live);

  /// The viewer uses another player: a Player app chosen in Settings (an
  /// app or Ask each time), or streams opening there automatically. The
  /// player's External player tile shows then; never touched = no tile.
  static bool inUse(StorageService storage) =>
      onAndroid() &&
      (storage.externalPlayerAppChosen() ||
          ExternalPlayerMode.fromName(storage.getExternalPlayerMode()) !=
              ExternalPlayerMode.off);

  /// The player's options row has its External player tile for [channel].
  static bool showsPlayerButton(Channel channel, StorageService storage) =>
      inUse(storage) && kindOf(channel) != null;

  /// [showsPlayerButton] with this device's settings.
  bool showsPlayerButtonFor(Channel channel) {
    final storage = _storage;
    return storage != null && showsPlayerButton(channel, storage);
  }

  /// "Open in external player" can be offered for [channel] (a hold menu):
  /// Android, and a stream another app can open ([kindOf]).
  bool canOpen(Channel channel) =>
      _storage != null && onAndroid() && kindOf(channel) != null;

  /// The Player app's name for "Open in VLC"; null = Ask each time, or never
  /// chosen: Android asks.
  static String? appName(StorageService storage) {
    final app = storage.getExternalPlayerApp();
    return app == null ? null : storage.getExternalPlayerAppLabel() ?? app;
  }

  /// What the menus, the pages' button and the player's tile say (owner,
  /// 2026-12-13: it "opens VLC automatically without asking me which
  /// player to use", and nothing named the app). [otherwise] without one.
  static String openLabel(StorageService? storage, {String? otherwise}) {
    final name = storage == null ? null : appName(storage);
    return name == null
        ? otherwise ?? tr('Open in external player')
        : tr('Open in {app}', {'app': name});
  }

  /// [openLabel] with this device's settings.
  String labelFor({String? otherwise}) =>
      openLabel(_storage, otherwise: otherwise);

  /// "Open in another player…" has a place beside it: an app is set (else
  /// Android asks anyway).
  bool get offersAnother => _storage != null && appName(_storage!) != null;

  bool _askOnce = false;

  /// Every choice of the external player says which of the two it was, just
  /// before its forced [handOff]: [ask] = Android's list this once, the
  /// Player app stays as set. (A choice that never got there, like a
  /// stream list closed with Back, is overruled by the next one.)
  void choose({required bool ask}) => _askOnce = ask;

  /// What [channel] is for [ExternalPlayerMode], or null when it always
  /// plays in VesperTV.
  static ExternalPlayKind? kindOf(Channel channel) {
    // Trailers (and anything else marked one-off).
    if (channel.transientPlayback) return null;
    // Recordings and the network folder: files VesperTV opens itself.
    if (Channel.isRecordingId(channel.rawId)) return null;
    // DRM (#KODIPROP keys / license): only VesperTV's player has them.
    if (channel.httpHeaders.containsKey(StreamDrm.headerKey)) return null;
    final url = channel.url;
    final hubLive = Channel.isHubLiveId(channel.rawId);
    // A Media Hub Live TV channel gets its link when it plays.
    if (url.isEmpty && !hubLive) return null;
    if (url.isNotEmpty && !_networkLink(url)) return null;
    if (channel.isLive || hubLive || Channel.isCatchupId(channel.rawId)) {
      return ExternalPlayKind.live;
    }
    return ExternalPlayKind.vod;
  }

  /// A link another app can open: not a file on the device (downloads),
  /// not VesperTV's own loopback servers (usenet engine sessions close
  /// when VesperTV's player leaves them).
  static bool _networkLink(String url) {
    if (url.startsWith('/')) return false;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    if (const {'file', 'content', 'asset'}.contains(uri.scheme)) return false;
    final host = uri.host.toLowerCase();
    return host != '127.0.0.1' && host != 'localhost' && host != '::1';
  }

  /// The one decision: does this full-screen play go to another app?
  static bool shouldHandle(Channel channel, ExternalPlayerMode mode,
      {required bool android}) {
    if (!android || mode == ExternalPlayerMode.off) return false;
    final kind = kindOf(channel);
    return kind != null && mode.takes(kind);
  }

  /// [shouldHandle] with this device's setting.
  bool wants(Channel channel) {
    final storage = _storage;
    return storage != null &&
        shouldHandle(channel,
            ExternalPlayerMode.fromName(storage.getExternalPlayerMode()),
            android: onAndroid());
  }

  /// The headers VesperTV's own player would send: the playlist's / app's
  /// ([Channel.httpHeaders], DRM entry removed), the playlist's User-Agent
  /// choice when the channel names none ([PlaylistUserAgent]), else
  /// VesperTV's ([PlayerUserAgent]). MX Player sends them; VLC and Just
  /// Player take no headers from an intent (ExternalPlayerBridge.kt).
  static Map<String, String> headersFor(Channel channel, {String? userAgent}) {
    final headers = {
      ...StreamDrm.withoutDrm(
          PlaylistUserAgent.instance.channelHeaders(channel))
    };
    if (!headers.keys.any((k) => k.toLowerCase() == 'user-agent')) {
      final agent = userAgent ?? PlayerUserAgent.value;
      if (agent.isNotEmpty) headers['User-Agent'] = agent;
    }
    return headers;
  }

  List<ExternalPlayerApp>? _apps;

  /// The installed player apps from the last [loadApps] (null = not asked
  /// yet). Settings' Player app row lists them.
  List<ExternalPlayerApp>? get apps => _apps;

  /// Asks Android which apps open a video link (Settings, each time it
  /// opens: a player installed since shows up).
  Future<List<ExternalPlayerApp>> loadApps() async {
    if (!onAndroid()) return _apps = const [];
    try {
      final raw =
          await methodChannel.invokeListMethod<Object?>('apps') ?? const [];
      return _apps = [
        for (final a in raw)
          if (a is Map && a['package'] is String)
            ExternalPlayerApp(a['package'] as String,
                (a['label'] as String?) ?? a['package'] as String),
      ];
    } on PlatformException catch (e) {
      debugPrint('ExternalPlayer: apps failed (${e.code})');
    } on MissingPluginException {
      // A build without the bridge.
    }
    return _apps = const [];
  }

  bool _opening = false;

  /// The full-screen entry points call this before opening VesperTV's
  /// player. True = [channel] went to the viewer's player app (or a
  /// recording question was answered Cancel): the caller opens nothing.
  /// False = VesperTV's own player as usual: the setting doesn't cover it,
  /// a DRM / local stream, not Android, or the other app couldn't be
  /// opened (a short notice says so).
  ///
  /// Completes when the other app closes; a movie's / episode's place is
  /// saved then (resume, Continue Watching, Trakt / Simkl, Tuliprox).
  ///
  /// [force]: this one stream, whatever the automatic setting says (Open in
  /// external player, the player's tile); every other check stays ([kindOf],
  /// Android, the app still there). [from]: where to start (the player's
  /// tile: the place it was at), instead of the saved place / the preview's.
  Future<bool> handOff(Channel channel,
      {bool force = false, Duration? from}) async {
    final storage = _storage;
    if (storage == null || !(force ? canOpen(channel) : wants(channel))) {
      return false;
    }
    // A second press while the first one is starting the other app.
    if (_opening) return true;
    _opening = true;
    try {
      final ask = force && _askOnce;
      _askOnce = false;
      return await _handOff(channel, storage, from, ask);
    } finally {
      _opening = false;
    }
  }

  Future<bool> _handOff(Channel channel, StorageService storage,
      Duration? startAt, bool ask) async {
    final playback = _playback;
    var ch = channel;
    // Media Hub Live TV: the link comes from its add-on now.
    if (ch.url.isEmpty) {
      final resolve = playback?.resolveLive;
      final resolved = resolve == null ? null : await resolve(ch);
      if (resolved == null || resolved.url.isEmpty) return false;
      ch = resolved;
    }
    final kind = kindOf(ch);
    if (kind == null) return false;
    final app = ask ? null : storage.getExternalPlayerApp();
    final url = LiveStreamFormat.urlFor(ch.url);
    // The chosen app still installed and able to open this link, before
    // anything stops: else VesperTV's player takes it as if nothing
    // happened.
    try {
      await methodChannel
          .invokeMethod<void>('check', {'url': url, 'package': app});
    } on PlatformException catch (e) {
      _notice(e.code, ask ? null : storage);
      return false;
    } on MissingPluginException {
      return false;
    }
    // A recording holding the playlist's only connection asks first (Stop
    // recording / Cancel), and a download on it lets go.
    final confirm = PlaybackService.confirmOpen;
    if (confirm != null && !await confirm(ch)) return true;
    final catchup = Channel.isCatchupId(ch.rawId);
    var from = startAt ?? Duration.zero;
    // Catch-up playing in the guide's preview (OK again = full screen):
    // the other app carries on where the preview is.
    if (startAt == null && catchup && playback?.currentChannel?.id == ch.id) {
      final c = playback!.controller;
      if (c != null && c.value.isInitialized) from = c.value.position;
    }
    // The preview / mini player stops, as VesperTV's player would replace
    // it: the provider's connection is free and a movie's place is saved.
    if (playback != null &&
        (playback.currentChannel != null || playback.controller != null)) {
      await playback.stop();
    }
    if (startAt == null && kind == ExternalPlayKind.vod) {
      final saved = storage.getLastPosition(ch.id);
      // A Trakt / Simkl fraction needs the length the other app knows.
      if (saved > 0 && !storage.isResumeFraction(ch.id)) {
        from = Duration(milliseconds: saved);
      }
    }
    // Something plays now: the launch's Hold > to resume pill has nothing
    // left to offer (as a play in VesperTV's player clears it).
    if (playback?.pendingResumeChannel != null) {
      playback!.setPendingResumeChannel(null);
    }
    // The channel being recorded: the recorder's local copy, one
    // connection for both (it serves as long as the recording runs).
    final openUrl = LiveStreamFormat.urlFor(
        await PlaybackService.openUrlFor?.call(ch) ?? ch.url);
    debugPrint('ExternalPlayer: ${kind.name}${catchup ? ' (catch-up)' : ''} '
        'to ${app ?? 'the chooser'}${from > Duration.zero ? ' from ${from.inSeconds} s' : ''}');
    final away = clock()..start();
    final Map<String, Object?>? closed;
    ExternalPlayer.away = true;
    await _noteAway(storage, ch, kind, catchup, from, app);
    try {
      closed = await methodChannel.invokeMapMethod<String, Object?>('open', {
        'url': openUrl,
        'title': ch.name,
        'headers': headersFor(ch),
        'position': from.inMilliseconds,
        'package': app,
        'chooserTitle': tr('Play with'),
      });
    } on PlatformException catch (e) {
      ExternalPlayer.away = false;
      await storage.setExternalPlayerAway(null);
      _notice(e.code, ask ? null : storage);
      return false;
    } on MissingPluginException {
      ExternalPlayer.away = false;
      await storage.setExternalPlayerAway(null);
      return false;
    }
    final result = ExternalPlayResult.from(closed);
    _logBack(app, result, away.elapsed, cold: false);
    try {
      await _afterPlay(
          ch, kind, catchup, result, away.elapsed, storage, playback);
    } finally {
      await storage.setExternalPlayerAway(null);
      ExternalPlayer.away = false;
    }
    // Once: VLC keeps the place only with its storage access.
    if (result.vlcRefused &&
        kind != ExternalPlayKind.live &&
        !storage.getExternalPlayerVlcTold()) {
      await storage.setExternalPlayerVlcTold();
      TopNotice.show(tr(
          'VesperTV couldn\'t see where VLC stopped. To keep your place, allow VLC\'s storage access (Android Settings > Apps > VLC > Permissions).'));
    }
    return true;
  }

  /// The short message when the other app couldn't be opened.
  void _notice(String code, StorageService? storage) {
    debugPrint('ExternalPlayer: not opened ($code)');
    final name = storage?.getExternalPlayerAppLabel() ??
        storage?.getExternalPlayerApp() ??
        '';
    TopNotice.show(switch (code) {
      'APP_GONE' when name.isNotEmpty => tr(
          '{app} is not installed any more. Playing in VesperTV.',
          {'app': name}),
      'CANT_OPEN' when name.isNotEmpty =>
        tr('{app} can\'t open this link. Playing in VesperTV.', {'app': name}),
      _ => tr('No other app can play this. Playing in VesperTV.'),
    });
  }

  /// Tests: how long the other app had the screen.
  @visibleForTesting
  static Stopwatch Function() clock = Stopwatch.new;

  /// "Played to the end" without a length counts as watched only after
  /// this long: a debrid add-on's "being downloaded" clip ends too.
  static const _endMinimum = Duration(minutes: 2);

  /// What a play in VesperTV's player records: History / Continue
  /// Watching, the last live channel (startup resume), and a movie's /
  /// episode's place as the other app reported it.
  Future<void> _afterPlay(
      Channel ch,
      ExternalPlayKind kind,
      bool catchup,
      ExternalPlayResult result,
      Duration away,
      StorageService storage,
      PlaybackService? playback) async {
    if (catchup) return;
    if (kind == ExternalPlayKind.live) {
      await playback?.recordWatched(ch);
      await storage.setLastChannelId(ch.id);
      return;
    }
    // Continue Watching's next episode, as when VesperTV's player leaves one.
    playback?.rememberNextEpisode(ch);
    // The place first: History tells Home, which reads it then.
    await _savePlace(ch, result, away, storage);
    await playback?.recordWatched(ch);
  }

  Future<void> _savePlace(Channel ch, ExternalPlayResult result, Duration away,
      StorageService storage) async {
    // The app couldn't play it: the place saved before stays.
    if (result.failed) return;
    // A Media Hub source's "being downloaded" clip: no place, no "watched".
    if (ArchiveReadyWatch.instance
        .ended(ch.id, result.duration ?? Duration.zero)) {
      return;
    }
    // A Trakt / Simkl fraction keeps its scale as the "length" until a real
    // one is known.
    final fraction = storage.isResumeFraction(ch.id);
    var duration = result.duration;
    if (duration == null && !fraction) {
      final known = storage.getLastDuration(ch.id);
      if (known > 0) duration = Duration(milliseconds: known);
    }
    // MX Player / Just Player leave the position out at the end; VLC can
    // say 0 there: a 0 never wipes the place saved before.
    final position = result.completed ? duration : result.position;
    if (result.completed && duration == null) {
      // Played to the end, length never heard (a title only ever opened in
      // the other app): watched all the same, as Mark as watched does it.
      if (away < _endMinimum) return;
      await TrackerSync.setLocalWatched(storage, ch.id, watched: true);
      _tellTrackers(ch, const Duration(seconds: 1), const Duration(seconds: 1));
      return;
    }
    if (position == null || position <= Duration.zero) return;
    if (fraction && duration == null) return;
    await storage.setLastPosition(ch.id, position.inMilliseconds);
    if (duration == null || duration <= Duration.zero) return;
    await storage.setLastDuration(ch.id, duration.inMilliseconds);
    if (fraction) await storage.clearResumeFraction(ch.id);
    unawaited(Tuliprox.instance
        .noteVodProgress(ch, position, duration, done: true)
        .catchError((Object _) {}));
    _tellTrackers(ch, position, duration);
  }

  /// Trakt / Simkl: the start (registers a provider movie by its TMDB id)
  /// and where it stopped (80 % and more = watched).
  void _tellTrackers(Channel ch, Duration position, Duration duration) =>
      unawaited(() async {
        try {
          await WatchTracker.instance.startedChannel(ch);
          await WatchTracker.instance.stopped(ch.id, position, duration);
        } catch (_) {/* No tracker, or it failed: nothing to tell. */}
      }());
}

/// A play handed to another app while VesperTV's process was killed
/// ([ExternalPlayer.takeColdReturn]).
class ExternalColdReturn {
  ExternalColdReturn({
    required this.viewer,
    required this.channel,
    required this.kind,
    required this.catchup,
    required this.from,
    required this.package,
    required this.at,
  });

  final String viewer;
  final Channel channel;
  final ExternalPlayKind kind;
  final bool catchup;
  final Duration from;
  final String? package;
  final DateTime at;

  /// The other app's answer (Android hands it to the new activity); an
  /// empty result when none came (the viewer opened VesperTV again).
  ExternalPlayResult? result;
  bool answered = false;
}
