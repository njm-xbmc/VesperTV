import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../b2b/b2b_panel.dart';
import '../utils/constants.dart';
import 'app_update_service.dart';
import 'external_player.dart';
import 'storage_service.dart';

/// What a remote button can do (Settings > Backup & devices > Remote
/// buttons). [label] is an English UI string: tr() it where it shows,
/// except Sports Trak (a brand).
class RemoteAction {
  const RemoteAction(this.id, this.label, this.icon, this.group, {this.help});

  /// Stored; never rename one.
  final String id;
  final String label;
  final IconData icon;
  final RemoteActionGroup group;

  /// Where it works, when not everywhere (English UI string).
  final String? help;

  static const all = <RemoteAction>[
    RemoteAction('play_pause', 'Play / Pause', Icons.play_arrow_outlined,
        RemoteActionGroup.playback),
    RemoteAction('stop', 'Stop playback', Icons.stop_outlined,
        RemoteActionGroup.playback),
    RemoteAction('full_screen', 'Full screen on the playing channel',
        Icons.fullscreen, RemoteActionGroup.playback),
    RemoteAction('last_channel', 'Previous channel', Icons.history,
        RemoteActionGroup.playback),
    RemoteAction('channel_up', 'Channel up', Icons.keyboard_arrow_up,
        RemoteActionGroup.playback,
        help: 'In the full-screen player'),
    RemoteAction('channel_down', 'Channel down', Icons.keyboard_arrow_down,
        RemoteActionGroup.playback,
        help: 'In the full-screen player'),
    RemoteAction(
        'info', 'Channel info', Icons.info_outline, RemoteActionGroup.playback,
        help: 'In the full-screen player'),
    // The player's own FF / RW keys: longer steps the more you press, and
    // back into catch-up on a live channel (owner, 2026-11-12: the box's
    // YouTube / Prime buttons as FF / RW).
    RemoteAction('rewind', 'Rewind', Icons.fast_rewind_outlined,
        RemoteActionGroup.playback,
        help: 'In the full-screen player'),
    RemoteAction('fast_forward', 'Fast forward', Icons.fast_forward_outlined,
        RemoteActionGroup.playback,
        help: 'In the full-screen player'),
    RemoteAction(
        'favourites', 'Favourites', Icons.star_outline, RemoteActionGroup.open),
    RemoteAction('guide', 'Live guide', Icons.view_list_outlined,
        RemoteActionGroup.open),
    RemoteAction(
        'multiview', 'Multiview', Icons.grid_view, RemoteActionGroup.open),
    RemoteAction('sports', AppConstants.sportsTabName,
        Icons.sports_score_outlined, RemoteActionGroup.open),
    RemoteAction('hub', 'Media Hub', Icons.video_library_outlined,
        RemoteActionGroup.open),
    RemoteAction('search', 'Search', Icons.search, RemoteActionGroup.open),
    RemoteAction(
        'vesper', 'Vesper AI', Icons.auto_awesome, RemoteActionGroup.open),
    RemoteAction('home', 'Home', Icons.home_outlined, RemoteActionGroup.open),
    RemoteAction('settings', 'Settings', Icons.settings_outlined,
        RemoteActionGroup.open),
    RemoteAction('audio_next', 'Next audio track', Icons.audiotrack_outlined,
        RemoteActionGroup.player),
    RemoteAction('subtitles', 'Subtitles on / off',
        Icons.closed_caption_outlined, RemoteActionGroup.player),
    RemoteAction(
        'picture', 'Picture mode', Icons.aspect_ratio, RemoteActionGroup.player,
        help: 'In the full-screen player'),
    RemoteAction('record', 'Record this channel',
        Icons.fiber_manual_record_outlined, RemoteActionGroup.player),
  ];

  static RemoteAction? byId(String? id) =>
      id == null ? null : all.where((a) => a.id == id).firstOrNull;
}

enum RemoteActionGroup {
  playback('Playback'),
  open('Open'),
  player('Player options');

  const RemoteActionGroup(this.label);

  /// English UI string.
  final String label;
}

/// One learned button: what a short press and a hold do (null = nothing).
@immutable
class RemoteBinding {
  const RemoteBinding({required this.keyId, this.short, this.hold});

  /// [LogicalKeyboardKey.keyId]; an Android key Flutter has no name for is
  /// 0x11 << 32 | keycode (the Homatics' YouTube / Netflix buttons).
  final int keyId;
  final String? short;
  final String? hold;

  RemoteBinding copyWith(
          {String? short,
          String? hold,
          bool clearShort = false,
          bool clearHold = false}) =>
      RemoteBinding(
          keyId: keyId,
          short: clearShort ? null : (short ?? this.short),
          hold: clearHold ? null : (hold ?? this.hold));

  bool get isEmpty => short == null && hold == null;

  Map<String, Object?> toJson() => {
        if (short != null) 's': short,
        if (hold != null) 'h': hold,
      };

  static RemoteBinding? fromJson(String key, Object? json) {
    final id = int.tryParse(key);
    if (id == null || json is! Map) return null;
    String? action(Object? v) =>
        v is String && RemoteAction.byId(v) != null ? v : null;
    final b = RemoteBinding(
        keyId: id, short: action(json['s']), hold: action(json['h']));
    return b.isEmpty ? null : b;
  }
}

/// The full-screen player's arrows on a live channel with nothing on
/// screen (owner, 2026-11-11: some want the side drawer on Right).
enum PlayerArrow {
  left('Left', 'panel'),
  // Hold Right = the Sources drawer (owner, 2026-11-30: "Hold right should
  // open the source menu directly - right drawer-").
  right('Right', 'last', 'opt:live_sources'),
  up('Up', 'channel_up'),
  down('Down', 'channel_down');

  const PlayerArrow(this.label, this.defaultAction,
      [this.defaultHoldAction = defaultHold]);

  /// English UI string.
  final String label;
  final String defaultAction;

  /// What holding this arrow does until the viewer picks something else.
  final String defaultHoldAction;

  /// Holding the arrow ~0.5 s: `none` = nothing, the arrow acts at once
  /// (owner, 2026-11-21: Left = guide, hold Left = side drawer). Stored as
  /// `<name>Hold`; only a choice other than [defaultHoldAction] is saved.
  static const defaultHold = 'none';
  String get holdKey => '${name}Hold';

  /// The choices, in order: id + English UI label.
  static const actions = <(String, String)>[
    ('panel', 'Side drawer'),
    // The side drawer on its Favourites tab: the viewer's favourite
    // channels and what's on, without the guide (Thefibertek, Discord
    // 2026-12-05: "Press the right button and it open Favorites group").
    ('favourites', 'Favourites'),
    ('last', 'Last channel'),
    ('channel_up', 'Channel up'),
    ('channel_down', 'Channel down'),
    ('bar', 'Player bar'),
    // What Back does: the guide, then Left / Back again = the groups, the
    // tabs (uzumaki, Fire TV, Discord 2026-11-21).
    ('back', 'Back to the guide'),
    // A tile of the player's options row, pressed as OK on it would
    // (owner, 2026-11-23: hold Right = Sources). `opt:` + the tile's id
    // (player_controls.dart / player_screen.dart: ids are saved, never
    // rename). A tile the channel doesn't have does nothing.
    ('opt:live_sources', 'Sources'),
    // The game's stats full screen, while the channel shows a game Sports
    // Trak knows (Kal-el23, Discord, 2026-12-05).
    ('opt:game_stats', 'Game stats'),
    ('opt:episodes', 'Episodes'),
    ('opt:audio', 'Audio track'),
    ('opt:subtitles', 'Subtitles'),
    ('opt:audio_sync', 'Audio sync'),
    // Shown while subtitles are on or the title has a delay.
    ('opt:subtitle_sync', 'Subtitle sync'),
    ('opt:skip_step', 'Skip buttons'),
    // Movies, episodes, recordings and catch-up only.
    ('opt:speed', 'Speed'),
    ('opt:recall', 'Recall — go back to a recent channel'),
    ('opt:start_over', 'Watch from the start'),
    ('opt:reload', 'Reload channel'),
    ('opt:buffer', 'Live buffer'),
    ('opt:stream_info', 'Stream info'),
    ('opt:data_overlay', 'Show / hide the Data pool overlay'),
    ('opt:picture', 'Picture'),
    ('opt:multiview', 'Open in Multiview'),
    ('opt:search', 'Search'),
    // Android: this stream in the viewer's other player app (the tile
    // shows once a Player app is chosen: ExternalPlayer.inUse).
    ('opt:external_player', 'Open in external player'),
    ('none', 'Nothing'),
  ];

  /// Whether Settings offers [id] on this device: the External player
  /// tile is Android's only.
  static bool offered(String id) =>
      id != 'opt:external_player' || ExternalPlayer.onAndroid();

  /// The options-row tile [action] presses (`opt:<id>`), or null.
  static String? optionTileOf(String action) =>
      action.startsWith('opt:') ? action.substring(4) : null;
}

/// The full-screen player while it is open ([RemoteButtons.player]): the
/// actions that only make sense there go to its own handlers.
abstract interface class RemotePlayerTarget {
  void lastChannel();
  void zap(int step);

  /// [step] 1 = fast forward, -1 = rewind (the remote's FF / RW keys).
  void skip(int step);
  void showInfo();

  /// The options row (the remote's Down twice; Vesper Remote's Options).
  void showOptions();
  void cycleFit();
  void openMultiview();
  void close();
}

/// Runs an action (the app root's, it knows the navigator and players).
typedef RemoteActionRunner = Future<void> Function(String action);

/// Remote buttons the viewer assigned to VesperTV actions, while the app is
/// open (no accessibility service: nothing outside the app). Learn mode:
/// Settings waits for a button ([learning]); a button that never reaches
/// the app is kept by the device.
///
/// A HardwareKeyboard handler can't stop the focused widget from also
/// getting the key (Flutter hands it to both), so this is a
/// [FocusManager.addEarlyKeyEventHandler]: called before the focus tree,
/// and a handled key never reaches it. A button set here does only what it
/// was set to (the player's own CH+ zap doesn't run on top of it). OK,
/// Back and the arrows are never taken.
///
/// A short press fires on the key going down when the button has no hold
/// action; with one, it fires on release unless a key repeat (the remote
/// held, like [HoldToActivate]) fired the hold action first.
class RemoteButtons {
  RemoteButtons._();

  static final instance = RemoteButtons._();

  StorageService? _storage;
  RemoteActionRunner? runner;

  /// False while the splash or Who's watching shows: keys pass through.
  bool Function() isActive = () => true;

  /// Set by Settings while it waits for "press your remote's button": key
  /// downs that aren't navigation come here first and are taken. Android:
  /// the box's own buttons are taken for it too ([RemoteKeys]).
  void Function(KeyDownEvent event)? get learning => _learning;
  set learning(void Function(KeyDownEvent event)? value) {
    if ((value == null) != (_learning == null)) {
      unawaited(RemoteKeys._call('setLearning', value != null));
    }
    _learning = value;
  }

  void Function(KeyDownEvent event)? _learning;

  /// Set while a full-screen player is open (the newest one).
  final _players = <RemotePlayerTarget>[];
  RemotePlayerTarget? get player => _players.lastOrNull;
  void registerPlayer(RemotePlayerTarget p) => _players.add(p);
  void unregisterPlayer(RemotePlayerTarget p) => _players.remove(p);

  /// Set by Home while its mini player is shown: gets Play/Pause and Stop
  /// actions first (the remote's own Play/Pause turns the mini player off
  /// there, it doesn't pause it). Returns true when it handled the action.
  bool Function(String action)? home;

  /// Bumped on every save (Settings rebuilds from it).
  final changes = ValueNotifier<int>(0);

  bool _installed = false;

  void attach(StorageService storage) {
    _storage = storage;
    _load();
  }

  /// Once, at the app root.
  void install() {
    if (_installed) return;
    _installed = true;
    FocusManager.instance.addEarlyKeyEventHandler((event) =>
        handle(event) ? KeyEventResult.handled : KeyEventResult.ignored);
  }

  // ------------------------------------------------------------- storage

  int _cacheGen = -1;
  Map<int, RemoteBinding> _bindings = const {};
  Map<PlayerArrow, String> _arrows = const {};
  Map<PlayerArrow, String> _holds = const {};

  void _load() {
    final storage = _storage;
    if (storage == null) return;
    if (_cacheGen == storage.viewerGeneration) return;
    _cacheGen = storage.viewerGeneration;
    _bindings = decodeBindings(storage.getRemoteButtons());
    _arrows = decodeArrows(storage.getPlayerArrows());
    _holds = decodeArrowHolds(storage.getPlayerArrows());
    RemoteKeys._take(_bindings.keys);
  }

  static Map<int, RemoteBinding> decodeBindings(String? json) {
    if (json == null || json.isEmpty) return const {};
    try {
      final map = jsonDecode(json);
      if (map is! Map) return const {};
      return {
        for (final e in map.entries)
          if (RemoteBinding.fromJson('${e.key}', e.value) case final b?)
            b.keyId: b,
      };
    } catch (_) {
      return const {};
    }
  }

  static Map<PlayerArrow, String> decodeArrows(String? json) {
    if (json == null || json.isEmpty) return const {};
    try {
      final map = jsonDecode(json);
      if (map is! Map) return const {};
      final ids = {for (final a in PlayerArrow.actions) a.$1};
      return {
        for (final arrow in PlayerArrow.values)
          if (map[arrow.name] case final String v when ids.contains(v))
            arrow: v,
      };
    } catch (_) {
      return const {};
    }
  }

  /// The hold actions, from the same JSON as [decodeArrows] (`leftHold`...;
  /// older versions ignore those keys).
  static Map<PlayerArrow, String> decodeArrowHolds(String? json) {
    if (json == null || json.isEmpty) return const {};
    try {
      final map = jsonDecode(json);
      if (map is! Map) return const {};
      final ids = {for (final a in PlayerArrow.actions) a.$1};
      return {
        for (final arrow in PlayerArrow.values)
          if (map[arrow.holdKey] case final String v when ids.contains(v))
            arrow: v,
      };
    } catch (_) {
      return const {};
    }
  }

  /// The current viewer's buttons, in the order they were learned.
  List<RemoteBinding> get bindings {
    _load();
    return _bindings.values.toList();
  }

  RemoteBinding? bindingFor(int keyId) {
    _load();
    return _bindings[keyId];
  }

  Future<void> saveBinding(RemoteBinding binding) async {
    _load();
    final next = Map<int, RemoteBinding>.of(_bindings);
    if (binding.isEmpty) {
      next.remove(binding.keyId);
    } else {
      next[binding.keyId] = binding;
    }
    await _saveBindings(next);
  }

  Future<void> forget(int keyId) async {
    _load();
    final next = Map<int, RemoteBinding>.of(_bindings)..remove(keyId);
    await _saveBindings(next);
  }

  Future<void> _saveBindings(Map<int, RemoteBinding> next) async {
    _bindings = next;
    RemoteKeys._take(next.keys);
    await _storage?.setRemoteButtons(next.isEmpty
        ? null
        : jsonEncode({for (final b in next.values) '${b.keyId}': b.toJson()}));
    changes.value++;
  }

  /// What [arrow] does in the full-screen player on a live channel.
  String arrowAction(PlayerArrow arrow) {
    _load();
    return _arrows[arrow] ?? arrow.defaultAction;
  }

  Future<void> setArrow(PlayerArrow arrow, String action) async {
    _load();
    final next = Map<PlayerArrow, String>.of(_arrows);
    if (action == arrow.defaultAction) {
      next.remove(arrow);
    } else {
      next[arrow] = action;
    }
    _arrows = next;
    await _saveArrows();
  }

  /// What holding [arrow] does ('none' = nothing: the arrow acts at once,
  /// as before; set, its normal action waits for the release).
  String arrowHold(PlayerArrow arrow) {
    _load();
    return _holds[arrow] ?? arrow.defaultHoldAction;
  }

  Future<void> setArrowHold(PlayerArrow arrow, String action) async {
    _load();
    final next = Map<PlayerArrow, String>.of(_holds);
    if (action == arrow.defaultHoldAction) {
      next.remove(arrow);
    } else {
      next[arrow] = action;
    }
    _holds = next;
    await _saveArrows();
  }

  Future<void> _saveArrows() async {
    final json = {
      for (final e in _arrows.entries) e.key.name: e.value,
      for (final e in _holds.entries) e.key.holdKey: e.value,
    };
    await _storage?.setPlayerArrows(json.isEmpty ? null : jsonEncode(json));
    changes.value++;
  }

  bool get isCustomised {
    _load();
    return _bindings.isNotEmpty || _arrows.isNotEmpty || _holds.isNotEmpty;
  }

  Future<void> reset() async {
    _bindings = const {};
    RemoteKeys._take(const []);
    _arrows = const {};
    _holds = const {};
    await _storage?.setRemoteButtons(null);
    await _storage?.setPlayerArrows(null);
    changes.value++;
  }

  // ---------------------------------------------------------------- keys

  /// Keys that only move around / go back: never learned or taken.
  static bool isNavigation(KeyEvent event) {
    final k = event.logicalKey;
    return k == LogicalKeyboardKey.arrowUp ||
        k == LogicalKeyboardKey.arrowDown ||
        k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight ||
        k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.gameButtonA ||
        k == LogicalKeyboardKey.escape ||
        k == LogicalKeyboardKey.goBack ||
        k == LogicalKeyboardKey.browserBack;
  }

  /// Names for the usual remote keys (English UI strings; [describe]).
  static final _names = <LogicalKeyboardKey, String>{
    LogicalKeyboardKey.channelUp: 'CH+',
    LogicalKeyboardKey.channelDown: 'CH-',
    LogicalKeyboardKey.mediaPlayPause: 'Play / Pause',
    LogicalKeyboardKey.mediaPlay: 'Play',
    LogicalKeyboardKey.mediaPause: 'Pause',
    LogicalKeyboardKey.mediaStop: 'Stop',
    LogicalKeyboardKey.mediaRecord: 'Record',
    LogicalKeyboardKey.mediaFastForward: 'Fast forward',
    LogicalKeyboardKey.mediaRewind: 'Rewind',
    LogicalKeyboardKey.mediaTrackNext: 'Next',
    LogicalKeyboardKey.mediaTrackPrevious: 'Previous',
    LogicalKeyboardKey.mediaLast: 'Last',
    LogicalKeyboardKey.guide: 'Guide',
    LogicalKeyboardKey.info: 'Info',
    LogicalKeyboardKey.browserFavorites: 'Bookmark',
    LogicalKeyboardKey.browserSearch: 'Search',
    LogicalKeyboardKey.launchAssistant: 'Assistant',
    LogicalKeyboardKey.colorF0Red: 'Red',
    LogicalKeyboardKey.colorF1Green: 'Green',
    LogicalKeyboardKey.colorF2Yellow: 'Yellow',
    LogicalKeyboardKey.colorF3Blue: 'Blue',
    LogicalKeyboardKey.closedCaptionToggle: 'Subtitles',
    LogicalKeyboardKey.tvInput: 'Input',
    LogicalKeyboardKey.settings: 'Settings',
    LogicalKeyboardKey.dvr: 'DVR',
  };

  /// A button's name in Settings: (English UI string to tr(), or null)
  /// and the text to show when there's none (a key label, "Button 172").
  static (String?, String) describe(int keyId) {
    final key = LogicalKeyboardKey.findKeyByKeyId(keyId);
    if (key != null) {
      final name = _names[key];
      if (name != null) return (name, name);
      final label = key.keyLabel.trim();
      if (label.isNotEmpty) return (null, label);
    }
    // Android keys Flutter has no name for: 0x11 << 32 | keycode.
    if (keyId >> 32 == 0x11) return (null, '#${keyId & 0xffffffff}');
    return (null, '#0x${keyId.toRadixString(16)}');
  }

  /// True when a learned button takes [event] (the Guide / voice keys'
  /// own handlers leave it alone then).
  bool owns(KeyEvent event) {
    if (!isActive() || isNavigation(event)) return false;
    return bindingFor(event.logicalKey.keyId) != null;
  }

  /// Physical keys held now that this took on the way down: their repeats
  /// and release are taken too. Value = the binding (null = learned /
  /// swallowed), and whether the hold already fired.
  final _held = <PhysicalKeyboardKey, _Held>{};

  /// Visible for tests: true = taken (the focused widget never sees it).
  @visibleForTesting
  bool handle(KeyEvent event) {
    // A profile switch: the new viewer's buttons go to RemoteKeys on the
    // first key (an arrow, usually) instead of whenever one is learned.
    _load();
    final physical = event.physicalKey;
    if (event is KeyUpEvent) {
      final held = _held.remove(physical);
      if (held == null) return false;
      final b = held.binding;
      if (b != null && !held.fired && b.hold != null && b.short != null) {
        _run(b.short!);
      }
      return true;
    }
    if (event is KeyRepeatEvent) {
      final held = _held[physical];
      if (held == null) return false;
      final b = held.binding;
      if (b != null && !held.fired && b.hold != null) {
        held.fired = true;
        _run(b.hold!);
      }
      return true;
    }
    if (event is! KeyDownEvent || isNavigation(event)) return false;
    final learn = learning;
    if (learn != null) {
      _held[physical] = _Held(null)..fired = true;
      learn(event);
      return true;
    }
    if (!isActive()) return false;
    final b = bindingFor(event.logicalKey.keyId);
    if (b == null || _typing) return false;
    final held = _Held(b);
    _held[physical] = held;
    if (b.hold == null) {
      held.fired = true;
      _run(b.short!);
    }
    return true;
  }

  /// A text field has the cursor: a keyboard's keys stay letters.
  static bool get _typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  void _run(String action) {
    final run = runner;
    debugPrint('RemoteButtons: $action');
    if (run != null) unawaited(run(action));
  }
}

/// Android: buttons the box keeps for itself (the Homatics' TV, YouTube,
/// Prime, app button and Settings never reach an app). The "VesperTV remote
/// buttons" add-on (a separate small app since 2026-11-24: Play Protect
/// blocks a sideloaded app that declares an accessibility service, so
/// VesperTV can't carry it) has an accessibility service the viewer turns on
/// in Android's settings. It sees them first and, while VesperTV is on
/// screen, hands it the Guide key, the learned buttons ([_take], by Android
/// key code) and any button while Settings waits for one (RemoteKeysLink.kt).
class RemoteKeys {
  RemoteKeys._();

  static const _channel = MethodChannel('vespertv/remote_keys');

  /// Tests stand in for Android (the add-on's state, Open by itself).
  @visibleForTesting
  static bool? debugSupported;

  static Future<T?> _call<T>(String method, [Object? arguments]) async {
    if (!(debugSupported ?? Platform.isAndroid)) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } catch (_) {
      return null;
    }
  }

  static List<int> _taken = const [];

  static void _take(Iterable<int> keyIds) {
    final codes = {for (final id in keyIds) ...androidKeyCodes(id)}.toList()
      ..sort();
    if (listEquals(codes, _taken)) return;
    _taken = codes;
    unawaited(_call('setTaken', codes));
  }

  static final Map<int, List<int>> _androidCodes = () {
    final out = <int, List<int>>{};
    kAndroidToLogicalKey
        .forEach((code, key) => (out[key.keyId] ??= <int>[]).add(code));
    return out;
  }();

  /// The Android key codes behind a learned [LogicalKeyboardKey.keyId]: an
  /// Android key Flutter has no name for carries its code.
  static List<int> androidKeyCodes(int keyId) {
    if (keyId & LogicalKeyboardKey.planeMask ==
        LogicalKeyboardKey.androidPlane) {
      return [keyId & LogicalKeyboardKey.valueMask];
    }
    return _androidCodes[keyId] ?? const [];
  }

  /// Where the add-on downloads from: small, signed with VesperTV's key,
  /// served by the site (docs/addons/), never attached to a GitHub release
  /// (the updater installs a release's first .apk).
  static String get addonUrl => B2BPanel.site('addons/VesperTV-remote-buttons.apk',
      'https://vespertv.app/addons/VesperTV-remote-buttons.apk');

  /// Null off Android. installed = the add-on is on this device; enabled =
  /// switched on in Android's settings; connected = running (on but not
  /// running: Android blocked it); version = its versionCode (2+ opens
  /// VesperTV by itself, `AutoStart`), 0 when unknown.
  static Future<({bool installed, bool enabled, bool connected, int version})?>
      status() async {
    final map = await _call<Map<Object?, Object?>>('status');
    if (map == null) return null;
    return (
      installed: map['installed'] == true,
      enabled: map['enabled'] == true,
      connected: map['connected'] == true,
      version: (map['version'] as num?)?.toInt() ?? 0,
    );
  }

  /// Open by itself's last decisions in the add-on (version 3+: "12-03
  /// 18:11:39 woke up: opened VesperTV (front ...)"), oldest first; empty
  /// when the add-on is older, not linked or off Android. For Send log.
  static Future<List<String>> addonNotes() async {
    final list = await _call<List<Object?>>('addonNotes');
    return [for (final n in list ?? const <Object?>[]) '$n'];
  }

  /// Downloads the add-on and hands it to Android's installer, like Check for
  /// Updates does with VesperTV itself (Settings > Remote buttons, and Open by
  /// itself, which needs version 2). [AddonInstall.needsPermission]: Android
  /// must allow VesperTV to install apps first (this opens that page).
  static Future<AddonInstall> installAddon() => installAddonFrom(addonUrl);

  /// Downloads an add-on APK from [url] and hands it to Android's installer
  /// (also the Sports helper's, `SportsHelper.install`).
  static Future<AddonInstall> installAddonFrom(String url) async {
    final updates = AppUpdateService();
    if (!await updates.canRequestInstalls()) {
      await updates.requestInstallPermission();
      return AddonInstall.needsPermission;
    }
    try {
      final head =
          await http.head(Uri.parse(url)).timeout(const Duration(seconds: 15));
      final size = int.tryParse(head.headers['content-length'] ?? '') ?? 0;
      if (head.statusCode != 200 || size <= 0) return AddonInstall.failed;
      final file = await updates.downloadUpdate(url, expectedSizeBytes: size);
      try {
        await updates.installApkSession(file.path);
      } catch (e) {
        // A box whose installer refuses sessions: the old hand-off (the
        // add-on may then need Allow restricted settings).
        debugPrint(
            'RemoteKeys: session install refused ($e), handing the file over');
        await updates.installApk(file.path);
      }
      return AddonInstall.started;
    } catch (_) {
      return AddonInstall.failed;
    }
  }

  static Future<bool> openSettings() async =>
      await _call<bool>('openSettings') ?? false;

  static Future<bool> openAppInfo() async =>
      await _call<bool>('openAppInfo') ?? false;
}

/// [RemoteKeys.installAddon]'s outcome.
enum AddonInstall { needsPermission, started, failed }

class _Held {
  _Held(this.binding);
  final RemoteBinding? binding;
  bool fired = false;
}
