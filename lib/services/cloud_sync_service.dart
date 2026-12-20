import 'dart:async';
import 'dart:convert';

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState, StringCharacters;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/l10n.dart';
import '../models/playlist_profile.dart';
import '../models/viewer_profile.dart';
import 'cloud_sync.dart';
import 'profile_keys.dart' show profileKeyOwner;
import 'profile_sync.dart';
import 'cloud_transfer.dart'
    show CloudTransfer, VaultKeys, downloadCloudTransfer, uploadCloudTransfer;
import 'device_memory_service.dart' show DeviceTypeService;
import 'app_log.dart' show AppLog;
import 'device_transfer.dart' show TransferError, TransferException;
import 'dispatcharr.dart' show Dispatcharr;
import 'perf_diagnostics.dart';
import 'play_on_tv/play_on_tv_protocol.dart'
    show PlayOnTvSyncAccess, PlayOnTvSyncKeys;
import '../utils/constants.dart';
import '../utils/desktop_platform.dart' show isAppleTv;
import 'storage_service.dart';
import 'sync_device_choice.dart';
import 'sync_parts.dart';
import 'sync_merge.dart'
    show SyncSnapshot, keepSyncListWhenMissing, syncViewerIds;
import 'tuliprox.dart' show Tuliprox;

/// A playlist's server login: Xtream's, or an M3U link's `username` /
/// `password` (Tuliprox's `get.php`). Null = none.
({String server, String user, String pass})? playlistServerLogin(
    PlaylistProfile p) {
  if (p.mode == 'xtream') {
    final server = p.xtreamServer ?? '';
    final user = p.xtreamUsername ?? '';
    final pass = p.xtreamPassword ?? '';
    if (server.isEmpty || user.isEmpty || pass.isEmpty) return null;
    return (server: server, user: user, pass: pass);
  }
  final u = Uri.tryParse(p.m3uUrl ?? '');
  if (u == null || u.host.isEmpty) return null;
  final user = u.queryParameters['username'] ?? '';
  final pass = u.queryParameters['password'] ?? '';
  if (user.isEmpty || pass.isEmpty) return null;
  return (server: '${u.scheme}://${u.authority}', user: user, pass: pass);
}

/// What Settings > Sync shows (dev-notes/cloud-sync.md).
enum SyncStatus {
  /// This device doesn't sync.
  off,

  /// Linked; [CloudSyncService.lastSync] says when it last worked.
  on,

  /// The sync code was reset on another device: link this one again.
  revoked,

  /// The sync already has [kSyncMaxDevices] devices, so this one was
  /// refused (joining, or its slot expired after 30 days unused). It
  /// doesn't sync; one of the others must stop syncing first, or it
  /// removes one in Devices on this sync ([CloudSyncService.canListDevices]).
  full,

  /// Another device removed this one in Devices on this sync: link it
  /// again to sync.
  removed,
}

/// This device as Devices on this sync shows it: the model on Android,
/// the computer's name, else the kind of device.
Future<SyncDeviceLabel> describeSyncDevice() async {
  var app = '';
  try {
    app = (await PackageInfo.fromPlatform()).version;
  } catch (_) {}
  if (isAppleTv) return SyncDeviceLabel(name: 'Apple TV', kind: 'tv', app: app);
  if (Platform.isAndroid) {
    Future<String> prop(String name) async {
      try {
        return '${(await Process.run('getprop', [name])).stdout}'.trim();
      } catch (_) {
        return '';
      }
    }

    final maker = await prop('ro.product.manufacturer');
    final model = await prop('ro.product.model');
    var tv = false;
    try {
      tv = await DeviceTypeService.isTelevision();
    } catch (_) {}
    String? given;
    try {
      given = await DeviceTypeService.deviceName();
    } catch (_) {}
    return SyncDeviceLabel(
        name: pickSyncDeviceName(given, maker, model,
            fallback: tv ? 'Android TV' : 'Android'),
        kind: tv ? 'tv' : 'phone',
        app: app);
  }
  if (Platform.isIOS) {
    return SyncDeviceLabel(name: 'iPhone / iPad', kind: 'phone', app: app);
  }
  final os = Platform.isWindows
      ? 'Windows'
      : Platform.isMacOS
          ? 'Mac'
          : Platform.isLinux
              ? 'Linux'
              : Platform.operatingSystem;
  var host = '';
  try {
    host = Platform.localHostname.split('.').first;
  } catch (_) {}
  return SyncDeviceLabel(
      name: host.isEmpty || host == 'localhost' ? os : '$os · $host',
      kind: 'computer',
      app: app);
}

/// The name the user gave the device in Android's settings when there is
/// one that says more than the model ("Living room box" over "Formuler Z11
/// Pro MAX"); else [syncDeviceName]. A name equal to the model or to maker +
/// model (case and spaces aside) is the factory default, not a choice, and
/// so is a generic one a box ships with ("Android TV", "Google TV", ...).
/// Trimmed, at most 40 characters (whole characters: no split emoji).
@visibleForTesting
String pickSyncDeviceName(String? given, String maker, String model,
    {required String fallback}) {
  final model0 = syncDeviceName(maker, model, fallback: fallback);
  final name = (given ?? '').trim();
  if (name.isEmpty) return model0;
  String key(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\p{P}]+', unicode: true), '');
  final k = key(name);
  if (k == key(model) ||
      k == key(model0) ||
      k == key('$maker$model') ||
      _genericDeviceNames.contains(k) ||
      _amazonAccountName.hasMatch(name)) {
    return model0;
  }
  final chars = name.characters;
  return chars.length <= 40 ? name : chars.take(40).toString().trimRight();
}

/// Names a device carries without anyone choosing them (compared through
/// the case-, space- and punctuation-blind key): they say less than the
/// model does.
const _genericDeviceNames = {
  'androidtv',
  'googletv',
  'smarttv',
  'tvbox',
  'androidbox',
  'androidtvbox',
  'android',
  'tv',
  'box',
  'firetv',
  'amazonfiretv',
  'androidtvdevice',
  'mediaplayer',
  'streamingdevice',
};

/// Amazon makes these from the account's first name ("Alex's Fire TV",
/// "Alex’s 2nd Fire TV Stick"): never shown, they would put that name on
/// the Wi-Fi, in Remote assistance and as the V-Musik server's name.
final _amazonAccountName = RegExp(
    r"^.+['\u2019]s( \d+(st|nd|rd|th))? fire tv( stick| cube| \w+)*$",
    caseSensitive: false);

/// "onn" + "onn 4K Pro Streaming Device" -> the model alone; a model
/// without its maker gets it in front ("Homatics Box R 4K Plus").
@visibleForTesting
String syncDeviceName(String maker, String model, {required String fallback}) {
  maker = maker.trim();
  model = model.trim();
  if (model.isEmpty) return maker.isEmpty ? fallback : maker;
  if (maker.isEmpty || model.toLowerCase().startsWith(maker.toLowerCase())) {
    return model;
  }
  return '${maker[0].toUpperCase()}${maker.substring(1)} $model';
}

/// The app's cloud sync: owns the [SyncEngine], keeps its state in the
/// support folder, and is what the Settings > Sync screen calls. Every
/// action throws [TransferException] when the relay can't be reached
/// (same errors and messages as Transfer).
///
/// When to sync (start, resume, after changes, every 5 minutes) and
/// applying other devices' changes to the running app are wired by the
/// app, not the screen.
class CloudSyncService extends ChangeNotifier {
  CloudSyncService(this._storage,
      {SyncStore? store, SyncStore Function(String viewerId)? profileStore})
      : _store = store,
        _profileStore = profileStore {
    AppLog.syncSection = diagnostics;
    SyncServer.authFor ??= _tuliproxAuth;
  }

  /// A sync kept on a Tuliprox signs in as its playlist user.
  static Future<Map<String, String>> _tuliproxAuth(SyncServer server,
          {bool fresh = false}) =>
      server.tuliprox
          ? Tuliprox.instance
              .syncAuth(server.base, server.user, server.pass, fresh: fresh)
          : Future.value(const <String, String>{});

  final StorageService _storage;
  SyncStore? _store;
  SyncEngine? _engine;

  /// Where each profile's own sync keeps its state (tests give their own).
  final SyncStore Function(String viewerId)? _profileStore;

  /// The engines of the profiles with their own sync that this device runs
  /// (profile_sync.dart), by viewer id.
  final Map<String, SyncEngine> _profileEngines = {};

  /// Each profile sync's last success / failure on this device.
  final Map<String, DateTime> _profileLastSync = {};
  final Map<String, Object> _profileError = {};

  SyncStatus _status = SyncStatus.off;
  SyncStatus get status => _status;

  DateTime? _lastSync;
  DateTime? get lastSync => _lastSync;

  bool _syncing = false;
  bool get syncing => _syncing;

  /// Settings from other devices waiting for the next launch (playlists,
  /// Media Hub sources...): the Sync screen offers Restart now.
  bool _restartNeeded = false;
  bool get restartNeeded => _restartNeeded;

  /// The last sync's error, cleared by the next success.
  TransferException? _lastError;
  TransferException? get lastError => _lastError;

  /// Where this device's sync lives: null = VesperTV's server, else the
  /// viewer's Tuliprox ([moveTo]).
  SyncServer? _server;
  SyncServer? get server => _server;

  /// Why the sync's Tuliprox or Dispatcharr refused the last sync (sync
  /// turned off / not there, sign-in refused, out of room, too big);
  /// cleared by the next success. Settings offers to move the sync back to
  /// VesperTV's server.
  SyncServerRefused? _refusal;
  SyncServerRefused? get serverRefusal => _refusal;
  SyncServerProblem? get serverProblem => _refusal?.problem;

  /// The sync outgrew the Dispatcharr it was kept on and moved back to
  /// VesperTV's server on its own (until the app closes or the sync moves
  /// again): Settings says so.
  ({SyncServer from, SyncServerRefused why})? _movedBack;
  ({SyncServer from, SyncServerRefused why})? get movedBack => _movedBack;

  /// The Tuliprox root this device left for the renamed one
  /// ([renameTuliproxRoot]) until a sync goes through there: a failed one
  /// puts it back.
  SyncServer? _renamedFrom;

  /// When [renameTuliproxRoot] last asked the server (at most every 6 h).
  DateTime? _renameAsked;

  /// Tests replace it: the sync path Tuliprox offers [user] on [base] now.
  @visibleForTesting
  static Future<String?> Function(String base, String user, String pass)
      tuliproxSyncRoutes = Tuliprox.instance.syncRoutesFor;

  /// The copy this device synced with said the sync moved ([SyncMoved]):
  /// [syncNow] follows it.
  ({SyncServer? server})? _follow;

  /// The sync that refused this device for the limit (memory only, until
  /// the app closes): Devices on this sync can still list it and make
  /// room, then [joinAgain].
  ({List<int> secret, String? deviceId, SyncServer? server})? _refused;

  /// Whether Settings can show Devices on this sync.
  bool get canListDevices =>
      _status == SyncStatus.on ||
      (_status == SyncStatus.full && _refused != null);

  /// Tests: what [describeSyncDevice] gives.
  @visibleForTesting
  static Future<SyncDeviceLabel> Function() describe = describeSyncDevice;

  Future<SyncDeviceLabel?>? _label;
  Future<String?> _deviceLabel() async {
    final base = await (_label ??= describe()
        .then<SyncDeviceLabel?>((l) => l)
        .catchError((Object _) => null));
    if (base == null) return null;
    final labelled = SyncDeviceLabel(
        name: base.name,
        kind: base.kind,
        app: base.app,
        syncFeatures: const [kProfileSyncFeature]);
    final play = playOnTvLabel?.call();
    return (play == null
            ? labelled
            : labelled.withPlayOnTv(
                playId: play.id,
                lanHost: play.host,
                lanPort: play.port,
                features: play.features))
        .encode();
  }

  /// Play on TV's part of this device's label while it listens (its id and
  /// Wi-Fi address), set by PlayOnTv; null = nothing to add.
  static ({String id, String? host, int? port, List<String> features})?
      Function()? playOnTvLabel;

  /// This device's name as Devices on this sync shows it (Play on TV's
  /// notices); null until known.
  Future<String?> deviceName() async {
    final base = await (_label ??= describe()
        .then<SyncDeviceLabel?>((l) => l)
        .catchError((Object _) => null));
    return base?.name;
  }

  /// Play on TV started or stopped listening: when this device's label
  /// changed (its Wi-Fi address), one light sync takes it to the relay now
  /// instead of at the next 5-minute sync (a 304 when nothing else changed).
  Future<void> refreshPlayOnTvLabel() async {
    if (_syncing) return;
    // The household's sync and every profile sync this device is on (a
    // phone on a profile's sync looks for TVs there too).
    final engines = [
      if (_status == SyncStatus.on && _engine != null) _engine!,
      ..._profileEngines.values,
    ];
    if (engines.isEmpty) return;
    final label = await _deviceLabel();
    if (label == null || engines.every((e) => e.deviceLabel == label)) return;
    try {
      await syncNow(pushLocal: false);
    } catch (e) {
      debugPrint('Sync: label update failed ($e)');
    }
  }

  ({List<int> secret, PlayOnTvSyncKeys keys, VaultKeys vault})? _playKeys;

  /// Play on TV's keys of each profile sync, by its secret.
  final Map<String, ({PlayOnTvSyncKeys keys, VaultKeys vault})> _profilePlayKeys =
      {};

  /// Play on TV through every sync this device is on: the household's
  /// ([playOnTvAccess], first) and each profile sync it has joined, its own
  /// profiles' or one shared here from another home
  /// ([PlayOnTvSyncAccess.viewer] = that profile). cillfog (2026-12-18): a
  /// phone on profile A's sync only and a Fire Stick with A shared to it
  /// found each other on the Wi-Fi, never away from it (only the household
  /// sync's relay path was used).
  Future<List<PlayOnTvSyncAccess>> playOnTvAccesses() async {
    final out = <PlayOnTvSyncAccess>[];
    final home = await playOnTvAccess();
    if (home != null) out.add(home);
    for (final MapEntry(key: viewer, value: engine)
        in _profileEngines.entries.toList()) {
      if (_profileError.containsKey(viewer)) continue;
      final SyncState? state;
      try {
        state = await engine.store.load();
      } catch (_) {
        continue;
      }
      final deviceId = state?.deviceId;
      if (state == null || deviceId == null) continue;
      final cacheKey = base64Url.encode(state.secret);
      final cached = _profilePlayKeys[cacheKey] ??= (
        keys: await PlayOnTvSyncKeys.fromSecret(state.secret),
        vault: await VaultKeys.fromMaster(state.secret),
      );
      if (out.any((a) => a.syncId == cached.vault.id)) continue;
      out.add(PlayOnTvSyncAccess(
          syncId: cached.vault.id,
          token: cached.vault.token,
          deviceId: deviceId,
          keys: cached.keys,
          viewer: viewer,
          relayRoot: state.server == null ? SyncServer.relayRoot : null));
    }
    if (_profilePlayKeys.length > 16) _profilePlayKeys.clear();
    return out;
  }

  /// The devices of the sync [access] is on (Play on TV's TV list): the
  /// household's Devices list, or that profile sync's.
  Future<SyncDeviceSlots> playOnTvDevicesOn(PlayOnTvSyncAccess access) async {
    final viewer = access.viewer;
    if (viewer == null) return devices();
    final link = _storage.getProfileSyncs()[viewer] ??
        _storage.getGuestProfileLinks()[viewer];
    if (link == null) return const SyncDeviceSlots(kSyncMaxDevices, []);
    final client = await SyncClient.forSecret(link.secret,
        deviceId: access.deviceId, server: link.server);
    try {
      return await client.devices();
    } finally {
      client.close();
    }
  }

  /// Play on TV: this device's place on its sync (null = not syncing), with
  /// the keys every device of the sync derives from its secret. The relay
  /// path only when the sync lives on VesperTV's relay.
  Future<PlayOnTvSyncAccess?> playOnTvAccess() async {
    if (_status != SyncStatus.on) return null;
    final state = await (await _ensureEngine()).store.load();
    final deviceId = state?.deviceId;
    if (state == null || deviceId == null) return null;
    var cached = _playKeys;
    if (cached == null || !listEquals(cached.secret, state.secret)) {
      cached = _playKeys = (
        secret: List<int>.of(state.secret),
        keys: await PlayOnTvSyncKeys.fromSecret(state.secret),
        vault: await VaultKeys.fromMaster(state.secret),
      );
    }
    return PlayOnTvSyncAccess(
        syncId: cached.vault.id,
        token: cached.vault.token,
        deviceId: deviceId,
        keys: cached.keys,
        relayRoot: state.server == null ? SyncServer.relayRoot : null);
  }

  Future<SyncEngine> _ensureEngine() async {
    final existing = _engine;
    if (existing != null) return existing;
    if (_store == null) await _ensureSupportDir();
    _store ??= FileSyncStore('$_supportDir/cloud_sync.json');
    final engine = _newEngine();
    // Before anything syncs (the launch's held keys included): the parts
    // this device keeps to itself.
    await _followOwnChoice(engine, take: false);
    return engine;
  }

  SyncEngine _newEngine() {
    return _engine = SyncEngine(_store!, _StorageSyncData(_storage),
        newestFirst: isHistoryKey,
        keepWhenMissing: (key) {
          final viewers = {
            AppConstants.mainViewerId,
            for (final p in _storage.getViewerProfiles()) p.id,
          };
          return keepHistoryWhenMissing(key, viewers) ||
              keepSyncListWhenMissing(key, viewers);
        },
        keepWhenServerMissing: (key, server) =>
            keepSyncListWhenMissing(key, syncViewerIds(server)))
      // Profiles with their own sync: their settings stay out of the
      // household's (profile_sync.dart). The note may arrive in this round.
      ..leaveOut = _profileSyncViewers
      ..leavesOutKey = householdLeavesOut
      ..takeServerFor = _putBackElsewhere;
  }

  /// The profiles the household leaves out this round: the ones the
  /// server's note lists (the note is the household's word: when another
  /// device put a profile back, this device's own copy of the note still
  /// lists it, and leaving it out by that copy stripped its settings from
  /// the household's server), and the ones shared here from another home
  /// (never in the household). Minus the ones this device is putting back.
  Set<String> _profileSyncViewers(Map<String, Object?> serverValues) => {
        ..._storage.getGuestProfileIds(),
        ...profileSyncViewersIn(serverValues),
      }..removeAll(_returning);

  /// The settings of profiles another device put back into the household
  /// since the last round (the last synced note listed them, the server's
  /// doesn't): that device's copy wins over this one's.
  bool Function(String key)? _putBackElsewhere(
      Map<String, Object?> base, Map<String, Object?> server) {
    final back = profileSyncViewersIn(base)
        .difference(profileSyncViewersIn(server))
        .difference(_returning);
    if (back.isEmpty) return null;
    debugPrint('ProfileSync: ${back.length} profile(s) back in the household '
        'from another device');
    return (key) {
      final owner = profileKeyOwner(key);
      return owner != null && back.contains(owner);
    };
  }

  /// Profiles this device is putting back into the household
  /// ([returnToHousehold]): their settings go up in the same round that
  /// takes their note entry away (the server's entry still lists them).
  final Set<String> _returning = {};

  /// Profiles being given their own sync right now ([giveOwnSync]): a
  /// timed round doesn't stop their new engine before the note says so.
  final Set<String> _giving = {};

  /// The profile syncs' round running now: a second one waits for it.
  Future<int>? _profilesRunning;

  /// Reads the saved state; call once at startup.
  Future<void> init() async {
    final engine = await _ensureEngine();
    final state = await engine.store.load();
    _status = state == null ? SyncStatus.off : SyncStatus.on;
    _lastSync = state?.lastSync;
    _server = state?.server;
    notifyListeners();
  }

  /// The Tuliprox servers this device's playlists can keep the sync on
  /// (Tuliprox 3.3.215+ with Vesper sync on for that playlist user), one
  /// per server. Signs those playlist users in to the Player API.
  Future<List<SyncServer>> tuliproxHomes() async {
    final logins = [
      for (final p in _storage.getPlaylists())
        if (playlistServerLogin(p) case final login?) login,
    ];
    final homes = await Tuliprox.instance.syncHomes(logins);
    return [
      for (final h in homes)
        SyncServer(h.root,
            tuliprox: true, base: h.base, user: h.user, pass: h.pass),
    ];
  }

  /// The Dispatcharr signed in at Settings > Dispatcharr, as a place for
  /// the sync (its App Data, Dispatcharr 0.33+); null = none signed in.
  /// Nothing is asked of the server here: [moveTo] checks it.
  SyncServer? dispatcharrHome() {
    final login = Dispatcharr.instance.login.value;
    if (login == null) return null;
    return SyncServer.dispatcharrAt(login.server,
        apiKey: login.apiKey, user: login.username);
  }

  /// Keeps the sync on [target] from now on: a Tuliprox from
  /// [tuliproxHomes] or the [dispatcharrHome] (no device limit), or null =
  /// back to VesperTV's server. A Dispatcharr is refused
  /// ([SyncServerProblem.tooBig] / [SyncServerProblem.full]) when the sync
  /// doesn't fit in what it keeps for one app. [target] is checked first (throws [TransferException] /
  /// [SyncServerRefused], nothing changed). Then this device writes the
  /// note that sends the others there ([AppConstants.keySyncHome]) into the
  /// old copy, moves, and uploads everything there; the other devices
  /// follow at their next sync ([syncNow]). Everything keeps syncing, every
  /// playlist (Tuliprox or not): the server only holds the sealed data.
  Future<void> moveTo(SyncServer? target) async {
    if (_status != SyncStatus.on) return;
    final engine = await _ensureEngine();
    final state = await engine.store.load();
    if (state == null || state.server == target) return;
    final probe = await SyncClient.forSecret(state.secret, server: target);
    try {
      try {
        await probe.fetch();
      } on SyncMoved {
        // An old copy there that moved away: this device replaces it.
      }
      await probe.checkRoomFor(state.base ?? SyncSnapshot.empty);
    } finally {
      probe.close();
    }
    await _storage.setSyncHome(await engine.homeNote(target));
    // The old copy tells the other devices. One that can't take it (a
    // Tuliprox that turned sync off) is left: its devices are refused too
    // and move back the same way.
    await _syncOnce();
    if (_status != SyncStatus.on) return;
    await engine.switchTo(target, follow: false);
    _server = target;
    _refusal = null;
    _movedBack = null;
    notifyListeners();
    await _syncOnce();
  }

  /// The sync grew past what the Dispatcharr [from] keeps for one app (or
  /// what's left of its user's total): back to VesperTV's server, on its
  /// own. The note to the others goes into the relay copy (like [moveTo])
  /// and into the Dispatcharr copy ([SyncClient.markMoved]), so devices that
  /// only read follow too.
  Future<int> _moveBackFrom(SyncServer from, SyncServerRefused why) async {
    final engine = await _ensureEngine();
    final state = await engine.store.load();
    if (state == null || state.server != from) return 0;
    debugPrint('Sync: the sync outgrew $from ($why): back to VesperTV\'s '
        'server');
    await _storage.setSyncHome(await engine.homeNote(null));
    final client = await SyncClient.forSecret(state.secret, server: from);
    try {
      await client.markMoved(null);
    } catch (e) {
      // Devices still there hit the same limit at their next upload.
      debugPrint('Sync: couldn\'t leave the note on $from ($e)');
    } finally {
      client.close();
    }
    await engine.switchTo(null, follow: false);
    _server = null;
    _refusal = null;
    _movedBack = (from: from, why: why);
    notifyListeners();
    return await _syncOnce() ?? 0;
  }

  /// First device: a new sync from this device's data.
  Future<void> setUp() async {
    final engine = await _ensureEngine();
    await _forgetChoices();
    await engine.start(newSyncSecret());
    _status = SyncStatus.on;
    await syncNow();
  }

  /// Joins the sync a 16-digit link code points to (shown on a linked
  /// device). Throws [TransferException] (`notFound` = wrong or expired).
  Future<void> joinWithLinkCode(String code) async {
    final link = await downloadSyncLink(code);
    await _join(link.secret, server: link.server);
  }

  /// Joins with a recovery code. False when the code isn't valid (typo);
  /// a valid code whose sync was deleted after 3 months unused starts a
  /// new one from this device.
  Future<bool> joinWithRecoveryCode(String code) async {
    final secret = parseSyncRecoveryCode(code);
    if (secret == null) return false;
    await _join(secret);
    return true;
  }

  /// Throws [SyncDeviceLimit] when the sync already has its devices
  /// (nothing is kept on this device then). [server]: where a link code
  /// says the sync lives; else a Tuliprox of this device's playlists that
  /// holds it, else VesperTV's server (whose old copy may send this device
  /// on: [syncNow]).
  Future<void> _join(List<int> secret, {SyncServer? server}) async {
    final engine = await _ensureEngine();
    server ??= await _tuliproxHolding(secret);
    await _forgetChoices();
    await engine.start(secret, server: server);
    _server = server;
    _refusal = null;
    _status = SyncStatus.on;
    await syncNow();
    if (_status == SyncStatus.full) {
      throw const SyncDeviceLimit(kSyncMaxDevices);
    }
  }

  /// Devices on this sync: its places, most recently seen first, with the
  /// names the devices sealed. Throws [TransferException].
  Future<SyncDeviceSlots> devices() async {
    final who = await _devicesAccess();
    if (who == null) return const SyncDeviceSlots(kSyncMaxDevices, []);
    final label = await _deviceLabel();
    final client = await SyncClient.forSecret(who.secret,
        deviceId: who.deviceId,
        label: _status == SyncStatus.on ? label : null,
        server: who.server);
    try {
      return await client.devices();
    } on SyncRevoked {
      await _onRevokedOutsideSync();
      return const SyncDeviceSlots(kSyncMaxDevices, []);
    } finally {
      client.close();
    }
  }

  /// Frees another device's place ([SyncDeviceSlot.id]): it stops syncing
  /// at its next sync. Throws [TransferException].
  Future<void> removeDevice(String slot) async {
    final who = await _devicesAccess();
    if (who == null) return;
    final client = await SyncClient.forSecret(who.secret, server: who.server);
    try {
      await client.removeDevice(slot);
      debugPrint('Sync: removed a device from this sync');
      // Its entry goes too (and the mother ship's place, if it held it).
      await _storage.setSyncDeviceChoice(slot, null);
      if (_storage.getSyncMothership()?.slot == slot) {
        await _storage.setSyncMothership(null);
      }
      noteLocalChange();
    } on SyncRevoked {
      await _onRevokedOutsideSync();
    } finally {
      client.close();
    }
  }

  // ------------------------------------------------ What each device uses

  /// The parts this device keeps to itself, as the engine uses them now.
  Set<SyncPart> _partsOff = const {};
  Set<SyncPart> get partsOff => _partsOff;

  /// The parts this device keeps to itself for one profile's settings
  /// (a profile's Devices page), as the engine uses them now.
  Map<String, Set<SyncPart>> _partsOffFor = const {};

  /// Each profile sync's parts off here, as its engine uses them now.
  final Map<String, Set<SyncPart>> _profileOffs = {};

  /// A round run by [_syncOnce] for a part the mother ship turned back on.
  bool _followingChoice = false;

  /// This device's place on the sync (Devices on this sync's id); null when
  /// it doesn't sync.
  String? get ownSlot => _storage.getSyncOwnSlot();

  /// [slot]'s entry; none = everything on, no profile hidden.
  SyncDeviceChoice choiceOf(String slot) =>
      _storage.getSyncDeviceChoice(slot) ?? const SyncDeviceChoice();

  SyncMothership? get mothership => _storage.getSyncMothership();

  /// This device is the mother ship.
  bool get isMothership {
    final own = ownSlot;
    return own != null && mothership?.slot == own;
  }

  /// Whether this device may change [slot]'s parts / profiles: the mother
  /// ship any device's, a device its own unless the mother ship locked it.
  bool canEdit(String slot) =>
      isMothership || (slot == ownSlot && !choiceOf(slot).locked);

  /// Takes this device's place and parts from storage into the engine.
  /// [take]: a part turned back on (here or by the mother ship) takes the
  /// synced copy ([SyncEngine.takeSynced]); true when one did.
  Future<bool> _followOwnChoice(SyncEngine engine, {bool take = true}) async {
    final state = await engine.store.load();
    final id = state?.deviceId;
    final slot = id == null ? null : syncDeviceSlot(id);
    if (slot != _storage.getSyncOwnSlot()) {
      await _storage.setSyncOwnSlot(slot);
    }
    final choice = slot == null
        ? const SyncDeviceChoice()
        : (_storage.getSyncDeviceChoice(slot) ?? const SyncDeviceChoice());
    final off = choice.off;
    final offFor = {
      for (final e in choice.offFor.entries)
        if (e.value.isNotEmpty) e.key: Set<SyncPart>.unmodifiable(e.value)
    };
    final before = _partsOff;
    final beforeFor = _partsOffFor;
    if (setEquals(before, off) &&
        _sameOffFor(beforeFor, offFor) &&
        (engine.skipKey == null) == (off.isEmpty && offFor.isEmpty)) {
      return false;
    }
    final oldSkip = syncSkipForDevice(before, beforeFor);
    _partsOff = Set.unmodifiable(off);
    _partsOffFor = Map.unmodifiable(offFor);
    final skip = engine.skipKey = syncSkipForDevice(off, offFor);
    debugPrint('Sync: parts off here: '
        '${off.isEmpty ? 'none' : [for (final p in off) p.id].join(', ')}'
        '${offFor.isEmpty ? '' : ' (+ for ${offFor.length} profile(s))'}');
    if (!take || oldSkip == null) return false;
    // A part back on (for the device or a profile) takes the synced copy.
    final n =
        await engine.takeSynced((k) => oldSkip(k) && !(skip?.call(k) ?? false));
    return n > 0;
  }

  static bool _sameOffFor(
      Map<String, Set<SyncPart>> a, Map<String, Set<SyncPart>> b) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      if (!setEquals(e.value, b[e.key])) return false;
    }
    return true;
  }

  /// After a sync: this device's entry, once (the Devices list names it,
  /// the mother ship can change it). Profiles on this device come from the
  /// device-only key Part 1 kept.
  Future<void> _seedOwnChoice() async {
    final own = ownSlot;
    if (own == null) return;
    final entry = _storage.getSyncDeviceChoice(own);
    if (entry != null && entry.profilesHidden != null) return;
    // No entry yet, or one the mother ship wrote first (profiles not
    // known): Part 1's key fills them in (read before the entry exists:
    // getProfilesHiddenHere falls back to it while they're unknown).
    final hidden = _storage.getProfilesHiddenHere();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.setSyncDeviceChoice(
        own,
        entry == null
            ? SyncDeviceChoice(
                name: await deviceName() ?? '',
                profilesHidden: hidden,
                by: own,
                at: now)
            : entry.copyWith(profilesHidden: hidden, by: own, at: now));
    noteLocalChange();
  }

  /// This device leaves a sync (stopped, removed, revoked, refused) or
  /// starts / joins one: the entries belong to the old sync and must never
  /// go up into another one. [keepOwn]: Reset sync code keeps this device's
  /// own entry (same place, new code); the others' entries go.
  Future<void> _forgetChoices({bool keepOwn = false}) async {
    final own = keepOwn ? _storage.getSyncOwnSlot() : null;
    final mine = own == null ? null : _storage.getSyncDeviceChoice(own);
    final ship = _storage.getSyncMothership();
    await _storage.clearSyncDeviceChoices();
    if (own != null) {
      await _storage.setSyncOwnSlot(own);
      if (mine != null) await _storage.setSyncDeviceChoice(own, mine);
      // A mother ship that resets the code stays the mother ship.
      if (ship?.slot == own) await _storage.setSyncMothership(ship);
    }
    if (!keepOwn) {
      _partsOff = const {};
      _partsOffFor = const {};
      _engine?.skipKey = null;
      await _forgetProfileSyncs(leave: true);
    }
  }

  Future<SyncDeviceChoice> _entryFor(String slot) async {
    final now = choiceOf(slot);
    if (slot == ownSlot && now.name.isEmpty) {
      return now.copyWith(
          name: await deviceName() ?? '', by: now.by, at: now.at);
    }
    return now;
  }

  Future<void> _writeChoice(
      String slot,
      SyncDeviceChoice Function(SyncDeviceChoice c, String by, int at)
          change) async {
    final own = ownSlot;
    if (own == null) return;
    final next = change(
        await _entryFor(slot), own, DateTime.now().millisecondsSinceEpoch);
    await _storage.setSyncDeviceChoice(slot, next);
    if (slot == own) {
      final engine = await _ensureEngine();
      await _followOwnChoice(engine);
    }
    notifyListeners();
    if (_status == SyncStatus.on) unawaited(syncNow());
  }

  /// What [slot] keeps to itself ([canEdit] first). On this device, a part
  /// turned back on takes the synced copy (the page warns first).
  Future<void> setPartsOff(String slot, Set<SyncPart> off) =>
      _writeChoice(slot, (c, by, at) => c.copyWith(off: off, by: by, at: at));

  /// What [slot] keeps to itself for [viewerId]'s settings (that profile's
  /// Devices page, [canEditProfileOn] first). A part turned back on takes
  /// the synced copy there.
  Future<void> setProfilePartsOff(
          String slot, String viewerId, Set<SyncPart> off) =>
      _writeChoice(
          slot,
          (c, by, at) => c.copyWith(
              offFor: {...c.offFor, viewerId: Set.of(off)}, by: by, at: at));

  /// Whether this device may change [viewerId]'s parts on [slot]: the
  /// mother ship always; else a device that shows that profile (the owner:
  /// "from any of that person's devices"), unless the mother ship locked
  /// [slot].
  bool canEditProfileOn(String slot, String viewerId) =>
      isMothership ||
      (!choiceOf(slot).locked &&
          !_storage.getProfilesHiddenHere().contains(viewerId));

  /// The devices of this sync that show [viewerId], this one first, then
  /// the most recently seen: what a profile's Devices page lists. Throws
  /// [TransferException].
  Future<List<ProfileDevice>> profileDevices(String viewerId) async {
    final slots = await devices();
    final out = <ProfileDevice>[];
    for (final d in slots.devices) {
      final choice = choiceOf(d.id);
      if (choice.profilesHidden?.contains(viewerId) ?? false) continue;
      out.add(ProfileDevice(
          slot: d,
          off: choice.offFor[viewerId] ?? const {},
          deviceOff: choice.off,
          canEdit: canEditProfileOn(d.id, viewerId)));
    }
    // TVs of other homes it was shared to.
    if (hasOwnSync(viewerId)) {
      try {
        for (final d in await _sharedDevices(
            viewerId, {for (final h in slots.devices) h.id})) {
          out.add(ProfileDevice(
              slot: d,
              off: const {},
              deviceOff: const {},
              canEdit: false,
              sharedTo: true));
        }
      } catch (e) {
        debugPrint('ProfileSync: couldn\'t list the TVs '
            '${_profileLabel(viewerId)} is shared to ($e)');
      }
    }
    out.sort((a, b) => a.slot.you
        ? -1
        : b.slot.you
            ? 1
            : b.slot.seen.compareTo(a.slot.seen));
    return out;
  }

  /// Takes [viewerId] off [slot] (Profiles on that device): it stops showing
  /// there at that device's next sync.
  Future<void> removeProfileFrom(String slot, String viewerId,
      {bool sharedTo = false}) async {
    if (sharedTo) {
      // A TV of another home: its place on the profile's sync is freed, and
      // it takes the profile off at its next sync.
      final link = _storage.getProfileSyncs()[viewerId];
      if (link == null) return;
      final client =
          await SyncClient.forSecret(link.secret, server: link.server);
      try {
        await client.removeDevice(slot);
        debugPrint('ProfileSync: ${_profileLabel(viewerId)} removed from a '
            'TV it was shared to');
      } finally {
        client.close();
      }
      notifyListeners();
      return;
    }
    final hidden = {...?choiceOf(slot).profilesHidden, viewerId};
    return setProfilesHiddenOn(slot, hidden);
  }

  /// Profiles another device doesn't offer (the mother ship). This device's
  /// own go through ViewerProfileService.setShownHere.
  Future<void> setProfilesHiddenOn(String slot, Set<String> ids) =>
      _writeChoice(
          slot, (c, by, at) => c.copyWith(profilesHidden: ids, by: by, at: at));

  /// The mother ship locks / unlocks [slot]'s choices.
  Future<void> setLocked(String slot, bool locked) async {
    if (!isMothership) return;
    await _writeChoice(
        slot, (c, by, at) => c.copyWith(locked: locked, by: by, at: at));
  }

  /// This device becomes the mother ship (the page asks the parental PIN,
  /// or a confirm without one).
  Future<void> makeMothership() async {
    final own = ownSlot;
    if (own == null) return;
    await _storage.setSyncMothership(
        SyncMothership(own, DateTime.now().millisecondsSinceEpoch));
    debugPrint('Sync: this device is the mother ship');
    notifyListeners();
    if (_status == SyncStatus.on) unawaited(syncNow());
  }

  /// Joins the sync that refused this device again, once a place is free.
  /// Throws [SyncDeviceLimit] when it's still full.
  Future<void> joinAgain() async {
    final refused = _refused;
    if (refused == null) return;
    await _join(refused.secret, server: refused.server);
  }

  /// A Tuliprox of this device's playlists, or its Dispatcharr, that already
  /// holds the sync of [secret] (a recovery code typed on a device that has
  /// the playlist / the Dispatcharr sign-in).
  Future<SyncServer?> _tuliproxHolding(List<int> secret) async {
    try {
      for (final home in [
        ...await tuliproxHomes(),
        if (dispatcharrHome() case final d?) d,
      ]) {
        final client = await SyncClient.forSecret(secret, server: home);
        try {
          if ((await client.fetch()).version > 0) return home;
        } catch (_) {
          // Not there, or not now: the next one.
        } finally {
          client.close();
        }
      }
    } catch (e) {
      debugPrint('Sync: no Tuliprox looked at ($e)');
    }
    return null;
  }

  Future<({List<int> secret, String? deviceId, SyncServer? server})?>
      _devicesAccess() async {
    if (_status == SyncStatus.full) return _refused;
    if (_status != SyncStatus.on) return null;
    final state = await (await _ensureEngine()).store.load();
    return state == null
        ? null
        : (
            secret: state.secret,
            deviceId: state.deviceId,
            server: state.server
          );
  }

  Future<void> _onRevokedOutsideSync() async {
    if (_status != SyncStatus.on) return;
    await (await _ensureEngine()).stop();
    await _forgetChoices();
    _status = SyncStatus.revoked;
    notifyListeners();
  }

  /// A 16-digit code (10 minutes) for linking another device; null when
  /// this device doesn't sync.
  /// Throws [SyncHouseholdFull] when the household already has
  /// [kHouseholdMaxDevices] devices across its syncs (the new device would
  /// join its profiles' syncs too).
  Future<CloudTransfer?> createLinkCode() async {
    final state = await (await _ensureEngine()).store.load();
    if (state == null) return null;
    await _checkHouseholdRoom(adding: 1, what: 'Add a device');
    return uploadSyncLink(state.secret, server: state.server);
  }

  /// The recovery code ("ABCD-EFGH-…"); null when not syncing. The screen
  /// asks for the profile PIN first when one is set.
  Future<String?> recoveryCode() async {
    final state = await (await _ensureEngine()).store.load();
    return state == null ? null : syncRecoveryCode(state.secret);
  }

  /// Reset sync code: a new secret holds the data from now on. The old
  /// one's encrypted data and device slots are removed from the server
  /// (only a small "reset" marker stays 30 days, so devices still on it
  /// stop and must be linked again). Returns the new recovery code.
  Future<String> resetCode() async {
    final engine = await _ensureEngine();
    final old = await engine.store.load();
    if (old != null) {
      final client = await SyncClient.forSecret(old.secret,
          deviceId: old.deviceId, server: old.server);
      try {
        await client.revoke();
      } finally {
        client.close();
      }
    }
    final secret = newSyncSecret();
    await _forgetChoices(keepOwn: true);
    await engine.start(secret, deviceId: old?.deviceId);
    _server = null;
    _refusal = null;
    _status = SyncStatus.on;
    await syncNow();
    final home = old?.server;
    if (home != null && _status == SyncStatus.on) {
      try {
        await moveTo(home);
      } catch (e) {
        debugPrint('Sync: the new code stays on VesperTV\'s server ($e)');
      }
    }
    return syncRecoveryCode(secret);
  }

  /// Stops syncing on this device and frees its slot on the server; its
  /// data stays, the other devices keep syncing.
  Future<void> stop() async {
    await (await _ensureEngine()).stop(leave: true);
    await _forgetProfileSyncs(leave: true);
    await _forgetChoices();
    _status = SyncStatus.off;
    _server = null;
    _refusal = null;
    _movedBack = null;
    _lastSync = null;
    _restartNeeded = false;
    _lastError = null;
    notifyListeners();
  }

  /// One sync now. Returns how many settings changed here from other
  /// devices (0 when not syncing or on error; see [lastError]).
  /// [pushLocal]: see [SyncEngine.sync] (false only before the services
  /// load, [syncBeforeLoad]).
  Future<int> syncNow({bool pushLocal = true}) async {
    var pulled = await _syncFollowing(pushLocal: pushLocal);
    // Profiles shared here from another home sync on their own, with this
    // TV's own sync off (or refused): the household round didn't run them.
    if (_status != SyncStatus.on && _storage.getGuestProfileIds().isNotEmpty) {
      pulled += await _syncProfiles(
          pushLocal: pushLocal,
          guestsOnly: true,
          applyNow: (key) =>
              !_appLoaded ||
              _isFileKey(key) ||
              StorageService.isLiveSyncKey(key));
    }
    if (_sendAfterSync) {
      _sendAfterSync = false;
      unawaited(_sendUnsent());
    }
    return pulled;
  }

  /// [syncNow]'s sync, following a renamed or moved server.
  Future<int> _syncFollowing({required bool pushLocal}) async {
    var pulled = await _syncOnce(pushLocal: pushLocal);
    final renamedFrom = _renamedFrom;
    if (pulled == null &&
        renamedFrom != null &&
        _status == SyncStatus.on &&
        (_lastError != null || _refusal != null)) {
      // The renamed Tuliprox routes failed: back on the old ones.
      _renamedFrom = null;
      await _putServer(renamedFrom);
      debugPrint('Sync: the Tuliprox sync path failed, back on '
          '${Tuliprox.oldSyncRoutes}');
      pulled = await _syncOnce(pushLocal: pushLocal);
    } else if (pulled != null) {
      _renamedFrom = null;
    }
    if (pulled == null) return _afterRefusal(pushLocal);
    await renameTuliproxRoot();
    final engine = await _ensureEngine();
    try {
      // Another device moved the sync (to a Tuliprox, or back): follow it.
      final moved = await engine.movedElsewhere();
      if (moved != null) {
        await engine.switchTo(moved.server, follow: true);
        _server = moved.server;
        notifyListeners();
        return pulled + (await _syncOnce(pushLocal: pushLocal) ?? 0);
      }
      if (_server != null) unawaited(engine.keepRelayCopy());
    } catch (e) {
      debugPrint('Sync: couldn\'t follow the sync ($e)');
    }
    return pulled;
  }

  /// Tuliprox renamed its VesperTV sync to a generic sync (uzumaki,
  /// 2026-12-10): `/api/v1/me/vesper-sync` -> `/api/v1/me/sync`, the old
  /// path an alias until VesperTV has switched. A sync saved on the old
  /// path moves to the new one when that server offers it to the same user
  /// (`sync` + `sync_path` in its capabilities), after the new path answered
  /// for this sync; the next sync failing there puts the old one back
  /// ([syncNow]). Asked at most every 6 h; never with only the old names.
  @visibleForTesting
  Future<void> renameTuliproxRoot() async {
    final engine = await _ensureEngine();
    final state = await engine.store.load();
    final old = state?.server;
    if (state == null ||
        old == null ||
        !old.tuliprox ||
        !old.root.endsWith(Tuliprox.oldSyncRoutes)) {
      return;
    }
    final now = DateTime.now();
    final asked = _renameAsked;
    if (asked != null && now.difference(asked) < const Duration(hours: 6)) {
      return;
    }
    _renameAsked = now;
    try {
      final routes = await tuliproxSyncRoutes(old.base, old.user, old.pass);
      if (routes == null || !routes.endsWith(Tuliprox.syncRoutes)) return;
      final target = SyncServer(Tuliprox.syncRootOf(old.base, routes),
          tuliprox: true, base: old.base, user: old.user, pass: old.pass);
      if (target.root == old.root || target.host != old.host) return;
      // Both paths hold the same sync: the new one must say so first.
      final probe = await SyncClient.forSecret(state.secret,
          deviceId: state.deviceId, server: target);
      try {
        if ((await probe.fetch()).version < state.version) return;
      } finally {
        probe.close();
      }
      await _putServer(target);
      _renamedFrom = old;
      debugPrint('Sync: Tuliprox renamed its sync routes, now on '
          '${Tuliprox.syncRoutes} (${target.host})');
    } catch (e) {
      debugPrint('Sync: Tuliprox sync path not changed ($e)');
    }
  }

  /// The same sync, same version and base, kept at [server]'s address.
  Future<void> _putServer(SyncServer server) async {
    final engine = await _ensureEngine();
    final state = await engine.store.load();
    if (state == null) return;
    await engine.store.save(state.copyWith(server: server));
    _server = server;
    notifyListeners();
  }

  /// After a sync that didn't go through: follows a copy that says the sync
  /// moved, or takes the sync off a Dispatcharr it outgrew (live syncs
  /// only: the launch's pull leaves it to the next one).
  Future<int> _afterRefusal(bool pushLocal) async {
    final follow = _follow;
    _follow = null;
    try {
      if (follow != null) {
        await (await _ensureEngine()).switchTo(follow.server, follow: true);
        _server = follow.server;
        _refusal = null;
        notifyListeners();
        return await _syncOnce(pushLocal: pushLocal) ?? 0;
      }
      final from = _server;
      final why = _refusal;
      if (pushLocal &&
          from != null &&
          from.dispatcharr &&
          why != null &&
          (why.problem == SyncServerProblem.tooBig ||
              why.problem == SyncServerProblem.full)) {
        return await _moveBackFrom(from, why);
      }
    } catch (e) {
      debugPrint('Sync: couldn\'t move the sync ($e)');
    }
    return 0;
  }

  /// One sync where the sync lives now; null when not syncing or on error
  /// ([lastError], [serverProblem], [status]).
  Future<int?> _syncOnce({bool pushLocal = true}) async {
    if (_status != SyncStatus.on) return null;
    final engine = await _ensureEngine();
    _syncing = true;
    _lastAttempt = DateTime.now();
    notifyListeners();
    final watch = Stopwatch()..start();
    try {
      engine.deviceLabel = await _deviceLabel();
      await _followOwnChoice(engine);
      // Checked per key when the merge decides, so a sync that started
      // before the services loaded still holds what they now own.
      final result = await PerfDiagnostics.task(
          'sync',
          () => engine.sync(
              pushLocal: pushLocal,
              applyNow: (key) =>
                  !_appLoaded ||
                  _isFileKey(key) ||
                  StorageService.isLiveSyncKey(key)));
      _lastError = null;
      _refusal = null;
      _lastSync = DateTime.now();
      _refused = null;
      if (result == null) return null;
      _restartNeeded = _appLoaded && result.deferred > 0;
      debugPrint('Sync: ${result.pulled} in, ${result.deferred} held, '
          '${result.pushed ? 'pushed ${(result.bytes / 1024).round()} KB' : result.pushLater ? 'nothing new, own changes go up after launch' : 'nothing pushed'}'
          '${result.busy ? ', busy (retry later)' : ''}, '
          '${watch.elapsedMilliseconds} ms');
      if (_appLoaded && result.applied.isNotEmpty) {
        onApplied?.call(result.applied);
      }
      if (!_profileSummaryLogged) {
        _profileSummaryLogged = true;
        final links = _storage.getProfileSyncs();
        final guests = _storage.getGuestProfileIds();
        debugPrint('ProfileSync: ${links.length} profile(s) with their own '
            'sync${links.isEmpty ? '' : ' (${links.keys.map(_profileLabel).join(', ')})'}, '
            '${guests.length} shared to this TV, this device runs '
            '${_profileEngines.length}');
      }
      // The mother ship changed this device's parts: a part back on takes
      // the synced copy now (one more round).
      if (await _followOwnChoice(engine) && !_followingChoice) {
        _followingChoice = true;
        try {
          return result.pulled + (await _syncOnce(pushLocal: pushLocal) ?? 0);
        } finally {
          _followingChoice = false;
        }
      }
      await _seedOwnChoice();
      // A profile this device put back went up with this round.
      _returning.clear();
      return result.pulled +
          await _syncProfiles(
              pushLocal: pushLocal,
              applyNow: (key) =>
                  !_appLoaded ||
                  _isFileKey(key) ||
                  StorageService.isLiveSyncKey(key));
    } on SyncRevoked {
      debugPrint('Sync: code was reset on another device');
      await engine.stop();
      await _forgetChoices();
      _status = SyncStatus.revoked;
      return null;
    } on SyncDeviceLimit catch (e) {
      debugPrint('Sync: refused, the sync already has ${e.max} devices');
      final state = await engine.store.load();
      _refused = state == null
          ? null
          : (
              secret: state.secret,
              deviceId: state.deviceId,
              server: state.server
            );
      await engine.stop();
      await _forgetChoices();
      _status = SyncStatus.full;
      return null;
    } on SyncRemoved {
      debugPrint('Sync: removed on another device');
      await engine.stop();
      await _forgetChoices();
      _status = SyncStatus.removed;
      _refused = null;
      return null;
    } on TransferException catch (e) {
      debugPrint('Sync: failed (${e.kind.name}) after '
          '${watch.elapsedMilliseconds} ms');
      _lastError = e;
      return null;
    } on SyncServerRefused catch (e) {
      debugPrint('Sync: ${_server ?? 'the server'} refused it ($e)');
      _refusal = e;
      return null;
    } on SyncMoved catch (e) {
      debugPrint('Sync: the copy on ${_server ?? 'the server'} says the sync '
          'moved to ${e.server ?? 'VesperTV\'s server'}');
      _follow = (server: e.server);
      return null;
    } on SyncConflict {
      // Three uploads lost the race in a row: next sync tries again.
      debugPrint('Sync: lost the race 3 times, later');
      return null;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  // ------------------------------------------------------- profile syncs

  /// Whether [viewerId] has its own sync (profile_sync.dart).
  bool hasOwnSync(String viewerId) =>
      _storage.getProfileSyncs().containsKey(viewerId);

  /// When [viewerId]'s own sync last went through on this device, and its
  /// last failure (null = none since).
  DateTime? profileLastSync(String viewerId) => _profileLastSync[viewerId];
  Object? profileSyncError(String viewerId) => _profileError[viewerId];

  /// The devices of this household that don't know profile syncs yet (their
  /// names): giving a profile its own sync waits for them to update
  /// ([kProfileSyncFeature]). Throws [TransferException].
  Future<List<String>> devicesWithoutProfileSyncs() async {
    final slots = await devices();
    return [
      for (final d in slots.devices)
        if (!d.you &&
            !(d.label?.syncFeatures?.contains(kProfileSyncFeature) ?? false))
          d.label?.name ?? '',
    ];
  }

  /// Gives [viewerId] its own sync: its settings go up into a new sync of
  /// their own first, then the household's note tells the other devices
  /// (those showing the profile join it, all of them leave its settings out
  /// of the household's). Throws [ProfileSyncNotReady] while a device of the
  /// household is on an older version, [TransferException] / the engine's
  /// errors when the first upload fails (nothing has changed then).
  Future<void> giveOwnSync(String viewerId) async {
    if (_status != SyncStatus.on) throw StateError('Sync is off');
    if (hasOwnSync(viewerId)) return;
    final older = await devicesWithoutProfileSyncs();
    if (older.isNotEmpty) {
      debugPrint('ProfileSync: ${_profileLabel(viewerId)} waits for '
          '${older.length} device(s) on an older VesperTV (Send log: '
          '== Sync lists them)');
      throw ProfileSyncNotReady(older);
    }
    // Its devices are the household's own: none comes on top, but a
    // household already past the cap gives no more syncs.
    await _checkHouseholdRoom(
        adding: 0, what: 'Giving ${_profileLabel(viewerId)} its own sync');
    // The other devices' latest changes to the profile first: this device's
    // copy becomes the profile's sync.
    await syncNow();
    final household = await (await _ensureEngine()).store.load();
    await _ensureSupportDir();
    final secret = newSyncSecret();
    _giving.add(viewerId);
    final engine = _profileEngineFor(viewerId);
    try {
      await engine.start(secret,
          deviceId: household?.deviceId, server: _server);
      engine.deviceLabel = await _deviceLabel();
      await engine.sync();
    } catch (e) {
      _giving.remove(viewerId);
      await engine.stop();
      _profileEngines.remove(viewerId);
      rethrow;
    }
    _profileLastSync[viewerId] = DateTime.now();
    await _storage.setProfileSyncs({
      ..._storage.getProfileSyncs(),
      viewerId: ProfileSyncLink(
          secret: secret,
          server: _server,
          by: ownSlot ?? '',
          at: DateTime.now().millisecondsSinceEpoch),
    });
    _giving.remove(viewerId);
    debugPrint('ProfileSync: ${_profileLabel(viewerId)} has its own sync now');
    await syncNow();
    notifyListeners();
  }

  /// Puts [viewerId]'s settings back into the household's sync and ends its
  /// own (the other devices leave it at their next sync).
  Future<void> returnToHousehold(String viewerId) async {
    final links = {..._storage.getProfileSyncs()};
    final link = links[viewerId];
    if (link == null) return;
    // This device's copy becomes the household's: the profile's sync's
    // latest first (joined for it when this device doesn't show it).
    final engine = _profileEngineFor(viewerId);
    final household = await (await _ensureEngine()).store.load();
    final state = await engine.store.load();
    if (state == null || !listEquals(state.secret, link.secret)) {
      await engine.start(link.secret,
          deviceId: household?.deviceId, server: link.server, takeServer: true);
    }
    engine.deviceLabel = await _deviceLabel();
    await engine.sync();
    links.remove(viewerId);
    _returning.add(viewerId);
    try {
      await _storage.setProfileSyncs(links);
      await _stopProfile(viewerId, leave: true);
      debugPrint(
          'ProfileSync: ${_profileLabel(viewerId)} back in the household');
      // Its settings go up with the note's change (the server's note still
      // names it during this round).
      await syncNow();
    } finally {
      // Kept after a failed round: the next one that goes through takes the
      // settings up ([_syncOnce] clears it).
      if (_lastError == null) _returning.remove(viewerId);
    }
    notifyListeners();
  }

  /// Runs every profile sync this device takes part in: the profiles in the
  /// household's note that show here. Leaves the ones it no longer does.
  /// Returns how many settings other devices changed here.
  Future<int> _syncProfiles(
      {required bool pushLocal,
      bool Function(String key)? applyNow,
      bool guestsOnly = false}) async {
    final running = _profilesRunning;
    if (running != null) {
      await running;
      return 0;
    }
    final round = _syncProfilesOnce(
        pushLocal: pushLocal, applyNow: applyNow, guestsOnly: guestsOnly);
    _profilesRunning = round;
    try {
      return await round;
    } finally {
      _profilesRunning = null;
    }
  }

  Future<int> _syncProfilesOnce(
      {required bool pushLocal,
      bool Function(String key)? applyNow,
      bool guestsOnly = false}) async {
    final guests = _storage.getGuestProfileLinks();
    final links = {
      if (!guestsOnly) ..._storage.getProfileSyncs(),
      ...guests,
    };
    if (links.isEmpty && _profileEngines.isEmpty) return 0;
    await _ensureSupportDir();
    for (final id in _profileEngines.keys.toList()) {
      if (!links.containsKey(id) &&
          !_giving.contains(id) &&
          !(guestsOnly && !guests.containsKey(id))) {
        await _stopProfile(id, leave: true);
      }
    }
    if (links.isEmpty) return 0;
    final household =
        _status == SyncStatus.on ? await _engine?.store.load() : null;
    final hidden = _storage.getProfilesHiddenHere();
    final known = {
      AppConstants.mainViewerId,
      for (final p in _storage.getViewerProfiles()) p.id,
    };
    var pulled = 0;
    for (final MapEntry(key: id, value: link) in links.entries) {
      final guest = guests.containsKey(id);
      if (!guest && (hidden.contains(id) || !known.contains(id))) {
        if (_profileEngines.containsKey(id) ||
            await _profileStoreOf(id).load() != null) {
          await _stopProfile(id, leave: true);
        }
        continue;
      }
      final engine = _profileEngineFor(id);
      final state = await engine.store.load();
      if (state == null || !listEquals(state.secret, link.secret)) {
        // Joining it (or its key was changed): the profile's sync wins,
        // lists merge in (a join, SyncEngine).
        if (state != null) await engine.stop();
        // The profile's sync is the up-to-date copy: this device's stale one
        // gives way (no merging in of lists removed elsewhere).
        await engine.start(link.secret,
            deviceId: household?.deviceId,
            server: link.server,
            takeServer: true);
        debugPrint('ProfileSync: joined ${_profileLabel(id)}\'s own sync');
      }
      engine.deviceLabel = await _deviceLabel();
      // This device's parts for the whole device and for this profile.
      final own = ownSlot;
      final offNow =
          own == null ? const <SyncPart>{} : choiceOf(own).offForProfile(id);
      final offBefore = _profileOffs[id];
      engine.skipKey = syncSkipFor(offNow);
      _profileOffs[id] = offNow;
      final backOn = offBefore?.difference(offNow) ?? const <SyncPart>{};
      if (backOn.isNotEmpty) {
        await engine.takeSynced((k) => backOn.contains(syncPartOf(k)));
      }
      try {
        final result =
            await engine.sync(pushLocal: pushLocal, applyNow: applyNow);
        _profileLastSync[id] = DateTime.now();
        _profileError.remove(id);
        if (result == null) continue;
        pulled += result.pulled;
        // Its playlists or other settings wait for the next start.
        if (_appLoaded && result.deferred > 0) _restartNeeded = true;
        if (result.pulled > 0 || result.pushed) {
          debugPrint('ProfileSync: ${_profileLabel(id)}: ${result.pulled} in, '
              '${result.deferred} held, '
              '${result.pushed ? 'pushed ${(result.bytes / 1024).round()} KB' : 'nothing pushed'}');
        }
        if (_appLoaded && result.applied.isNotEmpty) {
          onApplied?.call({
            for (final k in result.applied) ..._appliedNames(k, id),
          });
        }
      } on SyncDeviceLimit catch (e) {
        debugPrint('ProfileSync: ${_profileLabel(id)}\'s sync is full '
            '(${e.max} devices)');
        _profileError[id] = e;
        await engine.stop();
      } on SyncRevoked catch (e) {
        _profileError[id] = e;
        await engine.stop();
        // Shared here and its key changed (Stop sharing): it leaves.
        if (guest) await _endGuest(id);
      } on SyncRemoved catch (e) {
        _profileError[id] = e;
        await engine.stop();
        // Shared here and its owner removed this TV.
        if (guest) await _endGuest(id);
      } catch (e) {
        debugPrint('ProfileSync: ${_profileLabel(id)} failed ($e)');
        _profileError[id] = e;
      }
    }
    return pulled;
  }

  /// This device syncs, or a profile is shared here from another home.
  bool get _anySync =>
      _status == SyncStatus.on || _storage.getGuestProfileIds().isNotEmpty;

  /// Profiles came or went on this TV outside the Profiles screens (one
  /// shared here was added or ended): main.dart reloads ViewerProfileService.
  VoidCallback? onProfilesChanged;

  /// [viewerId] was shared to this TV from another home.
  bool isSharedHere(String viewerId) => _storage.isGuestProfile(viewerId);

  /// A code (16 digits + QR, 10 minutes, once) another home's TV types to
  /// add [viewerId] ([addSharedProfile]). Gives the profile its own sync
  /// first when it has none (throws what [giveOwnSync] throws). Only
  /// [viewerId] goes there: nothing of the household or the other profiles.
  Future<CloudTransfer> shareProfile(String viewerId) async {
    // A Kids profile on another home's TV is guarded by its own PIN only
    // (that home doesn't know this one's).
    final kid = _storage
        .getViewerProfiles()
        .any((p) => p.id == viewerId && p.isRestricted);
    if (kid && _storage.getProfilePin(viewerId) == null) {
      throw const ProfileSyncNeedsPin();
    }
    // The other home's TV is one more device of this household's syncs.
    await _checkHouseholdRoom(
        adding: 1, what: 'Sharing ${_profileLabel(viewerId)}');
    if (!hasOwnSync(viewerId)) await giveOwnSync(viewerId);
    final link = _storage.getProfileSyncs()[viewerId];
    if (link == null) throw StateError('No profile sync');
    // And one more on the profile's own sync: its server's limit (none on
    // the viewer's own server).
    if (link.server == null) {
      SyncDeviceSlots? slots;
      try {
        slots = await _profileSyncSlots(viewerId, link);
      } catch (e) {
        // Not listed now: the server refuses the TV itself when it's full.
        debugPrint('ProfileSync: ${_profileLabel(viewerId)}\'s devices not '
            'listed ($e)');
      }
      if (slots != null && slots.devices.length >= slots.max) {
        debugPrint('ProfileSync: ${_profileLabel(viewerId)}\'s sync is full '
            '(${slots.max} devices): no share code');
        throw SyncDeviceLimit(slots.max);
      }
    }
    return uploadCloudTransfer({
      's': base64Url.encode(link.secret),
      if (link.server != null) 'server': link.server!.toJson(),
    }, kSyncLinkLifetime, kind: kProfileShareKind, once: true);
  }

  /// Adds the profile another home shared ([shareProfile]'s code) to this
  /// TV, as its own profile here (a new id: every home's first profile is
  /// Main). It never enters this TV's household sync. Throws
  /// [TransferException] (`notFound` = wrong or expired code), the sync's
  /// errors ([SyncDeviceLimit] when that profile's sync is full: its
  /// server's limit).
  /// Returns the new profile.
  Future<ViewerProfile> addSharedProfile(String code) async {
    final data = await downloadCloudTransfer(code, kind: kProfileShareKind);
    final ProfileSyncLink link;
    try {
      link = ProfileSyncLink(
          secret: base64Url.decode(data['s'] as String),
          server: SyncServer.fromJson(data['server']));
      if (link.secret.length != kSyncSecretLength) {
        throw const FormatException();
      }
    } catch (_) {
      throw const TransferException(TransferError.invalid);
    }
    for (final MapEntry(key: id, value: other)
        in _storage.getGuestProfileLinks().entries) {
      if (listEquals(other.secret, link.secret)) {
        return _storage.getViewerProfiles().firstWhere((p) => p.id == id);
      }
    }
    await _ensureSupportDir();
    final id =
        'g${newSyncDeviceId().replaceAll(RegExp('[^A-Za-z0-9]'), '').substring(0, 10).toLowerCase()}';
    final placeholder = ViewerProfile(
        id: id,
        name: tr('Shared profile'),
        colorIndex: 1,
        isRestricted: false,
        createdAt: DateTime.now());
    await _storage.addGuestProfile(placeholder, link);
    final household =
        _status == SyncStatus.on ? await _engine?.store.load() : null;
    final engine = _profileEngineFor(id);
    try {
      await engine.start(link.secret,
          deviceId: household?.deviceId, server: link.server);
      engine.deviceLabel = await _deviceLabel();
      await engine.sync();
    } catch (e) {
      await _stopProfile(id, leave: true);
      await _storage.removeGuestProfile(id);
      rethrow;
    }
    _profileLastSync[id] = DateTime.now();
    debugPrint('ProfileSync: ${_profileLabel(id)} shared to this TV');
    onProfilesChanged?.call();
    notifyListeners();
    return _storage.getViewerProfiles().firstWhere((p) => p.id == id);
  }

  /// Takes a profile shared from another home off this TV (its settings
  /// here go with it; nothing changes in its home).
  Future<void> removeSharedProfile(String viewerId) async {
    if (!_storage.isGuestProfile(viewerId)) return;
    await _stopProfile(viewerId, leave: true);
    await _endGuest(viewerId);
  }

  Future<void> _endGuest(String viewerId) async {
    await _storage.removeGuestProfile(viewerId);
    _profileEngines.remove(viewerId);
    debugPrint('ProfileSync: ${_profileLabel(viewerId)} left this TV');
    onProfilesChanged?.call();
    notifyListeners();
  }

  /// Stop sharing / Change this profile's key: [viewerId]'s sync moves to a
  /// new key. Its own devices follow by themselves (the household's note);
  /// every TV it was shared to is cut off (its copy goes at its next sync)
  /// and needs a new code. Only from a device of [viewerId]'s household.
  Future<void> changeProfileKey(String viewerId) async {
    final links = _storage.getProfileSyncs();
    final old = links[viewerId];
    if (old == null || _status != SyncStatus.on) return;
    final household = await (await _ensureEngine()).store.load();
    final engine = _profileEngineFor(viewerId);
    final secret = newSyncSecret();
    await engine.stop();
    await engine.start(secret,
        deviceId: household?.deviceId, server: old.server);
    engine.deviceLabel = await _deviceLabel();
    await engine.sync();
    await _storage.setProfileSyncs({
      ...links,
      viewerId: ProfileSyncLink(
          secret: secret,
          server: old.server,
          by: ownSlot ?? '',
          at: DateTime.now().millisecondsSinceEpoch),
    });
    // The household's devices learn the new key first; then the old one
    // ends (a TV it was shared to reads it as revoked).
    await syncNow();
    final client = await SyncClient.forSecret(old.secret, server: old.server);
    try {
      await client.revoke();
    } catch (e) {
      debugPrint('ProfileSync: the old key of ${_profileLabel(viewerId)} '
          'couldn\'t be ended now ($e)');
    } finally {
      client.close();
    }
    debugPrint('ProfileSync: ${_profileLabel(viewerId)} has a new key');
    notifyListeners();
  }

  // ------------------------------------------------------------- guardians

  /// [viewerId]'s identity on every TV: its own sync's id (or the one of the
  /// profile shared here); null when it has none (a guardian needs one).
  Future<String?> profileSyncId(String viewerId) async {
    final link = _storage.getProfileSyncs()[viewerId] ??
        _storage.getGuestProfileLinks()[viewerId];
    return link == null ? null : (await VaultKeys.fromMaster(link.secret)).id;
  }

  /// The guardians of Kids profile [kidId]: their sync ids and names.
  List<({String id, String name})> guardiansOf(String kidId) =>
      _storage.getProfileGuardians(kidId);

  /// Makes [guardianId] (a profile of this TV with its own sync) a guardian
  /// of [kidId]: on any TV, with [guardianId] in use, the kid's page opens
  /// without the PIN. Gives [guardianId] its own sync first when needed.
  Future<void> addGuardian(String kidId, String guardianId) async {
    if (!hasOwnSync(guardianId) && !isSharedHere(guardianId)) {
      await giveOwnSync(guardianId);
    }
    final id = await profileSyncId(guardianId);
    if (id == null) return;
    final name = _storage
            .getViewerProfiles()
            .where((p) => p.id == guardianId)
            .firstOrNull
            ?.name ??
        '';
    await _storage.setProfileGuardians(kidId, [
      for (final g in guardiansOf(kidId))
        if (g.id != id) g,
      (id: id, name: name),
    ]);
    noteLocalChange();
    notifyListeners();
  }

  Future<void> removeGuardian(String kidId, String guardianSyncId) async {
    await _storage.setProfileGuardians(kidId, [
      for (final g in guardiansOf(kidId))
        if (g.id != guardianSyncId) g,
    ]);
    noteLocalChange();
    notifyListeners();
  }

  /// The profile in use is a guardian of [kidId]: its page (what it may
  /// see, its PIN, its key) opens without the PIN.
  Future<bool> activeIsGuardianOf(String kidId) async {
    final guardians = guardiansOf(kidId);
    if (guardians.isEmpty) return false;
    final id = await profileSyncId(_storage.getActiveViewerId());
    return id != null && guardians.any((g) => g.id == id);
  }

  /// The devices on [viewerId]'s own sync that aren't in this household (a
  /// TV it was shared to). Throws [TransferException].
  Future<List<SyncDeviceSlot>> _sharedDevices(
      String viewerId, Set<String> household) async {
    final link = _storage.getProfileSyncs()[viewerId];
    if (link == null) return const [];
    return [
      for (final d in (await _profileSyncSlots(viewerId, link)).devices)
        if (!household.contains(d.id)) d,
    ];
  }

  /// The places on [viewerId]'s own sync and its server's limit. Throws
  /// [TransferException].
  Future<SyncDeviceSlots> _profileSyncSlots(
      String viewerId, ProfileSyncLink link) async {
    final state = await _profileStoreOf(viewerId).load();
    final client = await SyncClient.forSecret(link.secret,
        deviceId: state?.deviceId, server: link.server);
    try {
      return await client.devices();
    } finally {
      client.close();
    }
  }

  // ------------------------------------------------- Household device cap

  /// How many devices this household's syncs hold together, each physical
  /// device once ([householdDeviceCount]): the household's own places and
  /// those of every profile sync it owns on VesperTV's server. Null = no
  /// limit to keep: the sync is off or lives on the viewer's own Tuliprox /
  /// Dispatcharr. A profile sync that can't be listed now is left out.
  /// Throws [TransferException] when the household's own list fails.
  Future<int?> householdDevices() async {
    if (_status != SyncStatus.on || _server != null) return null;
    final all = [...(await devices()).devices];
    for (final MapEntry(key: id, value: link)
        in _storage.getProfileSyncs().entries) {
      if (link.server != null) continue;
      try {
        all.addAll((await _profileSyncSlots(id, link)).devices);
      } catch (e) {
        debugPrint('Sync: ${_profileLabel(id)}\'s devices not counted ($e)');
      }
    }
    return householdDeviceCount(all);
  }

  /// Throws [SyncHouseholdFull] when [adding] more devices would take the
  /// household past [kHouseholdMaxDevices]. A list that fails lets it go
  /// (the cap is there against abuse; the server still has its own limit).
  Future<void> _checkHouseholdRoom(
      {required int adding, required String what}) async {
    final int? count;
    try {
      count = await householdDevices();
    } on TransferException catch (e) {
      debugPrint('Sync: household devices not counted for $what ($e)');
      return;
    }
    if (count == null ||
        householdHasRoom(count, adding: adding, server: _server)) {
      return;
    }
    debugPrint('Sync: $what refused: the household has $count of '
        '$kHouseholdMaxDevices devices');
    throw SyncHouseholdFull(kHouseholdMaxDevices, count);
  }

  /// A key a profile sync wrote, as [onApplied] knows it (this device's name).
  static Iterable<String> _appliedNames(String key, String viewerId) => [
        viewerId == AppConstants.mainViewerId
            ? key
            : '$key${AppConstants.viewerKeySuffix}$viewerId'
      ];

  SyncStore _profileStoreOf(String viewerId) =>
      _profileEngines[viewerId]?.store ??
      _profileStore?.call(viewerId) ??
      FileSyncStore('${_supportDir ?? ''}/cloud_sync_profile_$viewerId.json');

  /// The app support folder: read when a sync file is first needed (a
  /// test giving its own stores never asks the platform for it).
  String? _supportDir;

  Future<void> _ensureSupportDir() async {
    if (_supportDir != null || _profileStore != null) return;
    try {
      _supportDir = (await getApplicationSupportDirectory()).path;
    } catch (_) {
      _supportDir = '';
    }
  }

  SyncEngine _profileEngineFor(String viewerId) =>
      _profileEngines[viewerId] ??= SyncEngine(
          _profileStoreOf(viewerId), ProfileSyncData(_storage, viewerId),
          newestFirst: isHistoryKey,
          // Its keys are named as Main's.
          keepWhenMissing: (key) =>
              keepHistoryWhenMissing(key, const {AppConstants.mainViewerId}) ||
              keepSyncListWhenMissing(key, const {AppConstants.mainViewerId}),
          keepWhenServerMissing: (key, _) =>
              keepSyncListWhenMissing(key, const {AppConstants.mainViewerId}))
        ..trimSettledHeld = true;

  Future<void> _stopProfile(String viewerId, {required bool leave}) async {
    final engine = _profileEngineFor(viewerId);
    try {
      await engine.stop(leave: leave);
    } catch (e) {
      debugPrint(
          'ProfileSync: couldn\'t leave ${_profileLabel(viewerId)} ($e)');
      await engine.store.save(null);
    }
    _profileEngines.remove(viewerId);
    _profileOffs.remove(viewerId);
    _profileLastSync.remove(viewerId);
    _profileError.remove(viewerId);
  }

  /// This device stopped syncing, left the household or joined another: the
  /// profile syncs went with it ([leave]: their places are freed too).
  Future<void> _forgetProfileSyncs({bool leave = false}) async {
    if (_profileEngines.isEmpty && _storage.getProfileSyncs().isEmpty) return;
    await _ensureSupportDir();
    final guests = _storage.getGuestProfileIds();
    for (final id in {
      ..._profileEngines.keys,
      ..._storage.getProfileSyncs().keys,
    }) {
      if (guests.contains(id)) continue;
      if (_profileEngines.containsKey(id) ||
          await _profileStoreOf(id).load() != null) {
        await _stopProfile(id, leave: leave);
      }
    }
    await _storage.setProfileSyncs(const {});
  }

  Future<void> _applyHeldProfiles() async {
    final ids = {
      ..._storage.getProfileSyncs().keys,
      ..._storage.getGuestProfileIds(),
    };
    if (ids.isEmpty) return;
    await _ensureSupportDir();
    for (final id in ids) {
      final engine = _profileEngineFor(id);
      if (await engine.store.load() == null) continue;
      final result = await engine.applyHeld();
      if ((result?.pulled ?? 0) > 0) {
        debugPrint('ProfileSync: launch wrote ${result!.pulled} held '
            'settings of ${_profileLabel(id)}');
      }
    }
  }

  Future<bool> _profilesHaveChanges() async {
    for (final engine in _profileEngines.values) {
      if (await engine.hasLocalChanges()) return true;
    }
    return false;
  }

  /// A profile's name for the log (never its settings).
  String _profileLabel(String viewerId) => viewerId == AppConstants.mainViewerId
      ? 'Main'
      : 'profile ${viewerId.length > 6 ? viewerId.substring(0, 6) : viewerId}';

  // ------------------------------------------------------------- Send log

  /// Send log's "== Sync" section (owner, 2026-12-18: what moving to
  /// profile syncs needs us to see): the household's sync, every device's
  /// VesperTV and whether it knows profile syncs, this device's switches,
  /// and each profile's sync here. Never a secret, a sync's id, an address
  /// or a computer's name; places and profiles by their first 6 letters.
  Future<String> diagnostics() async {
    final out = StringBuffer()..writeln('== Sync');
    String short(String? id) => id == null || id.isEmpty
        ? '-'
        : id.length > 6
            ? id.substring(0, 6)
            : id;
    String age(DateTime? t) {
      if (t == null) return 'never';
      final d = DateTime.now().difference(t);
      if (d.inMinutes < 1) return '${d.inSeconds} s ago';
      if (d.inHours < 1) return '${d.inMinutes} min ago';
      if (d.inDays < 1) return '${d.inHours} h ago';
      return '${d.inDays} d ago';
    }

    String who(String id) =>
        id == AppConstants.mainViewerId ? 'Main' : short(id);
    String parts(Iterable<SyncPart> p) =>
        p.isEmpty ? 'none' : p.map((e) => e.name).join(',');
    String where(SyncServer? s) =>
        s == null ? "VesperTV's server" : 'own server';
    String err(Object? e) => e == null
        ? 'none'
        : e is TransferException
            ? e.kind.name
            : e.runtimeType.toString();

    out.writeln('Status: ${_status.name}, ${where(_server)}, last sync '
        '${age(_lastSync)}, error ${err(_lastError)}'
        '${_refusal == null ? '' : ', server refused (${_refusal!.problem.name})'}'
        '${_restartNeeded ? ', restart asked' : ''}, this build knows '
        'profile syncs');
    if (_status == SyncStatus.off) {
      final guests = _storage.getGuestProfileIds();
      if (guests.isEmpty) {
        out.writeln();
        return out.toString();
      }
    }

    // The household's sync on this device.
    final links = _storage.getProfileSyncs();
    try {
      if (_status != SyncStatus.off) {
        final engine = await _ensureEngine();
        final state = await engine.store.load();
        final exported = await engine.data.exportForSync();
        final viewers = _profileSyncViewers(state?.base?.values ?? const {});
        final leftOut =
            exported.keys.where((k) => householdLeavesOut(k, viewers)).length;
        out.writeln('Household: ${exported.length} settings here, '
            '${state?.base?.values.length ?? 0} in the last merge, '
            '${state?.pending.length ?? 0} unsent, '
            '${state?.deferred.length ?? 0} held for a launch, $leftOut left '
            'out for ${viewers.length} profile(s) with their own sync or '
            'shared here');
      }
    } catch (e) {
      out.writeln('Household: not read (${err(e)})');
    }

    // This device and its switches.
    final own = ownSlot;
    final ship = mothership;
    if (own != null) {
      final choice = choiceOf(own);
      final offFor = choice.offFor.entries
          .where((e) => e.value.isNotEmpty)
          .map((e) => '${who(e.key)}=${parts(e.value)}')
          .join('; ');
      out.writeln('This device: ${short(own)}'
          '${isMothership ? ', the mother ship' : ship == null ? ', no mother ship' : ', mother ship ${short(ship.slot)}'}'
          '${choice.locked ? ', locked' : ''}, parts off: ${parts(choice.off)}'
          '${offFor.isEmpty ? '' : ', off for a profile: $offFor'}'
          ', profiles hidden: ${choice.profilesHidden == null ? 'not set yet' : choice.profilesHidden!.isEmpty ? 'none' : choice.profilesHidden!.map(who).join(', ')}');
    }

    // Every device on the household's sync.
    if (_status == SyncStatus.on) {
      try {
        final slots = await devices().timeout(const Duration(seconds: 8));
        var know = 0;
        for (final d in slots.devices) {
          final l = d.label;
          final knows = l?.syncFeatures?.contains(kProfileSyncFeature) ?? false;
          if (knows) know++;
          final choice = choiceOf(d.id);
          out.writeln('Device ${short(d.id)}${d.you ? ' (this one)' : ''}: '
              // Never its name: Android's can be the one its owner gave it.
              '${l == null ? 'no label (1.0.73 or older)' : l.kind}, VesperTV '
              '${l == null || l.app.isEmpty ? '?' : l.app}, profile syncs '
              '${knows ? 'yes' : 'no'}, seen ${age(d.seen)}, parts off '
              '${parts(choice.off)}'
              '${choice.offFor.values.any((p) => p.isNotEmpty) ? ', some off for a profile' : ''}');
        }
        out.writeln('Profile syncs known by $know of ${slots.devices.length} '
            'device(s) ${slots.max == 0 ? '(no device limit)' : '(max ${slots.max})'}');
      } catch (e) {
        out.writeln('Devices: not listed (${err(e)})');
      }
    }

    // Each profile here.
    final hidden = _storage.getProfilesHiddenHere();
    final guests = _storage.getGuestProfileIds();
    final seen = <String>{};
    for (final p in _storage.getViewerProfiles()) {
      seen.add(p.id);
      final guest = guests.contains(p.id);
      final link = links[p.id];
      final b = StringBuffer('Profile ${who(p.id)}'
          '${guest ? ' (shared from another home)' : ''}: '
          '${p.isRestricted ? 'kids' : 'regular'}'
          '${p.isLocked ? ', locked' : ''}'
          ', shown here ${hidden.contains(p.id) ? 'no' : 'yes'}');
      if (p.isRestricted) {
        b.write(
            ', own PIN ${_storage.getProfilePin(p.id) == null ? 'no' : 'yes'}'
            ', guardians ${_storage.getProfileGuardians(p.id).length}');
      }
      try {
        b.write(', settings '
            '${(await ProfileSyncData(_storage, p.id).exportForSync()).length}');
      } catch (_) {}
      final playlists = _storage.profilePlaylistsFor(p.id);
      if (playlists != null) {
        try {
          b.write(', own playlists ${(jsonDecode(playlists) as List).length}');
        } catch (_) {}
      }
      if (link == null && !guest) {
        b.write(', syncs with the household');
      } else {
        if (link != null) {
          b.write(', own sync given by ${short(link.by)} '
              '${age(DateTime.fromMillisecondsSinceEpoch(link.at))} on '
              '${where(link.server)}');
        }
        try {
          final state = await _profileStoreOf(p.id).load();
          b.write(state == null
              ? ', not joined here'
              : ', joined here, ${state.pending.length} unsent, '
                  '${state.deferred.length} held');
        } catch (_) {}
        b.write(', last sync ${age(_profileLastSync[p.id])}, error '
            '${err(_profileError[p.id])}');
      }
      out.writeln(b);
    }
    for (final id in links.keys.where((id) => !seen.contains(id))) {
      out.writeln('Note for ${who(id)}: own sync, no such profile '
          'on this device');
    }
    out.writeln();
    return out.toString();
  }

  // ------------------------------------------------------------- lifecycle

  /// How long the splash waits for the sync before the services load.
  static const coldBudget = Duration(seconds: 4);

  /// Sync on its own every this long while the app is open.
  static const _every = Duration(minutes: 5);

  /// Changes noticed by [noteLocalChange] go up at most this often (watch
  /// positions change every few seconds while playing).
  static const _changeEvery = Duration(minutes: 2);

  bool _appLoaded = false;

  /// [_syncOnce] wrote where profile syncs stand once this run.
  bool _profileSummaryLogged = false;
  DateTime? _lastAttempt;
  Timer? _periodic;
  Timer? _changeTimer;
  AppLifecycleListener? _lifecycle;

  /// The app left the screen while a sync was running: what that one missed
  /// goes when it ends ([_sendOnLeaving]).
  bool _sendAfterSync = false;

  /// Called with the keys a live sync wrote, so the app can reload what
  /// holds them (favourites, hidden groups, positions, palette).
  void Function(Set<String> keys)? onApplied;

  /// The sync before the services load (they read storage once): every
  /// key may be written here. Waits at most [coldBudget]; a slower sync
  /// keeps going and holds what the services own from then on.
  /// Pull only: this device's own changes wait for [pushPending].
  Future<void> syncBeforeLoad() async {
    if (_status != SyncStatus.on) return;
    await syncNow(pushLocal: false).timeout(coldBudget, onTimeout: () => 0);
  }

  /// Every launch, before the services load: writes what earlier syncs
  /// held for a launch (playlists, settings, editor changes; everything
  /// after a join that remapped ids) from this device's own sync file, no
  /// network ([SyncEngine.applyHeld]). With Fast startup nothing else did
  /// since 1.0.71, so those never arrived. Costs one file check when
  /// nothing is held ([FileSyncStore.hasHeld]).
  Future<void> applyHeldBeforeLoad() async {
    final engine = await _ensureEngine();
    await _applyHeldProfiles();
    final store = engine.store;
    if (store is FileSyncStore && !store.hasHeld()) return;
    final watch = Stopwatch()..start();
    await init();
    if (_status != SyncStatus.on) return;
    final result = await engine.applyHeld();
    if (store is FileSyncStore) store.markChecked();
    debugPrint('Sync: launch wrote ${result?.pulled ?? 0} held settings '
        'from this device\'s sync file, ${watch.elapsedMilliseconds} ms');
  }

  /// Fast startup: the launch doesn't wait for the server (the state file
  /// + the round trip cost ~1.8 s of every cold launch on the Homatics,
  /// owner 2026-11-19). Called once the services are loaded and [onApplied]
  /// is set: like the 5-minute sync, live-safe keys (favourites, hidden
  /// groups, positions, palette) apply now, the rest at the next launch.
  Future<void> initAndPullAfterLaunch() async {
    await init();
    if (_status != SyncStatus.on) return;
    _appLoaded = true;
    await syncNow(pushLocal: false);
  }

  /// After the launch (main.dart, past StartupQuiet): sends what
  /// [syncBeforeLoad] left pending, if anything.
  Future<void> pushPending() async {
    if (!_anySync) return;
    final engine = await _ensureEngine();
    if (await PerfDiagnostics.task('sync', engine.hasLocalChanges) ||
        await _profilesHaveChanges()) {
      await syncNow();
    }
  }

  /// The services are up: from now on only live-safe keys are written,
  /// and sync runs on a timer, on resume, after changes and on leaving the
  /// screen with changes not sent yet.
  void startAutomatic() {
    _appLoaded = true;
    _periodic?.cancel();
    _periodic = Timer.periodic(_every, (_) {
      if (onScreen()) unawaited(syncNow());
    });
    _lifecycle?.dispose();
    try {
      _lifecycle =
          AppLifecycleListener(onHide: () => unawaited(_sendOnLeaving()));
    } catch (_) {
      _lifecycle = null; // No binding (tests).
    }
  }

  /// The app left the screen: what [noteLocalChange] is still waiting to
  /// send goes now. Its timer does nothing off screen, so a change made
  /// just before leaving waited for this device's next launch (owner's
  /// phone, LOG-3C4VEC: a playlist turned on never reached the TV).
  Future<void> _sendOnLeaving() async {
    if (!_anySync) return;
    if (_syncing) {
      // It may have read the settings before the change: looked at again
      // when it ends.
      _sendAfterSync = true;
      return;
    }
    _changeTimer?.cancel();
    _changeTimer = null;
    await _sendUnsent();
  }

  /// One sync if something here differs from what was last agreed with the
  /// server.
  Future<void> _sendUnsent() async {
    if (!_anySync) return;
    try {
      final engine = await _ensureEngine();
      // Asked here rather than "is the timer waiting": a change whose sync
      // failed has no timer any more.
      if (await engine.hasLocalChanges() || await _profilesHaveChanges()) {
        await syncNow();
      }
    } catch (e) {
      debugPrint('Sync: couldn\'t send on leaving ($e)');
    }
  }

  /// Whether VesperTV is on screen. In the background Android cuts an
  /// app's network (`blocked=APP_BACKGROUND`, owner's Xiaomi 2026-12-01):
  /// every timed sync there failed in ~150 ms and left "Couldn't reach..."
  /// on the Sync page (most of the 1,200 quick failures in saved logs).
  /// Coming back syncs anyway ([onResumed]). Tests replace it.
  @visibleForTesting
  static bool Function() onScreen = _onScreen;

  static bool _onScreen() {
    try {
      final state = SchedulerBinding.instance.lifecycleState;
      return state == null ||
          state == AppLifecycleState.resumed ||
          state == AppLifecycleState.inactive;
    } catch (_) {
      return true; // No binding (tests).
    }
  }

  /// The app came back to the screen.
  void onResumed() {
    final last = _lastAttempt;
    if (last != null && DateTime.now().difference(last) < _changeEvery) {
      return;
    }
    unawaited(syncNow());
  }

  /// Something the user owns may have changed (favourites, positions…):
  /// syncs within [_changeEvery] if it really differs from the server's.
  void noteLocalChange() {
    if (!_anySync || _changeTimer != null) return;
    final last = _lastAttempt;
    final wait = last == null
        ? const Duration(seconds: 10)
        : _changeEvery - DateTime.now().difference(last);
    _changeTimer =
        Timer(wait.isNegative ? const Duration(seconds: 10) : wait, () async {
      _changeTimer = null;
      // Left the app meanwhile: leaving sent it ([_sendOnLeaving]).
      if (!onScreen()) return;
      final engine = await _ensureEngine();
      if (await engine.hasLocalChanges() || await _profilesHaveChanges()) {
        await syncNow();
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    if (AppLog.syncSection == diagnostics) AppLog.syncSection = null;
    _periodic?.cancel();
    _changeTimer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  /// A sync still running when the service goes (a change's sync is not
  /// awaited) ends quietly.
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}

/// Sync keys for files rather than prefs: `file:<cache name>`. Only the
/// Continue Watching histories (re-read by `PlaybackService.reloadForViewer`).
const _filePrefix = 'file:';

bool _isFileKey(String key) => key.startsWith(_filePrefix);

/// A Continue Watching file missing here is "unknown" (Android emptied the
/// cache folder: sync writes it back) only while its viewer still exists;
/// a deleted profile's file is a real removal, or the profile's history
/// would come back and stay on the server for good.
bool keepHistoryWhenMissing(String key, Set<String> viewerIds) {
  if (!_isFileKey(key)) return false;
  final name = key.substring(_filePrefix.length);
  const viewerPrefix = 'recently_played_vp_';
  return !name.startsWith(viewerPrefix) ||
      viewerIds.contains(name.substring(viewerPrefix.length));
}

/// Newest-first lists: Continue Watching, Media Hub Recently watched and the
/// watch list.
bool isHistoryKey(String key) =>
    _isFileKey(key) ||
    key.startsWith(AppConstants.keyArchiveHistory) ||
    key.startsWith(AppConstants.keyVesperWatchList);

class _StorageSyncData implements SyncData {
  _StorageSyncData(this.storage);
  final StorageService storage;

  @override
  Future<Map<String, Object?>> exportForSync() async => {
        ...storage.exportForSync(),
        for (final e in (await storage.recentlyPlayedFiles()).entries)
          '$_filePrefix${e.key}': {'t': 's', 'v': e.value},
      };

  @override
  Future<void> applySyncChanges(
      Map<String, Object?> changed, Set<String> removed) async {
    String? file(String key) {
      final name = key.substring(_filePrefix.length);
      return StorageService.isRecentlyPlayedFile(name) ? name : null;
    }

    for (final e in changed.entries) {
      if (!_isFileKey(e.key)) continue;
      final name = file(e.key);
      final v = e.value is Map ? (e.value as Map)['v'] : null;
      if (name != null && v is String) await storage.writeCacheFile(name, v);
    }
    for (final key in removed.where(_isFileKey)) {
      final name = file(key);
      if (name != null) await storage.deleteCacheFile(name);
    }
    await storage.applySyncChanges({
      for (final e in changed.entries)
        if (!_isFileKey(e.key)) e.key: e.value
    }, removed.where((k) => !_isFileKey(k)).toSet());
  }
}
