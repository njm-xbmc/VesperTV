// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../l10n/l10n.dart';
import '../../models/playlist_profile.dart';
import '../../models/sports.dart';
import '../../services/app_preferences.dart';
import '../../services/epg_service.dart';
import '../../services/parental_pin.dart';
import '../../services/playlist_editor_server.dart';
import '../../services/playlist_manager.dart';
import '../../services/storage_service.dart';
import '../../services/viewer_profile_service.dart';
import '../../services/vesper_remote/remote_protocol.dart';
import '../../services/vesper_remote/remote_server.dart';
import '../../utils/constants.dart';
import '../../utils/xtream.dart';
import '../settings/settings_catalog.dart';
import 'walkthrough_step.dart';

/// Setup through a phone (owner, 2026-12-14; dev-notes/phone-setup.md): the
/// steps a phone's setup page walks through, applied on this device at once
/// with the same setters the walkthrough's pages use. The TV's screen
/// (phone_setup_screen.dart) shows [steps] with their state and the
/// [current] one; the page gets [state] and sends [ask].
///
/// Never puts a PIN, a password or a login on the TV: errors go back to the
/// phone only.
class PhoneSetup extends ChangeNotifier implements RemoteSetupHost {
  PhoneSetup({
    required this.prefs,
    required this.storage,
    required this.playlists,
    required this.epg,
    required this.viewers,
    required this.pin,
    required this.answers,
    required this.tvName,
    this.editorServer,
    this.changed,
  });

  final AppPreferences prefs;
  final StorageService storage;
  final PlaylistManager playlists;
  final EpgService epg;
  final ViewerProfileService viewers;
  final ParentalPin pin;

  /// The walkthrough's answers (a playlist added here is the groups pages'
  /// playlist if the remote takes over).
  final WalkthroughAnswers answers;
  final String Function() tvName;

  /// The playlist editor's server for the groups step (Group Management's
  /// "Use your phone" one); null = no groups step.
  final PlaylistEditorServer Function()? editorServer;

  /// The page should hear of a change (PlayOnTv.setupChanged).
  final VoidCallback? changed;

  /// Step ids, in order (the page and the TV list them; never rename).
  static const language = 'language',
      mode = 'mode',
      playlist = 'playlist',
      groups = 'groups',
      look = 'look',
      profile = 'profile',
      start = 'start',
      sports = 'sports',
      finish = 'finish';

  /// The walkthrough's page for each step, where the remote takes over.
  static const walkthroughPage = {
    language: 'welcome',
    mode: 'mode',
    playlist: 'playlist',
    groups: 'groups_why',
    look: 'look_tabs',
    profile: 'profile_ask',
    start: 'startup',
    sports: 'sports_leagues',
    finish: 'finish',
  };

  /// Each step's name (English: the page and the TV translate it).
  static const labels = {
    language: 'Language',
    mode: 'Basic or Advanced',
    playlist: 'Playlist',
    groups: 'Groups',
    look: 'Look',
    profile: 'Profile',
    start: 'Open on',
    sports: AppConstants.sportsTabName,
    finish: 'Finish',
  };

  /// done / skip per step (absent = still to do).
  final Map<String, String> _status = {};
  String current = language;

  /// What the TV is doing for the phone ('playlist' while a login is
  /// checked), for both screens.
  String? busy;

  /// Setup pages connected, and the last phone's name.
  int phones = 0;
  String phoneName = '';

  /// The step the phone asked to finish on (the TV's screen closes).
  final _done = Completer<void>();
  Future<void> get done => _done.future;

  PlaylistEditorServer? _editor;
  Future<void>? _editorStarted;

  String? statusOf(String step) => _status[step];

  bool get _basic => prefs.minimalist;

  /// The steps this device shows now (Basic leaves profile, Open on and
  /// Sports Trak out, as the walkthrough does).
  List<String> get steps => [
        language,
        mode,
        playlist,
        if (editorServer != null && _playlistId != null) groups,
        look,
        if (!_basic) ...[
          profile,
          start,
          if (!prefs.sportsTabHidden && !viewers.active.isRestricted) sports,
        ],
        finish,
      ];

  /// The playlist this setup added, else the newest one.
  String? get _playlistId {
    final added = answers['playlistId'];
    if (added is String && playlists.profiles.any((p) => p.id == added)) {
      return added;
    }
    final all = playlists.profiles;
    return all.isEmpty ? null : all.last.id;
  }

  void _note() {
    notifyListeners();
    changed?.call();
  }

  // --------------------------------------------------------------- state

  @override
  Map<String, Object?> state() {
    final active = viewers.active;
    final shownLeagues = storage.getSportsLeagues() ?? kDefaultSportsLeagueIds;
    return {
      'tv': tvName(),
      'lang': prefs.language,
      'cur': current,
      if (busy != null) 'busy': busy,
      'steps': [
        for (final s in steps)
          {'i': s, if (_status[s] case final st?) 'st': st},
      ],
      'langs': [
        for (final (code, name) in SettingsCatalog.languages)
          [code, code == 'auto' ? tr('Automatic') : name],
      ],
      'mode': _basic ? 'basic' : 'advanced',
      'playlists': playlists.profiles.length,
      'look': {
        'tabs': prefs.mainTabs,
        'size': prefs.uiSize,
        'pal': prefs.palette.id,
        'pals': [
          for (final p in AppConstants.cyberpunkPalettes)
            [
              p.id,
              tr(p.label),
              _hex(p.primary.toARGB32()),
              _hex(p.secondary.toARGB32())
            ],
        ],
      },
      'profile': {
        'name': active.name,
        'pin': pin.isSet,
        'kids': viewers.profiles.any((p) => p.isRestricted),
      },
      'start': {
        'v': prefs.startSection,
        'all': [
          for (final (id, label) in prefs.availableStartSections)
            [id, tr(label)],
        ],
      },
      'sports': [
        for (final l in kSportsLeagues)
          [l.id, l.name, shownLeagues.contains(l.id)],
      ],
    };
  }

  static String _hex(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  // ----------------------------------------------------------------- ask

  @override
  Future<RemoteSetupAnswer> ask(RemoteSetupAsk ask) async {
    final step = ask.step;
    if (!labels.containsKey(step)) {
      return RemoteSetupAnswer(ask.q, ok: false);
    }
    if (ask.go) {
      if (current != step) {
        current = step;
        _note();
      }
      return RemoteSetupAnswer(ask.q, ok: true);
    }
    final v = ask.values;
    if (v['next'] == true) return _passed(ask);
    if (v['skip'] == true) {
      _status[step] = 'skip';
      debugPrint('PhoneSetup: $step skipped');
      _note();
      return RemoteSetupAnswer(ask.q, ok: true);
    }
    final ({bool ok, String? error, Map<String, Object?> extra}) r;
    try {
      r = await _apply(step, v);
    } catch (e) {
      debugPrint('PhoneSetup: $step failed (${e.runtimeType})');
      return RemoteSetupAnswer(ask.q,
          ok: false, error: tr('Something went wrong. Try again.'));
    }
    if (r.ok && _status[step] != 'done') {
      _status[step] = 'done';
      debugPrint('PhoneSetup: $step done');
    }
    _note();
    return RemoteSetupAnswer(ask.q, ok: r.ok, error: r.error, extra: r.extra);
  }

  /// Next on the phone: a step is done once the phone moves past it, its
  /// value changed or not (owner, box 1315: Next on the language already
  /// picked left it without its check mark). Finish is its own button, and
  /// the playlist step with no playlist is only left by Skip. Next on the
  /// groups is Done with groups (an Xtream catalog downloads then).
  Future<RemoteSetupAnswer> _passed(RemoteSetupAsk ask) async {
    final step = ask.step;
    var counts = step != finish && steps.contains(step);
    if (step == playlist && playlists.profiles.isEmpty) counts = false;
    if (counts && step == groups) {
      counts = (await _groups(const {'done': true})).ok;
    }
    if (counts && _status[step] != 'done') {
      _status[step] = 'done';
      debugPrint('PhoneSetup: $step done (Next)');
      _note();
    }
    return RemoteSetupAnswer(ask.q, ok: true);
  }

  static const _ok = (ok: true, error: null, extra: <String, Object?>{});
  static ({bool ok, String? error, Map<String, Object?> extra}) _no(
          String error) =>
      (ok: false, error: error, extra: const <String, Object?>{});

  Future<({bool ok, String? error, Map<String, Object?> extra})> _apply(
      String step, Map<String, Object?> v) async {
    switch (step) {
      case language:
        final code = v['lang'];
        if (code is! String ||
            !SettingsCatalog.languages.any((l) => l.$1 == code)) {
          return _no(tr('Something went wrong. Try again.'));
        }
        await prefs.setLanguage(code);
        return _ok;
      case mode:
        await prefs.setMinimalist(v['basic'] == true);
        return _ok;
      case playlist:
        return _addPlaylist(v);
      case groups:
        return _groups(v);
      case look:
        if (v['tabs'] case final String tabs
            when const ['column', 'pill', 'pill_auto'].contains(tabs)) {
          prefs.setMainTabs(tabs);
        }
        if (v['size'] case final String size
            when const ['compact', 'normal', 'large'].contains(size)) {
          prefs.setUiSize(size);
        }
        if (v['pal'] case final String id) {
          final p = AppConstants.cyberpunkPalettes
              .where((p) => p.id == id)
              .firstOrNull;
          if (p != null) prefs.setPalette(p);
        }
        return _ok;
      case profile:
        return _profile(v);
      case start:
        final section = v['section'];
        if (section is! String ||
            !prefs.availableStartSections.any((s) => s.$1 == section)) {
          return _no(tr('Something went wrong. Try again.'));
        }
        prefs.setStartSection(section);
        answers[WalkthroughAnswers.startSection] = section;
        return _ok;
      case sports:
        final on = v['on'];
        if (on is! List) return _no(tr('Something went wrong. Try again.'));
        final picked = {for (final id in on) '$id'};
        final before = storage.getSportsLeagues() ?? kDefaultSportsLeagueIds;
        final base = {for (final l in kSportsLeagues) l.id};
        final shown = [
          for (final l in kSportsLeagues)
            if (picked.contains(l.id)) l.id,
          // Leagues added from the bank stay as they were.
          for (final id in before)
            if (!base.contains(id)) id,
        ];
        if (shown.isEmpty) {
          return _no(tr('Pick at least one league.'));
        }
        await storage.setSportsLeagues(shown);
        return _ok;
      case finish:
        _status[finish] = 'done';
        if (!_done.isCompleted) _done.complete();
        return _ok;
    }
    return _no(tr('Something went wrong. Try again.'));
  }

  /// The walkthrough's Add Playlist, from the phone: Xtream or M3U, checked
  /// with the provider here; a refused login is told on the phone and
  /// nothing is saved (Add Playlist's rule: a failed add adds nothing).
  Future<({bool ok, String? error, Map<String, Object?> extra})> _addPlaylist(
      Map<String, Object?> v) async {
    String text(String k) => v[k] is String ? (v[k] as String).trim() : '';
    final kind = text('kind');
    final name = text('name');
    final epgTyped = text('epg');
    if (name.isEmpty) return _no(tr('Playlist name is required.'));
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final base = PlaylistProfile(
        id: id,
        name: name,
        mode: kind == 'm3u' ? 'm3u' : 'xtream',
        sortOrder: playlists.profiles.length,
        createdAt: DateTime.now());
    PlaylistProfile profile;
    String epgUrl;
    if (kind == 'm3u') {
      final url = text('url');
      if (url.isEmpty) return _no(tr('M3U playlist URL is required.'));
      epgUrl = epgTyped;
      profile =
          base.withLogin(name: name, mode: 'm3u', m3uUrl: url, epgUrl: epgUrl);
    } else {
      final server = XtreamHelper.normalizeServer(text('server'));
      final user = text('user');
      final pass = text('pass');
      if (server.isEmpty || user.isEmpty || pass.isEmpty) {
        return _no(tr('Server, username, and password are all required.'));
      }
      epgUrl = epgTyped.isNotEmpty
          ? epgTyped
          : XtreamHelper.buildEpgUrl(
              server: server, username: user, password: pass);
      profile = base.withLogin(
          name: name,
          mode: 'xtream',
          xtreamServer: server,
          xtreamUsername: user,
          xtreamPassword: pass,
          epgUrl: epgUrl);
    }
    busy = playlist;
    _note();
    try {
      await playlists.addPlaylist(profile);
      await playlists.loadPlaylist(id);
      final error = playlists.error;
      if (error != null) {
        debugPrint('PhoneSetup: the playlist was refused');
        await playlists.removePlaylist(id);
        return _no(error.replaceFirst('Exception: ', ''));
      }
    } catch (e) {
      debugPrint('PhoneSetup: the playlist failed (${e.runtimeType})');
      try {
        await playlists.removePlaylist(id);
      } catch (_) {}
      return _no(tr('Something went wrong. Try again.'));
    } finally {
      busy = null;
      _note();
    }
    answers['playlistId'] = id;
    if (epgUrl.isNotEmpty) {
      unawaited(epg.refresh(epgUrl,
          knownChannelIds: playlists.knownChannelIdsFor(id)));
    }
    // A new playlist = its groups to look at again.
    _status.remove(groups);
    _xtreamAdded = profile.isXtream;
    return (ok: true, error: null, extra: <String, Object?>{'name': name});
  }

  /// An Xtream playlist added here downloads its catalog once its groups
  /// are picked (Add Playlist's Choose Groups First, then Download).
  bool _xtreamAdded = false;

  /// The groups step: the playlist editor's own phone page (its Groups
  /// tab), its link handed over this session (no second QR); `done` marks
  /// it and lets the catalog download.
  Future<({bool ok, String? error, Map<String, Object?> extra})> _groups(
      Map<String, Object?> v) async {
    final id = _playlistId;
    final make = editorServer;
    if (id == null || make == null) {
      return _no(tr('Add a playlist first.'));
    }
    if (v['done'] == true) {
      if (_xtreamAdded) {
        _xtreamAdded = false;
        answers['groupsChosen'] = true;
        unawaited(playlists.warmAllCategories(id));
      }
      return _ok;
    }
    final server = _editor ??= make();
    _editorStarted ??= server.start();
    await _editorStarted;
    final url = server.qrUrlFor(playlistId: id, tab: 'groups', kind: 'tv');
    if (url == null) return _no(tr('Connect this TV to Wi-Fi first.'));
    // Opening the groups page isn't the step done.
    return (ok: false, error: null, extra: <String, Object?>{'url': url});
  }

  /// The profile in use's name, and a kids profile (its PIN typed on the
  /// phone: never on the TV).
  Future<({bool ok, String? error, Map<String, Object?> extra})> _profile(
      Map<String, Object?> v) async {
    final name = v['name'] is String ? (v['name'] as String).trim() : '';
    if (name.isEmpty) return _no(tr('Type a name.'));
    final kids = v['kids'];
    if (kids is Map) {
      final kidsName =
          kids['name'] is String ? (kids['name'] as String).trim() : '';
      if (kidsName.isEmpty) return _no(tr('Type a name.'));
      final code = kids['pin'] is String ? kids['pin'] as String : '';
      if (!RegExp(r'^\d{4}$').hasMatch(code)) {
        return _no(tr('The PIN is 4 digits.'));
      }
      if (pin.isSet) {
        if (!await pin.verify(code)) return _no(tr('Wrong PIN.'));
      } else {
        await pin.setPin(code);
      }
      await viewers.createProfile(
          name: kidsName,
          colorIndex: viewers.profiles.length % 8,
          isRestricted: true);
      debugPrint('PhoneSetup: a kids profile was added');
    }
    final active = viewers.active;
    if (name != active.name) await viewers.renameProfile(active.id, name);
    return _ok;
  }

  // ------------------------------------------------------------ sessions

  @override
  void phonesChanged(int open, {String? phone}) {
    phones = open;
    if (phone != null && phone.isNotEmpty) phoneName = phone;
    notifyListeners();
  }

  /// The setup screen closes: the groups page's server goes with it.
  Future<void> close() async {
    final editor = _editor;
    _editor = null;
    if (editor != null) {
      await editor.stop();
      editor.dispose();
    }
  }
}
