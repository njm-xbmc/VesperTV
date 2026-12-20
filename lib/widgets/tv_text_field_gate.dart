import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/app_preferences.dart';
import '../services/device_defaults.dart';
import '../services/held_key_swallow.dart';
import '../services/vesper_ai/voice_input.dart';
import '../l10n/l10n.dart';
import '../utils/desktop_platform.dart';
import '../utils/reveal_on_screen.dart';
import 'glass_menu.dart';
import 'vesper_keyboard.dart';

/// The ring a gated field with its own borderless outline shows while the
/// remote is on it (`InputDecoration.focusedBorder`; Search's look): with
/// `BorderSide.none` as `border`, Flutter draws no focus look at all.
/// Null while not [readOnly] (typing, or not a TV box).
OutlineInputBorder? gatedFieldRing(BuildContext context, bool readOnly,
        {double radius = 30}) =>
    readOnly
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary, width: 2),
          )
        : null;

/// "Press OK to type" for a text field on a TV box (remote, no touch).
///
/// A plain `TextField` raises the system keyboard the moment it *gains*
/// focus, so D-pad focus could never pass over one: on a Fire Stick the
/// keyboard took over the remote as soon as focus landed, and Back closing
/// it cleared Flutter's focus (nothing focused, remote "stuck"); a TCL
/// Android TV keyboard came up unusable on the Search screen (user reports,
/// 2026-10-19). Here the field is `readOnly` (no input connection, no
/// keyboard) until OK/Select is pressed on it; leaving the field closes it
/// again. If the keyboard closing left nothing focused, focus goes back to
/// the field so the remote keeps working. Phones and Windows get the plain
/// field ([builder] with `readOnly: false`).
///
/// The [builder] must pass `readOnly` and [focusNode] to its `TextField`.
/// While editing, arrows belong to the field/IME. A disappearing keyboard
/// inset, focus loss, or Back delivered to the app ends editing. Overlay
/// keyboards may consume the first Back without reporting dismissal; another
/// Back then returns the field to navigation without closing its page.
/// A [FocusNode] created and disposed with this widget, for a
/// [TvTextFieldGate] in a dialog or a picker that has no node of its own:
/// `FocusNodeOwner(builder: (_, node) => TvTextFieldGate(focusNode: node, …))`.
class FocusNodeOwner extends StatefulWidget {
  const FocusNodeOwner({super.key, required this.builder});

  final Widget Function(BuildContext context, FocusNode node) builder;

  @override
  State<FocusNodeOwner> createState() => _FocusNodeOwnerState();
}

class _FocusNodeOwnerState extends State<FocusNodeOwner> {
  final _node = FocusNode(debugLabel: 'gated-text-field');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _node);
}

class TvTextFieldGate extends StatefulWidget {
  const TvTextFieldGate({
    super.key,
    required this.focusNode,
    required this.builder,
    this.onTypingEnded,
  });

  final FocusNode focusNode;
  final Widget Function(BuildContext context, bool readOnly) builder;

  /// TV: the keyboard closed (its action key, Back, or Down after a Back it
  /// never told the app about) with the remote still on the field, for a
  /// page that moves on to its results. Not when focus went elsewhere.
  final VoidCallback? onTypingEnded;

  static final _editors = <FocusNode, _TvTextFieldGateState>{};

  /// Screen-level shortcuts must leave arrows with an actively edited field.
  /// Never on Apple TV ([_fullScreenKeyboard]): an arrow only reaches the app
  /// once its keyboard is gone. Screens ask this from their own key handlers,
  /// some of which run before the gate's ([_TvTextFieldGateState._onKey]
  /// ends typing): Add Playlist's fields, the Multiview picker, channel
  /// linking, EPG matching. So the first Down after the keyboard is theirs.
  /// VesperTV's keyboard on Apple TV is the app's own: while it's up the
  /// field is editing there too, so those handlers leave its arrows alone.
  static bool isEditing(FocusNode? node) {
    final gate = _editors[node];
    if (gate == null || !gate._typing) return false;
    return !_fullScreenKeyboard || gate._own != null;
  }

  /// Apple TV: the system keyboard is a full-screen page that has the remote
  /// to itself, and Menu closes it without telling the app (no inset, no
  /// Back, the input connection stays open). So an arrow that reaches the
  /// field means that keyboard is gone: typing ends and the arrow moves
  /// focus. Before this, Down moved the field's cursor: Search's results
  /// could never be reached (Mycue66), and Add Playlist's Xtream fields
  /// needed Menu before Down (cleverclogs17), TestFlight 954, 2026-11-22.
  /// Not on Android: Gboard and other overlay keyboards forward cursor
  /// arrows while they are up.
  @visibleForTesting
  static bool? debugFullScreenKeyboard;

  static bool get _fullScreenKeyboard => debugFullScreenKeyboard ?? isAppleTv;

  /// Whether Android shows the on-screen keyboard now; null = can't tell
  /// (before Android 11, or no answer). See [_TvTextFieldGateState._onKey].
  static Future<bool?> _keyboardShown() async {
    final fake = debugKeyboardShown;
    if (fake != null) return fake();
    try {
      return await const MethodChannel('com.nox.nox_iptv/device_type')
          .invokeMethod<bool>('keyboardShown');
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static Future<bool?> Function()? debugKeyboardShown;

  @visibleForTesting
  static bool? debugFireOs;

  /// Keys from the remote that reached a typing field while Android said
  /// its keyboard was up ([_TvTextFieldGateState._noteStuckKey]).
  static final _stuckKeys = <DateTime>[];

  /// The offer of VesperTV's keyboard is on its way or on screen, or the TV
  /// keyboard wouldn't close for it: not again this app run. An answer is
  /// remembered on the device ([AppPreferences.tvKeyboardAsked]).
  static bool _offerDone = false;

  /// Keys in the TV keyboard's first moments after OK reach the app before
  /// its window has the remote: they say nothing about it.
  static const openingGrace = Duration(milliseconds: 1500);

  /// A press this soon after the same key's release is the remote
  /// repeating it (a hold sent as presses, or a stuck key), not a new press.
  static const burstGap = Duration(milliseconds: 300);

  /// The offer waits for this long without any key from the remote.
  static const offerQuiet = Duration(milliseconds: 800);

  /// The offer closes by itself (= Keep) when nothing answers it: a remote
  /// that can't reach it is never left on it.
  static const offerTimeout = Duration(seconds: 30);

  @visibleForTesting
  static void debugResetOffer() {
    _stuckKeys.clear();
    _offerDone = false;
  }

  /// Closes [node]'s keyboard and leaves the field focused, read-only (a
  /// search key with nothing to move on to).
  static void stopEditing(FocusNode node) => _editors[node]?._stopTyping();

  /// Opens [node]'s keyboard as OK would (a page meant for typing: Movies'
  /// / TV Shows' own search). Call it after the field's first frame.
  static void startEditing(FocusNode node) => _editors[node]?._startTyping();

  @override
  State<TvTextFieldGate> createState() => _TvTextFieldGateState();
}

/// Navigation shortcuts yield to text editing, including zero-inset TV IMEs.
class TvNavigationActivator extends SingleActivator {
  const TvNavigationActivator(super.trigger);

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) =>
      !TvTextFieldGate.isEditing(FocusManager.instance.primaryFocus) &&
      super.accepts(event, state);
}

class _TvTextFieldGateState extends State<TvTextFieldGate>
    with WidgetsBindingObserver {
  bool _typing = false;

  /// The keyboard took screen space while typing (it reports an inset).
  bool _keyboardShown = false;

  bool get _foreground =>
      WidgetsBinding.instance.lifecycleState == null ||
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  bool get _canRecover {
    if (!mounted || !_foreground) return false;
    final route = ModalRoute.of(context);
    // VesperTV's keyboard is a route over the page (VesperKeyboard).
    return route == null || route.isCurrent || VesperKeyboard.guards(route);
  }

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
    TvTextFieldGate._editors[widget.focusNode] = this;
    HardwareKeyboard.instance.addHandler(_onKey);
    WidgetsBinding.instance.addObserver(this);
  }

  /// The keyboard closed (Back on it) while typing: back to read-only, so
  /// the input connection closes and the D-pad moves focus again. Google
  /// TV (Chromecast): with the connection left open, Gboard kept taking the
  /// arrows as cursor moves and the remote could not leave the field (user
  /// report, 1.0.51). Only when the keyboard reported an inset: Fire OS
  /// draws its own over the app and keeps its existing handling.
  @override
  void didChangeMetrics() {
    if (!_typing || !mounted) return;
    final view = View.maybeOf(context);
    if (view == null) return;
    final inset = view.viewInsets.bottom;
    if (inset > 0) {
      _keyboardShown = true;
      return;
    }
    if (!_keyboardShown) return;
    _keyboardShown = false;
    setState(() => _typing = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_canRecover) return;
      final now = FocusManager.instance.primaryFocus;
      if (now == null || now is FocusScopeNode) {
        widget.focusNode.requestFocus();
      }
    });
  }

  @override
  void didUpdateWidget(TvTextFieldGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      if (TvTextFieldGate._editors[oldWidget.focusNode] == this) {
        TvTextFieldGate._editors.remove(oldWidget.focusNode);
      }
      TvTextFieldGate._editors[widget.focusNode] = this;
      _rehide?.cancel();
      _typing = false;
      _keyboardShown = false;
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _rehide?.cancel();
    _opening?.cancel();
    _offerQuiet?.cancel();
    for (final timer in _justReleased.values) {
      timer.cancel();
    }
    widget.focusNode.removeListener(_onFocus);
    if (TvTextFieldGate._editors[widget.focusNode] == this) {
      TvTextFieldGate._editors.remove(widget.focusNode);
    }
    HardwareKeyboard.instance.removeHandler(_onKey);
    WidgetsBinding.instance.removeObserver(this);
    if (_own != null && VesperKeyboard.current == _own) {
      VesperKeyboard.closeNow();
    }
    _own = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _rehide?.cancel();
    if (_typing) _log('$state while typing');
    // Inactive can mean that the TV keyboard owns the window. Only an actual
    // background transition ends typing; never steal focus from that IME.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _keyboardShown = false;
      // Apple TV: the keyboard, and Siri dictation into it (hold the Siri
      // button), are system pages. Ending typing here closes the input
      // connection under them, which would close the keyboard at once: the
      // likely cause of "voice search shuts it down immediately"
      // (cleverclogs17, TestFlight 954; the TextGate lines in Send log tell).
      // The next arrow or Menu ends typing there anyway.
      // VesperTV's keyboard there is the app's own: typing ends as elsewhere.
      if (TvTextFieldGate._fullScreenKeyboard && _own == null) return;
      if (_typing && mounted) setState(() => _typing = false);
    }
  }

  /// Apple TV keyboard trace for Send log (`TextGate:` lines).
  void _log(String what) {
    if (TvTextFieldGate._fullScreenKeyboard) debugPrint('TextGate: $what');
  }

  void _stopTyping() {
    if (!_typing) return;
    _keyboardShown = false;
    _rehide?.cancel();
    setState(() => _typing = false);
    if (_canRecover && !_ownDirect) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      if (!_isFireOs) _hideAgainLater();
    }
  }

  /// An arrow reached the field while typing with a keyboard that reported
  /// no size: if Android says no keyboard is up, typing ends and the arrow
  /// moves focus (the arrow itself already went to the field's cursor).
  Future<void> _checkClosed(TraversalDirection arrow) async {
    final shown = await TvTextFieldGate._keyboardShown();
    if (shown != false || !_typing || !_canRecover) return;
    if (!widget.focusNode.hasPrimaryFocus) return;
    debugPrint('TextGate: keyboard closed without telling the app, '
        'typing ended: ${arrow.name}');
    _keyboardGone(arrow);
  }

  /// Apple TV: the full-screen keyboard closed without a word to the app.
  /// Read-only again closes the input connection (EditableText), so OK
  /// reopens the keyboard as usual; [direction] then moves focus unless the
  /// screen's own handling already did.
  void _keyboardGone(TraversalDirection direction) {
    _log('typing ended: ${direction.name}');
    _keyboardShown = false;
    _rehide?.cancel();
    final toResults = widget.onTypingEnded != null;
    // Another arrow moves on by itself; Down is the page's to answer.
    _endedByArrow = direction != TraversalDirection.down;
    setState(() => _typing = false);
    if (toResults && !_endedByArrow) return;
    _move(direction);
  }

  /// The next field never opens its keyboard by itself, even after the
  /// keyboard's Next: Fire OS reports Back on its keyboard as that same
  /// Next, and keeping the keyboard up across fields made Back walk from
  /// field to field with the keyboard reopening each time (Fire Stick 4K
  /// Max, 2026-10-19). One more OK per field, never stuck.
  void _onFocus() {
    if (widget.focusNode.hasFocus) {
      _revealWhole();
      return;
    }
    if (!_typing) return;
    _log('typing ended: focus left');
    _keyboardShown = false;
    setState(() => _typing = false);
    if (!_isFireOs && _canRecover) _hideAgainLater();
    // Fire OS: Back on its keyboard drops Flutter's focus altogether.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_canRecover) return;
      final now = FocusManager.instance.primaryFocus;
      if (now == null || now is FocusScopeNode) {
        widget.focusNode.requestFocus();
      }
    });
  }

  /// The field shows whole when focus comes to it, label and border too:
  /// the remote's traversal reveals only its line of text, so a field
  /// reached with Down stayed cut at a scrolling panel's lower edge
  /// (Settings > Debrid accounts, owner, 2026-12-05).
  void _revealWhole() {
    if (!mounted || !context.read<AppPreferences>().isTelevision) return;
    revealOnScreenSoon(context, whileFocused: widget.focusNode);
  }

  /// A raw handler, not a `Focus.onKeyEvent`: it runs before anything in
  /// the field's own subtree can claim the key.
  bool _onKey(KeyEvent event) {
    final burst = _noteBurst(event);
    if (event is! KeyDownEvent || !widget.focusNode.hasFocus) return false;
    if (!_canRecover) return false;
    if (!context.read<AppPreferences>().isTelevision) return false;
    final key = event.logicalKey;
    final ok = key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.gameButtonA;
    // VesperTV's keyboard takes the remote's keys itself (VesperKeyboard).
    if (_typing && _own != null) return false;
    if (_typing) {
      final arrow = _arrows[key];
      if ((arrow != null || ok) && !burst) _noteStuckKey();
      if (arrow != null) {
        // Apple TV: the keyboard is gone ([TvTextFieldGate._fullScreenKeyboard]).
        // Typing ends here, before the screen's own shortcuts see this arrow
        // ([TvNavigationActivator]), and [_move] covers screens without them.
        if (TvTextFieldGate._fullScreenKeyboard) {
          _keyboardGone(arrow);
        } else if (!_keyboardShown && !_isFireOs) {
          // Elsewhere IMEs may forward cursor arrows while visible (including
          // overlay Gboard with no inset): an arrow is not evidence of
          // dismissal by itself, so Android is asked. A floating keyboard
          // that reported no size (Google TV's Gboard) closes on Back
          // without a word to the app: typing went on and Down only moved
          // the cursor, V-Musik's suggestions were out of reach (onn box,
          // 2026-12-05; reproduced on the Android TV emulator). Fire OS
          // keeps its own handling (Back drops Flutter's focus).
          unawaited(_checkClosed(arrow));
        }
        return false;
      }
      // Keyboard dismissed but the field kept focus (Formuler): OK raises
      // it again. Only the remote's own OK key: Fire OS turns Back on its
      // keyboard into a numpadEnter, which must not reopen it.
      if (!ok) return false;
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
      return true;
    }
    if (!ok &&
        key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter) {
      return false;
    }
    if (!ok && _ownKeyboardOn) {
      final closed = _ownClosedAt;
      if (closed != null &&
          DateTime.now().difference(closed) < const Duration(seconds: 2)) {
        return false;
      }
    }
    _startTyping();
    return true;
  }

  /// readOnly -> false while focused opens the input connection and shows
  /// the keyboard (EditableText.didUpdateWidget). With VesperTV's keyboard
  /// on, it is set as the text input control first, so that connection
  /// tells Android "no keyboard" and VesperTV's shows instead.
  void _startTyping() {
    _rehide?.cancel();
    // Stuck keys count within one typing session only.
    TvTextFieldGate._stuckKeys.clear();
    _opening?.cancel();
    _opening = Timer(TvTextFieldGate.openingGrace, () {});
    _textAtStart = _fieldText;
    // Apple TV: VesperTV's keyboard types into the read-only field itself,
    // so no input connection opens and tvOS's keyboard never comes up.
    final field = TvTextFieldGate._fullScreenKeyboard ? _editable : null;
    if (_ownKeyboardOn &&
        (!TvTextFieldGate._fullScreenKeyboard || field != null)) {
      _ownDirect = field != null;
      _own = VesperKeyboard.open(context, onDone: _ownDone, field: field,
          onBack: () {
        if (_typing && mounted) _stopTyping();
      });
      _keyboardShown = false;
    } else {
      _ownDirect = false;
      _keyboardShown = (View.maybeOf(context)?.viewInsets.bottom ?? 0) > 0;
    }
    _log('typing');
    setState(() => _typing = true);
  }

  /// VesperTV's keyboard while it's up (this field's typing).
  VesperKeyboard? _own;

  /// Apple TV: [_own] types into the field directly, which stays read-only
  /// (no input connection, so no tvOS keyboard).
  bool _ownDirect = false;

  EditableTextState? get _editable =>
      widget.focusNode.context?.findAncestorStateOfType<EditableTextState>();

  /// When VesperTV's keyboard last closed: an Enter right after (Fire OS
  /// sends a numpadEnter when its keyboard closes; a remote's held key) is
  /// not a new OK, so it doesn't reopen it.
  DateTime? _ownClosedAt;

  /// Settings > Advanced > Device fixes > On-screen keyboard: VesperTV's
  /// keyboard. Android TV boxes, and Apple TV since 2026-12-11 (owner: "I
  /// find the apple keyboard to be so bad"; there it never opens an input
  /// connection, [_startTyping]).
  bool get _ownKeyboardOn => context.read<AppPreferences>().tvKeyboard;

  /// Done on VesperTV's keyboard after the field's own action: like the
  /// TV keyboard's action key, the keyboard closes (unless the action
  /// moved focus on, which already ended typing).
  ///
  /// After the frame: the action's own focus change (Done unfocuses, Next
  /// moves on) lands first, and [_onFocus] then ends typing and puts focus
  /// back on the field when nothing has it. Ending typing first left that
  /// unfocus with nothing focused (the remote stuck).
  void _ownDone() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_typing || !mounted) return;
      _stopTyping();
      if (_canRecover) {
        final now = FocusManager.instance.primaryFocus;
        if (now == null || now is FocusScopeNode) {
          widget.focusNode.requestFocus();
        }
      }
    });
  }

  /// Typing ended: VesperTV's keyboard goes with the input connection
  /// ([VesperKeyboard.hide]); this closes it in any case.
  void _ownGone() {
    final own = _own;
    _own = null;
    _ownClosedAt = DateTime.now();
    if (own != null && VesperKeyboard.current == own) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (VesperKeyboard.current == own && !_typing) {
          VesperKeyboard.closeNow();
        }
      });
    }
  }

  /// The TV's keyboard is up and the remote's keys still reach the app:
  /// that keyboard isn't getting the remote (Hisense U8QG Google TV,
  /// r/VesperTV 2026-12-10: Gboard up, "nothing moves on keyboard").
  /// Twice within 10 s = VesperTV's keyboard is offered. An inset says the
  /// keyboard is up; else Android is asked (null = can't tell = nothing).
  /// Never on Fire OS: Back on its keyboard arrives as arrows and
  /// numpadEnter. Nothing else changes for these keys.
  ///
  /// Only separate presses count: not a held key's repeats, not a press
  /// right after the same key's release ([TvTextFieldGate.burstGap]: a hold
  /// some remotes send as presses, or a stuck key), not one in the TV
  /// keyboard's first moments ([TvTextFieldGate.openingGrace]). An offer
  /// that opened in the middle of a stuck Left, with Gboard still up, left
  /// the remote with nothing to choose (Evilmaggot, onn 4K Pro, 2026-12-14:
  /// unplugged twice).
  void _noteStuckKey() {
    if (TvTextFieldGate._offerDone ||
        TvTextFieldGate._fullScreenKeyboard ||
        _isFireOs ||
        _own != null ||
        _offerQuiet != null ||
        (_opening?.isActive ?? false)) {
      return;
    }
    final prefs = context.read<AppPreferences>();
    if (prefs.tvKeyboard || prefs.tvKeyboardAsked) return;
    final at = DateTime.now();
    if (_keyboardShown) {
      _countStuck(at);
    } else {
      unawaited(TvTextFieldGate._keyboardShown().then((shown) {
        if (shown == true) _countStuck(at);
      }));
    }
  }

  /// The field's text when typing started: a keyboard that changed it
  /// works (one that forwards cursor arrows to the app is not stuck).
  String? _textAtStart;

  String? get _fieldText => _editable?.textEditingValue.text;

  void _countStuck(DateTime at) {
    if (!_typing || !_canRecover || TvTextFieldGate._offerDone) return;
    if (_fieldText != _textAtStart) {
      TvTextFieldGate._stuckKeys.clear();
      return;
    }
    final keys = TvTextFieldGate._stuckKeys
      ..removeWhere((t) => at.difference(t) > const Duration(seconds: 10))
      ..add(at);
    if (keys.length < 2) return;
    debugPrint('TextGate: TV keyboard not taking the remote '
        '(${keys.length} keys reached the app while it was up)');
    keys.clear();
    _offerWhenQuiet();
  }

  /// Releases of the remote's keys a moment ago ([TvTextFieldGate.burstGap]).
  final _justReleased = <LogicalKeyboardKey, Timer>{};

  /// The TV keyboard's first moments ([TvTextFieldGate.openingGrace]).
  Timer? _opening;

  /// An offer waiting for a quiet remote ([TvTextFieldGate.offerQuiet]).
  Timer? _offerQuiet;

  /// Every key event, before anything else: whether this one is the remote
  /// repeating a key (a repeat, or a press right after the same key's
  /// release). A waiting offer waits again on any key, and is dropped by a
  /// repeated one: a held or stuck key isn't the TV keyboard's fault.
  bool _noteBurst(KeyEvent event) {
    final key = event.logicalKey;
    final tracked = _arrows.containsKey(key) ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.gameButtonA;
    var burst = event is KeyRepeatEvent;
    if (tracked) {
      if (event is KeyDownEvent) {
        final released = _justReleased.remove(key);
        burst = released?.isActive ?? false;
        released?.cancel();
      } else if (event is KeyUpEvent) {
        _justReleased.remove(key)?.cancel();
        _justReleased[key] = Timer(TvTextFieldGate.burstGap, () {});
      }
    }
    if (_offerQuiet != null) {
      if (burst && tracked) {
        debugPrint("TextGate: no offer of VesperTV's keyboard: "
            '${_arrows[key]?.name ?? 'OK'} keeps coming (a held or stuck key)');
        _offerQuiet!.cancel();
        _offerQuiet = null;
        TvTextFieldGate._stuckKeys.clear();
      } else {
        _waitForQuiet();
      }
    }
    return burst;
  }

  void _offerWhenQuiet() {
    if (_offerQuiet != null || TvTextFieldGate._offerDone) return;
    _waitForQuiet();
  }

  void _waitForQuiet() {
    _offerQuiet?.cancel();
    _offerQuiet = Timer(TvTextFieldGate.offerQuiet, () {
      _offerQuiet = null;
      if (!mounted || !_typing || !_canRecover) return;
      unawaited(_offerOwnKeyboard());
    });
  }

  /// No TV keyboard on screen: no inset, and Android doesn't say it's up.
  Future<bool> _tvKeyboardGone() async {
    final inset = View.maybeOf(context)?.viewInsets.bottom ?? 0;
    if (inset > 0) return false;
    return await TvTextFieldGate._keyboardShown() != true;
  }

  /// The TV keyboard closes first: typing ends (the input connection closes
  /// with the next frame), then it's hidden again until Android says it's
  /// gone. Google TV's Gboard can stay up after the connection closed and
  /// keep the remote (+568); the field's own hide again later
  /// ([_hideAgainLater]) never runs under a dialog. Still up after 1 s =
  /// no offer: a dialog under that keyboard can't be reached.
  Future<bool> _closeTvKeyboard() async {
    _stopTyping();
    await WidgetsBinding.instance.endOfFrame;
    for (var i = 0; i < 4; i++) {
      if (!mounted || !_canRecover || _typing) return false;
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted || !_canRecover || _typing) return false;
      if (await _tvKeyboardGone()) return true;
    }
    return false;
  }

  Future<void> _offerOwnKeyboard() async {
    TvTextFieldGate._offerDone = true;
    final closed = await _closeTvKeyboard();
    if (!mounted) return;
    if (!closed) {
      debugPrint("TextGate: no offer of VesperTV's keyboard: "
          "the TV keyboard didn't close");
      return;
    }
    if (!widget.focusNode.hasFocus) {
      // The remote moved on meanwhile: it works. A later case may offer.
      TvTextFieldGate._offerDone = false;
      return;
    }
    // The rest of any press still down never reaches the offer.
    for (final key in HardwareKeyboard.instance.logicalKeysPressed.toList()) {
      HeldKeySwallow.restOfPress(key);
    }
    final prefs = context.read<AppPreferences>();
    // Says so when its microphone key can type by voice here.
    final voice = await VoiceInput.instance.available;
    if (!mounted || !_canRecover || !widget.focusNode.hasFocus) {
      TvTextFieldGate._offerDone = false;
      return;
    }
    final use = await showGlassMenu<bool>(
      context: context,
      builder: (dialogContext) => _OfferTimeout(
          child: GlassMenuDialog(
        title: Text(tr("The TV's keyboard isn't taking the remote.")),
        content: Text(voice
            ? tr(
                "VesperTV's keyboard types with the remote: letters, numbers and symbols, and its microphone key types what you say. You can change it in Settings > Advanced > Device fixes.")
            : tr(
                "VesperTV's keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.")),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr("Use VesperTV's keyboard")),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('Keep the TV keyboard')),
          ),
        ],
      )),
    );
    debugPrint("TextGate: offered VesperTV's keyboard: ${switch (use) {
      true => 'used',
      false => 'kept',
      null => 'closed (Back or no answer)',
    }}");
    // Any answer is remembered: never offered again on this device.
    if (use != true) {
      prefs.markTvKeyboardAsked();
      return;
    }
    prefs.setTvKeyboard(true);
    if (!mounted) return;
    HeldKeySwallow.restOfPress(LogicalKeyboardKey.select);
    // The dialog gave focus back to the field: typing goes on there, with
    // VesperTV's keyboard.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _typing || !_canRecover) return;
      if (!widget.focusNode.hasFocus) widget.focusNode.requestFocus();
      _startTyping();
    });
  }

  /// Google TV: Gboard could stay up after focus left the field (the hide
  /// came before the input connection closed) and keep the D-pad, so the
  /// remote looked stuck on Add Playlist's source list (owner, 2026-11-02,
  /// +568). Once the field is read-only and focus has moved, hide again.
  Timer? _rehide;

  void _hideAgainLater() {
    _rehide?.cancel();
    _rehide = Timer(const Duration(milliseconds: 250), () {
      if (!_canRecover || _typing) return;
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    });
  }

  static final _arrows = {
    LogicalKeyboardKey.arrowUp: TraversalDirection.up,
    LogicalKeyboardKey.arrowDown: TraversalDirection.down,
    LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
    LogicalKeyboardKey.arrowRight: TraversalDirection.right,
  };

  static bool get _isFireOs =>
      TvTextFieldGate.debugFireOs ??
      DeviceDefaults.fingerprint.manufacturer.toLowerCase() == 'amazon';

  /// D-pad arrows on the field move focus, not the cursor. Once a field has
  /// a cursor (typed in once), EditableText's own arrow actions move it —
  /// Up/Down to the start/end of a one-line field, Left/Right a character —
  /// and consume the key even with the keyboard closed and the field
  /// read-only, and Flutter's fallback for arrows in a text field is "stay".
  /// So on screens without their own arrow handling the remote could not
  /// get past a search field it had typed in (the long-standing "stuck in
  /// the text field" report, 2026-10-21). While the keyboard is up it owns
  /// the D-pad, so this only acts once it's closed.
  ///
  /// A screen's own key handler (Add Playlist's field-to-field Up/Down) gets
  /// the key first, but Flutter still delivers it to the field afterwards.
  /// Its focus change is applied in a microtask queued before this one, so
  /// the move only happens when nothing else has moved focus already.
  void _move(TraversalDirection direction) => scheduleMicrotask(() {
        if (_canRecover && !_typing && widget.focusNode.hasPrimaryFocus) {
          widget.focusNode.focusInDirection(direction);
        }
      });

  /// Whether the last build was typing, for [TvTextFieldGate.onTypingEnded].
  bool _wasTyping = false;
  bool _endedByArrow = false;

  void _tellTypingEnded() {
    final byArrow = _endedByArrow;
    _endedByArrow = false;
    if (byArrow || widget.onTypingEnded == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_typing && _canRecover && widget.focusNode.hasPrimaryFocus) {
        widget.onTypingEnded?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Every way typing ends comes through here (a setState).
    if (_wasTyping && !_typing) _tellTypingEnded();
    _wasTyping = _typing;
    if (!_typing && _own != null) _ownGone();
    if (!_typing) _ownDirect = false;
    if (!context.read<AppPreferences>().isTelevision) {
      return widget.builder(context, false);
    }
    // Apple TV: Menu reaches the app only once its keyboard is closed (Menu
    // on the keyboard closes it inside the system), so Back goes back at
    // once; it used to end typing first, one extra press before Down worked
    // (cleverclogs17's Xtream fields: "hit the back button and then go down").
    // VesperTV's keyboard is up there: its own route takes Menu first.
    final fullScreenKeyboard =
        TvTextFieldGate._fullScreenKeyboard && _own == null;
    return PopScope(
      canPop: !_typing || fullScreenKeyboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!_typing) return;
        if (fullScreenKeyboard) _log('typing ended: Back');
        // Popped: this field goes with its page. Kept (another PopScope
        // said no): typing ends, the keyboard closes.
        if (!didPop) _stopTyping();
      },
      child: Actions(
        actions: _typing
            ? const <Type, Action<Intent>>{}
            : {
                ExtendSelectionVerticallyToAdjacentLineIntent:
                    _FieldArrowAction<
                        ExtendSelectionVerticallyToAdjacentLineIntent>(
                  widget.focusNode,
                  (i) => _move(i.forward
                      ? TraversalDirection.down
                      : TraversalDirection.up),
                ),
                ExtendSelectionByCharacterIntent:
                    _FieldArrowAction<ExtendSelectionByCharacterIntent>(
                  widget.focusNode,
                  (i) => _move(i.forward
                      ? TraversalDirection.right
                      : TraversalDirection.left),
                ),
              },
        child: widget.builder(context, !_typing || _ownDirect),
      ),
    );
  }
}

/// One of the gate's arrow overrides. Enabled only while the field itself
/// has focus: the gate's Actions also cover the field's own buttons (a
/// clear X, a password eye), where an always-enabled action took the arrow
/// and did nothing, so the remote was stuck there (cillfog, Settings search,
/// 2026-11-26). Disabled, the app's own arrow traversal runs.
class _FieldArrowAction<T extends Intent> extends Action<T> {
  _FieldArrowAction(this._node, this._onInvoke);

  final FocusNode _node;
  final void Function(T intent) _onInvoke;

  @override
  bool isEnabled(T intent) => _node.hasPrimaryFocus;

  @override
  Object? invoke(T intent) {
    _onInvoke(intent);
    return null;
  }
}

/// Closes the offer of VesperTV's keyboard by itself after
/// [TvTextFieldGate.offerTimeout] (= no answer, like Back): a remote that
/// can't reach it is never left on it.
class _OfferTimeout extends StatefulWidget {
  const _OfferTimeout({required this.child});

  final Widget child;

  @override
  State<_OfferTimeout> createState() => _OfferTimeoutState();
}

class _OfferTimeoutState extends State<_OfferTimeout> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(TvTextFieldGate.offerTimeout, () {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      debugPrint("TextGate: the offer of VesperTV's keyboard closed itself");
      final navigator = Navigator.of(context);
      route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
