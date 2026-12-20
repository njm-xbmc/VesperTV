// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/phone_pairing_service.dart';
import '../../l10n/l10n.dart';
import '../../services/remote_assist/assist_host.dart';
import '../../widgets/mode_button.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/settings_scaffold.dart';

/// Settings > Help > Remote assistance (Mom's side, dev-notes/remote-assist.md):
/// a code to give the person helping, "Let ... help you?" when they join,
/// then Stop. Leaving this page before anyone is connected ends the session;
/// once a helper is connected it goes on (the banner says so) until Stop,
/// holding Back 3 s, the helper leaving or leaving VesperTV.
class RemoteAssistScreen extends StatefulWidget {
  const RemoteAssistScreen({super.key, this.host});

  /// Tests: a host with a fake relay.
  final AssistHost? host;

  @override
  State<RemoteAssistScreen> createState() => _RemoteAssistScreenState();
}

class _RemoteAssistScreenState extends State<RemoteAssistScreen> {
  late final AssistHost _host = widget.host ?? AssistHost.instance;
  final _mainNode = FocusNode(debugLabel: 'assist-main');
  final _noNode = FocusNode(debugLabel: 'assist-no');
  AssistHostState? _shown;

  /// "Let ... help you?" answers only to a press made for it: OK presses for
  /// 1.2 s after it shows are ignored (the Homatics' late OK repeat, someone
  /// pressing OK as it pops up), and an OK already held then counts only after
  /// its release. One stray press must never give the box away.
  DateTime _armedAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _waitRelease = false;
  static final _okKeys = {
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.gameButtonA,
  };

  void _arm() {
    _armedAt = DateTime.now().add(const Duration(milliseconds: 1200));
    _waitRelease =
        HardwareKeyboard.instance.logicalKeysPressed.any(_okKeys.contains);
  }

  bool _onKey(KeyEvent e) {
    if (e is KeyUpEvent && _okKeys.contains(e.logicalKey)) {
      _waitRelease = false;
    }
    return false;
  }

  VoidCallback _guarded(Future<void> Function() answer) => () {
        if (_waitRelease || DateTime.now().isBefore(_armedAt)) return;
        answer();
      };

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    if (_host.state == AssistHostState.asking) _arm();
    _host.addListener(_changed);
    if (_host.state == AssistHostState.idle ||
        _host.state == AssistHostState.ended) {
      _host.reset();
      _host.start();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusMain());
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (_shown != _host.state) {
      _shown = _host.state;
      if (_host.state == AssistHostState.asking) _arm();
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusMain());
    }
  }

  void _focusMain() {
    if (mounted && _mainNode.context?.mounted == true) _mainNode.requestFocus();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _host.removeListener(_changed);
    // Nobody connected yet: leaving the page ends it.
    if (_host.state == AssistHostState.opening ||
        _host.state == AssistHostState.waiting ||
        _host.state == AssistHostState.asking) {
      _host.stop();
    }
    _mainNode.dispose();
    _noNode.dispose();
    super.dispose();
  }

  String _endText(AssistHostEnd? why) => switch (why) {
        AssistHostEnd.helperLeft => tr('The helper left.'),
        AssistHostEnd.denied => tr('You said no. Nobody was connected.'),
        AssistHostEnd.timedOut => tr('Nobody used the code in time.'),
        AssistHostEnd.tooMany =>
          tr('Too many codes asked from here. Try again later.'),
        AssistHostEnd.busy =>
          tr('Remote assistance is busy. Try again in a minute.'),
        AssistHostEnd.network =>
          tr('The connection was lost. Check the internet connection.'),
        AssistHostEnd.leftApp =>
          tr('Remote assistance stopped when VesperTV was closed.'),
        _ => tr('Remote assistance stopped.'),
      };

  String _spaced(String code) =>
      code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = Theme.of(context).colorScheme.primary;
    final h = _host;
    final children = <Widget>[];
    switch (h.state) {
      case AssistHostState.idle:
      case AssistHostState.opening:
        children.addAll([
          Text(tr('Getting a code...'), style: text.bodyLarge),
          const SizedBox(height: 20),
          const LinearProgressIndicator(),
          const SizedBox(height: 20),
          _button(tr('Cancel'), Icons.close,
              () => Navigator.of(context).maybePop()),
        ]);
      case AssistHostState.waiting:
        children.addAll([
          Text(
            tr('Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.')
                .replaceAll('pair.vespertv.app', kPairRelayHost)
                .replaceAll('VesperTV >', 'B2B VESPER TV >'),
            style: text.bodyMedium,
          ),
          const SizedBox(height: 20),
          Text(_spaced(h.code ?? ''),
              style: text.displayMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 6,
                  color: accent)),
          const SizedBox(height: 8),
          Text(tr('Waiting for them to type it...'), style: text.bodySmall),
          const SizedBox(height: 20),
          _button(tr('Cancel'), Icons.close,
              () => Navigator.of(context).maybePop()),
        ]);
      case AssistHostState.asking:
        final name = h.helperName ?? tr('Someone');
        children.addAll([
          Text(tr('Let {name} help you?', {'name': name}),
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(
            tr('They will see VesperTV\'s screen and press its buttons until you stop it. Only say yes if they read you this number:'),
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          Text(h.checkNumber ?? '----',
              style: text.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 6,
                  color: accent)),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 12, children: [
            _button(tr('Yes, let them help'), Icons.check, _guarded(h.accept)),
            _button(tr('No'), Icons.close, _guarded(h.deny), node: _noNode),
          ]),
        ]);
      case AssistHostState.active:
        children.addAll([
          Text(
              tr('{name} is helping you',
                  {'name': h.helperName ?? tr('Someone')}),
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(
            tr('They see VesperTV\'s screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.'),
            style: text.bodyMedium,
          ),
          const SizedBox(height: 20),
          _button(tr('Stop'), Icons.stop_circle_outlined, h.stop),
        ]);
      case AssistHostState.ended:
        children.addAll([
          Text(_endText(h.endReason), style: text.bodyLarge),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 12, children: [
            _button(tr('Get a new code'), Icons.refresh, () {
              h.reset();
              h.start();
            }),
            _button(tr('Close'), Icons.close,
                () => Navigator.of(context).maybePop(),
                node: _noNode),
          ]),
        ]);
    }
    return withTvThemeIfNeeded(
      context,
      (context) => SettingsScaffold(
        title: tr('Remote assistance'),
        body: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: children,
        ),
      ),
    );
  }

  Widget _button(String label, IconData icon, VoidCallback onTap,
          {FocusNode? node}) =>
      Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: ModeButton(
          focusNode: node ?? _mainNode,
          icon: icon,
          label: label,
          selected: false,
          onTap: onTap,
        ),
      );
}
