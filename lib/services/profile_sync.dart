// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

import '../utils/constants.dart';
import 'cloud_sync.dart';
import 'profile_keys.dart';
import 'storage_service.dart';
import 'sync_parts.dart';

/// Profile-first sync, step 3 (owner + cillfog, 2026-12-17; plan:
/// https://claude.ai/artifact/Y1WqQRZFrZP7SsiXmjLN49, technical brief
/// C:/Users/aarse/sync-choice-plan/PROFILE-FIRST.md): a profile can have
/// its own sync. Its settings ([profileKeyOwner]) then live in that sync,
/// under the names every profile shares (Main's form), and the household
/// sync leaves them out. The household keeps a note of which profiles have
/// their own sync and how to join it ([ProfileSyncLink]), so every device
/// of the household that shows the profile joins it by itself.

/// The feature a device's label lists when it knows about profile syncs
/// (`SyncDeviceLabel.syncFeatures`). Giving a profile its own sync waits
/// until every device of the household lists it: an older device would read
/// the profile's settings leaving the household as removals and delete them.
const String kProfileSyncFeature = 'profile-sync';

/// Most devices one household takes on VesperTV's server, counted across
/// its own sync and every profile sync it owns (owner, 2026-12-18). The
/// relay limits each sync on its own (`SYNC_MAX_DEVICES`) and can't tell
/// they belong together (by design), so the app keeps this one. A sync on
/// the viewer's own Tuliprox / Dispatcharr has no limit.
const int kHouseholdMaxDevices = 6;

/// Giving a profile its own sync, sharing a profile to another TV or adding
/// a device would take the household past [max] devices ([devices] = how
/// many it has now). Caught as a [SyncDeviceLimit] everywhere.
class SyncHouseholdFull extends SyncDeviceLimit {
  const SyncHouseholdFull(super.max, this.devices);
  final int devices;
  @override
  String toString() => 'SyncHouseholdFull($devices of $max devices)';
}

/// How many devices a household's syncs hold together, each physical device
/// once: [slots] = the places of the household's sync and of every profile
/// sync it owns. A household device uses its household id on the profile
/// syncs it joins (the same relay place), and a device listening for Play
/// on TV seals the same Play on TV id in every label: places sharing either
/// are one device. A TV of another home a profile is shared to counts on
/// top (the extra devices a profile sync has beyond the household's own).
int householdDeviceCount(Iterable<SyncDeviceSlot> slots) {
  final groups = <({Set<String> ids, Set<String> plays})>[];
  for (final d in slots) {
    final play = d.label?.playId;
    final hits = [
      for (final g in groups)
        if (g.ids.contains(d.id) || (play != null && g.plays.contains(play))) g,
    ];
    final merged =
        (ids: <String>{d.id}, plays: <String>{if (play != null) play});
    for (final g in hits) {
      merged.ids.addAll(g.ids);
      merged.plays.addAll(g.plays);
      groups.remove(g);
    }
    groups.add(merged);
  }
  return groups.length;
}

/// Whether [adding] more devices fit a household that has [count]: always
/// on the viewer's own server ([server] not null), else up to
/// [kHouseholdMaxDevices].
bool householdHasRoom(int count, {int adding = 1, SyncServer? server}) =>
    server != null || count + adding <= kHouseholdMaxDevices;

/// The kind of a Share on another TV code (cloud_transfer.dart's sealed
/// envelope): never read as a Transfer or a sync link.
const String kProfileShareKind = 'profile-share';

/// One profile's own sync, as the household's note holds it
/// ([AppConstants.keySyncProfileSyncs]).
class ProfileSyncLink {
  const ProfileSyncLink(
      {required this.secret, this.server, this.by = '', this.at = 0});

  /// The profile sync's secret (sealed inside the household's sync like
  /// everything else in it).
  final List<int> secret;

  /// Where it lives; null = VesperTV's server.
  final SyncServer? server;

  /// Slot of the device that made it, and when (ms).
  final String by;
  final int at;

  Map<String, Object?> toJson() => {
        's': base64Url.encode(secret),
        if (server != null) 'server': server!.toJson(),
        if (by.isNotEmpty) 'by': by,
        if (at != 0) 'at': at,
      };

  static ProfileSyncLink? fromJson(Object? json) {
    if (json is! Map) return null;
    try {
      final secret = base64Url.decode(json['s'] as String);
      if (secret.length != kSyncSecretLength) return null;
      return ProfileSyncLink(
          secret: secret,
          server: SyncServer.fromJson(json['server']),
          by: json['by'] is String ? json['by'] as String : '',
          at: json['at'] is num ? (json['at'] as num).toInt() : 0);
    } catch (_) {
      return null;
    }
  }

  /// One note entry's text ([AppConstants.keySyncProfileSyncs] + viewer).
  String encode() => jsonEncode(toJson());

  static ProfileSyncLink? decode(String? text) {
    if (text == null || text.isEmpty) return null;
    try {
      return ProfileSyncLink.fromJson(jsonDecode(text));
    } catch (_) {
      return null;
    }
  }
}

/// The profiles with their own sync in [values] (sync values, tagged form):
/// the viewer ids of their note entries.
Set<String> profileSyncViewersIn(Map<String, Object?> values) {
  const prefix = AppConstants.keySyncProfileSyncs;
  return {
    for (final e in values.entries)
      if (e.key.startsWith(prefix) &&
          e.value is Map &&
          ProfileSyncLink.decode((e.value as Map)['v'] as String?) != null)
        e.key.substring(prefix.length),
  };
}

/// The viewer of a note entry's key; null when [key] isn't one.
String? profileSyncNoteViewer(String key) =>
    key.startsWith(AppConstants.keySyncProfileSyncs)
        ? key.substring(AppConstants.keySyncProfileSyncs.length)
        : null;

/// What the household sync leaves out: the settings of the profiles in
/// [viewers] (they have their own sync).
bool householdLeavesOut(String key, Set<String> viewers) {
  if (viewers.isEmpty) return false;
  final owner = profileKeyOwner(key);
  return owner != null && viewers.contains(owner);
}

/// The data of one profile's own sync: [viewerId]'s settings on this device,
/// named as every profile shares them ([canonicalProfileKey]), so the same
/// profile can sit under another id on another device (every install's
/// first profile is Main). Only profile settings ever come in: a household
/// or device setting in a profile sync is never written.
class ProfileSyncData implements SyncData {
  ProfileSyncData(this.storage, this.viewerId);

  final StorageService storage;

  /// The profile's id on this device.
  final String viewerId;

  @override
  Future<Map<String, Object?>> exportForSync() async {
    // Shared here from another home: its settings for this TV's own
    // playlists (hidden groups, positions on them...) stay on this TV.
    final local = storage.isGuestProfile(viewerId)
        ? storage.householdPlaylistIds()
        : const <String>{};
    final out = <String, Object?>{
      for (final e in storage.exportForSync().entries)
        if (profileKeyOwner(e.key) == viewerId &&
            !local.any((id) => e.key.contains(id)))
          canonicalProfileKey(e.key): e.value,
    };
    final playlists = storage.profilePlaylistsFor(viewerId);
    if (playlists != null) {
      out[AppConstants.keyProfilePlaylists] = {'t': 's', 'v': playlists};
    }
    final me =
        storage.getViewerProfiles().where((p) => p.id == viewerId).firstOrNull;
    if (me != null) {
      out[AppConstants.keyProfileRecord] = {
        't': 's',
        'v': jsonEncode({
          'name': me.name,
          'colorIndex': me.colorIndex,
          'isRestricted': me.isRestricted,
          if (me.isLocked) 'isLocked': true,
        }),
      };
    }
    return out;
  }

  /// Whether [key] (a profile sync's name) may be written here.
  static bool _accepts(String key) =>
      !key.contains(AppConstants.viewerKeySuffix) && isProfileKeyBase(key);

  @override
  Future<void> applySyncChanges(
      Map<String, Object?> changed, Set<String> removed) async {
    // A TV this profile is shared to shows its details as they come (a
    // household device has them in the household's list of profiles).
    if (changed[AppConstants.keyProfileRecord] case {'v': final String v}) {
      if (storage.isGuestProfile(viewerId)) {
        try {
          final record = jsonDecode(v);
          if (record is Map) {
            await storage.setGuestProfileRecord(
                viewerId, record.cast<String, Object?>());
          }
        } on FormatException {
          // A newer build's form: kept as it is here.
        }
      }
    }
    const lists = AppConstants.keyProfilePlaylists;
    if (changed[lists] case {'v': final String v}) {
      await storage.setProfilePlaylists(viewerId, v);
    } else if (removed.contains(lists)) {
      await storage.setProfilePlaylists(viewerId, null);
    }
    await storage.applySyncChanges({
      for (final e in changed.entries)
        if (_accepts(e.key)) localProfileKey(e.key, viewerId): e.value,
    }, {
      for (final key in removed)
        if (_accepts(key)) localProfileKey(key, viewerId),
    });
  }
}

/// A device of the household is on a version that doesn't know profile
/// syncs ([kProfileSyncFeature]): [devices] are their names ('' = a device
/// without a name).
class ProfileSyncNotReady implements Exception {
  const ProfileSyncNotReady(this.devices);
  final List<String> devices;
  @override
  String toString() => 'ProfileSyncNotReady(${devices.length} device(s))';
}

/// One row of a profile's Devices page ([CloudSyncService.profileDevices]).
class ProfileDevice {
  const ProfileDevice(
      {required this.slot,
      required this.off,
      required this.deviceOff,
      required this.canEdit,
      this.sharedTo = false});

  /// The device (name, kind, last seen, this device or not).
  final SyncDeviceSlot slot;

  /// What it keeps to itself for this profile's settings.
  final Set<SyncPart> off;

  /// What it keeps to itself for everything (This device's switches): off
  /// for the profile too, whatever [off] says.
  final Set<SyncPart> deviceOff;

  /// Whether this device may change [off] there.
  final bool canEdit;

  /// A TV of another home the profile is shared to (Remove takes it off
  /// there: `removeProfileFrom(..., sharedTo: true)`).
  final bool sharedTo;
}

/// A Kids profile needs its own PIN before it is shared to another home's
/// TV (that home doesn't know this one's PIN).
class ProfileSyncNeedsPin implements Exception {
  const ProfileSyncNeedsPin();
  @override
  String toString() => 'ProfileSyncNeedsPin';
}
