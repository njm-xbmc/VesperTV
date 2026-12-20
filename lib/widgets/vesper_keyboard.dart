// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/app_preferences.dart';
import '../services/device_defaults.dart';
import '../services/held_key_swallow.dart';
import '../services/vesper_ai/voice_input.dart';
import '../utils/desktop_platform.dart';
import '../utils/refined_finish.dart';

/// VesperTV's own on-screen keyboard for a TV box whose system keyboard
/// never gets the remote (Hisense U8QG Google TV, r/VesperTV 2026-12-10:
/// Gboard came up, "nothing moves on keyboard", Android sent the D-pad to
/// the app instead). Turned on in Settings > Backup & devices > Remote >
/// On-screen keyboard, or from the offer [TvTextFieldGate] makes when the
/// TV's keyboard is up and the remote's keys still reach the app.
///
/// It is a Flutter [TextInputControl]: while one is set, the field's input
/// connection tells Android "no keyboard" (`TextInputType.none`), the field
/// is a normal editable field (its cursor shows) and every key goes through
/// [TextInput.updateEditingValue], the same path as a real keyboard's
/// typing: input formatters, max length, `onChanged` and obscured text all
/// apply. Done runs the field's own action ([TextInputClient.performAction]:
/// `onSubmitted` / `onEditingComplete`).
///
/// The field keeps Flutter's focus the whole time (focus leaving it ends
/// typing, [TvTextFieldGate]); the remote's keys are taken first by an
/// early key handler: arrows move over the keys (explicit grid moves; a
/// new press at an edge wraps to the other side, a held arrow's repeats
/// stop at the edge), OK types. Back closes the keyboard and nothing
/// else. The panel is a small route of its own on top ([_KeyboardRoute],
/// no focus taken, the field keeps it), so a system Back (popRoute) pops
/// that route, never the page: Android 16 sends popRoute for the remote's
/// Back even when the app took the key (the emulator's Settings went back
/// to its categories, 2026-12-10), so the page's PopScope / AppExit would
/// have run on the press that closed the keyboard. The Back key itself is
/// taken here too (older Android sends nothing else), the rest of that
/// press is swallowed ([HeldKeySwallow]), and the route stays a moment
/// after it to catch Android 16's popRoute ([_guardAfterBack]). Either way
/// the connection closes ([hide]). The panel shows the field's text and cursor in its own line,
/// so it never matters what it covers.
///
/// Apple TV (Settings > Advanced > Device fixes > On-screen keyboard, owner
/// 2026-12-11: "I find the apple keyboard to be so bad"): no input
/// connection at all, so tvOS never brings up its full-screen keyboard. The
/// field stays read-only and the keyboard types into it directly
/// ([EditableTextState.userUpdateTextEditingValue]: formatters, max length
/// and `onChanged` apply the same) and runs its action
/// ([EditableTextState.performAction]); see [open]'s `field`.
class VesperKeyboard with TextInputControl {
  VesperKeyboard._(
      this._navigator, this._onDone, this._onBack, this._large, this._field);

  static VesperKeyboard? _current;

  /// The keyboard on screen now, if any.
  static VesperKeyboard? get current => _current;

  static bool get isOpen => _current != null;

  /// Counts every remote press the keyboard takes (arrows, OK, repeats), so
  /// a search can wait for the remote to rest, not only for the letters: the
  /// way to the next letter takes longer than a short wait, and a search
  /// that runs on the way stalls this keyboard (owner, 1261).
  static ValueListenable<int> get presses => _presses;
  static final _presses = ValueNotifier<int>(0);

  /// Tests: a remote press on the keyboard.
  @visibleForTesting
  static void debugPress() => _presses.value++;

  final NavigatorState _navigator;

  /// Settings > Appearance > Look > Interface size: Large = a little bigger
  /// keys and text (not a wider panel).
  final bool _large;

  /// Done pressed after the field's action: the gate ends typing when the
  /// action didn't (a real TV keyboard closes on its action key too).
  final VoidCallback _onDone;

  /// Back pressed: the gate ends typing (the field stays focused,
  /// read-only), nothing else happens on that press.
  final VoidCallback _onBack;

  _KeyboardRoute? _route;

  /// Apple TV: the read-only field typed into directly, no input
  /// connection ([open]).
  final EditableTextState? _field;

  /// After a Back key closed the keyboard, the route stays this long (or
  /// until the popRoute Android 16 sends for that same press pops it).
  static const _guardAfterBack = Duration(milliseconds: 700);

  /// The keyboard's route is on top of [route]'s page (the field's): that
  /// page isn't "current" meanwhile, but its field still types and takes
  /// focus back ([TvTextFieldGate]).
  static bool guards(ModalRoute<dynamic>? route) {
    for (final k in _guarding) {
      final r = k._route;
      if (r != null && r.isActive && r.navigator != null) return true;
    }
    return false;
  }

  static final _guarding = <VesperKeyboard>{};
  TextInputClient? _client;
  TextInputConfiguration _config = const TextInputConfiguration();
  TextEditingValue _value = TextEditingValue.empty;
  final _tick = ValueNotifier<int>(0);

  bool _symbols = false;
  _Shift _shift = _Shift.off;
  int _row = 1, _col = 0;

  /// The letter OK typed last on this press: a hold makes it a capital.
  String? _heldLetter;
  bool _closing = false;

  /// Keys held when the keyboard opened (the OK that opened it): the rest
  /// of that press, its repeats and release, types nothing.
  final Set<LogicalKeyboardKey> _openingKeys =
      Set.of(HardwareKeyboard.instance.logicalKeysPressed);

  /// Until the key event that opened it has gone through.
  bool _justOpened = true;

  /// The box can type by voice ([VoiceInput.available]: Android's speech
  /// recognizer, Google TV / Android TV with Google's app): the bottom row
  /// gets a microphone key ([_Kind.voice]). Never on Fire TV (Amazon gives
  /// apps no speech recognizer, its remote's microphone is Alexa's) nor on
  /// Apple TV (none on tvOS). A Fire Stick user asked for it (2026-12-14):
  /// the remote's voice button searched Amazon instead.
  bool _voice = false;

  /// Not for a password: what's said would show in the hint line.
  bool get _voiceKey => _voice && !_config.obscureText;

  /// Listening now (the microphone key pressed), and what's heard so far.
  StreamSubscription<VoiceEvent>? _listening;
  String _heard = '';

  /// Voice typing's word for the hint line: listening, or why it stopped.
  /// Null = the usual hint.
  String? _voiceNote;

  /// Sets VesperTV's keyboard as Flutter's text input control and shows its
  /// panel; call before the field opens its input connection (the gate
  /// turns read-only off right after), so Android is told "no keyboard".
  ///
  /// With [field] (Apple TV), nothing goes through Flutter's text input:
  /// the field stays read-only and gets every key from here.
  static VesperKeyboard open(BuildContext context,
      {required VoidCallback onDone,
      required VoidCallback onBack,
      EditableTextState? field}) {
    _current?._close();
    var large = false;
    try {
      large = Provider.of<AppPreferences>(context, listen: false).largeUi;
    } catch (_) {
      // No preferences above (a test page): normal size.
    }
    final keyboard = VesperKeyboard._(
        Navigator.of(context, rootNavigator: true),
        onDone,
        onBack,
        large,
        field);
    _current = keyboard;
    if (field != null) {
      keyboard._client = field;
      keyboard._config = _configOf(field.widget);
      keyboard._value = field.textEditingValue;
    } else {
      TextInput.setInputControl(keyboard);
    }
    keyboard._route = _KeyboardRoute(keyboard);
    keyboard._checkVoice();
    _guarding.add(keyboard);
    unawaited(keyboard._navigator.push(keyboard._route!));
    FocusManager.instance.addEarlyKeyEventHandler(keyboard._onKey);
    scheduleMicrotask(() => keyboard._justOpened = false);
    debugPrint('TextGate: VesperTV keyboard opened'
        '${field != null ? ' (no system keyboard)' : ''}');
    return keyboard;
  }

  /// What the field's input connection would have said: the action key,
  /// dots for a password.
  static TextInputConfiguration _configOf(EditableText w) =>
      TextInputConfiguration(
        inputType: w.keyboardType,
        obscureText: w.obscureText,
        inputAction: w.textInputAction ??
            (w.keyboardType == TextInputType.multiline
                ? TextInputAction.newline
                : TextInputAction.done),
      );

  /// Closes the panel now and gives typing back to the system's keyboard.
  static void closeNow() => _current?._close();

  void _close() {
    if (_closing) return;
    _closing = true;
    // Back (or the field going) ends voice typing too.
    unawaited(_listening?.cancel());
    _listening = null;
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    if (_current == this) _current = null;
    if (_field == null) TextInput.restorePlatformInputControl();
    _bump(force: true);
    if (_backAt != null &&
        DateTime.now().difference(_backAt!) < _guardAfterBack) {
      // Closed by the Back key: the route catches Android 16's popRoute
      // for that press, then goes.
      Timer(_guardAfterBack, _removeRoute);
    } else {
      _removeRoute();
    }
  }

  /// When the Back key closed it.
  DateTime? _backAt;

  void _removeRoute() {
    final route = _route;
    _route = null;
    _guarding.remove(this);
    if (route != null && route.isActive) {
      route.navigator?.removeRoute(route);
    }
  }

  /// The route was popped (a system Back): typing ends like with the key.
  void _popped() {
    _route = null;
    _guarding.remove(this);
    final byKey = _backAt != null &&
        DateTime.now().difference(_backAt!) < _guardAfterBack;
    if (!_closing && !byKey) {
      debugPrint('TextGate: VesperTV keyboard closed: Back (system)');
      _onBack();
    }
  }

  // ------------------------------------------------- TextInputControl

  @override
  void attach(TextInputClient client, TextInputConfiguration configuration) {
    _client = client;
    _config = configuration;
    _bump();
  }

  @override
  void detach(TextInputClient client) {
    if (_client == client) _client = null;
  }

  @override
  void updateConfig(TextInputConfiguration configuration) {
    _config = configuration;
    _bump();
  }

  @override
  void setEditingState(TextEditingValue value) {
    _value = value;
    _bump();
  }

  /// The connection closed (typing ended: Back, focus left, Done): the
  /// panel goes. Called while Flutter walks its controls, so later.
  @override
  void hide() => scheduleMicrotask(() {
        if (_client == null) _close();
      });

  void _bump({bool force = false}) {
    if (!_closing || force) _tick.value++;
  }

  // ------------------------------------------------------------ editing

  TextEditingValue get _now => _client?.currentTextEditingValue ?? _value;

  TextSelection _selectionOf(TextEditingValue v) => v.selection.isValid
      ? v.selection
      : TextSelection.collapsed(offset: v.text.length);

  void _send(TextEditingValue v) {
    if (_client == null) return;
    final field = _field;
    if (field != null) {
      if (!field.mounted) return;
      field.userUpdateTextEditingValue(v, SelectionChangedCause.keyboard);
      _value = field.textEditingValue;
      _bump();
      return;
    }
    TextInput.updateEditingValue(v);
    _value = _client?.currentTextEditingValue ?? v;
    _bump();
  }

  void _insert(String s) {
    final v = _now;
    final sel = _selectionOf(v);
    _send(TextEditingValue(
        text: v.text.replaceRange(sel.start, sel.end, s),
        selection: TextSelection.collapsed(offset: sel.start + s.length)));
  }

  void _backspace() {
    final v = _now;
    final sel = _selectionOf(v);
    if (!sel.isCollapsed) {
      _send(TextEditingValue(
          text: v.text.replaceRange(sel.start, sel.end, ''),
          selection: TextSelection.collapsed(offset: sel.start)));
      return;
    }
    if (sel.start == 0) return;
    // One whole character, emoji and accents included.
    final before = v.text.substring(0, sel.start).characters;
    final kept = before.skipLast(1).toString();
    _send(TextEditingValue(
        text: kept + v.text.substring(sel.start),
        selection: TextSelection.collapsed(offset: kept.length)));
  }

  void _moveCursor(int by) {
    final v = _now;
    final sel = _selectionOf(v);
    final at = (by < 0 ? sel.start : sel.end) + by;
    _send(v.copyWith(
        selection:
            TextSelection.collapsed(offset: at.clamp(0, v.text.length).toInt()),
        composing: TextRange.empty));
  }

  void _done() {
    final client = _client;
    final action = _config.inputAction;
    HeldKeySwallow.restOfPress(LogicalKeyboardKey.select);
    HeldKeySwallow.restOfPress(LogicalKeyboardKey.enter);
    // The panel off first: it is a route on top of the field's page, so a
    // field whose action closes its own page (Media Hub's Search panel:
    // `onSubmitted: (v) => Navigator.of(context).pop(v)`) popped the
    // keyboard instead, and the search never ran (owner, box 1323: worked
    // with Gboard, not with this keyboard). Not a pop: [_popped] (Back)
    // doesn't run.
    _removeRoute();
    client?.performAction(action);
    _onDone();
  }

  // ------------------------------------------------------------- layout

  List<List<_Key>> get _rows => _voiceKey
      ? (_symbols ? _symbolRowsVoice : _letterRowsVoice)
      : (_symbols ? _symbolRows : _letterRows);

  void _checkVoice() {
    // Fire TV: never, whatever a recognizer says (Settings tells why).
    if (DeviceDefaults.fingerprint.manufacturer.toLowerCase() == 'amazon') {
      return;
    }
    unawaited(VoiceInput.instance.available.then((ok) {
      if (!ok || _closing) return;
      _voice = true;
      _bump();
    }));
  }

  /// The microphone key: listens until a pause (or a second press), then
  /// types what was said at the cursor. Back closes the keyboard and stops.
  Future<void> _toggleVoice() async {
    if (_listening != null) {
      // Done talking: the words come.
      unawaited(VoiceInput.instance.stop());
      return;
    }
    if (!await VoiceInput.instance.ensurePermission()) {
      if (_closing) return;
      _voiceNote = tr(
          'VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.');
      _bump();
      return;
    }
    if (_closing || _listening != null) return;
    _heard = '';
    _voiceNote = tr('Listening...');
    debugPrint('TextGate: VesperTV keyboard listening');
    _listening = VoiceInput.instance.listen().listen((e) {
      if (_closing) return;
      switch (e.type) {
        case 'partial':
          _heard = e.text;
        case 'final':
          _heard = '';
          _typeSpoken(e.text);
        case 'error':
          _heard = '';
          debugPrint('TextGate: voice typing: ${e.code}');
          _voiceNote = switch (e.code) {
            'nomatch' => tr('I did not hear anything.'),
            'network' => tr('Voice needs the internet.'),
            'permission' => tr(
                'VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.'),
            'busy' => tr('The microphone is busy. Try again.'),
            _ => tr("Voice typing didn't work. Try again, or type."),
          };
        case 'end':
          _listening = null;
          _heard = '';
          if (_voiceNote == tr('Listening...')) _voiceNote = null;
        default:
          // The sound level: nothing on screen follows it.
          return;
      }
      _bump();
    });
    _bump();
  }

  /// What was said, at the cursor, a space before it after a word.
  void _typeSpoken(String spoken) {
    final words = spoken.trim();
    if (words.isEmpty) return;
    final v = _now;
    final before = v.text.substring(0, _selectionOf(v).start);
    _insert(before.isEmpty || before.endsWith(' ') ? words : ' $words');
  }

  _Key get _focused {
    final rows = _rows;
    _row = _row.clamp(0, rows.length - 1).toInt();
    _col = _col.clamp(0, rows[_row].length - 1).toInt();
    return rows[_row][_col];
  }

  bool get _upper => _shift != _Shift.off;

  double get _scale => _large ? 1.15 : 1.0;

  void _press(_Key k) {
    _heldLetter = null;
    switch (k.kind) {
      case _Kind.char:
        final letter = _isLetter(k.text);
        final s = letter && _upper ? k.text.toUpperCase() : k.text;
        _insert(s);
        if (letter) {
          _heldLetter = s;
          if (_shift == _Shift.once) _shift = _Shift.off;
        }
      case _Kind.text:
        _insert(k.text);
      case _Kind.space:
        _insert(' ');
      case _Kind.backspace:
        _backspace();
      case _Kind.left:
        _moveCursor(-1);
      case _Kind.right:
        _moveCursor(1);
      case _Kind.shift:
        _shift = switch (_shift) {
          _Shift.off => _Shift.once,
          _Shift.once => _Shift.locked,
          _Shift.locked => _Shift.off,
        };
      case _Kind.page:
        _symbols = !_symbols;
        _focused; // clamps the place to the new page
      case _Kind.done:
        _done();
        return;
      case _Kind.voice:
        unawaited(_toggleVoice());
        return;
    }
    _bump();
  }

  /// OK held: Backspace and the cursor keys repeat; a letter just typed
  /// becomes its capital once.
  void _repeat(_Key k) {
    switch (k.kind) {
      case _Kind.backspace:
        _backspace();
      case _Kind.left:
        _moveCursor(-1);
      case _Kind.right:
        _moveCursor(1);
      case _Kind.char:
        final typed = _heldLetter;
        _heldLetter = null;
        if (typed == null || typed.toUpperCase() == typed) return;
        _backspace();
        _insert(typed.toUpperCase());
      default:
        return;
    }
  }

  static bool _isLetter(String s) =>
      s.length == 1 && s.toUpperCase() != s.toLowerCase();

  /// Up / Down: the key of the next row nearest under the focused one's
  /// middle; Left / Right: the next key of the row. At an edge, [wrap]
  /// (a new press, owner 2026-12-10) goes round to the other side: the
  /// row's other end, the bottom / top row. A held arrow's repeats never
  /// wrap, so a hold stops at the edge instead of going round and round.
  void _move(TraversalDirection d, {bool wrap = false}) {
    final rows = _rows;
    _focused;
    switch (d) {
      case TraversalDirection.left:
        if (_col > 0) {
          _col--;
        } else if (wrap) {
          _col = rows[_row].length - 1;
        }
      case TraversalDirection.right:
        if (_col < rows[_row].length - 1) {
          _col++;
        } else if (wrap) {
          _col = 0;
        }
      case TraversalDirection.up:
      case TraversalDirection.down:
        var to = _row + (d == TraversalDirection.up ? -1 : 1);
        if (to < 0 || to >= rows.length) {
          if (!wrap) return;
          to = to < 0 ? rows.length - 1 : 0;
        }
        final mid = _middle(rows[_row], _col);
        var best = 0;
        var bestGap = double.infinity;
        for (var i = 0; i < rows[to].length; i++) {
          final gap = (_middle(rows[to], i) - mid).abs();
          if (gap < bestGap - 1e-9) {
            best = i;
            bestGap = gap;
          }
        }
        _row = to;
        _col = best;
    }
    _bump();
  }

  static double _middle(List<_Key> row, int index) {
    final total = row.fold<double>(0, (a, k) => a + k.flex);
    var start = 0.0;
    for (var i = 0; i < index; i++) {
      start += row[i].flex;
    }
    return (start + row[index].flex / 2) / total;
  }

  static final _arrows = {
    LogicalKeyboardKey.arrowUp: TraversalDirection.up,
    LogicalKeyboardKey.arrowDown: TraversalDirection.down,
    LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
    LogicalKeyboardKey.arrowRight: TraversalDirection.right,
  };

  static bool _isBack(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.goBack ||
      key == LogicalKeyboardKey.escape ||
      key == LogicalKeyboardKey.browserBack;

  static bool _isOk(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.select ||
      key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter ||
      key == LogicalKeyboardKey.gameButtonA;

  /// Runs before the focus tree: the field (and the screen's own arrow
  /// handling) never see the keys the keyboard takes. Back and the
  /// remote's other keys go on as usual (number keys type through the
  /// field's connection).
  KeyEventResult _onKey(KeyEvent event) {
    if (_closing) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (_openingKeys.contains(key)) {
      if (event is! KeyRepeatEvent) _openingKeys.remove(key);
      // The very press that opened it, on its way past the early handlers
      // (Apple TV: the field is already there to type into).
      if (event is! KeyDownEvent || _justOpened) return KeyEventResult.handled;
      // A new press of that key (its release was lost): an ordinary one.
    }
    if (_isBack(key)) {
      if (event is KeyDownEvent) {
        _backAt = DateTime.now();
        HeldKeySwallow.restOfPress(key);
        debugPrint('TextGate: VesperTV keyboard closed: Back');
        _onBack();
      }
      return KeyEventResult.handled;
    }
    final arrow = _arrows[key];
    if (arrow != null) {
      if (event is! KeyUpEvent) {
        _presses.value++;
        _move(arrow, wrap: event is KeyDownEvent && !_swipeGoesOn(arrow));
      }
      return KeyEventResult.handled;
    }
    if (!_isOk(key)) return KeyEventResult.ignored;
    if (event is! KeyUpEvent) _presses.value++;
    if (event is KeyDownEvent) {
      _press(_focused);
    } else if (event is KeyRepeatEvent) {
      _repeat(_focused);
    }
    return KeyEventResult.handled;
  }

  /// Apple TV: a swipe on the Siri Remote's touch surface comes as a run
  /// of separate arrow presses (the engine makes one per stretch of the
  /// pad), so a press that follows the last one in the same direction
  /// within [swipeGap] is the same swipe going on: it stops at the edge
  /// like a held arrow, and only a new swipe or click wraps round. Android
  /// keeps its rule (every new press wraps).
  bool _swipeGoesOn(TraversalDirection arrow) {
    if (!(debugSwipeArrows ?? isAppleTv)) return false;
    final now = debugNow();
    final last = _lastArrowAt;
    final same = _lastArrow == arrow;
    _lastArrow = arrow;
    _lastArrowAt = now;
    return same && last != null && now.difference(last) < swipeGap;
  }

  TraversalDirection? _lastArrow;
  DateTime? _lastArrowAt;

  /// Longer than the engine's gap between the arrows of one swipe and its
  /// auto-repeat (80-110 ms, [AppleTvRemote]), shorter than two deliberate
  /// swipes.
  static const swipeGap = Duration(milliseconds: 250);

  /// Tests: Apple TV's swipe rule ([_swipeGoesOn]) on or off.
  @visibleForTesting
  static bool? debugSwipeArrows;

  /// Tests: the clock [_swipeGoesOn] reads.
  @visibleForTesting
  static DateTime Function() debugNow = DateTime.now;

  /// Tests: puts the remote on the key typing [name] (a character, a
  /// quick key's text) or named by its kind (shift, page, space,
  /// backspace, left, right, done) on the page shown.
  @visibleForTesting
  bool debugFocus(String name) {
    final rows = _rows;
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final k = rows[r][c];
        final match = (k.kind == _Kind.char || k.kind == _Kind.text)
            ? k.text == name
            : k.kind.name == name;
        if (match) {
          _row = r;
          _col = c;
          _bump();
          return true;
        }
      }
    }
    return false;
  }

  /// Tests: where the remote is (row, column).
  @visibleForTesting
  (int, int) get debugPlace => (_row, _col);

  /// Tests: the text the keyboard's own line shows.
  @visibleForTesting
  String get debugShownText =>
      _config.obscureText ? '•' * _now.text.characters.length : _now.text;

  // ------------------------------------------------------------- panel

  Widget _buildPanel(BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: _tick,
      builder: (context, _, __) =>
          _closing ? const SizedBox.shrink() : _KeyboardPanel(keyboard: this));
}

enum _Shift { off, once, locked }

enum _Kind {
  char,
  text,
  space,
  backspace,
  left,
  right,
  shift,
  page,
  done,
  voice
}

class _Key {
  const _Key.char(this.text)
      : kind = _Kind.char,
        flex = 1,
        label = null;
  const _Key.text(this.text, {this.flex = 1.25})
      : kind = _Kind.text,
        label = null;
  const _Key(this.kind, {this.flex = 1, this.label}) : text = '';

  final _Kind kind;
  final String text;
  final double flex;
  final String? label;
}

List<_Key> _chars(String s) => [for (final c in s.split('')) _Key.char(c)];

const _bottomFlex = 1.25;

List<_Key> _bottomRow(bool symbols, {bool voice = false}) => [
      _Key(_Kind.page, flex: _bottomFlex, label: symbols ? 'ABC' : '?123'),
      const _Key.text('.com'),
      const _Key.text('http://', flex: 1.5),
      const _Key.text('https://', flex: 1.5),
      if (voice) const _Key(_Kind.voice, flex: 0.75),
      _Key(_Kind.space, flex: voice ? 1.25 : 1.75),
      const _Key(_Kind.left, flex: 0.75),
      const _Key(_Kind.right, flex: 0.75),
      const _Key(_Kind.done, flex: 1.25),
    ];

final _letterRows = <List<_Key>>[
  _chars('1234567890'),
  _chars('qwertyuiop'),
  [..._chars('asdfghjkl'), const _Key(_Kind.backspace)],
  [const _Key(_Kind.shift), ..._chars('zxcvbnm'), ..._chars('.@')],
  _bottomRow(false),
];

final _symbolRows = <List<_Key>>[
  _chars('1234567890'),
  _chars('@.-_/:?=&%'),
  [..._chars('#!+*\$,;()'), const _Key(_Kind.backspace)],
  _chars('~\'"[]{}<>|'),
  _bottomRow(true),
];

/// The same pages with the microphone key ([VesperKeyboard._voiceKey]).
final _letterRowsVoice = <List<_Key>>[
  ..._letterRows.take(_letterRows.length - 1),
  _bottomRow(false, voice: true),
];

final _symbolRowsVoice = <List<_Key>>[
  ..._symbolRows.take(_symbolRows.length - 1),
  _bottomRow(true, voice: true),
];

class _KeyboardPanel extends StatelessWidget {
  const _KeyboardPanel({required this.keyboard});

  final VesperKeyboard keyboard;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final s = keyboard._scale;
    final width = _KeyboardPanel.widthFor(media.size.width, s);
    final scheme = Theme.of(context).colorScheme;
    final rows = keyboard._rows;
    final focused = keyboard._focused;
    return Positioned(
      left: (media.size.width - width) / 2,
      width: width,
      // Apple TV: inside tvOS's safe area (60 pt at the bottom = 30 on
      // the app's 960x540 canvas, which reports no padding: TvCanvas).
      bottom: (isAppleTv ? 30 : 10) + media.padding.bottom,
      child: Material(
        type: MaterialType.transparency,
        // Its own sizes: the TV's text scale (or Large) already chose them.
        child: MediaQuery.withNoTextScaling(
            child: Container(
          padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
          decoration: BoxDecoration(
            color: const Color(0xFF141418),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white24),
            boxShadow: GlassBlur.shadows(const [
              BoxShadow(color: Colors.black54, blurRadius: 24),
            ]),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _TypedLine(keyboard: keyboard, accent: scheme.primary),
            const SizedBox(height: 5),
            for (var r = 0; r < rows.length; r++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: Row(children: [
                  for (var c = 0; c < rows[r].length; c++)
                    Expanded(
                      flex: (rows[r][c].flex * 100).round(),
                      child: _KeyCap(
                        keyboard: keyboard,
                        k: rows[r][c],
                        focused: identical(rows[r][c], focused) &&
                            r == keyboard._row &&
                            c == keyboard._col,
                        accent: scheme.primary,
                      ),
                    ),
                ]),
              ),
            const SizedBox(height: 4),
            Text(
                keyboard._voiceNote ??
                    tr('OK types · hold OK: capital · Back closes'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: keyboard._voiceNote != null
                        ? scheme.primary
                        : Colors.white54,
                    fontSize: 11 * s)),
          ]),
        )),
      ),
    );
  }

  /// About 55 % of a TV's width (owner, Homatics 1260: the first panel,
  /// 960 wide, "takes up the whole screen"), never wider than the screen.
  static double widthFor(double screen, double scale) =>
      ((screen * 0.55).clamp(460.0, 620.0) * scale)
          .clamp(0.0, screen - 24)
          .toDouble();
}

/// The field's text as the keyboard sees it, with its cursor: the panel
/// may cover the field itself. A password shows dots.
class _TypedLine extends StatelessWidget {
  const _TypedLine({required this.keyboard, required this.accent});

  final VesperKeyboard keyboard;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final v = keyboard._now;
    final text =
        keyboard._config.obscureText ? '•' * v.text.characters.length : v.text;
    final sel = keyboard._selectionOf(v);
    // Where the cursor sits in what's shown (dots: one per character).
    var at = sel.extentOffset.clamp(0, v.text.length).toInt();
    if (keyboard._config.obscureText) {
      at = v.text.substring(0, at).characters.length;
    }
    final s = keyboard._scale;
    final style = TextStyle(color: Colors.white, fontSize: 16 * s);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
      ),
      child: Text.rich(
        TextSpan(style: style, children: [
          TextSpan(text: text.substring(0, at)),
          WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Container(width: 2, height: 18 * s, color: accent)),
          // Voice typing: what's heard so far, typed once it's final.
          if (keyboard._heard.isNotEmpty)
            TextSpan(
                text: keyboard._heard,
                style: const TextStyle(
                    color: Colors.white54, fontStyle: FontStyle.italic)),
          TextSpan(text: text.substring(at)),
        ]),
        maxLines: 1,
        overflow: TextOverflow.fade,
        softWrap: false,
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap({
    required this.keyboard,
    required this.k,
    required this.focused,
    required this.accent,
  });

  final VesperKeyboard keyboard;
  final _Key k;
  final bool focused;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final upper = keyboard._upper;
    final s = keyboard._scale;
    final quick = TextStyle(fontSize: 13 * s);
    final shiftOn = k.kind == _Kind.shift && keyboard._shift != _Shift.off;
    final listening = k.kind == _Kind.voice && keyboard._listening != null;
    final Widget face = switch (k.kind) {
      _Kind.char => Text(
          VesperKeyboard._isLetter(k.text) && upper
              ? k.text.toUpperCase()
              : k.text,
          style: TextStyle(fontSize: 16 * s)),
      _Kind.text =>
        FittedBox(fit: BoxFit.scaleDown, child: Text(k.text, style: quick)),
      _Kind.page => FittedBox(
          fit: BoxFit.scaleDown, child: Text(k.label ?? '', style: quick)),
      _Kind.space => Icon(Icons.space_bar, size: 18 * s),
      _Kind.backspace => Icon(Icons.backspace_outlined, size: 16 * s),
      _Kind.left => Icon(Icons.chevron_left, size: 20 * s),
      _Kind.right => Icon(Icons.chevron_right, size: 20 * s),
      _Kind.shift => Icon(
          keyboard._shift == _Shift.locked
              ? Icons.keyboard_capslock
              : Icons.arrow_upward,
          size: 16 * s),
      _Kind.done => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(_doneLabel(keyboard._config.inputAction), style: quick)),
      _Kind.voice => Icon(listening ? Icons.mic : Icons.mic_none, size: 18 * s),
    };
    final fg = focused ? Colors.black : Colors.white;
    return Container(
      height: 31 * s,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: focused
            ? accent
            : listening
                ? Colors.redAccent.withValues(alpha: 0.55)
                : shiftOn || k.kind == _Kind.done
                    ? accent.withValues(alpha: 0.28)
                    : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: focused ? Colors.white : Colors.transparent, width: 1.5),
      ),
      child: IconTheme(
        data: IconThemeData(color: fg),
        child: DefaultTextStyle.merge(
          style: TextStyle(
              color: fg,
              fontWeight: focused ? FontWeight.w700 : FontWeight.w500),
          child: face,
        ),
      ),
    );
  }

  static String _doneLabel(TextInputAction action) => switch (action) {
        TextInputAction.next => tr('Next'),
        TextInputAction.search => tr('Search'),
        TextInputAction.go => tr('Go'),
        TextInputAction.send => tr('Send'),
        _ => tr('Done'),
      };
}

/// The keyboard's panel as a route over the page: a system Back pops it
/// (and only it). No barrier colour, no focus taken (the field keeps it),
/// no animation.
class _KeyboardRoute extends PopupRoute<void> {
  _KeyboardRoute(this.keyboard) : super(requestFocus: false);

  final VesperKeyboard keyboard;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) =>
      Stack(children: [keyboard._buildPanel(context)]);

  @override
  bool didPop(void result) {
    final popped = super.didPop(result);
    keyboard._popped();
    return popped;
  }
}
