// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

import 'sync_parts.dart';

/// What one device of the sync uses (owner, 2026-12-17: "select a device and
/// toggle what is being sync for it and directly on the device also ... a
/// Mother ship device that can control all"). Saved under
/// `AppConstants.keySyncDevicePrefix + slot` (the slot = the id Devices on
/// this sync shows, `syncDeviceSlot`), a synced setting: any device shows
/// it, the device itself and the mother ship change it. A device without
/// one = everything on, no profile hidden (older builds).
class SyncDeviceChoice {
  const SyncDeviceChoice({
    this.name = '',
    this.off = const {},
    this.profilesHidden,
    this.offFor = const {},
    this.locked = false,
    this.by = '',
    this.at = 0,
  });

  /// The device's name when the entry was last written (Devices on this
  /// sync names it from its own label; this is for when it's away).
  final String name;

  /// Parts this device keeps to itself (SyncEngine.skipKey).
  final Set<SyncPart> off;

  /// Profiles this device doesn't offer (Profiles on this device); null =
  /// not known yet: only the device itself fills it in (from Part 1's
  /// device-only key), so an entry the mother ship wrote first never
  /// shows profiles that device had hidden (Monkey's review).
  final Set<String>? profilesHidden;

  /// Parts this device keeps to itself for one profile's settings only
  /// (profile-first sync step 4, a profile's Devices page; owner: "a profile
  /// has also a tab with devices. Where I would see my phone and my box and
  /// toggle"): viewer id -> parts. Added to [off] for that profile's keys.
  final Map<String, Set<SyncPart>> offFor;

  /// What this device keeps to itself for [viewerId]'s settings.
  Set<SyncPart> offForProfile(String viewerId) =>
      {...off, ...?offFor[viewerId]};

  /// The mother ship locked it: the device itself can't change it.
  final bool locked;

  /// Slot of the device that wrote it, and when (ms).
  final String by;
  final int at;

  SyncDeviceChoice copyWith({
    String? name,
    Set<SyncPart>? off,
    Set<String>? profilesHidden,
    Map<String, Set<SyncPart>>? offFor,
    bool? locked,
    required String by,
    required int at,
  }) =>
      SyncDeviceChoice(
        name: name ?? this.name,
        off: off ?? this.off,
        profilesHidden: profilesHidden ?? this.profilesHidden,
        offFor: offFor ?? this.offFor,
        locked: locked ?? this.locked,
        by: by,
        at: at,
      );

  String encode() => jsonEncode({
        if (name.isNotEmpty) 'name': name,
        'off': [
          for (final p in SyncPart.values)
            if (off.contains(p)) p.id
        ],
        if (profilesHidden case final ids?)
          'profilesHidden': ids.toList()..sort(),
        if (offFor.values.any((p) => p.isNotEmpty))
          'offFor': {
            for (final e in offFor.entries)
              if (e.value.isNotEmpty)
                e.key: [
                  for (final p in SyncPart.values)
                    if (e.value.contains(p)) p.id
                ],
          },
        if (locked) 'locked': true,
        'by': by,
        'at': at,
      });

  /// Null when [text] isn't an entry. Unknown part ids (a newer build) are
  /// left out.
  static SyncDeviceChoice? decode(String? text) {
    if (text == null) return null;
    try {
      final m = jsonDecode(text);
      if (m is! Map) return null;
      List<String> strings(Object? v) => v is List
          ? [
              for (final s in v)
                if (s is String) s
            ]
          : const [];
      return SyncDeviceChoice(
        name: m['name'] is String ? m['name'] as String : '',
        off: {
          for (final id in strings(m['off']))
            if (SyncPart.byId(id) case final p?) p
        },
        profilesHidden: m.containsKey('profilesHidden')
            ? strings(m['profilesHidden']).toSet()
            : null,
        offFor: m['offFor'] is Map
            ? {
                for (final e in (m['offFor'] as Map).entries)
                  if (e.key is String)
                    e.key as String: {
                      for (final id in strings(e.value))
                        if (SyncPart.byId(id) case final p?) p
                    },
              }
            : const {},
        locked: m['locked'] == true,
        by: m['by'] is String ? m['by'] as String : '',
        at: m['at'] is num ? (m['at'] as num).toInt() : 0,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Which device is the mother ship (`AppConstants.keySyncMothership`): it
/// changes every device's parts and profiles and can lock them.
class SyncMothership {
  const SyncMothership(this.slot, this.at);
  final String slot;
  final int at;

  String encode() => jsonEncode({'id': slot, 'at': at});

  static SyncMothership? decode(String? text) {
    if (text == null) return null;
    try {
      final m = jsonDecode(text);
      if (m is! Map || m['id'] is! String) return null;
      return SyncMothership(
          m['id'] as String, m['at'] is num ? (m['at'] as num).toInt() : 0);
    } catch (_) {
      return null;
    }
  }
}
