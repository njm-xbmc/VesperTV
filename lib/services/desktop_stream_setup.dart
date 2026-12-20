import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleState, WidgetsBinding, WidgetsBindingObserver;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/channel.dart';
import '../models/stream_drm.dart';
import '../utils/desktop_platform.dart' show isAppleTv;
import 'aether/aether_player.dart';
import 'aether/player_engine.dart';
import 'apple_tv_render_size.dart';
import 'apple_tv_video_plane.dart';
import 'desktop_audio.dart';
import 'recording_service.dart';
import 'mpv_tls_fallback.dart';
import 'stream_open_check.dart';
import 'subtitle_delay.dart';
import 'live_stream_format.dart';
import 'live_timeshift.dart';
import 'linux_render_size.dart';
import 'mpv_live_cushion.dart';
import 'playback_speed.dart';
import 'playlist_dns_relay.dart';
import 'playlist_user_agent.dart';
import 'rebuffer_count.dart';
import 'vod_buffering.dart';
import 'app_purchase.dart';
import 'connection_check.dart';
import 'music/music_player.dart';

/// mpv's forward cache (`demuxer-max-bytes`) for the full-screen and mini
/// players. See [newDesktopPlayer].
const kDesktopMainCacheBytes = 256 * 1024 * 1024;

/// Apple TV's full-screen / preview read-ahead: half a computer's, since
/// tvOS ends apps that take too much memory (try 64 MiB if testers see the
/// app restart during big movies).
const kAppleTvMainCacheBytes = 128 * 1024 * 1024;

/// Every media_kit player open in this process: full screen, the mini
/// player, Multiview tiles, automatic trailers.
final Set<Player> _openPlayers = {};

/// A new media_kit [Player] that [disposeAllDesktopPlayers] closes when the
/// app quits. Release it with [disposeDesktopPlayer], never `dispose()`.
///
/// [bigCache] (full screen and the mini player, never Multiview tiles or
/// trailers) lifts mpv's read-ahead from media_kit's 32 MiB to
/// [kDesktopMainCacheBytes]: 32 MiB is 3-6 s of a 40-80 Mbps 4K stream, so a
/// Wi-Fi dip stalled it (Steam Deck user, "lots of buffering", 2026-11-12).
/// Computers: [kDesktopMainCacheBytes]. Apple TV: [kAppleTvMainCacheBytes]
/// (dev-notes/apple-tv-parity-plan.md point 3: media_kit's 32 MiB stalled
/// 4K remuxes, and an Apple TV 4K has 3-4 GB of memory). An iPhone could
/// not spare it.
Player newDesktopPlayer({bool bigCache = false, Channel? aetherFor}) {
  // iPhone / iPad / Apple TV on 18+: full screen can play with AetherEngine
  // (PlayerEngine, dev-notes/aether-engine.md).
  if (aetherFor != null) {
    final aether = PlayerEngine.newAetherPlayer(aetherFor);
    if (aether != null) {
      _openPlayers.add(aether);
      _IosBackgroundVideo.ensure();
      return aether;
    }
  }
  final appleTv = bigCache && isAppleTv;
  final big = bigCache && !Platform.isIOS && !Platform.isAndroid;
  final player = big
      ? Player(
          configuration:
              const PlayerConfiguration(bufferSize: kDesktopMainCacheBytes))
      // iPhone / Apple TV: mpv's warnings too, for the HLS lines
      // ([isHlsTroubleLog]); media_kit's default is errors only.
      : Platform.isIOS
          ? Player(
              configuration: PlayerConfiguration(
                  logLevel: MPVLogLevel.warn,
                  bufferSize:
                      appleTv ? kAppleTvMainCacheBytes : 32 * 1024 * 1024))
          : Player();
  if (big || appleTv) {
    // media_kit gives the rewind cache the same size; nothing here rewinds
    // far, so keep it at the old 32 MiB.
    unawaited((player.platform as NativePlayer)
        .setProperty('demuxer-max-back-bytes', '${32 * 1024 * 1024}'));
  }
  _openPlayers.add(player);
  _IosBackgroundVideo.ensure();
  return player;
}

/// iPhone / iPad: media_kit draws video with OpenGL ES, which iOS forbids
/// in the background. Home or the lock screen froze the video output, the
/// sound stopped with it (mpv waits for video), and back in the app a 4K
/// remux stuttered until restarted: the hardware decoder had been dropped
/// (owner's iPhone 8, 2026-11-09). Off screen, every open player turns its
/// video track off and keeps the sound going (UIBackgroundModes audio);
/// back on screen the same track comes back with a fresh decoder (mpv
/// refreshes the picture at the current position).
class _IosBackgroundVideo with WidgetsBindingObserver {
  static _IosBackgroundVideo? _instance;

  static void ensure() {
    if (!Platform.isIOS || _instance != null) return;
    WidgetsBinding.instance.addObserver(_instance = _IosBackgroundVideo());
  }

  /// Players whose video is off for the background, with the track to
  /// give back.
  final Map<Player, VideoTrack> _parked = {};

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _park();
      case AppLifecycleState.resumed:
        _restore();
      default:
        break;
    }
  }

  void _park() {
    for (final player in _openPlayers) {
      if (_parked.containsKey(player)) continue;
      final track = player.state.track.video;
      if (track.id == 'no') continue;
      _parked[player] = track;
      unawaited(player
          .setVideoTrack(VideoTrack.no())
          .catchError((Object e) => debugPrint('IosBackground: park $e')));
    }
    if (_parked.isNotEmpty) {
      debugPrint('IosBackground: video off for ${_parked.length} player(s)');
    }
  }

  void _restore() {
    if (_parked.isEmpty) return;
    final parked = Map.of(_parked);
    _parked.clear();
    final back = DateTime.now();
    for (final MapEntry(key: player, value: track) in parked.entries) {
      // Closed while the app was away.
      if (!_openPlayers.contains(player)) continue;
      // Apple TV, native video plane: tvOS switches the TV back to the
      // app's mode now, and presenting meanwhile crashes MoltenVK.
      final safe = AppleTvVideoPlane.isOn(player)
          ? AppleTvVideoPlane.whenDisplaySafe(back)
          : Future<void>.value();
      unawaited(safe.then((_) {
        if (!_openPlayers.contains(player)) return null;
        return player.setVideoTrack(track);
      }).catchError((Object e) => debugPrint('IosBackground: restore $e')));
    }
    debugPrint('IosBackground: video back for ${parked.length} player(s)');
  }
}

/// Every player streaming from the network, by provider account: a
/// download waits while the app uses its account's last connection and
/// slows down while anything plays ([RecordingService.multiviewChanged]
/// takes the whole list on Windows).
final Map<Player, String> _streamAccounts = {};

/// Streams the mpv players play now, by playlist id
/// (`ConnectionCheck.myStreams` on computers / iPhone / Apple TV).
Map<String, int> desktopStreamsByPlaylist() {
  final m = <String, int>{};
  for (final id in _streamAccounts.values) {
    m.update(id, (n) => n + 1, ifAbsent: () => 1);
  }
  return m;
}

void _reportStreams() {
  if (!RecordingService.downloadsSupported) return;
  RecordingService.instance.multiviewChanged(_streamAccounts.values.toList());
}

/// [player] was stopped and stays open (the full-screen player while
/// Multiview runs, Multiview's screens between Back and their dispose, a
/// stream that is never opened): its connection is free, so it no longer
/// counts as this device's ([desktopStreamsByPlaylist], downloads). Until
/// 2026-12-03 only a dispose let go of it, and the connection check counted
/// stopped players as streams this device used. Its next [openDesktopStream]
/// counts it again.
void forgetDesktopStream(Player player) {
  if (_streamAccounts.remove(player) != null) _reportStreams();
}

/// Disposes [player] once: a screen closing after quitting already
/// disposed it does nothing (media_kit throws on a second dispose).
Future<void> disposeDesktopPlayer(Player player) async {
  if (_streamAccounts.remove(player) != null) _reportStreams();
  if (!_openPlayers.remove(player)) return;
  // Apple TV: mpv lets go of the native video plane first.
  if (AppleTvVideoPlane.isOn(player)) {
    await AppleTvVideoPlane.playerClosing(player)
        .timeout(const Duration(seconds: 2), onTimeout: () {});
  }
  return player.dispose();
}

/// Quitting (AppExit.beforeQuit): stops and disposes every open player
/// before the window goes away. mpv's event thread wakes the Dart side
/// through a callback that lives in the Dart VM; closing the window with
/// players still open shut the VM down under it, and mpv's next wakeup
/// jumped into freed memory: a segfault in libmpv on every close (Steam
/// Machine, Linux, 2026-11-08). Disposing a player clears that callback
/// and frees its video output first. Each player gets 2 s, so a stuck one
/// never keeps the window open.
Future<void> disposeAllDesktopPlayers() async {
  final players = _openPlayers.toList();
  if (players.isEmpty) return;
  debugPrint('AppExit: closing ${players.length} player(s)');
  await Future.wait([
    for (final player in players)
      disposeDesktopPlayer(player)
          .timeout(const Duration(seconds: 2))
          .catchError((Object e) {
        debugPrint('AppExit: player close failed (${e.runtimeType})');
      }),
  ]);
}

/// What the Windows player says it is. mpv's own "libmpv" is on many IPTV
/// panels' blocked list for live streams: a Windows user had black live TV
/// (no picture, no sound, no error) while VOD, Media Hub and the same
/// playlist on their phone all worked (LOG-HCLSJZ, 2026-11-02). Android's
/// player identifies as Dalvik, which panels accept. The last word names
/// the device (Tuliprox's player column called every Apple TV, iPhone and
/// Mac "VesperTV Windows"). A stream's own headers win over it (FFmpeg
/// sends a `User-Agent` among `http-header-fields` instead of this one):
/// the channel's own, else its playlist's choice (`PlaylistUserAgent`,
/// added in [openDesktopStream]).
String get kDesktopStreamUserAgent =>
    'Dalvik/2.1.0 (Linux; U; Android 11; VesperTV $desktopDeviceName)';

/// Windows, Mac, Linux, iPhone (iPad too) or Apple TV.
String get desktopDeviceName => isAppleTv
    ? 'Apple TV'
    : Platform.isIOS
        ? 'iPhone'
        : Platform.isMacOS
            ? 'Mac'
            : Platform.isLinux
                ? 'Linux'
                : 'Windows';

/// The shared mpv setup for every Windows stream player (full screen, mini
/// player, Multiview): reconnect tuning, the User-Agent above, mpv errors
/// into Send log (a refused stream used to fail silently), and Settings >
/// Playback > Audio ([DesktopAudio]; never passthrough in Multiview).
void configureDesktopStreamPlayer(Player player, String tag) {
  // AetherEngine: none of mpv's options, only the viewer's audio delay (the
  // rest is the engine's own: reconnects, captions off until picked; its
  // failures and log lines go to Send log through AetherPlayer).
  if (isAetherPlayer(player)) {
    DesktopAudio.track(player, multiview: false);
    return;
  }
  final native = player.platform as NativePlayer;
  DesktopAudio.track(player, multiview: tag == 'multiview');
  // Software video: no GPU surfaces ([desktopSoftwareHwdec]).
  final hwdec = desktopSoftwareHwdec;
  if (hwdec != null) native.setProperty('hwdec', hwdec);
  // Apple TV / iPhone: VideoToolbox gives 10-bit HDR (4K HEVC Main10)
  // frames in a 10-bit format that the OpenGL ES output can't map, so the
  // picture sampled zeros: every UHD channel was solid blue while the
  // Data pool showed it decoding (Apple TV tester, 2026-11-20). 8-bit
  // frames map; mpv still knows the stream is HDR10 and tone-maps it.
  if (Platform.isIOS) native.setProperty('hwdec-image-format', 'nv12');
  // Apple TV: mpv's `fast` drawing from the start ([appleTvFastDrawing];
  // 4K at 60 fps dropped 85 % of its frames with the default, LOG-B7D5U7).
  if (isAppleTv) unawaited(_appleTvFastDrawing(native));
  native.setProperty(
      'demuxer-lavf-o', desktopLavfOptions(apple: Platform.isIOS));
  // mpv's network-timeout (media_kit sets 5 s) becomes ffmpeg's tcp
  // `timeout`, which overrides rw_timeout above: those bursty servers timed
  // out after 5 s ("tcp: ffurl_read returned" -60 on macOS, -138 on
  // Windows), then reconnected or ended every 30-40 s. Same 30 s.
  native.setProperty('network-timeout', '30');
  // media_kit turns on cache-on-disk; inside the macOS sandbox mpv can't
  // create its cache folder ("Failed to create file cache"). iPhone apps are
  // sandboxed the same way. The demuxer cache stays in memory
  // (demuxer-max-bytes). Live pause & rewind ([DesktopTimeshift]) turns it
  // on for the full-screen live player only, with a folder in the app's
  // temporary directory, and turns it off again when it stops.
  if (Platform.isMacOS || Platform.isIOS) {
    native.setProperty('cache-on-disk', 'no');
  }
  native.setProperty('user-agent', kDesktopStreamUserAgent);
  // Broadcast closed captions (EIA-608 inside the video, like Android's CC
  // track): listed in the Subtitles menu from the start. mpv marks the
  // track default and would show it by itself; it stays off until the
  // viewer picks it ([desktopCaptionsWanted]), then follows them on zaps.
  native.setProperty('sub-create-cc-track', 'yes');
  // Checked again when the track list changes: mpv can pick the captions
  // track before the list naming its codec arrives (the selection alone
  // then reads as an unknown codec), and an Apple TV viewer had captions
  // on (Discord, 2026-11-20).
  //
  // Apple TV, build 1050 (owner's photo, ESPN 4K): a row of "H@H@H@" over
  // the picture with nobody picking captions. When mpv picks a track by
  // itself media_kit can report it as `auto` (no codec), so the check above
  // never matched: mpv is asked which track it really shows, and on Apple
  // TV / iPhone every track list and choice goes to Send log (`Captions:`).
  final logTracks = isAppleTv || Platform.isIOS;
  String? lastTracks;
  String? lastChoice;
  var autoLooks = 0;
  Timer? lookAgain;
  Future<void> captionsOff() async {
    if (native.disposed) return;
    if (logTracks) {
      final list = [
        for (final t in player.state.tracks.subtitle)
          if (t.id != 'auto' && t.id != 'no')
            '${t.id}:${t.codec ?? '?'}'
                '${t.title == null ? '' : ' "${t.title}"'}'
                '${t.language == null ? '' : ' ${t.language}'}'
      ].join(', ');
      if (list != lastTracks) {
        lastTracks = list;
        debugPrint('Captions[$tag]: tracks [${list.isEmpty ? 'none' : list}]');
      }
    }
    final current = player.state.track.subtitle;
    if (logTracks && current.id != lastChoice) {
      lastChoice = current.id;
      debugPrint('Captions[$tag]: showing ${current.id}'
          '${current.codec == null ? '' : ' (${current.codec})'}'
          '${desktopCaptionsWanted[player] == true ? ', picked by the viewer' : ''}');
    }
    if (desktopCaptionsWanted[player] == true) return;
    if (current.id == 'no') return;
    final listed =
        player.state.tracks.subtitle.where((t) => t.id == current.id);
    var captions =
        isClosedCaptionTrack(current) || listed.any(isClosedCaptionTrack);
    var codec = current.codec;
    if (!captions && (current.codec == null || current.id == 'auto')) {
      try {
        codec = (await native.getProperty('current-tracks/sub/codec')).trim();
      } catch (_) {
        codec = null;
      }
      captions = isClosedCaptionCodec(codec);
      // mpv picks its default track (the captions, often) a moment after
      // the list arrives and media_kit still says `auto`: look again, up
      // to 5 s (1069, owner: captions on the first channel until the
      // Subtitles menu was opened).
      if (!captions &&
          current.id == 'auto' &&
          (codec == null || codec.isEmpty) &&
          autoLooks < 10) {
        autoLooks++;
        lookAgain?.cancel();
        lookAgain = Timer(
            const Duration(milliseconds: 500), () => unawaited(captionsOff()));
      }
    }
    if (!captions) return;
    if (logTracks) {
      debugPrint('Captions[$tag]: turned off ${current.id} (${codec ?? '?'}): '
          'not picked by the viewer');
    }
    unawaited(player.setSubtitleTrack(SubtitleTrack.no()));
  }

  player.stream.track.listen((_) => unawaited(captionsOff()));
  player.stream.tracks.listen((_) {
    autoLooks = 0;
    unawaited(captionsOff());
  });
  player.stream.error.listen((e) {
    debugPrint('DesktopPlayer[$tag]: $e');
    // mpv names no HTTP status: ask the provider what it answered
    // (LOG-NSNXPY, StreamOpenCheck).
    if (e.startsWith('Failed to open')) {
      final opened = StreamOpenCheck.openedOf(player);
      final tls = _tlsStates[player];
      unawaited(StreamOpenCheck.afterFailedOpen(player, tag).then((answer) {
        final channel = _openedChannels[player];
        final status = answer?.status;
        if (status == null || status >= 400 || isAetherPlayer(player)) return;
        // mpv's own TLS (mbedTLS) and an https server it can't talk to:
        // the relay first (MpvTlsFallback, GitHub #28).
        final step = mpvFailureStep(
            tlsSupported: MpvTlsFallback.supported,
            https: opened?.uri.isScheme('https') ?? false,
            tlsLogged: tls?.logged ?? false,
            viaRelay: tls?.viaRelay ?? false);
        if (step == MpvFailureStep.relay && opened != null) {
          MpvTlsFallback.note(opened.uri,
              status: status,
              what: "the server of ${channel?.name ?? 'a stream'}");
          return;
        }
        // The provider sends it, mpv can't open it (even through the
        // relay): Automatic plays it full screen with AetherEngine
        // (PlayerEngine.noteMpvFailed).
        if (channel != null && PlayerEngine.aetherAvailable) {
          PlayerEngine.noteMpvFailed(channel);
        }
      }));
    }
  });
  String? lastWarning;
  var lastWarningAt = DateTime(0);
  String? lastError;
  var lastErrorAt = DateTime(0);
  player.stream.log.listen((log) {
    // ffmpeg's TLS failing (mbedTLS): the provider is asked once per open;
    // answered = its server goes through the relay (MpvTlsFallback).
    if (MpvTlsFallback.isTlsTrouble(log.prefix, log.text)) {
      final state = _tlsStates[player];
      if (state != null && !state.logged) {
        state.logged = true;
        if (!state.viaRelay) unawaited(_askAfterTls(player));
      }
    }
    if (log.level == 'error' || log.level == 'fatal') {
      // The same line again within 1 s once is enough (a copy file that
      // can't be written fails on every packet).
      final text = log.text.trim();
      final now = DateTime.now();
      if (text == lastError &&
          now.difference(lastErrorAt) < const Duration(seconds: 1)) {
        return;
      }
      lastError = text;
      lastErrorAt = now;
      debugPrint('DesktopPlayer[$tag] mpv ${log.prefix}: $text');
    } else if (log.level == 'warn' &&
        (isHlsTroubleLog(log.prefix, log.text) ||
            (isAppleTv && isVideoOutputLog(log.prefix)))) {
      // The same line again within 5 s (each segment retry) once is enough.
      final text = log.text.trim();
      final now = DateTime.now();
      if (text == lastWarning &&
          now.difference(lastWarningAt) < const Duration(seconds: 5)) {
        return;
      }
      lastWarning = text;
      lastWarningAt = now;
      debugPrint('DesktopPlayer[$tag] mpv ${log.prefix}: $text');
    }
  });
}

/// What [openDesktopStream] did with an mpv player's current link: through
/// the relay or not, and whether ffmpeg's TLS failed on it.
class _TlsState {
  _TlsState(this.viaRelay);
  final bool viaRelay;
  bool logged = false;
}

final _tlsStates = Expando<_TlsState>('desktopTlsState');

/// After ffmpeg's TLS failed: the app's own request to the same link.
Future<void> _askAfterTls(Player player) async {
  final opened = StreamOpenCheck.openedOf(player);
  if (opened == null) return;
  final answer = await StreamOpenCheck.ask(opened.uri, opened.headers);
  final channel = _openedChannels[player];
  MpvTlsFallback.note(opened.uri,
      status: answer.status,
      what: "the server of ${channel?.name ?? 'a stream'}");
}

/// After mpv's "Failed to open" a link its provider answers.
enum MpvFailureStep {
  /// Again through the app's relay (Dart does the TLS).
  relay,

  /// Automatic: AetherEngine for its full screen.
  aether,
}

/// [MpvFailureStep] for a link mpv couldn't open while the provider
/// answers it: an https link (or a TLS failure logged on it) not yet
/// through the relay goes there first; anything else, or the relay failing
/// too, = AetherEngine.
@visibleForTesting
MpvFailureStep mpvFailureStep({
  required bool tlsSupported,
  required bool https,
  required bool tlsLogged,
  required bool viaRelay,
}) =>
    tlsSupported && !viaRelay && (https || tlsLogged)
        ? MpvFailureStep.relay
        : MpvFailureStep.aether;

/// ffmpeg options for every desktop / iPhone stream (mpv's
/// `demuxer-lavf-o`). The http ones (reconnect*, rw_timeout) never reach
/// the connection: mpv opens http itself (stream_lavf, `stream-lavf-o`),
/// so ffmpeg never reconnects a dropped live stream; [DesktopLiveRecovery]
/// reopens it, and mpv's `network-timeout` bounds a read. Measured on the
/// PC's libmpv against a provider that resends its last 10 s on every
/// connection (2026-12-12): as set here, the cut stream ends, the cache
/// plays out and the reopen lands 2.5 s ahead of the last picture; moved to
/// `stream-lavf-o`, ffmpeg reconnects mid-stream and mpv shows the resent
/// 9 s again ("Reset playback due to audio timestamp reset"). Don't move
/// them without dropping the resent seconds (Android's TsResend.java).
/// `http_multiple` is the HLS demuxer's own option and does apply.
/// (rw_timeout's history: some IPTV servers send live .ts in bursts with
/// 3-9.5 s gaps on a healthy line; Android's 8 s timeout reconnected on
/// them and replayed the start burst, 8125351.)
///
/// [apple] (iPhone): `http_multiple=0`. A provider whose live channels come
/// as HLS over https cut out every 20-30 s on an iPhone, 3.4 s each time,
/// Wi-Fi and cellular, while Apple's own player was fine in other apps
/// (Discord, LOG-SKRVK2 / LOG-B2ES7H, 2026-11-20). Its server closed
/// connections mid-handshake (`tls: mbedtls_ssl_handshake returned
/// -0x7280`), and ffmpeg's HLS reader opens the next segment on a second
/// connection while the current one downloads; one connection at a time is
/// what most one-connection IPTV accounts expect. (The reconnect options
/// above don't reach HLS segment and playlist requests: ffmpeg's HLS reader
/// passes only headers, user agent, cookies and rw_timeout to them, and one
/// failed playlist reload ends the stream; [DesktopLiveRecovery] reopens it.)
String desktopLavfOptions({required bool apple}) => [
      'reconnect=1',
      'reconnect_at_eof=1',
      'reconnect_streamed=1',
      'reconnect_delay_max=5',
      'rw_timeout=30000000',
      if (apple) 'http_multiple=0',
    ].join(',');

/// An mpv warning from the video output (Apple TV's native video plane:
/// `vo/gpu-next`, its Vulkan / libplacebo parts, the hardware decoder).
bool isVideoOutputLog(String prefix) {
  final p = prefix.toLowerCase();
  return p.startsWith('vo') ||
      p.contains('vulkan') ||
      p.contains('placebo') ||
      p.contains('moltenvk') ||
      p.contains('hwdec');
}

/// An mpv warning worth Send log on the iPhone: the HLS reader giving up on
/// a playlist reload or a segment, which ends or skips a live channel. The
/// decoder's many warnings stay out.
bool isHlsTroubleLog(String prefix, String text) {
  if (!prefix.contains('demuxer') && !prefix.contains('lavf')) return false;
  final t = text.toLowerCase();
  return t.contains('playlist') ||
      t.contains('segment') ||
      t.contains('keepalive') ||
      t.contains('eof');
}

bool _drawingLogged = false;

Future<void> _appleTvFastDrawing(NativePlayer native) async {
  final before = <String>[];
  if (!_drawingLogged) {
    for (final k in ['mpv-version', ...appleTvFastDrawing.keys]) {
      try {
        before.add('$k=${(await native.getProperty(k)).trim()}');
      } catch (_) {}
    }
  }
  for (final e in appleTvFastDrawing.entries) {
    try {
      await native.setProperty(e.key, e.value);
    } catch (_) {}
  }
  if (_drawingLogged) return;
  _drawingLogged = true;
  debugPrint("RenderSize: Apple TV players draw with mpv's fast settings "
      '(was ${before.join(' ')})');
}

/// The viewer picked the closed captions track on this player (set by the
/// Subtitles menu and Vesper's subtitle command).
final desktopCaptionsWanted = Expando<bool>('desktopCaptionsWanted');

/// mpv's closed captions track ([configureDesktopStreamPlayer]).
bool isClosedCaptionTrack(SubtitleTrack? t) => isClosedCaptionCodec(t?.codec);

/// mpv / ffmpeg's names for broadcast captions (EIA-608 / CEA-708).
bool isClosedCaptionCodec(String? codec) {
  final c = codec?.toLowerCase() ?? '';
  return c.contains('608') || c.contains('708') || c == 'cc_dec';
}

/// Shows [track] (null = off) and remembers whether captions were wanted.
Future<void> setDesktopSubtitle(Player player, SubtitleTrack? track) {
  desktopCaptionsWanted[player] = isClosedCaptionTrack(track);
  return player.setSubtitleTrack(track ?? SubtitleTrack.no());
}

/// Set in main.dart to `PlaylistManager.isPlaylistOffForViewer`: a
/// playlist the profile in use turned off never opens here (Recall's run
/// list, Top Shelf items, anything holding a Channel), as Android's
/// `PlaybackService.play` refuses it.
bool Function(String playlistId)? desktopPlaylistOff;

/// Set in main.dart to `PlaylistManager.isChannelLocked`: a channel or
/// title of a group locked with the parental PIN never opens here until
/// the PIN opens its group, as Android's `PlaybackService.play` refuses it.
bool Function(Channel channel)? desktopChannelLocked;

/// Set in main.dart: after mpv opens a live channel, the audio track the
/// viewer picked on it before (`AudioTrackPreferences`, its own choice
/// only), as Android's `PlaybackService` does for the preview and full
/// screen. AetherEngine opens on it instead ([aetherAudioLanguages]).
Future<void> Function(Player player, Channel channel)? desktopLiveAudio;

/// Set in main.dart: the audio languages an AetherEngine open asks for first
/// (the title's remembered track, else Settings > Playback > Audio language),
/// so the engine opens on that track instead of switching to it after the
/// first load: a switch reloads the stream (owner's Spider-Man, LOG-V9EEWV:
/// Russian first, then English).
List<String> Function(Channel channel)? aetherAudioLanguages;

/// Opens [channel] on [player] the way every Windows player does: the
/// playlist's HLS stream format ([LiveStreamFormat]), and for live TV the
/// Settings > Playback > Live buffer (mpv waits until that much is cached
/// before it starts; Gradual: [MpvLiveCushion], 96 % speed while the
/// reserve is low, as on Android).
/// The channel [openDesktopStream] last opened on each player: the radio
/// screen (`widgets/radio_screen.dart`) shows its logo, name and guide.
final _openedChannels = Expando<Channel>('desktopOpenedChannel');

Channel? desktopChannelOf(Player player) => _openedChannels[player];

/// Set in main.dart: the Subtitle sync delay of [channel]'s title in ms
/// (`SubtitleDelay`; positive = subtitles later).
int Function(Channel channel)? desktopSubtitleDelayOf;

/// Subtitle sync on mpv (`sub-delay`, seconds, positive = later). mpv keeps
/// the option from one file to the next, so every open sets its own title's
/// (0 for a title without one).
Future<void> _setSubtitleDelay(NativePlayer native, int ms) async {
  try {
    await native.setProperty('sub-delay', (ms / 1000).toStringAsFixed(3));
  } catch (_) {
    // A disposed player: nothing shows on it any more.
  }
}

/// The Subtitle sync dialog changed a title's delay ([SubtitleDelay]'s
/// listener, main.dart): every mpv player showing that title takes it at
/// once. AetherEngine (Apple 18+ full screen) has no subtitle delay yet.
void desktopSubtitleDelayChanged() {
  final change = SubtitleDelay.instance.lastChange;
  if (change == null) return;
  for (final player in DesktopAudio.players) {
    final native = mpvOf(player);
    if (native == null ||
        SubtitleDelay.keyOf(desktopChannelOf(player)) != change.key) {
      continue;
    }
    unawaited(_setSubtitleDelay(native, change.ms));
  }
}

/// The players that follow the viewer's playback speed ([PlaybackSpeed]):
/// the full-screen player only ([followPlaybackSpeed]); the value = its
/// episode queue. Multiview tiles, the guide's preview and trailers always
/// play at 1x.
final _speedFollowers = Expando<_SpeedFollow>('desktopSpeedFollower');

class _SpeedFollow {
  _SpeedFollow(this.queue);
  final List<Channel> Function() queue;
}

/// [player] is the full-screen player: every [openDesktopStream] on it asks
/// [PlaybackSpeed.playing] for the title's speed (a show's next episode and
/// a catch-up skip keep it, anything else starts at 1x, live is always 1x).
/// [queue]: the episodes that follow one another.
void followPlaybackSpeed(Player player, {List<Channel> Function()? queue}) {
  _speedFollowers[player] = _SpeedFollow(queue ?? () => const []);
}

/// [player] leaves full screen still playing (the guide's preview takes it):
/// back to 1x, as every player but the full screen's.
void stopFollowingPlaybackSpeed(Player player) {
  if (_speedFollowers[player] == null) return;
  _speedFollowers[player] = null;
  if (isAetherPlayer(player)) {
    unawaited(_aetherRate(player, PlaybackSpeed.normal));
  } else if (player.state.rate != PlaybackSpeed.normal) {
    unawaited(_applyRate(player, PlaybackSpeed.normal));
  }
}

/// The viewer picked [speed] for what [player] plays (the picker already
/// told [PlaybackSpeed]): mpv's `speed` at once, AetherEngine's rate at
/// once while it plays ([_aetherRate]).
Future<void> setDesktopPlaybackSpeed(Player player, double speed) =>
    isAetherPlayer(player)
        ? _aetherRate(player, speed, force: true)
        : _applyRate(player, speed);

/// The newest rate asked of each AetherEngine player: a rate still held
/// for a paused engine gives way to a newer one.
final _aetherRateAsks = Expando<int>('aetherRateAsk');

/// [speed] on an AetherEngine player, never waking a paused one: whether
/// the engine's rate change starts a paused player isn't known (AVPlayer's
/// `rate` does), so a paused engine (a `play: false` open, a source switch
/// while paused) gets it at its next play ([sendRateWhenPlaying]).
Future<void> _aetherRate(Player player, double speed,
    {bool force = false, bool startsPlaying = false}) async {
  final ask = (_aetherRateAsks[player] ?? 0) + 1;
  _aetherRateAsks[player] = ask;
  final held = !player.state.playing && !startsPlaying;
  final sent = await sendRateWhenPlaying(
    speed: speed,
    current: player.state.rate,
    playing: player.state.playing,
    playingStream: player.stream.playing,
    force: force,
    startsPlaying: startsPlaying,
    stillWanted: () => _aetherRateAsks[player] == ask,
    setRate: (r) => _applyRate(player, r),
  );
  if (sent && held) {
    debugPrint('Speed: AetherEngine ${PlaybackSpeed.label(speed)} sent at '
        'play (held while paused)');
  }
}

/// Sends [speed] through [setRate] once the engine plays: at once when
/// [playing], else at the first `true` on [playingStream] (nothing when the
/// player closes first, or [stillWanted] says a newer rate took over).
/// Nothing when it already runs at [speed] unless [force] (an engine that
/// may not keep its rate across loads). [startsPlaying]: an open that plays
/// anyway (`play: true`), so the rate goes at once: waiting for `playing`
/// let a live channel opened after a 2x film run fast for an instant.
/// Returns whether it was sent.
@visibleForTesting
Future<bool> sendRateWhenPlaying({
  required double speed,
  required double current,
  required bool playing,
  required Stream<bool> playingStream,
  required bool Function() stillWanted,
  required Future<void> Function(double rate) setRate,
  bool force = false,
  bool startsPlaying = false,
}) async {
  if (speed == current && !force) return false;
  if (!playing && !startsPlaying) {
    try {
      await playingStream.firstWhere((p) => p);
    } catch (_) {
      // Closed before it played.
      return false;
    }
  }
  if (!stillWanted()) return false;
  await setRate(speed);
  return true;
}

Future<void> _applyRate(Player player, double speed) async {
  try {
    await player.setRate(speed);
  } catch (e) {
    // A disposed player: nothing plays on it any more.
    debugPrint('Speed: ${PlaybackSpeed.label(speed)} not set ($e)');
  }
}

/// The speed [title] opens at on [player]: [PlaybackSpeed]'s for the
/// full-screen player, 1x for every other one. Live = 1x (mpv keeps the
/// speed from one file to the next, so a live channel after a 2x movie
/// would play fast; Gradual's own 96 % is [MpvLiveCushion]'s, after this).
double _openSpeed(Player player, Channel title, {required bool live}) {
  final follow = _speedFollowers[player];
  return desktopOpenSpeed(title,
      follows: follow != null, live: live, queue: follow?.queue() ?? const []);
}

/// [_openSpeed]'s rule, for tests: [follows] = the full-screen player.
@visibleForTesting
double desktopOpenSpeed(Channel title,
    {required bool follows,
    required bool live,
    List<Channel> queue = const []}) {
  final speed = follows
      ? PlaybackSpeed.instance.playing(title, queue: queue)
      : PlaybackSpeed.normal;
  return live ? PlaybackSpeed.normal : speed;
}

Future<void> openDesktopStream(Player player, Channel channel,
    {Duration? start, bool play = true}) async {
  // V-Musik: a channel / film starting pauses the music (Apple's V-Musik,
  // fed by a V-Musik server, too).
  if (play && (MusicPlayer.supported || MusicPlayer.serverOnly)) {
    unawaited(MusicPlayer.instance.pauseForVideo());
  }
  // Null: an AetherEngine player ([_openAether]).
  final native = mpvOf(player);
  _openedChannels[player] = channel;
  // DRM (StreamDrm): only the Android player decrypts it. The bundled
  // libmpv (FFmpeg 6.0) crashed in its DASH reader on these live manifests,
  // with or without the key (2026-11-22, RTP / SIC from m3upt.com), so the
  // stream is not opened at all.
  if (StreamDrm.of(channel.httpHeaders) != null) {
    debugPrint('DesktopPlayer: ${channel.name} is DRM-protected '
        '(not opened: Android only)');
    await player.stop();
    forgetDesktopStream(player);
    return;
  }
  // App Store builds (iPhone / iPad / Apple TV): a video needs the free
  // trial, the subscription or Lifetime (AppPurchase). Trailers stay open;
  // V-Musik over a server never comes here and stays open on purpose (owner,
  // 2026-12-15).
  if (AppPurchase.required &&
      channel.playlistId != 'trailer' &&
      !await AppPurchase.instance.allowsPlayback()) {
    debugPrint('Purchase: ${channel.name} not opened (no subscription)');
    await player.stop();
    forgetDesktopStream(player);
    AppPurchase.instance.askToSubscribe();
    return;
  }
  if (!Channel.isArchiveId(channel.rawId) &&
      !Channel.isHubLiveId(channel.rawId) &&
      !Channel.isRecordingId(channel.rawId) &&
      (desktopPlaylistOff?.call(channel.playlistId) ?? false)) {
    debugPrint('DesktopPlayer: ${channel.name} is in a playlist off for '
        'this profile (not opened)');
    await player.stop();
    forgetDesktopStream(player);
    return;
  }
  if (desktopChannelLocked?.call(channel) ?? false) {
    debugPrint('GroupLock: ${channel.name} is in a locked group '
        '(not opened)');
    await player.stop();
    forgetDesktopStream(player);
    return;
  }
  // A download plays from its file (the network folder's through
  // Windows' own share path); anything else from the network first asks
  // a download on the same account to give its connection back.
  // Connection check (Settings > Playback, off by default): a full account
  // = the same channel from another playlist, before anything opens.
  final picked = await ConnectionCheck.instance
      .pick(channel, replacingPlaylist: _streamAccounts[player]);
  if (picked != null) channel = picked;
  final downloaded = Channel.isRecordingId(channel.rawId);
  var url = channel.url;
  if (downloaded) {
    url = await RecordingService.instance.playbackUrl(channel) ?? url;
    if (_streamAccounts.remove(player) != null) _reportStreams();
  } else {
    await RecordingService.instance.yieldConnection(channel);
    _streamAccounts[player] = channel.playlistId;
    _reportStreams();
  }
  final live = channel.isLive && !channel.transientPlayback;
  final formatted = live ? LiveStreamFormat.urlFor(url) : url;
  // The channel's own headers + its playlist's User-Agent when it names none
  // (Settings > Playlist Manager > User agent): mpv, AetherEngine, the open
  // check and the DNS relay all send these.
  final headers = PlaylistUserAgent.instance.channelHeaders(channel);
  // A playlist with its own DNS (Settings > Playlist Manager > DNS, Apple TV
  // / iPhone): mpv and AetherEngine look names up themselves, so the stream
  // opens on the app's loopback relay, which reaches the provider by that
  // DNS (PlaylistDnsRelay). Anything else opens as before.
  // mpv: a server its own TLS can't reach (MpvTlsFallback) goes through
  // the relay too.
  final openUrl = downloaded
      ? formatted
      : await PlaylistDnsRelay.instance
          .urlFor(channel, formatted, mpv: native != null);
  if (native != null) _tlsStates[player] = _TlsState(openUrl != formatted);
  // The title's speed ([PlaybackSpeed]): the title asked for, before a
  // Connection check copy replaced it.
  final speed =
      _openSpeed(player, _openedChannels[player] ?? channel, live: live);
  if (native == null) {
    await _openAether(player, channel, openUrl, headers,
        live: live, start: start, play: play);
    // AetherEngine: the rate after the load (whether the engine keeps one
    // across loads isn't known: a picked speed is always sent again); at
    // once for an open that plays, at its first play for a paused one (it
    // stays paused).
    unawaited(_aetherRate(player, speed,
        force: speed != PlaybackSpeed.normal, startsPlaying: play));
    return;
  }
  // mpv keeps `speed` between files: this one's before it opens.
  if (player.state.rate != speed) await _applyRate(player, speed);
  // The title asked for (a Connection check copy plays the same title).
  final title = _openedChannels[player];
  await _setSubtitleDelay(
      native, title == null ? 0 : desktopSubtitleDelayOf?.call(title) ?? 0);
  final ms = live ? VodBuffering.liveBufferMs : 0;
  await native.setProperty('cache-pause-initial', ms > 0 ? 'yes' : 'no');
  if (ms > 0) {
    await native.setProperty(
        'cache-pause-wait', (ms / 1000).toStringAsFixed(1));
  }
  // Data pool's Rebuffers: another channel / file counts from 0; a reopen of
  // the same one (recovery, a catch-up jump) carries on.
  MpvRebuffers.begin(player, channel.id);
  // The provider's own link: a failed open asks the provider itself
  // (through the playlist's DNS too: PlaylistDnsOverrides).
  StreamOpenCheck.noteOpened(
      player, formatted, headers, kDesktopStreamUserAgent);
  await player.open(
      Media(openUrl,
          start: start, httpHeaders: headers.isEmpty ? null : headers),
      play: play);
  MpvLiveCushion.opened(player,
      live: live, gradual: VodBuffering.liveBufferMs < 0, name: channel.name);
  // Coming from a live channel Gradual had slowed, the cushion just put mpv
  // back to 1x: a picked speed goes on top again (the cushion only touches
  // live channels after that).
  if (!live && speed != PlaybackSpeed.normal) {
    await native.setProperty('speed', '$speed');
  }
  if (live) unawaited(desktopLiveAudio?.call(player, channel));
}

/// [channel] on an AetherEngine player: the same link as mpv's ([openUrl]:
/// the live stream format and the playlist's DNS relay already applied),
/// the channel's own headers + its playlist's User-Agent ([streamHeaders]:
/// either wins over ours), live
/// with the Pause & rewind window as the engine's DVR
/// ([AetherTimeshiftMpv]), and the viewer's audio delay from the start. The
/// engine opens HLS and MPEG-TS itself and reconnects on its own
/// ([DesktopLiveRecovery] reopens what it gives up on).
Future<void> _openAether(Player player, Channel channel, String openUrl,
    Map<String, String> streamHeaders,
    {required bool live, Duration? start, required bool play}) async {
  final headers = PlaylistUserAgent.withAgent(
      StreamDrm.withoutDrm(streamHeaders), kDesktopStreamUserAgent);
  final minutes = LiveTimeshift.minutes;
  // Data pool's Rebuffers, as mpv's ([MpvRebuffers.begin]): the engine's own
  // count, on the Player the overlay and card look up.
  final aether = player.platform;
  if (aether is AetherPlayer) {
    aether.beginRebuffers(channel.id);
    RebufferCount.attach(player, aether.rebuffers);
  }
  await player.open(
      Media(openUrl, start: start, httpHeaders: headers, extras: {
        'aether': {
          'live': live,
          if (live && minutes > 0) 'dvrSeconds': minutes * 60,
          if (live)
            'liveCushionSeconds':
                PlayerEngine.liveCushionSeconds(VodBuffering.liveBufferMs),
          'audioDelaySeconds': DesktopAudio.delayMs / 1000.0,
          'audioLanguages':
              aetherAudioLanguages?.call(channel) ?? const <String>[],
        },
      }),
      play: play);
}

/// Settings > Playback > Software video (Windows; StorageService
/// getDesktopSoftwareVideo, set at startup and on change). For PCs where the
/// GPU video path stays black while the stream plays (decoder reports the
/// picture, screen shows nothing): some HDR / two-GPU / driver setups.
/// Applies to players created after the change.
///
/// On by default on Linux: there the app window draws with OpenGL ES while
/// media_kit_video's GPU path sets mpv up for desktop OpenGL, so mpv's
/// shaders don't compile ("GLSL 4.40 is not supported. Supported versions
/// are: 1.00 ES ...") and every channel shows blue / wrong colours (Steam
/// Machine, SteamOS, AMD, LOG-CUBM2E, 2026-11-08). The software path
/// renders on the CPU (at most 1920x1080, media_kit_video's limit).
/// media_kit_video 2.0.1 (GitHub #30) gives mpv its own OpenGL ES context,
/// which should end the blue picture; the default stays on until that is
/// confirmed on real Linux hardware.
bool desktopSoftwareVideo = false;

/// mpv's `hwdec` with Software video on, null = media_kit's default
/// (`auto`). Windows decodes on the CPU too (its black-picture cases were
/// GPU surfaces). Linux keeps GPU decoding, copied back to memory
/// (`auto-copy`: VA-API on AMD / Intel), so a 4K HEVC channel isn't decoded
/// by the CPU as well; the drawing alone moves there.
String? get desktopSoftwareHwdec =>
    !desktopSoftwareVideo ? null : (Platform.isLinux ? 'auto-copy' : 'no');

/// Every computer player's [VideoController] (full screen, mini player,
/// Multiview, trailers). media_kit_video sets `hwdec` itself when the
/// controller is created, so the software choice goes in here too.
VideoController desktopVideoController(Player player, {String tag = 'player'}) {
  // AetherEngine draws in its own view (AetherVideo): the controller only
  // carries the player (subtitles, hand-offs); its texture never starts.
  if (isAetherPlayer(player)) return VideoController(player);
  final controller = VideoController(player,
      configuration: VideoControllerConfiguration(
          enableHardwareAcceleration: !desktopSoftwareVideo,
          hwdec: desktopSoftwareHwdec));
  // Apple TV / iPhone: a 4K picture the box can't draw in time goes to 1080p.
  AppleTvRenderSize.attach(player, controller, tag);
  // Linux: a picture bigger than the screen is drawn at the screen's size
  // (GitHub #30: 4K drawn at 3840x2160 dropped most frames).
  LinuxRenderSize.attach(player, controller, tag);
  return controller;
}
