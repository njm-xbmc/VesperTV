// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/app_reset.dart';
import '../../services/app_restart.dart';
import '../../services/backup_service.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/parental_pin.dart';
import '../../services/remote_assist/assist_host.dart';
import '../../services/viewer_profile_service.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/hold_to_activate.dart';
import '../../widgets/pin_pad.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/top_notice_overlay.dart';
import '../../widgets/tv_menu_tile.dart';
import '../../widgets/tv_switch_list_tile.dart';
import 'backup_screen.dart';

/// Why Reset VesperTV can't open now (null = it can).
enum ResetBlock { kids, assisting }

/// Settings > Help > Reset VesperTV's rules: never on a kids profile, never
/// while Remote assistance hosts (a helper must not wipe the box).
ResetBlock? resetBlock({required bool kids, required bool assisting}) {
  if (kids) return ResetBlock.kids;
  if (assisting) return ResetBlock.assisting;
  return null;
}

/// A Remote assistance session is open on this device (a code is shown, a
/// helper asks or is connected).
bool get remoteAssistHosting {
  final s = AssistHost.instance.state;
  return s != AssistHostState.idle && s != AssistHostState.ended;
}

/// The Settings row: the rules, the household PIN when one is set, then the
/// page. [assisting] replaces the Remote assistance check in tests.
Future<void> openAppReset(BuildContext context, {bool? assisting}) async {
  final viewers = context.read<ViewerProfileService?>();
  final block = resetBlock(
      kids: viewers?.isActiveRestricted ?? false,
      assisting: assisting ?? remoteAssistHosting);
  if (block != null) {
    TopNotice.show(block == ResetBlock.kids
        ? tr('Reset VesperTV isn\'t available on a Kids profile.')
        : tr(
            'Reset VesperTV is off while someone helps you through Remote assistance.'));
    return;
  }
  final pin = context.read<ParentalPin?>();
  if (pin != null && pin.isSet && !await promptForPin(context)) return;
  if (!context.mounted) return;
  await openSettingsPage<void>(context, (_) => const ResetAppScreen());
}

class ResetAppScreen extends StatefulWidget {
  const ResetAppScreen({super.key});

  @override
  State<ResetAppScreen> createState() => _ResetAppScreenState();
}

class _ResetAppScreenState extends State<ResetAppScreen> {
  final _backupNode = FocusNode();
  final _eraseNode = FocusNode();
  bool _leaveSync = true;
  bool _busy = false;

  /// iPhone / Apple TV after the erase was marked: the page stays until the
  /// viewer closes VesperTV.
  bool _waiting = false;
  String? _error;

  @override
  void dispose() {
    _backupNode.dispose();
    _eraseNode.dispose();
    super.dispose();
  }

  Future<void> _erase() async {
    if (_busy) return;
    final ok = await confirmErase(context);
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final sync = context.read<CloudSyncService?>();
    try {
      final end = await AppReset.start(sync: sync, leaveTheSync: _leaveSync);
      if (!mounted) return;
      switch (end) {
        case ResetEnd.restarts:
        case ResetEnd.closes:
          // Android has ended already; computers start again (Mac quits).
          await restartApp();
        case ResetEnd.reopen:
          setState(() => _waiting = true);
      }
    } catch (e) {
      debugPrint('AppReset: failed (${e.runtimeType})');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = tr('Couldn\'t erase VesperTV. Nothing was changed.');
      });
      _eraseNode.requestFocus();
    }
  }

  Widget _list(BuildContext context, String title, List<String> lines) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Text('• $l', style: text.bodyMedium),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sync = context.watch<CloudSyncService?>();
    final syncOn = sync?.status == SyncStatus.on;
    final goes = [
      tr('Settings, playlists, profiles and their photos'),
      tr('The TV guide and the movie and show catalogs'),
      tr('Media Hub sources and every sign-in: Trakt, Simkl, Dispatcharr, Tuliprox, V-Musik, WireGuard'),
      Platform.isAndroid
          ? tr(
              'Recordings and downloads on this device, also those in VesperTV\'s folder on a USB drive or SD card')
          : tr('Recordings and downloads kept in VesperTV\'s own storage'),
      tr('Saved pictures, caches and the log'),
    ];
    final stays = [
      if (BackupService.supported)
        tr('Your backups ({place})', {'place': BackupService.locationLabel}),
      tr('Files on a network folder'),
      if (!Platform.isAndroid) tr('Files on a USB drive or SD card'),
      tr('Your other devices on the sync'),
    ];
    return withTvThemeIfNeeded(
      context,
      (context) => PopScope(
        canPop: !_busy && !_waiting,
        child: SettingsScaffold(
          title: tr('Reset VesperTV'),
          body: _waiting
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      tr('Close VesperTV and open it again. It starts like a fresh install.'),
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      tr('Erases everything VesperTV keeps on this device. It then starts like a fresh install.'),
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    _list(context, tr('What goes'), goes),
                    _list(context, tr('What stays'), stays),
                    if (BackupService.supported)
                      TvMenuTile(
                        key: const ValueKey('reset-backup'),
                        focusNode: _backupNode,
                        autofocus: true,
                        icon: Icons.save_outlined,
                        title: tr('Make a backup first'),
                        subtitle: tr('Opens Backup & restore'),
                        enabled: !_busy,
                        onTap: () => openSettingsPage<void>(
                            context, (_) => const BackupScreen()),
                      ),
                    if (syncOn)
                      TvSwitchListTile(
                        key: const ValueKey('reset-leave-sync'),
                        title: Text(tr('Also take this device off the sync')),
                        subtitle: Text(tr(
                            'Frees its place for another device. Your other devices keep everything.')),
                        value: _leaveSync,
                        onChanged: (v) {
                          if (!_busy) setState(() => _leaveSync = v);
                        },
                      ),
                    TvMenuTile(
                      key: const ValueKey('reset-erase'),
                      focusNode: _eraseNode,
                      autofocus: !BackupService.supported,
                      icon: Icons.delete_forever_outlined,
                      title: _busy
                          ? tr('Erasing...')
                          : tr('Erase and start fresh'),
                      subtitle: switch (AppReset.end) {
                        ResetEnd.restarts =>
                          tr('VesperTV starts again on its own.'),
                        ResetEnd.closes =>
                          tr('VesperTV closes. Open it again to start fresh.'),
                        ResetEnd.reopen =>
                          tr('Then close VesperTV and open it again.'),
                      },
                      enabled: !_busy,
                      onTap: () => unawaited(_erase()),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(_error!,
                            style: text.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.error)),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// "Erase everything on this device?": Cancel focused; Erase only answers a
/// fresh press after 1.2 s, so a held or repeated OK from the row can't
/// erase (like Remote assistance's yes).
Future<bool> confirmErase(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => const _ConfirmErase(),
    ) ??
    false;

class _ConfirmErase extends StatefulWidget {
  const _ConfirmErase();

  @override
  State<_ConfirmErase> createState() => _ConfirmEraseState();
}

class _ConfirmEraseState extends State<_ConfirmErase> {
  static const guard = Duration(milliseconds: 1200);
  bool _armed = false;
  Timer? _arming;
  late bool _waitRelease =
      HardwareKeyboard.instance.logicalKeysPressed.any((k) => isActivateKey(k));

  bool _onKey(KeyEvent e) {
    if (e is KeyUpEvent && isActivateKey(e.logicalKey)) _waitRelease = false;
    return false;
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _arming = Timer(guard, () => _armed = true);
  }

  @override
  void dispose() {
    _arming?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  void _eraseTapped() {
    if (_waitRelease || !_armed) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => SwallowHeldActivate(
        child: AlertDialog(
          title: Text(tr('Erase everything on this device?')),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr('This can\'t be undone.')),
                const SizedBox(height: 16),
                TvMenuTile(
                  key: const ValueKey('reset-cancel'),
                  autofocus: true,
                  icon: Icons.close,
                  title: tr('Cancel'),
                  onTap: () => Navigator.of(context).pop(false),
                ),
                TvMenuTile(
                  key: const ValueKey('reset-confirm'),
                  icon: Icons.delete_forever_outlined,
                  title: tr('Erase'),
                  onTap: _eraseTapped,
                ),
              ],
            ),
          ),
        ),
      );
}
