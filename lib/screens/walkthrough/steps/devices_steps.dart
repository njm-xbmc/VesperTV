// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../services/app_preferences.dart';
import '../../../services/apple_tv_remote.dart';
import '../../../services/auto_start.dart';
import '../../../services/storage_service.dart';
import '../../../utils/desktop_platform.dart';
import '../../settings/remote_buttons_screen.dart';
import '../../settings/remote_tips_screen.dart';
import '../../settings/settings_catalog.dart';
import '../../settings/sync_screen.dart';
import '../walkthrough_card.dart';
import '../walkthrough_step.dart';

/// The walkthrough's devices part (plan section 14, "fill the gaps"): Sync
/// with the viewer's other devices (and Play on TV on a phone), then, on an
/// Android TV box, the remote: Remote tips, Remote buttons and Open by
/// itself. Every page can be skipped; each opens the real Settings page or
/// uses Settings' own setter.

/// A phone or tablet (Play on TV sends from these).
bool _handheld(BuildContext context) {
  final tv = context.read<AppPreferences?>()?.isTelevision ?? false;
  return isIosTarget || (Platform.isAndroid && !tv);
}

/// `devices_sync`: VesperTV on another device too? Sync / its link code.
class DevicesSyncStep extends WalkthroughStep {
  const DevicesSyncStep();

  @override
  String get id => 'devices_sync';

  @override
  String get section => 'devices';

  static String coach() => tr(
      'Start a sync here, or join one with its link code. Press Back to go on.');

  /// Tests: act as a phone, or not; null = the real device.
  @visibleForTesting
  static bool? debugHandheld;

  @override
  Widget build(BuildContext context, WalkthroughHost host) {
    final phone = debugHandheld ?? _handheld(context);
    return WalkthroughCard(
      title: tr('VesperTV on another device too?'),
      body: tr(
          'Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Add one later with its code in Settings > Sync.'),
      actions: [
        WalkthroughAction(tr('Set up Sync'), () async {
          await host.openScreen<void>(
              MaterialPageRoute<void>(
                  builder: (_) => const SyncScreen(),
                  settings: const RouteSettings(name: 'walkthrough-sync')),
              coach: coach());
          host.next();
        }, primary: true),
        WalkthroughAction(tr('Next'), host.next),
        WalkthroughAction(tr('Skip devices'), host.skipSection),
      ],
      child: phone
          ? Row(
              key: const ValueKey('devices-play-on-tv'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cast, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(tr(
                      'Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.')),
                ),
              ],
            )
          : null,
    );
  }
}

/// `devices_remote` (Android TV boxes): Remote tips, Remote buttons, Open by
/// itself. Apple TV has none of them (no spare buttons on the Siri Remote,
/// no box restart to follow, Remote tips names other platforms).
class DevicesRemoteStep extends WalkthroughStep {
  const DevicesRemoteStep();

  @override
  String get id => 'devices_remote';

  @override
  String get section => 'devices';

  /// Tests: act as an Android TV box, or not; null = the real device.
  @visibleForTesting
  static bool? debugTvBox;

  @override
  bool available(BuildContext context, WalkthroughAnswers answers) =>
      debugTvBox ??
      (Platform.isAndroid &&
          (context.read<AppPreferences?>()?.isTelevision ?? false));

  @override
  Widget build(BuildContext context, WalkthroughHost host) =>
      _RemotePage(host: host);
}

class _RemotePage extends StatefulWidget {
  const _RemotePage({required this.host});

  final WalkthroughHost host;

  @override
  State<_RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<_RemotePage> {
  Future<void> _open(Widget page, String name, String coach) =>
      widget.host.openScreen<void>(
          MaterialPageRoute<void>(
              builder: (_) => page, settings: RouteSettings(name: name)),
          coach: coach);

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<AppPreferences>();
    final accent = Theme.of(context).colorScheme.primary;
    return WalkthroughCard(
      title: tr('Your remote'),
      body: tr(
          'A few things that make the remote nicer. All of them are optional and stay in Settings.'),
      actions: [
        WalkthroughAction(tr('Next'), widget.host.next, primary: true),
        WalkthroughAction(
            tr('Remote tips'),
            () => unawaited(_open(
                const RemoteTipsScreen(),
                'walkthrough-remote-tips',
                tr('Scan the code with your phone for every remote move. Press Back to go on.')))),
        WalkthroughAction(
            tr('Remote buttons'),
            () => unawaited(_open(
                const RemoteButtonsScreen(),
                'walkthrough-remote-buttons',
                tr('Give a spare button on your remote a job. Press Back to go on.')))),
        WalkthroughAction(tr('Skip devices'), widget.host.skipSection),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (AutoStart.supported) ...[
            Text(tr('Open by itself'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (choice, label) in [
                (AutoStart.off, tr('Off')),
                (AutoStart.boot, tr('When the box starts')),
                (AutoStart.wake, tr('When the box starts or wakes up')),
              ])
                ChoiceChip(
                  key: ValueKey('remote-auto-$choice'),
                  label: Text(label),
                  selected: prefs.autoStart == choice,
                  selectedColor: accent.withValues(alpha: 0.35),
                  // Settings' own pick: saved, then what the box still
                  // needs for it (the add-on, Display over other apps).
                  onSelected: (_) => unawaited(
                      SettingsCatalog(context, refresh: () {})
                          .pickAutoStart(choice)),
                ),
            ]),
          ],
        ],
      ),
    );
  }
}

/// `devices_remote_apple` (Apple TV only, Julius 2026-12-11): the Siri
/// Remote's touch surface, Settings > Remote > Touch surface. Same steps as
/// Settings' choice ([AppleTvRemote.apply] + the saved level), so the swipe
/// changes at once and the viewer can try it on this page.
class DevicesAppleRemoteStep extends WalkthroughStep {
  const DevicesAppleRemoteStep();

  @override
  String get id => 'devices_remote_apple';

  @override
  String get section => 'devices';

  /// Tests: act as an Apple TV, or not; null = the real device.
  @visibleForTesting
  static bool? debugAppleTv;

  @override
  bool available(BuildContext context, WalkthroughAnswers answers) =>
      debugAppleTv ?? isAppleTv;

  @override
  Widget build(BuildContext context, WalkthroughHost host) =>
      _AppleRemotePage(host: host);
}

class _AppleRemotePage extends StatefulWidget {
  const _AppleRemotePage({required this.host});

  final WalkthroughHost host;

  @override
  State<_AppleRemotePage> createState() => _AppleRemotePageState();
}

class _AppleRemotePageState extends State<_AppleRemotePage> {
  late String _level =
      AppleTvRemote.levelOf(context.read<StorageService>().getAppleTvTouch());

  Future<void> _pick(String level) async {
    setState(() => _level = level);
    AppleTvRemote.apply(level);
    await context.read<StorageService>().setAppleTvTouch(level);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final options = [
      (
        AppleTvRemote.low,
        tr('Less sensitive'),
        tr('A longer swipe moves the selection: a light touch does nothing.')
      ),
      (
        AppleTvRemote.normal,
        tr('Normal'),
        tr('Right for most people. VesperTV starts on this one.')
      ),
      (
        AppleTvRemote.high,
        tr('Very sensitive'),
        tr('The lightest touch moves the selection.')
      ),
    ];
    return WalkthroughCard(
      title: tr('Touch surface'),
      body:
          '${tr('How lightly a swipe on the Siri Remote moves the selection. This device only.')} '
          '${tr('Try a swipe after picking: it changes at once.')}',
      actions: [
        WalkthroughAction(tr('Next'), widget.host.next, primary: true),
        WalkthroughAction(tr('Skip devices'), widget.host.skipSection),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (level, label, line) in options)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                ChoiceChip(
                  key: ValueKey('apple-touch-$level'),
                  label: Text(label),
                  selected: _level == level,
                  selectedColor: accent.withValues(alpha: 0.35),
                  onSelected: (_) => unawaited(_pick(level)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(line)),
              ]),
            ),
        ],
      ),
    );
  }
}
