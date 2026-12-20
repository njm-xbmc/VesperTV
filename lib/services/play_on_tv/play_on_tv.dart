// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../utils/desktop_platform.dart';
import '../cloud_sync.dart' show SyncDeviceSlots;
import '../cloud_sync_service.dart';
import '../device_memory_service.dart' show DeviceTypeService;
import '../music/music_catalog.dart' show MusicCatalog;
import '../phone_pairing_service.dart' show kRelayAppHeaders;
import '../storage_service.dart';
import '../vesper_remote/remote_client.dart';
import '../vesper_remote/remote_protocol.dart';
import '../vesper_remote/remote_server.dart';
import '../vesper_remote/web_remote_page.dart';
import 'play_on_tv_protocol.dart';
import 'play_on_tv_receiver.dart';
import 'play_on_tv_sender.dart';

export 'play_on_tv_protocol.dart';
export 'play_on_tv_sender.dart' show PlayOnTvTv;

/// The app's Play on TV (play_on_tv_protocol.dart has the design): one per
/// app. On a TV box, an Apple TV or a computer it runs the
/// [PlayOnTvReceiver] while VesperTV is in front (Settings > Backup &
/// devices > Play on TV; on by default on TVs, off on computers). On a
/// phone or an iPhone it sends ([sender], the Play on TV sheet).
class PlayOnTv extends ChangeNotifier {
  PlayOnTv._();
  static final instance = PlayOnTv._();

  StorageService? _storage;
  CloudSyncService? _sync;
  PlayOnTvReceiver? _receiver;
  PlayOnTvSender? _sender;
  bool _foreground = true;
  String _name = '';
  String? _lanHost;

  /// Plays what a message asks for (play_on_tv_host.dart, set by the app).
  PlayOnTvHandler? handler;

  /// "Allow <phone> to play on this TV?" (play_on_tv_host.dart).
  PlayOnTvAsk? askAllow;

  /// Vesper Remote's question ("Allow <phone> to control VesperTV on this
  /// TV?"), answered into the same allowed phones.
  PlayOnTvAsk? askRemote;

  /// What a Vesper Remote drives on this TV (remote_tv_host.dart, set by
  /// the app); null = no remote yet (the TV doesn't list the feature).
  RemoteTvHost? remoteHost;

  /// Takes a remote: an Android TV box (Fire TV, Google TV: real key
  /// presses), or an Apple TV or a computer (key events made in the app,
  /// RemoteKeyInjector; a mini PC on a projector, used from the couch). A
  /// computer's receiver is off until turned on ([enabled]).
  static bool get remoteHere =>
      isAppleTv ||
      isDesktop ||
      (DeviceTypeService.television && Platform.isAndroid);

  /// Remotes connected to this TV now.
  int get remoteSessions => _receiver?.remote?.sessions ?? 0;

  // ---------------------------------------------- setup through a phone

  /// Setup through a phone (dev-notes/phone-setup.md): wherever phones can
  /// reach this device (TV boxes, Apple TV, computers with Play on TV on).
  static bool get setupHere => canReceive;

  /// What a phone's setup page drives: the TV's setup screen while it is
  /// open (null = no setup: a page that joins is refused).
  RemoteSetupHost? setupHost;

  /// A setup key lasts until Done, or this long.
  static const setupKeyLife = Duration(hours: 24);

  /// The setup's state changed: its page hears of it soon.
  void setupChanged() => _receiver?.remote?.changed();

  /// Setup pages connected now.
  int get setupSessions => _receiver?.remote?.setupSessions ?? 0;

  ({String kid, List<int> key, DateTime at})? _setupKey() =>
      setupKeyFrom(_storage?.getPhoneSetup(), DateTime.now());

  /// The saved setup key ([StorageService.getPhoneSetup]) while it lasts
  /// ([setupKeyLife] from when it was made), else null.
  @visibleForTesting
  static ({String kid, List<int> key, DateTime at})? setupKeyFrom(
      String? saved, DateTime now) {
    try {
      final m = jsonDecode(saved ?? '');
      if (m is! Map || m['kid'] is! String || m['key'] is! String) {
        return null;
      }
      final at = DateTime.fromMillisecondsSinceEpoch((m['at'] as num).toInt());
      if (now.difference(at) > setupKeyLife) return null;
      final key = base64Url.decode(base64Url.normalize(m['key'] as String));
      if (key.length != 32) return null;
      return (kid: m['kid'] as String, key: key, at: at);
    } catch (_) {
      return null;
    }
  }

  Future<List<int>?> _setupKeyFor(String kid) async {
    final k = _setupKey();
    return k != null && k.kid == kid ? k.key : null;
  }

  /// The setup page's QR link, `http://<this device>:<port>/setup#<key>`:
  /// the same key until Done or [setupKeyLife] ([fresh]: a new run, a new
  /// key). Null when nothing listens or there's no home-network address.
  Future<String?> newSetupLink({bool fresh = false}) async {
    final receiver = _receiver;
    if (!setupHere || receiver == null || !receiver.running) return null;
    final host = await _localAddress() ?? _lanHost;
    final port = receiver.port;
    if (host == null || port == null) return null;
    _lanHost = host;
    final tvId = (await _identity()).id;
    var saved = fresh ? null : _setupKey();
    if (saved == null) {
      final key = WebRemoteKey.create(tvId);
      saved = (kid: key.keyId, key: key.key, at: DateTime.now());
      await _storage?.setPhoneSetup(jsonEncode({
        'kid': saved.kid,
        'key': base64Url.encode(saved.key).replaceAll('=', ''),
        'at': saved.at.millisecondsSinceEpoch,
      }));
    }
    final key = WebRemoteKey(tvId: tvId, keyId: saved.kid, key: saved.key);
    return 'http://$host:$port$kPhoneSetupPagePath#${key.fragment}';
  }

  /// This device's name as phones see it.
  String get name => _name.isEmpty ? (isDesktop ? 'Computer' : 'TV') : _name;

  /// The TV's setup screen closed (the remote took over): its pages close,
  /// the key stays (the same QR resumes).
  Future<void> closeSetupPages() async => _receiver?.remote?.closeSetup();

  /// The setup is over (Done): the key goes and its pages close.
  Future<void> endSetup() async {
    await _storage?.setPhoneSetup(null);
    await _receiver?.remote?.closeSetup();
  }

  /// The TV's state changed: the remotes hear of it soon.
  void remoteChanged() => _receiver?.remote?.changed();

  /// Whether VesperTV can play now (past the splash, a profile chosen), and
  /// what to do when a phone asks while it can't. Set by the app.
  bool Function()? ready;
  void Function(String phoneName)? onNotReady;

  /// A phone asked through a profile's own sync while another profile is
  /// on screen ([profileName] = that profile's name here). Set by the app.
  void Function(String phoneName, String profileName)? onOtherProfile;

  /// A TV box, an Apple TV or a computer: listens for phones.
  static bool get canReceive =>
      DeviceTypeService.television || isAppleTv || isDesktop;

  /// An Android phone / tablet or an iPhone / iPad: sends to TVs.
  static bool get canSend =>
      !DeviceTypeService.television && !isAppleTv && !isDesktop;

  /// The receiver switch: on by default on a TV, off on a computer (a
  /// listening app there brings up the firewall's question).
  bool get enabled =>
      canReceive &&
      (_storage?.getPlayOnTvOn() ??
          (DeviceTypeService.television || isAppleTv));

  List<PlayOnTvAllowed> get allowed =>
      PlayOnTvAllowed.listFrom(_storage?.getPlayOnTvAllowed());

  void attach(StorageService storage, CloudSyncService sync) {
    _storage = storage;
    _sync = sync;
    CloudSyncService.playOnTvLabel = _label;
    sync.addListener(_syncChanged);
    unawaited(sync.deviceName().then((n) => _name = n ?? _name));
    if (canReceive && enabled) unawaited(_start());
  }

  Future<void> setEnabled(bool on) async {
    final storage = _storage;
    if (storage == null) return;
    await storage.setPlayOnTvOn(on);
    debugPrint('PlayOnTv: receiver turned ${on ? 'on' : 'off'}');
    if (on) {
      await _start();
    } else {
      await _receiver?.stop();
    }
    notifyListeners();
  }

  /// Forgets every allowed phone: each asks again next time (web remotes
  /// need a new scan, the QR codes not used yet included).
  Future<void> forgetAllowed() async {
    _receiver?.forgetWebPending();
    await _storage?.setPlayOnTvAllowed(null);
    debugPrint('PlayOnTv: allowed phones forgotten');
    notifyListeners();
  }

  void _changed() => notifyListeners();

  /// The app left the screen. A computer keeps listening while minimized or
  /// in the notification area (a phone brings it back: a mini PC on a
  /// projector); elsewhere nothing listens or polls ([pause]).
  void hidden() {
    if (!isDesktop) pause();
  }

  /// The app went to the background: nothing listens or polls.
  void pause() {
    _foreground = false;
    unawaited(_receiver?.stop());
  }

  void resume() {
    _foreground = true;
    if (canReceive && enabled) unawaited(_start());
  }

  Future<void> _start() async {
    if (!_foreground || _storage == null) return;
    final receiver = _receiver ??= PlayOnTvReceiver(
      identity: _identity,
      name: () => _name.isEmpty ? (isDesktop ? 'Computer' : 'TV') : _name,
      kind: isDesktop ? 'computer' : 'tv',
      features: _features,
      trust: _Trust(this),
      syncAccess: _access,
      // Only the profile on screen: what comes through a profile's sync
      // plays only for it, and each poll is ~72 requests an hour against
      // the relay's per-address budget (SYNC_PER_HOUR, 1200).
      profileAccesses: () async => [
        for (final a in await _profileAccesses())
          if (a.viewer == _storage?.getActiveViewerId()) a,
      ],
      viewerOnScreen: (viewer) => _storage?.getActiveViewerId() == viewer,
      onOtherProfile: (phone, viewer) =>
          onOtherProfile?.call(phone, _profileName(viewer)),
      handler: (message, {required via}) async {
        final h = handler;
        if (h == null) return const PlayOnTvAnswer(PlayOnTvResult.failed);
        return h(message, via: via);
      },
      askAllow: (phone) async => await askAllow?.call(phone),
      askRemote: (phone) async => await (askRemote ?? askAllow)?.call(phone),
      ready: () => ready?.call() ?? true,
      onNotReady: (phone) => onNotReady?.call(phone),
      appHeaders: kRelayAppHeaders,
    );
    // The remote's server (Vesper Remote, and the setup through a phone,
    // which every receiver offers).
    if ((remoteHere || setupHere) && receiver.remote == null) {
      // No Vesper Remote here: the setup page and its icon only, not a
      // remote page that could never join.
      receiver.webFile = remoteHere
          ? WebRemotePage.file
          : (path) async =>
              path.startsWith(kPhoneSetupPagePath) || path == '/remote/icon.png'
                  ? WebRemotePage.file(path)
                  : null;
      receiver.remote = VesperRemoteServer(
        identity: _identity,
        name: () => name,
        syncAccess: _access,
        allow: receiver.allowRemote,
        webKey: remoteHere ? receiver.webRemoteKey : null,
        webJoined: receiver.webRemoteJoined,
        setupKey: _setupKeyFor,
        setup: () => setupHost,
        host: () => remoteHost ?? const _NoRemoteHost(),
        ready: () => ready?.call() ?? true,
        // A remote needs this TV's host; a setup page only the app past
        // its splash (the walkthrough is open).
        remoteReady: () => remoteHost != null,
        log: debugPrint,
      );
    }
    if (_name.isEmpty) _name = await _sync?.deviceName() ?? '';
    _lanHost = await _localAddress();
    await _identity();
    await receiver.start();
    // The sync label now says where this TV listens.
    unawaited(_sync?.refreshPlayOnTvLabel());
  }

  /// This device's place on its sync; null = not syncing.
  Future<PlayOnTvSyncAccess?> _access() async => await _sync?.playOnTvAccess();

  /// The profile syncs this device is on (cloud_sync_service's
  /// playOnTvAccesses less the household's).
  Future<List<PlayOnTvSyncAccess>> _profileAccesses() async => [
        for (final a in await _sync?.playOnTvAccesses() ?? const [])
          if (a.viewer != null) a,
      ];

  String _profileName(String viewer) =>
      _storage
          ?.getViewerProfiles()
          .where((p) => p.id == viewer)
          .firstOrNull
          ?.name ??
      '';

  void _syncChanged() => _receiver?.syncChanged();

  /// Music only where V-Musik is, and only while its tab is shown.
  List<String> _features() => [
        if (playOnTvMusicHere(hidden: _storage?.getHideMusic() ?? false))
          kPlayOnTvMusicFeature,
        if (remoteHere && remoteHost != null) kRemoteFeature,
      ];

  ({String id, String? host, int? port, List<String> features})? _label() {
    final receiver = _receiver;
    final id = _identityId;
    if (receiver == null || !receiver.running || id == null) return null;
    return (id: id, host: _lanHost, port: receiver.port, features: _features());
  }

  String? _identityId;
  Future<PlayOnTvIdentity>? _identityFuture;

  Future<PlayOnTvIdentity> _identity() => _identityFuture ??= () async {
        final storage = _storage!;
        String? id;
        List<int>? seed;
        try {
          final m = jsonDecode(storage.getPlayOnTvIdentity() ?? '');
          if (m is Map && m['id'] is String) {
            id = m['id'] as String;
            seed = decodePlayOnTvB64(m['seed']);
          }
        } catch (_) {}
        if (id == null || seed == null || seed.length != 32) {
          id = randomPlayOnTvId();
          seed = PlayOnTvIdentity.newSeed();
          await storage.setPlayOnTvIdentity(jsonEncode(
              {'id': id, 'seed': base64Url.encode(seed).replaceAll('=', '')}));
        }
        _identityId = id;
        return PlayOnTvIdentity.fromSeed(id, seed);
      }();

  /// Vesper Remote on the web: a new QR link to this TV's page,
  /// `http://<this TV>:<port>/remote#<key>` ([WebRemoteKey]); null when
  /// nothing listens (Play on TV off, the app in the background) or this TV
  /// has no address on a home network.
  Future<String?> newWebRemoteLink() async {
    final receiver = _receiver;
    if (!remoteHere || receiver == null || !receiver.running) return null;
    // Looked up again: the box may have moved to another network.
    final host = await _localAddress() ?? _lanHost;
    final port = receiver.port;
    if (host == null || port == null) return null;
    _lanHost = host;
    final key = receiver.newWebRemote((await _identity()).id);
    return 'http://$host:$port$kWebRemotePagePath#${key.fragment}';
  }

  /// Vesper Remote on a phone: a client for one remote page.
  VesperRemoteClient newRemoteClient() => VesperRemoteClient(
        identity: _identity,
        name: () => _name.isEmpty ? 'Phone' : _name,
        syncAccess: _access,
      );

  /// The TV a phone's remote drove last, and where it answered: the page
  /// connects there at once while it looks for TVs (about 1 s to a usable
  /// pad, not the probe's 1.5 s first).
  PlayOnTvTv? get lastRemoteTv {
    try {
      final m = jsonDecode(_storage?.getRemoteTv() ?? '');
      if (m is! Map || m['id'] is! String) return null;
      final host = m['h'] is String ? InternetAddress.tryParse(m['h']) : null;
      return PlayOnTvTv(
          name: m['n'] is String ? m['n'] as String : 'TV',
          id: m['id'] as String,
          address: host,
          port: m['p'] is num ? (m['p'] as num).toInt() : null,
          features: const [kRemoteFeature]);
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastRemoteTv(PlayOnTvTv tv) async {
    final id = tv.id;
    if (id == null) return;
    await _storage?.setRemoteTv(jsonEncode({
      'id': id,
      'n': tv.name,
      if (tv.address != null) 'h': tv.address!.address,
      if (tv.port != null) 'p': tv.port,
    }));
  }

  /// The phone side, built on first use.
  PlayOnTvSender get sender => _sender ??= PlayOnTvSender(
        identity: _identity,
        name: () => _name.isEmpty ? 'Phone' : _name,
        syncAccess: _access,
        syncedDevices: _syncedDevices,
        profileAccesses: _profileAccesses,
        syncedDevicesOn: (access) async =>
            _devicesOf(await _sync!.playOnTvDevicesOn(access)),
        appHeaders: kRelayAppHeaders,
      );

  /// Refreshes this phone's name (the sheet opens before [attach] read it).
  Future<void> ensureName() async {
    if (_name.isEmpty) _name = await _sync?.deviceName() ?? '';
  }

  Future<List<PlayOnTvSyncedDevice>> _syncedDevices() async {
    final sync = _sync;
    if (sync == null) return const [];
    return _devicesOf(await sync.devices());
  }

  static List<PlayOnTvSyncedDevice> _devicesOf(SyncDeviceSlots slots) {
    return [
      for (final d in slots.devices)
        if (!d.you && d.label != null)
          PlayOnTvSyncedDevice(
            slot: d.id,
            name: d.label!.name,
            kind: d.label!.kind,
            receiverId: d.label!.playId,
            lanHost: d.label!.lanHost,
            lanPort: d.label!.lanPort,
            features: d.label!.features,
            online: d.playOnline,
          ),
    ];
  }

  /// The TV's address on its home network (the label's): the first private
  /// IPv4 address.
  static Future<String?> _localAddress() async {
    try {
      final interfaces = await NetworkInterface.list(
          includeLoopback: false, type: InternetAddressType.IPv4);
      return pickLocalAddress([
        for (final i in interfaces)
          for (final a in i.addresses)
            if (!a.isLinkLocal && isLocalAddress(a)) (i.name, a.address),
      ], computer: isDesktop);
    } catch (_) {}
    return null;
  }

  /// Network adapters a phone can't reach: a computer's virtual machines,
  /// containers and VPNs.
  static final _virtualAdapter = RegExp(
      r'vethernet|virtual|vmware|vmnet|vboxnet|hyper-v|wsl|docker|^br-|virbr|'
      r'veth|^tun|^tap|utun|bridge|tailscale|zerotier|^zt|wireguard|^wg|vpn|'
      r'bluetooth',
      caseSensitive: false);

  /// Which of [found] (adapter name, address) phones are told. On a
  /// [computer] a real adapter wins over a virtual one (Windows with Docker
  /// or Hyper-V lists those first: a QR code no phone could open).
  @visibleForTesting
  static String? pickLocalAddress(List<(String, String)> found,
      {required bool computer}) {
    if (computer) {
      for (final (name, address) in found) {
        if (!_virtualAdapter.hasMatch(name)) return address;
      }
    }
    return found.isEmpty ? null : found.first.$2;
  }
}

/// Before the app set its [PlayOnTv.remoteHost]: nothing to drive.
class _NoRemoteHost implements RemoteTvHost {
  const _NoRemoteHost();
  @override
  Future<void> key(int code, RemoteKeyAction action) async {}
  @override
  Future<void> releaseKeys() async {}
  @override
  String? keyNotes() => null;
  @override
  Future<void> action(String id) async {}
  @override
  Future<bool> open(String tab) async => false;
  @override
  Future<bool> text(String field, String value, {required bool submit}) async =>
      false;
  @override
  Future<void> reorder(List<String> tabs, List<String> more) async {}
  @override
  RemoteState state() => const RemoteState(ready: false);
  @override
  void sessionsChanged(int open, {String? phone}) {}
}

class _Trust implements PlayOnTvTrust {
  _Trust(this.owner);
  final PlayOnTv owner;

  @override
  List<PlayOnTvAllowed> load() => owner.allowed;

  @override
  Future<void> save(List<PlayOnTvAllowed> allowed) async {
    await owner._storage?.setPlayOnTvAllowed(PlayOnTvAllowed.listTo(allowed));
    owner._changed();
  }
}

/// V-Musik plays on this device, for Play on TV (a phone sending, a TV
/// taking music): its own V-Musik (Android, computers), or an iPhone /
/// Apple TV while a V-Musik server is added in Media Hub
/// ([MusicCatalog.available]); never while its tab is hidden ([hidden]).
bool playOnTvMusicHere({bool hidden = false}) =>
    MusicCatalog.available && !hidden;
