// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';

import '../../l10n/l10n.dart';
import '../../models/channel.dart';
import '../../services/app_preferences.dart';
import '../../services/desktop_mini_player.dart';
import '../../services/desktop_tray.dart';
import '../../services/desktop_window.dart';
import '../../services/epg_service.dart';
import '../../services/guide_key.dart';
import '../../services/music/music_player.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../services/playback_service.dart';
import '../../services/recording_service.dart';
import '../../services/remote_buttons.dart';
import '../../services/vesper_remote/remote_fields.dart';
import '../../services/vesper_remote/remote_key_injector.dart';
import '../../services/vesper_remote/remote_mpv.dart';
import '../../services/vesper_remote/remote_protocol.dart';
import '../../services/vesper_remote/remote_server.dart';
import '../../utils/constants.dart';
import '../../utils/desktop_platform.dart';
import '../../widgets/player_options_order.dart';
import '../../widgets/top_notice_overlay.dart';
import '../desktop_player_screen.dart';

/// Vesper Remote's TV side in the app (remote_server.dart runs the
/// sessions): a phone's key goes to the activity like the remote's own
/// (RemoteAssistBridge.kt `keyDown` / `keyUp`: real holds, the TV's own
/// repeats), its buttons run the same actions as Remote buttons, a section
/// tile opens the main tab as the pill does, a reorder writes the viewer's
/// `vesper_tab_order`, and typed text goes into the focused field as if
/// typed there.
///
/// Apple TV and computers ([mpv]): the keys become Flutter key events in the
/// app ([RemoteKeyInjector]: tvOS lets no app press keys, and a computer's
/// would go to whatever program is in front), and what plays is mpv's: the
/// full screen ([RemoteMpvScreen], DesktopPlayerScreen) or the preview
/// ([DesktopMiniPlayer]). A computer ([desktop]) also comes to the front on a
/// phone's first press and keeps its screen on while a phone is connected.
class AppRemoteTvHost implements RemoteTvHost {
  AppRemoteTvHost({
    required this.navigatorKey,
    required this.playback,
    required this.prefs,
    required this.epg,
    required this.profileName,
    MethodChannel? channel,
    bool? mpv,
    bool? desktop,
    RemoteKeyInjector? keys,
    double Function()? restoreVolume,
    void Function(double volume)? saveVolume,
    bool? systemVolume,
    Future<void> Function()? toFront,
    Future<void> Function(bool on)? keepScreen,
  })  : _channel = channel ?? const MethodChannel('vespertv/assist'),
        mpv = mpv ?? (isAppleTv || isDesktop),
        desktop = desktop ?? isDesktop,
        _toFront = toFront ?? DesktopWindow.raise,
        _keepScreen = keepScreen ?? DesktopTray.holdScreen,
        _restoreVolume = restoreVolume ?? (() => 100),
        _saveVolume = saveVolume ?? ((_) {}),
        systemVolume = systemVolume ?? Platform.isAndroid {
    _keys = keys ??
        (this.mpv
            ? RemoteKeyInjector(
                backIsEscape: this.desktop, repeatOk: this.desktop)
            : null);
  }

  final GlobalKey<NavigatorState> navigatorKey;
  final PlaybackService playback;
  final AppPreferences prefs;
  final EpgService epg;
  final String Function() profileName;
  final MethodChannel _channel;

  /// Plays through media_kit (Apple TV, computers), not PlaybackService.
  final bool mpv;

  /// Windows, Mac or Linux.
  final bool desktop;
  final Future<void> Function() _toFront;
  final Future<void> Function(bool on) _keepScreen;

  /// The window already came to the front for the phones connected now.
  bool _raised = false;

  /// The first press since a phone connected brings a computer's window up:
  /// it may be minimized or behind another program.
  Future<void> _wake() async {
    if (!desktop || _raised) return;
    _raised = true;
    await _toFront();
  }

  /// Keys pressed in the app (Apple TV, computers); null = the activity's
  /// (RemoteAssistBridge.kt).
  RemoteKeyInjector? _keys;

  /// mpv's volume when the sound comes back (the viewer's own).
  final double Function() _restoreVolume;

  bool _muted = false;
  bool _listening = false;

  /// The phone's Volume keys change the box's own media volume (an Android
  /// TV box: AudioManager, RemoteAssistBridge.kt `volume`); else the player's
  /// ([mpv]).
  final bool systemVolume;

  /// mpv's volume kept (the viewer's own, the computer's remembered one).
  final void Function(double volume) _saveVolume;

  /// The box's media volume as last read, 0-100.
  int? _sysLevel;
  bool _sysMuted = false;

  /// One step of the phone's Volume - / +.
  static const volumeStep = 5;

  /// Whose volume the phone's keys change ([RemoteState.volume]).
  String get _volumeKind => mpv
      ? 'player'
      : systemVolume
          ? 'system'
          : '';

  // ------------------------------------------------------------------ keys

  @override
  Future<void> key(int code, RemoteKeyAction action) async {
    // Before the key: a minimized window draws nothing to press.
    if (action != RemoteKeyAction.up) await _wake();
    final keys = _keys;
    if (keys != null) {
      switch (action) {
        case RemoteKeyAction.down:
          keys.down(code);
        case RemoteKeyAction.up:
          keys.up(code);
        case RemoteKeyAction.press:
          keys.press(code);
      }
      return;
    }
    try {
      switch (action) {
        case RemoteKeyAction.down:
          await _channel.invokeMethod<void>('keyDown', {'code': code});
        case RemoteKeyAction.up:
          await _channel.invokeMethod<void>('keyUp', {'code': code});
        case RemoteKeyAction.press:
          await _channel.invokeMethod<void>('keyDown', {'code': code});
          await _channel.invokeMethod<void>('keyUp', {'code': code});
      }
    } on MissingPluginException {
      // Not an Android build: nothing presses keys here.
    }
  }

  @override
  String? keyNotes() => _keys?.notes();

  @override
  Future<void> releaseKeys() async {
    final keys = _keys;
    if (keys != null) {
      keys.releaseAll();
      return;
    }
    try {
      await _channel.invokeMethod<void>('keysUp');
    } on MissingPluginException {
      // Not Android.
    }
  }

  // --------------------------------------------------------------- actions

  @override
  Future<void> action(String id) async {
    await _wake();
    final player = RemoteButtons.instance.player;
    switch (id) {
      case RemoteActions.mute:
        _setMuted(!_muted);
        return;
      case RemoteActions.volumeUp:
      case RemoteActions.volumeDown:
      case RemoteActions.volumeMute:
        await _volume(id);
        return;
      case RemoteActions.options:
        if (player != null) {
          player.showOptions();
        } else {
          TopNotice.show(tr('Not available here'),
              duration: const Duration(seconds: 2));
        }
        return;
      case RemoteActions.recall:
        // The player's Recall (recent channels); out of it, the channel
        // before this one.
        if (player is RemoteMpvScreen) {
          (player as RemoteMpvScreen).remoteRecall();
          return;
        }
        if (player != null && PlayerOptionsOrder.activate('recall')) return;
        await RemoteButtons.instance.runner?.call(RemoteActions.lastChannel);
        return;
      case RemoteActions.fullScreen:
        // The phone's now-on card (owner, box 1312): the playing channel /
        // movie / episode full screen, as OK on the preview. Already full
        // screen, or nothing playing (V-Musik isn't a player) = nothing,
        // not even a notice.
        if (mpv) {
          if (player == null) _mpvFullScreen();
          return;
        }
        if (player != null ||
            playback.currentChannel == null ||
            playback.controller == null) {
          return;
        }
    }
    // Full screen and Settings are Remote buttons' own actions (Settings
    // through the TV home's opener: its PIN, as More > Settings).
    await RemoteButtons.instance.runner?.call(id);
  }

  /// mpv: the preview full screen on the same player, as OK on it in
  /// the guide (TvHomeScreen._previewOrOpenChannel / its catch-up).
  void _mpvFullScreen() {
    final mini = DesktopMiniPlayer.instance;
    final channel = mini.channel.value;
    final nav = navigatorKey.currentState;
    if (channel == null || nav == null) return;
    final session = mini.take();
    if (session == null) return;
    debugPrint('VesperRemote: full screen on ${channel.name}');
    unawaited(nav.push(MaterialPageRoute(
        builder: (_) => DesktopPlayerScreen(
              channel: channel,
              existingPlayer: session.$1,
              existingController: session.$2,
            ))));
  }

  /// mpv: what plays now, full screen first, else the preview.
  ({Channel channel, Player? player, bool catchup})? _mpvPlaying() {
    final screen = RemoteButtons.instance.player;
    if (screen is RemoteMpvScreen) {
      final s = screen as RemoteMpvScreen;
      return (
        channel: s.remoteChannel,
        player: s.remotePlayer,
        catchup: s.remoteInCatchup
      );
    }
    final mini = DesktopMiniPlayer.instance;
    final channel = mini.channel.value;
    if (channel == null) return null;
    return (channel: channel, player: mini.player, catchup: mini.inCatchup);
  }

  /// VesperTV's own sound (never the TV's volume): the playing video's.
  void _setMuted(bool on) {
    _muted = on;
    if (mpv) {
      final player = _mpvPlaying()?.player;
      if (player != null) {
        unawaited(player.setVolume(on ? 0 : _restoreVolume()));
      }
      debugPrint('VesperRemote: sound ${on ? 'off' : 'on'}');
      PlayOnTv.instance.remoteChanged();
      return;
    }
    unawaited(playback.controller?.setVolume(on ? 0 : 1));
    debugPrint('VesperRemote: sound ${on ? 'off' : 'on'}');
    PlayOnTv.instance.remoteChanged();
  }

  Future<void> _readSystemLevel() async {
    try {
      _noteSystemLevel(
          await _channel.invokeMapMethod<String, Object?>('volumeLevel'));
      PlayOnTv.instance.remoteChanged();
    } catch (_) {
      // No such call here (tests, an older native side).
    }
  }

  /// The phone's Volume - / + / Mute: the box's own volume on an Android TV
  /// box (its volume bar shows, CEC passes it on where the box does), the
  /// player's on Apple TV / computers (a small level at the top).
  Future<void> _volume(String id) async {
    final dir = switch (id) {
      RemoteActions.volumeUp => 'up',
      RemoteActions.volumeDown => 'down',
      _ => 'mute',
    };
    if (_volumeKind == 'system') {
      try {
        final level = await _channel
            .invokeMapMethod<String, Object?>('volume', {'dir': dir});
        _noteSystemLevel(level);
      } catch (e) {
        debugPrint('VesperRemote: volume $dir failed ($e)');
        return;
      }
      debugPrint('VesperRemote: volume $dir -> system '
          '(${_sysMuted ? 'muted' : '${_sysLevel ?? '?'} %'})');
      PlayOnTv.instance.remoteChanged();
      return;
    }
    if (_volumeKind != 'player') return;
    if (dir == 'mute') {
      _setMuted(!_muted);
    } else {
      final before = _muted ? _restoreVolume() : _playerVolume();
      final next = (before + (dir == 'up' ? volumeStep : -volumeStep))
          .clamp(0.0, 100.0)
          .roundToDouble();
      _muted = false;
      _saveVolume(next);
      final player = _mpvPlaying()?.player;
      if (player != null) unawaited(player.setVolume(next));
      PlayOnTv.instance.remoteChanged();
    }
    final shown = _muted ? 0 : _playerVolume().round();
    TopNotice.show(
        _muted
            ? tr("VesperTV's sound is off")
            : tr("VesperTV's volume: {n}%", {'n': shown}),
        duration: const Duration(milliseconds: 1500));
    debugPrint('VesperRemote: volume $dir -> player '
        '(${_muted ? 'muted' : '$shown %'})');
  }

  /// mpv's volume now: the playing player's, else the viewer's own.
  double _playerVolume() {
    final v = _mpvPlaying()?.player?.state.volume;
    return v ?? _restoreVolume();
  }

  void _noteSystemLevel(Map<String, Object?>? level) {
    if (level == null) return;
    final l = level['level'];
    if (l is int) _sysLevel = l.clamp(0, 100);
    _sysMuted = level['muted'] == true;
  }

  /// A new channel while muted stays muted.
  void _playbackChanged() {
    if (mpv) {
      _keepMpvMuted();
    } else if (_muted) {
      unawaited(playback.controller?.setVolume(0));
    }
    PlayOnTv.instance.remoteChanged();
  }

  /// mpv: a player that opened a stream at the viewer's volume (a zap,
  /// the preview's next channel) goes back to 0 while muted.
  void _keepMpvMuted() {
    if (!_muted) return;
    final player = _mpvPlaying()?.player;
    if (player != null && player.state.volume > 0) {
      unawaited(player.setVolume(0));
    }
  }

  // -------------------------------------------------------------- sections

  @override
  Future<bool> open(String tab) async {
    await _wake();
    if (!AppPreferences.mainTabIds.contains(tab) || !_shown(tab)) return false;
    final nav = navigatorKey.currentState;
    if (nav == null) return false;
    final opened = GuideKey.openMainTab(nav, tab) ?? false;
    if (!opened) {
      TopNotice.show(tr('Not available here'),
          duration: const Duration(seconds: 2));
    }
    return opened;
  }

  @override
  Future<void> reorder(List<String> tabs, List<String> more) async {
    // Hidden tabs keep their place among the shown ones: the phone only
    // knows the shown ones.
    final shownTabs = [
      for (final t in tabs)
        if (_shown(t)) t
    ];
    final shownMore = [
      for (final t in more)
        if (_shown(t)) t
    ];
    // At least two tabs stay in the pill (the pill's own rule).
    if (shownTabs.length < 2) return;
    prefs.setTabLayout(mergeOrder(prefs.tabOrder, shownTabs, shownMore),
        mergeOrder(prefs.moreTabs, shownMore, shownTabs));
    debugPrint('VesperRemote: tab order from the phone');
  }

  /// [saved]'s hidden ids where they were, the [order] of shown ones in
  /// the shown places, [order]'s ids new to this list at the end; [other]'s
  /// out.
  @visibleForTesting
  static List<String> mergeOrder(
      List<String> saved, List<String> order, List<String> other) {
    final shown = {...order};
    final out = <String>[];
    var next = 0;
    for (final id in saved) {
      if (other.contains(id)) continue;
      if (shown.contains(id)) {
        if (next < order.length) out.add(order[next++]);
      } else {
        out.add(id);
      }
    }
    while (next < order.length) {
      out.add(order[next++]);
    }
    return out;
  }

  /// The pill shows tab [id] (TvHomeScreen's `_destSpec`).
  bool _shown(String id) => switch (id) {
        'Home' => !prefs.homeHidden,
        'search' => true,
        'multiview' => !prefs.hideMultiview,
        'sports' => !prefs.sportsTabHidden,
        'TV' => !prefs.isTabHidden('TV'),
        'ondemand' => prefs.onDemandTabs.isNotEmpty,
        'hub' => !prefs.hideArchive,
        'music' => !prefs.musicTabHidden,
        'news' => !prefs.newsTabHidden,
        'recordings' =>
          !prefs.hideRecordings && RecordingService.downloadsSupported,
        _ => false,
      };

  static String _label(String id) => switch (id) {
        'Home' => 'Home',
        'search' => 'Search',
        'multiview' => 'Multiview',
        'sports' => AppConstants.sportsTabName,
        'TV' => 'TV',
        'ondemand' => 'On Demand',
        'hub' => 'Media Hub',
        'music' => 'V-Musik',
        'news' => 'News',
        'recordings' => RecordingService.supported ? 'Recordings' : 'Downloads',
        _ => id,
      };

  // ----------------------------------------------------------------- text

  @override
  Future<bool> text(String field, String value, {required bool submit}) async {
    await _wake();
    final ok = RemoteFields.type(field, value, submit: submit);
    if (ok) PlayOnTv.instance.remoteChanged();
    return ok;
  }

  // ----------------------------------------------------------------- state

  @override
  RemoteState state() {
    return RemoteState(
      now: _now(),
      section: RemoteButtons.instance.player != null
          ? 'player'
          : GuideKey.remoteSection(),
      tabs: [
        for (final id in prefs.tabOrder)
          if (_shown(id)) RemoteTab(id, _label(id)),
        for (final id in prefs.moreTabs)
          if (_shown(id)) RemoteTab(id, _label(id), inMore: true),
      ],
      field: RemoteFields.focused(),
      muted: _muted,
      profile: profileName(),
      ready: PlayOnTv.instance.ready?.call() ?? true,
      volume: _volumeKind,
      volumeLevel: switch (_volumeKind) {
        'system' => _sysLevel,
        'player' => _muted ? 0 : _playerVolume().round(),
        _ => null,
      },
      volumeMuted: _volumeKind == 'system' ? _sysMuted : _muted,
    );
  }

  RemoteNow? _now() {
    if (mpv) return _nowMpv() ?? _nowMusic();
    final c = playback.liveChannel;
    final controller = playback.controller;
    if (c != null) {
      final value = controller?.value;
      final paused = value != null && value.isInitialized && !value.isPlaying;
      final logo = c.logoUrl ?? '';
      if (c.isLive) {
        final programme = epg.getCurrentProgram(c.epgId);
        return RemoteNow(
          kind: playback.catchup != null ? 'catchup' : 'live',
          title: c.name,
          subtitle: programme?.title ?? '',
          logo: logo,
          startMs: programme?.start.millisecondsSinceEpoch ?? 0,
          endMs: programme?.stop.millisecondsSinceEpoch ?? 0,
          paused: paused,
        );
      }
      final playing = playback.currentChannel ?? c;
      return RemoteNow(
        kind: 'movie',
        title: playing.name,
        logo: playing.logoUrl ?? logo,
        positionMs: value != null && value.isInitialized
            ? value.position.inMilliseconds
            : 0,
        durationMs: value != null && value.isInitialized
            ? value.duration.inMilliseconds
            : 0,
        paused: paused,
      );
    }
    return _nowMusic();
  }

  RemoteNow? _nowMusic() {
    final music = MusicPlayer.instance;
    final track = music.current;
    if (music.active && track != null) {
      return RemoteNow(
        kind: 'music',
        title: track.title,
        subtitle: track.artistLine,
        logo: track.thumbnailAt(240) ?? track.thumbnail ?? '',
        positionMs: music.position.inMilliseconds,
        durationMs: track.duration?.inMilliseconds ?? 0,
        paused: !music.playing,
      );
    }
    return null;
  }

  /// mpv's now-on card: its player state (the poll also keeps a muted
  /// player at 0 after a zap).
  RemoteNow? _nowMpv() {
    final playing = _mpvPlaying();
    if (playing == null) return null;
    _keepMpvMuted();
    final c = playing.channel;
    final st = playing.player?.state;
    final paused = st != null && !st.playing;
    final logo = c.logoUrl ?? '';
    if (c.isLive) {
      final programme = epg.getCurrentProgram(c.epgId);
      return RemoteNow(
        kind: playing.catchup ? 'catchup' : 'live',
        title: c.name,
        subtitle: programme?.title ?? '',
        logo: logo,
        startMs: programme?.start.millisecondsSinceEpoch ?? 0,
        endMs: programme?.stop.millisecondsSinceEpoch ?? 0,
        paused: paused,
      );
    }
    return RemoteNow(
      kind: 'movie',
      title: c.name,
      logo: logo,
      positionMs: st?.position.inMilliseconds ?? 0,
      durationMs: st?.duration.inMilliseconds ?? 0,
      paused: paused,
    );
  }

  // -------------------------------------------------------------- sessions

  @override
  void sessionsChanged(int open, {String? phone}) {
    if (phone != null) {
      TopNotice.show(tr('Remote: {phone}', {'phone': phone}),
          duration: const Duration(seconds: 2));
    }
    unawaited(_lowLatency(open > 0));
    // The box's volume as it is when a phone connects (its Volume keys
    // show the level).
    if (open > 0 && _volumeKind == 'system') unawaited(_readSystemLevel());
    if (open == 0) _raised = false;
    if (desktop && (open > 0) != _listening) {
      unawaited(_keepScreen(open > 0));
    }
    if (open > 0 && !_listening) {
      _listening = true;
      FocusManager.instance.addListener(_focusChanged);
      playback.addListener(_playbackChanged);
      if (mpv) DesktopMiniPlayer.instance.channel.addListener(_playbackChanged);
      prefs.addListener(_prefsChanged);
    } else if (open == 0 && _listening) {
      _listening = false;
      FocusManager.instance.removeListener(_focusChanged);
      playback.removeListener(_playbackChanged);
      if (mpv) {
        DesktopMiniPlayer.instance.channel.removeListener(_playbackChanged);
        // The last phone left with a held key: it goes up.
        _keys?.releaseAll();
      }
      prefs.removeListener(_prefsChanged);
    }
  }

  /// A text field taking or losing focus: the phone's text box follows at
  /// once (the 1 s look would show it late).
  String? _lastField;
  void _focusChanged() {
    final id = RemoteFields.focused()?.id;
    if (id == _lastField) return;
    _lastField = id;
    PlayOnTv.instance.remoteChanged();
  }

  void _prefsChanged() => PlayOnTv.instance.remoteChanged();

  bool _lowLatencyOn = false;
  Future<void> _lowLatency(bool on) async {
    if (_lowLatencyOn == on) return;
    _lowLatencyOn = on;
    try {
      await _channel.invokeMethod<void>('lowLatency', {'on': on});
    } on MissingPluginException {
      // Not Android.
    }
  }
}
