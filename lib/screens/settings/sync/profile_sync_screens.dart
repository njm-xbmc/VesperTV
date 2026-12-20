// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/viewer_profile.dart';
import '../../../services/cloud_sync_service.dart';
import '../../../services/parental_pin.dart';
import '../../../services/profile_sync.dart';
import '../../../services/storage_service.dart';
import '../../../services/sync_parts.dart';
import '../../../services/viewer_profile_service.dart';
import '../../../utils/tv_theme.dart';
import '../../../widgets/pin_pad.dart';
import '../../../widgets/profile_card.dart';
import '../../../widgets/settings_scaffold.dart';
import '../../../widgets/top_notice_overlay.dart';
import '../../../widgets/tv_menu_tile.dart';
import '../../../widgets/tv_switch_list_tile.dart';
import '../profiles_here_screen.dart';
import '../sync_screen.dart';

// Profile-first sync, steps 3-4 (owner + cillfog, 2026-12-17; plan:
// https://claude.ai/artifact/Y1WqQRZFrZP7SsiXmjLN49): Settings > Sync >
// Profiles. Each person can have a sync of their own (favourites, history,
// look), and choose per device what of it that device keeps to itself.

/// "a device" for a device without a name, else its name.
String _deviceName(String name) => name.isEmpty ? tr('a device') : name;

/// Why sharing a profile and its own sync wait (owner on box 1349: "I don't
/// see how to share my profile"): the devices on an older VesperTV, named as
/// Sync's Devices tab names them. The rule itself stays (refused while one
/// lacks profile syncs).
String profileSyncWaitsFor(List<String> names) {
  final shown = [
    for (final n in names) n.isEmpty ? tr('A device without a name') : n
  ];
  return shown.length == 1
      ? tr(
          'Sharing and their own sync wait for: {device} (needs the newer VesperTV). Update it or remove it in Devices.',
          {
              'device': shown.single
            })
      : tr(
          'Sharing and their own sync wait for: {devices} (they need the newer VesperTV). Update them or remove them in Devices.',
          {'devices': shown.join(', ')});
}

/// The devices still on an older VesperTV, in one line.
String _updateFirst(List<String> names) => tr(
    'Update VesperTV on {names} first',
    {'names': names.map(_deviceName).join(', ')});

/// Step 7: a person alone (one profile, no other device on the sync)
/// never reads "household". Unknown devices count as none.
Future<bool> syncAlone(
    CloudSyncService sync, ViewerProfileService viewers) async {
  if (viewers.profiles.length > 1) return false;
  try {
    return !(await sync.devices()).devices.any((d) => !d.you);
  } catch (e) {
    debugPrint('SyncProfiles: devices not listed ($e)');
    return true;
  }
}

/// "Syncs with the household", or with your devices for a person alone.
String _withOthers(bool alone) =>
    alone ? tr('Syncs with your devices') : tr('Syncs with the household');

/// A profile's sync in a few words.
String profileSyncLine(CloudSyncService sync, String viewerId,
    {bool alone = false}) {
  if (!sync.hasOwnSync(viewerId)) return _withOthers(alone);
  if (sync.profileSyncError(viewerId) case final error?) {
    return syncErrorText(error, sync) ?? tr('The last sync didn\'t go through');
  }
  final last = sync.profileLastSync(viewerId);
  return last == null
      ? tr('Its own sync · not synced yet on this device')
      : tr('Its own sync · {time}', {'time': syncAge(last)});
}

/// A Kids profile, a profile locked with the PIN, or any profile while a
/// Kids profile is in use: the PIN first (as Settings > Profiles asks).
Future<bool> _unlockProfile(BuildContext context, ViewerProfile profile) async {
  final viewers = context.read<ViewerProfileService>();
  final needs = viewers.isActiveRestricted ||
      profile.isRestricted ||
      (profile.isLocked && profile.id != viewers.active.id);
  if (!needs || !context.read<ParentalPin>().isSet) return true;
  // A guardian of this Kids profile (step 8) opens its page without it.
  if (profile.isRestricted &&
      await context.read<CloudSyncService>().activeIsGuardianOf(profile.id)) {
    return true;
  }
  if (!context.mounted) return false;
  return promptForPin(context);
}

/// A profile's page (its sync, devices, PIN...), after the PIN when its
/// rules ask for it: the Sync page's Profiles tab.
Future<void> openSyncProfile(BuildContext context, ViewerProfile p) async {
  if (!await _unlockProfile(context, p) || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SyncProfileScreen(viewerId: p.id)));
}

/// Settings > Sync > Profiles: one card per profile.
class SyncProfilesScreen extends StatefulWidget {
  const SyncProfilesScreen({super.key});

  @override
  State<SyncProfilesScreen> createState() => _SyncProfilesScreenState();
}

class _SyncProfilesScreenState extends State<SyncProfilesScreen> {
  final _back = FocusNode();
  final _nodes = <String, FocusNode>{};

  /// How many devices show each profile with its own sync (loaded once).
  final _devices = <String, int>{};

  /// A person alone ([syncAlone]): no "household".
  late bool _alone = context.read<ViewerProfileService>().profiles.length == 1;

  FocusNode _node(String id) => _nodes.putIfAbsent(id, FocusNode.new);

  @override
  void initState() {
    super.initState();
    unawaited(_count());
    unawaited(_checkAlone());
  }

  Future<void> _checkAlone() async {
    final alone = await syncAlone(
        context.read<CloudSyncService>(), context.read<ViewerProfileService>());
    if (mounted && alone != _alone) setState(() => _alone = alone);
  }

  Future<void> _count() async {
    final sync = context.read<CloudSyncService>();
    final viewers = context.read<ViewerProfileService>();
    for (final p in viewers.profiles) {
      if (!sync.hasOwnSync(p.id)) continue;
      try {
        final n = (await sync.profileDevices(p.id)).length;
        if (mounted) setState(() => _devices[p.id] = n);
      } catch (e) {
        debugPrint('SyncProfiles: no device count for a profile ($e)');
      }
    }
  }

  @override
  void dispose() {
    _back.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  String _line(CloudSyncService sync, String id) {
    if (sync.isSharedHere(id)) return tr('Shared from another home');
    if (!sync.hasOwnSync(id)) return _withOthers(_alone);
    final n = _devices[id];
    if (n == null) return tr('Its own sync');
    return n == 1
        ? tr('Its own sync · on 1 device')
        : tr('Its own sync · on {n} devices', {'n': n});
  }

  Future<void> _open(ViewerProfile p) async {
    if (!await _unlockProfile(context, p) || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SyncProfileScreen(viewerId: p.id)));
    if (!mounted) return;
    _devices.clear();
    setState(() {});
    unawaited(_count());
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final viewers = context.watch<ViewerProfileService>();
    final profiles = viewers.profiles;
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: [_back, for (final p in profiles) _node(p.id)],
        child: SettingsScaffold(
          title: tr('Profiles'),
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    tr('Each person\'s favourites, history and look, and the devices they use.'),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                for (final (i, p) in profiles.indexed)
                  TvMenuTile(
                    key: ValueKey('sync-profile-card-${p.id}'),
                    focusNode: _node(p.id),
                    autofocus: i == 0,
                    leading: ProfilePortrait(profile: p, width: 44, height: 58),
                    title: p.displayName,
                    subtitle: _line(sync, p.id),
                    onTap: () => unawaited(_open(p)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings > Sync > Profiles > a profile: how it syncs, its devices, and
/// its own sync on / off.
class SyncProfileScreen extends StatefulWidget {
  const SyncProfileScreen({super.key, required this.viewerId});
  final String viewerId;

  @override
  State<SyncProfileScreen> createState() => _SyncProfileScreenState();
}

class _SyncProfileScreenState extends State<SyncProfileScreen> {
  final _back = FocusNode();
  final _devices = FocusNode();
  final _switch = FocusNode();
  final _share = FocusNode();
  final _key = FocusNode();
  final _removeShared = FocusNode();
  final _pin = FocusNode();
  final _pinRemove = FocusNode();
  final _guardians = FocusNode();
  final _syncDevices = FocusNode();
  bool _busy = false;

  /// Sharing a Kids profile waits for its own PIN (ProfileSyncNeedsPin).
  bool _needsPin = false;

  /// A person alone ([syncAlone]): no "household".
  late bool _alone = context.read<ViewerProfileService>().profiles.length == 1;
  String? _error;

  /// Devices still on an older VesperTV (null = not known yet).
  List<String>? _older;

  @override
  void initState() {
    super.initState();
    unawaited(_loadOlder());
    unawaited(_checkAlone());
  }

  Future<void> _checkAlone() async {
    final alone = await syncAlone(
        context.read<CloudSyncService>(), context.read<ViewerProfileService>());
    if (mounted && alone != _alone) setState(() => _alone = alone);
  }

  String _backTitle(String name) => _alone
      ? tr('Sync {name} with the others again', {'name': name})
      : tr('Sync {name} with the household again', {'name': name});

  Future<void> _loadOlder() async {
    final sync = context.read<CloudSyncService>();
    if (sync.hasOwnSync(widget.viewerId) ||
        sync.isSharedHere(widget.viewerId)) {
      return;
    }
    try {
      final older = await sync.devicesWithoutProfileSyncs();
      if (mounted) setState(() => _older = older);
    } catch (e) {
      // Giving it its own sync asks again (and says why it can't).
      debugPrint('SyncProfile: devices not listed ($e)');
    }
  }

  @override
  void dispose() {
    for (final n in [
      _back,
      _devices,
      _switch,
      _share,
      _key,
      _removeShared,
      _pin,
      _pinRemove,
      _guardians,
      _syncDevices,
    ]) {
      n.dispose();
    }
    super.dispose();
  }

  void _focusLater(FocusNode node) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (node.context != null) {
          node.requestFocus();
        } else if (_devices.context != null) {
          _devices.requestFocus();
        } else {
          _back.requestFocus();
        }
      });

  /// Runs [action] with the progress bar; says what went wrong.
  Future<void> _act(FocusNode after, Future<void> Function() action) async {
    if (_busy) return;
    var then = after;
    final sync = context.read<CloudSyncService>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ProfileSyncNotReady catch (e) {
      if (mounted) setState(() => _older = e.devices);
    } on ProfileSyncNeedsPin {
      // A Kids profile shared to another home needs its own PIN first.
      if (mounted) setState(() => _needsPin = true);
      then = _pin;
    } catch (e) {
      final text = syncErrorText(e, sync);
      if (text == null) rethrow;
      if (mounted) setState(() => _error = text);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        // The button may have turned into the update line: Devices then.
        _focusLater(
            (_older?.isNotEmpty ?? false) && (then == _switch || then == _share)
                ? _syncDevices
                : then);
      }
    }
  }

  Future<void> _toggle(String name) async {
    final sync = context.read<CloudSyncService>();
    final own = sync.hasOwnSync(widget.viewerId);
    final ok = own
        ? await confirmSync(
            context,
            _backTitle(name),
            _alone
                ? tr(
                    '{name}\'s favourites, history and look go back into the main sync. Their own sync ends on every device.',
                    {
                        'name': name
                      })
                : tr(
                    '{name}\'s favourites, history and look go back into the household\'s sync. Their own sync ends on every device.',
                    {
                        'name': name
                      }))
        : await confirmSync(
            context,
            tr('Give {name} their own sync', {'name': name}),
            tr('{name}\'s favourites, history and look will sync on their own. {name}\'s devices join it by themselves.',
                {'name': name}));
    if (!ok || !mounted) return;
    await _act(_switch, () async {
      if (own) {
        await sync.returnToHousehold(widget.viewerId);
      } else {
        await sync.giveOwnSync(widget.viewerId);
      }
    });
  }

  Future<void> _shareIt() => _act(_share, () async {
        final sync = context.read<CloudSyncService>();
        final link = await sync.shareProfile(widget.viewerId);
        if (!mounted) return;
        await showProfileShareCode(context, link);
      });

  ParentalPin get _kidPin =>
      ParentalPin(context.read<StorageService>(), viewerId: widget.viewerId);

  /// A Kids profile's own PIN: set or change it; a share waiting for it
  /// goes on right after.
  Future<void> _setPin() async {
    final ok = await setupPinFlow(context, pin: _kidPin);
    if (!mounted) return;
    setState(() {});
    if (ok && _needsPin) {
      setState(() => _needsPin = false);
      await _shareIt();
    } else {
      _focusLater(_pin);
    }
  }

  Future<void> _removePin(String name) async {
    final ok = await confirmSync(
        context,
        tr('Remove {name}\'s PIN', {'name': name}),
        tr('Leaving {name} then asks this home\'s PIN only.', {'name': name}));
    if (!ok || !mounted) return;
    await _kidPin.clearPin();
    if (mounted) {
      setState(() {});
      _focusLater(_pin);
    }
  }

  Future<void> _changeKey(String name) async {
    final ok = await confirmSync(
        context,
        tr('Change {name}\'s key', {'name': name}),
        tr('Every TV {name} was shared to stops getting {name}\'s favourites and history. {name}\'s own devices keep working.',
            {'name': name}));
    if (!ok || !mounted) return;
    await _act(
        _key,
        () =>
            context.read<CloudSyncService>().changeProfileKey(widget.viewerId));
  }

  Future<void> _removeHere(String name) async {
    final ok = await confirmSync(
        context,
        tr('Remove from this TV'),
        tr('{name} leaves this TV. Nothing changes in {name}\'s own home.',
            {'name': name}));
    if (!ok || !mounted) return;
    final sync = context.read<CloudSyncService>();
    final viewers = context.read<ViewerProfileService>();
    await _act(_removeShared, () async {
      await sync.removeSharedProfile(widget.viewerId);
      await viewers.reloadProfiles();
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final viewers = context.watch<ViewerProfileService>();
    final profile =
        viewers.profiles.where((p) => p.id == widget.viewerId).firstOrNull;
    final name = profile?.displayName ?? '';
    final shared = sync.isSharedHere(widget.viewerId);
    final own = sync.hasOwnSync(widget.viewerId);
    final older =
        own || shared ? const <String>[] : (_older ?? const <String>[]);
    final kid = !shared && (profile?.isRestricted ?? false);
    final hasPin = kid && _kidPin.hasOwnPin;
    final nodes = shared
        ? [_back, _removeShared]
        : [
            _back,
            _devices,
            if (older.isEmpty) ...[_switch, _share] else _syncDevices,
            if (own) _key,
            if (kid) ...[_pin, if (hasPin) _pinRemove, _guardians],
          ];
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: nodes,
        child: SettingsScaffold(
          title: name,
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (profile != null)
                  Row(children: [
                    ProfilePortrait(profile: profile, width: 44, height: 58),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                          shared
                              ? tr('Shared from another home')
                              : profileSyncLine(sync, widget.viewerId,
                                  alone: _alone),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                const SizedBox(height: 16),
                if (shared)
                  TvMenuTile(
                    key: const ValueKey('sync-profile-remove-shared'),
                    focusNode: _removeShared,
                    autofocus: true,
                    icon: Icons.person_remove_outlined,
                    title: tr('Remove from this TV'),
                    subtitle: tr(
                        'Its settings here go with it. Nothing changes in its own home.'),
                    onTap: () => unawaited(_removeHere(name)),
                  )
                else ...[
                  TvMenuTile(
                    key: const ValueKey('sync-profile-devices'),
                    focusNode: _devices,
                    autofocus: true,
                    icon: Icons.devices_other,
                    title: tr('Devices'),
                    subtitle: tr(
                        'The devices {name} uses, and what each one syncs for them.',
                        {'name': name}),
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => SyncProfileDevicesScreen(
                                viewerId: widget.viewerId))),
                  ),
                  if (older.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      // Why Share and their own sync aren't here, and the way
                      // out (an old device nobody uses would block it
                      // forever).
                      child: Text(profileSyncWaitsFor(older),
                          key: const ValueKey('sync-profile-update-first'),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600)),
                    ),
                    TvMenuTile(
                      key: const ValueKey('sync-profile-sync-devices'),
                      focusNode: _syncDevices,
                      icon: Icons.devices_other,
                      title: tr('Open Sync > Devices'),
                      onTap: () async {
                        await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => syncDevicesPage()));
                        if (!mounted) return;
                        setState(() => _older = null);
                        await _loadOlder();
                      },
                    ),
                  ] else ...[
                    TvMenuTile(
                      key: const ValueKey('sync-profile-switch'),
                      focusNode: _switch,
                      icon: own ? Icons.group_outlined : Icons.person_outline,
                      title: own
                          ? _backTitle(name)
                          : tr('Give {name} their own sync', {'name': name}),
                      subtitle: own
                          ? _alone
                              ? tr('Their settings go back into the main sync.')
                              : tr(
                                  'Their settings go back into the household\'s sync.')
                          : tr(
                              'Their favourites, history and look sync on their own.'),
                      onTap: () => unawaited(_toggle(name)),
                    ),
                    TvMenuTile(
                      key: const ValueKey('sync-profile-share'),
                      focusNode: _share,
                      icon: Icons.qr_code_2,
                      title: tr('Share on another TV'),
                      subtitle: tr(
                          'Show a code for a TV in another home: only {name} goes there.',
                          {'name': name}),
                      onTap: () => unawaited(_shareIt()),
                    ),
                  ],
                  if (own)
                    TvMenuTile(
                      key: const ValueKey('sync-profile-key'),
                      focusNode: _key,
                      icon: Icons.key,
                      title: tr('Change {name}\'s key', {'name': name}),
                      subtitle: tr(
                          'Stops sharing with every other home\'s TV at once.'),
                      onTap: () => unawaited(_changeKey(name)),
                    ),
                ],
                if (kid) ...[
                  if (_needsPin)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Text(
                          tr('Give {name} a PIN first: that home doesn\'t know yours.',
                              {'name': name}),
                          key: const ValueKey('sync-profile-needs-pin'),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600)),
                    ),
                  TvMenuTile(
                    key: const ValueKey('sync-profile-pin'),
                    focusNode: _pin,
                    icon: Icons.pin_outlined,
                    title: hasPin
                        ? tr('Change {name}\'s PIN', {'name': name})
                        : tr('Give {name} their own PIN', {'name': name}),
                    subtitle: tr(
                        'Asked when leaving {name}, on every TV. This home\'s PIN works too.',
                        {'name': name}),
                    onTap: () => unawaited(_setPin()),
                  ),
                  if (hasPin)
                    TvMenuTile(
                      key: const ValueKey('sync-profile-pin-remove'),
                      focusNode: _pinRemove,
                      icon: Icons.backspace_outlined,
                      title: tr('Remove {name}\'s PIN', {'name': name}),
                      onTap: () => unawaited(_removePin(name)),
                    ),
                  TvMenuTile(
                    key: const ValueKey('sync-profile-guardians'),
                    focusNode: _guardians,
                    icon: Icons.shield_outlined,
                    title: tr('Guardians'),
                    subtitle: guardianNames(sync, widget.viewerId),
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) =>
                                SyncGuardiansScreen(kidId: widget.viewerId))),
                  ),
                ],
                if (_busy) const LinearProgressIndicator(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Mum, Dad" or "None yet".
String guardianNames(CloudSyncService sync, String kidId) {
  final names = [
    for (final g in sync.guardiansOf(kidId))
      g.name.isEmpty ? tr('a profile') : g.name
  ];
  return names.isEmpty ? tr('None yet') : names.join(', ');
}

/// Settings > Sync > Profiles > a Kids profile > Guardians: the profiles
/// that open it without the PIN, on any TV.
class SyncGuardiansScreen extends StatefulWidget {
  const SyncGuardiansScreen({super.key, required this.kidId});
  final String kidId;

  @override
  State<SyncGuardiansScreen> createState() => _SyncGuardiansScreenState();
}

class _SyncGuardiansScreenState extends State<SyncGuardiansScreen> {
  final _back = FocusNode();
  final _add = FocusNode();
  final _rows = <String, FocusNode>{};
  bool _busy = false;
  String? _error;

  FocusNode _row(String id) => _rows.putIfAbsent(id, FocusNode.new);

  @override
  void dispose() {
    _back.dispose();
    _add.dispose();
    for (final n in _rows.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _focusLater(FocusNode node) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) (node.context != null ? node : _add).requestFocus();
      });

  Future<void> _addOne(String kidName) async {
    final viewers = context.read<ViewerProfileService>();
    final picked = await Navigator.of(context).push<String>(MaterialPageRoute(
        builder: (_) => _GuardianPicker(kidName: kidName, profiles: [
              for (final p in viewers.profiles)
                if (!p.isRestricted) p
            ])));
    if (picked == null || !mounted) return;
    final sync = context.read<CloudSyncService>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await sync.addGuardian(widget.kidId, picked);
    } on ProfileSyncNotReady catch (e) {
      if (mounted) setState(() => _error = _updateFirst(e.devices));
    } catch (e) {
      final text = syncErrorText(e, sync);
      if (text == null) rethrow;
      if (mounted) setState(() => _error = text);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _focusLater(_add);
      }
    }
  }

  Future<void> _remove(({String id, String name}) g, String kidName) async {
    final name = g.name.isEmpty ? tr('a profile') : g.name;
    final ok = await confirmSync(
        context,
        tr('Remove {name} as a guardian', {'name': name}),
        tr("{name} then needs the PIN to open {kid}'s page.",
            {'name': name, 'kid': kidName}));
    if (!ok || !mounted) return;
    await context.read<CloudSyncService>().removeGuardian(widget.kidId, g.id);
    _focusLater(_add);
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final viewers = context.watch<ViewerProfileService>();
    final kidName = viewers.profiles
            .where((p) => p.id == widget.kidId)
            .firstOrNull
            ?.displayName ??
        '';
    final guardians = sync.guardiansOf(widget.kidId);
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: [_back, for (final g in guardians) _row(g.id), _add],
        child: SettingsScaffold(
          title: tr('Guardians'),
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    tr("A guardian can change what {name} may see, {name}'s PIN and key, on any TV, without the PIN.",
                        {'name': kidName}),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                for (final g in guardians)
                  TvMenuTile(
                    key: ValueKey('sync-guardian-${g.id}'),
                    focusNode: _row(g.id),
                    icon: Icons.shield_outlined,
                    title: g.name.isEmpty ? tr('a profile') : g.name,
                    subtitle: tr('OK: remove'),
                    onTap: () => unawaited(_remove(g, kidName)),
                  ),
                TvMenuTile(
                  key: const ValueKey('sync-guardian-add'),
                  focusNode: _add,
                  autofocus: true,
                  icon: Icons.add,
                  title: tr('Add a guardian'),
                  onTap: () => unawaited(_addOne(kidName)),
                ),
                if (_busy) const LinearProgressIndicator(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Add a guardian: a profile of this TV that isn't a Kids profile.
class _GuardianPicker extends StatelessWidget {
  const _GuardianPicker({required this.kidName, required this.profiles});
  final String kidName;
  final List<ViewerProfile> profiles;

  @override
  Widget build(BuildContext context) => withTvThemeIfNeeded(
        context,
        (context) => SettingsScaffold(
          title: tr('Add a guardian'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr('Who looks after {name}?', {'name': kidName}),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                for (final (i, p) in profiles.indexed)
                  TvMenuTile(
                    key: ValueKey('sync-guardian-pick-${p.id}'),
                    autofocus: i == 0,
                    leading: ProfilePortrait(profile: p, width: 44, height: 58),
                    title: p.displayName,
                    onTap: () => Navigator.of(context).pop(p.id),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// Settings > Sync > Profiles > a profile > Devices: the devices that show
/// it, this one first.
class SyncProfileDevicesScreen extends StatefulWidget {
  const SyncProfileDevicesScreen({super.key, required this.viewerId});
  final String viewerId;

  @override
  State<SyncProfileDevicesScreen> createState() =>
      _SyncProfileDevicesScreenState();
}

class _SyncProfileDevicesScreenState extends State<SyncProfileDevicesScreen> {
  final _back = FocusNode();
  final _retry = FocusNode();
  final _rows = <String, FocusNode>{};
  List<ProfileDevice>? _list;
  String? _error;
  bool _busy = false;

  FocusNode _row(String id) => _rows.putIfAbsent(id, FocusNode.new);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _back.dispose();
    _retry.dispose();
    for (final n in _rows.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _focusLater(FocusNode node) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && node.context != null) node.requestFocus();
      });

  Future<void> _load({String? focus}) async {
    final sync = context.read<CloudSyncService>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final list = await sync.profileDevices(widget.viewerId);
      if (!mounted) return;
      setState(() => _list = list);
      final keep = list.where((d) => d.slot.id == focus).firstOrNull;
      final first = keep ?? list.firstOrNull;
      _focusLater(first == null ? _back : _row(first.slot.id));
    } catch (e) {
      final text = syncErrorText(e, sync);
      if (text == null) rethrow;
      if (!mounted) return;
      setState(() => _error = text);
      _focusLater(_retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _name(ProfileDevice d) => d.slot.you
      ? tr('This device')
      : d.slot.label?.name ?? tr('A device without a name');

  IconData _icon(ProfileDevice d) => d.sharedTo
      ? Icons.tv
      : switch (d.slot.label?.kind) {
          'tv' => Icons.tv,
          'phone' => Icons.smartphone,
          'computer' => Icons.computer,
          _ => Icons.devices_other,
        };

  /// A TV of another home: no parts, only Remove (asks first).
  Future<void> _removeShared(ProfileDevice d, String name) async {
    final ok = await confirmSync(
        context,
        tr('Remove {name} from that TV', {'name': name}),
        tr('That TV stops getting {name}\'s favourites and history. Sharing again needs a new code.',
            {'name': name}));
    if (!ok || !mounted) return;
    final sync = context.read<CloudSyncService>();
    setState(() => _busy = true);
    try {
      await sync.removeProfileFrom(d.slot.id, widget.viewerId, sharedTo: true);
    } catch (e) {
      final text = syncErrorText(e, sync);
      if (text == null) rethrow;
      if (mounted) setState(() => _error = text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted && _error == null) await _load();
  }

  Future<void> _open(ProfileDevice d, String name) async {
    if (d.sharedTo) return _removeShared(d, name);
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SyncProfileDeviceScreen(
            viewerId: widget.viewerId,
            slot: d.slot.id,
            device: _name(d),
            you: d.slot.you)));
    if (mounted) await _load(focus: d.slot.id);
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final viewers = context.watch<ViewerProfileService>();
    final name = viewers.profiles
            .where((p) => p.id == widget.viewerId)
            .firstOrNull
            ?.displayName ??
        '';
    final list = _list ?? const <ProfileDevice>[];
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: [
          _back,
          for (final d in list) _row(d.slot.id),
          if (_error != null) _retry,
        ],
        child: SettingsScaffold(
          title: tr('{name}\'s devices', {'name': name}),
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    tr('The devices that show {name}. OK on one: what it syncs for {name}.',
                        {'name': name}),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                for (final d in list)
                  TvMenuTile(
                    key: ValueKey('sync-profile-device-${d.slot.id}'),
                    focusNode: _row(d.slot.id),
                    icon: _icon(d),
                    title: _name(d),
                    subtitle: d.sharedTo
                        ? tr('Shared to another home')
                        : [
                            if (!d.slot.you)
                              tr('Last synced: {time}',
                                  {'time': syncAge(d.slot.seen)}),
                            if ({
                              ...sync
                                      .choiceOf(d.slot.id)
                                      .offFor[widget.viewerId] ??
                                  d.off,
                              ...d.deviceOff
                            }.isNotEmpty)
                              tr('Keeps its own: {parts}', {
                                'parts': [
                                  for (final p in SyncPart.values)
                                    if (d.deviceOff.contains(p) ||
                                        (sync
                                                    .choiceOf(d.slot.id)
                                                    .offFor[widget.viewerId] ??
                                                d.off)
                                            .contains(p))
                                      syncPartText(p).$1
                                ].join(', ')
                              }),
                          ].join('\n'),
                    onTap: () => unawaited(_open(d, name)),
                  ),
                if (_busy) const LinearProgressIndicator(),
                if (_error != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
                  TvMenuTile(
                      focusNode: _retry,
                      icon: Icons.refresh,
                      title: tr('Try again'),
                      onTap: () => unawaited(_load())),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings > Sync > Profiles > a profile > Devices > a device: the 8 parts
/// for that profile on that device, and Remove.
class SyncProfileDeviceScreen extends StatefulWidget {
  const SyncProfileDeviceScreen(
      {super.key,
      required this.viewerId,
      required this.slot,
      required this.device,
      required this.you});
  final String viewerId;
  final String slot;

  /// The device's name ("This device" for this one).
  final String device;
  final bool you;

  @override
  State<SyncProfileDeviceScreen> createState() =>
      _SyncProfileDeviceScreenState();
}

class _SyncProfileDeviceScreenState extends State<SyncProfileDeviceScreen> {
  final _back = FocusNode();
  final _nodes = <String, FocusNode>{};
  FocusNode _node(String id) => _nodes.putIfAbsent(id, FocusNode.new);

  @override
  void initState() {
    super.initState();
    // The first part takes the remote (no hunting on a TV).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _node('part-${SyncPart.values.first.id}').requestFocus();
    });
  }

  @override
  void dispose() {
    _back.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  String get _where => widget.you ? tr('this device') : widget.device;

  Future<void> _togglePart(
      CloudSyncService sync, String name, SyncPart part, bool on) async {
    final choice = sync.choiceOf(widget.slot);
    if (choice.off.contains(part)) {
      TopNotice.show(tr('Off for everyone on this device'));
      return;
    }
    if (!sync.canEditProfileOn(widget.slot, widget.viewerId)) {
      TopNotice.show(tr('Change this on that device, or from the mother ship'));
      return;
    }
    final off = {...?choice.offFor[widget.viewerId]};
    if (on) {
      final partName = syncPartText(part).$1;
      final ok = await confirmSync(
          context,
          tr('Sync {part} again', {'part': partName}),
          tr('{name}\'s own {part} on {device} will be replaced by the synced one.',
              {'name': name, 'part': partName, 'device': _where}));
      if (!ok || !mounted) return;
      off.remove(part);
    } else {
      off.add(part);
    }
    await sync.setProfilePartsOff(widget.slot, widget.viewerId, off);
  }

  Future<void> _remove(CloudSyncService sync, String name) async {
    final title = widget.you
        ? tr('Remove {name} from this device', {'name': name})
        : tr('Remove {name} from {device}',
            {'name': name, 'device': widget.device});
    // Another device: only the mother ship (as Profiles on that device).
    if (!widget.you && !sync.canEdit(widget.slot)) {
      TopNotice.show(tr('Change this on that device, or from the mother ship'));
      return;
    }
    final ok = await confirmSync(
        context,
        title,
        tr('{name} no longer shows on {device}. Their settings stay in the sync and on their other devices.',
            {'name': name, 'device': _where}));
    if (!ok || !mounted) return;
    if (widget.you) {
      // The profile in use and the last one shown stay (it says why).
      final viewers = context.read<ViewerProfileService>();
      await ProfilesHereScreen.toggle(context, widget.viewerId, false);
      if (!viewers.isHiddenHere(widget.viewerId)) return;
    } else {
      final choice = sync.choiceOf(widget.slot);
      if (choice.profilesHidden == null) {
        TopNotice.show(tr(
            'Its profiles show here once it has synced with this version of VesperTV.'));
        return;
      }
      final viewers = context.read<ViewerProfileService>();
      final hidden = {...?choice.profilesHidden, widget.viewerId};
      if (viewers.profiles.every((p) => hidden.contains(p.id))) {
        TopNotice.show(tr('At least one profile stays on {device}.',
            {'device': widget.device}));
        return;
      }
      await sync.removeProfileFrom(widget.slot, widget.viewerId);
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final viewers = context.watch<ViewerProfileService>();
    final name = viewers.profiles
            .where((p) => p.id == widget.viewerId)
            .firstOrNull
            ?.displayName ??
        '';
    final choice = sync.choiceOf(widget.slot);
    final off = choice.offFor[widget.viewerId] ?? const <SyncPart>{};
    final editable = sync.canEditProfileOn(widget.slot, widget.viewerId);
    final ids = [for (final p in SyncPart.values) 'part-${p.id}', 'remove'];
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: [_back, for (final id in ids) _node(id)],
        child: SettingsScaffold(
          title:
              tr('{name} on {device}', {'name': name, 'device': widget.device}),
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    tr('A part that is off keeps {name}\'s own copy on {device}: it isn\'t sent to {name}\'s other devices and their changes don\'t arrive there.',
                        {'name': name, 'device': _where}),
                    style: const TextStyle(color: Colors.white70)),
                if (!editable) ...[
                  const SizedBox(height: 8),
                  Text(
                      tr('Change this on that device, or from the mother ship'),
                      key: const ValueKey('sync-profile-read-only'),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 12),
                for (final p in SyncPart.values)
                  TvSwitchListTile(
                    key: ValueKey('sync-profile-part-${p.id}'),
                    focusNode: _node('part-${p.id}'),
                    title: Text(syncPartText(p).$1),
                    subtitle: Text(choice.off.contains(p)
                        ? tr('Off for everyone on this device')
                        : syncPartText(p).$2),
                    value: !choice.off.contains(p) && !off.contains(p),
                    onChanged: (on) =>
                        unawaited(_togglePart(sync, name, p, on)),
                  ),
                const SizedBox(height: 8),
                TvMenuTile(
                  key: const ValueKey('sync-profile-remove'),
                  focusNode: _node('remove'),
                  icon: Icons.person_remove_outlined,
                  title: widget.you
                      ? tr('Remove {name} from this device', {'name': name})
                      : tr('Remove {name} from {device}',
                          {'name': name, 'device': widget.device}),
                  onTap: () => unawaited(_remove(sync, name)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
