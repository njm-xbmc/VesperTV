import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/app_restart.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/cloud_sync.dart'
    show
        SyncDeviceLimit,
        SyncDeviceSlot,
        SyncDeviceSlots,
        SyncServer,
        SyncServerProblem,
        SyncServerRefused,
        kSyncMaxDevices;
import '../../services/cloud_transfer.dart';
import '../../services/device_transfer.dart';
import '../../services/parental_pin.dart';
import '../../services/profile_sync.dart' show SyncHouseholdFull;
import '../../services/viewer_profile_service.dart';
import '../../services/sync_link.dart';
import '../../utils/time_format.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/pin_pad.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/tv_app_bar_button.dart';
import '../../widgets/tv_menu_tile.dart';
import '../../widgets/tv_text_field_gate.dart';
import '../../services/sync_parts.dart';
import '../../widgets/top_notice_overlay.dart';
import '../../widgets/tv_switch_list_tile.dart';
import '../../services/profile_sync.dart' show kProfileSyncFeature;
import '../../utils/reveal_on_screen.dart';
import '../../widgets/glass_filter_chip.dart';
import '../../widgets/profile_card.dart';
import '../../widgets/section_label.dart';
import '../../widgets/setting_row.dart';
import '../../widgets/settings_panel.dart';
import 'sync/sync_how_it_works.dart';
import 'profiles_here_screen.dart';
import 'sync/profile_sync_screens.dart';
import 'transfer_screen.dart' show TransferCodeKey;

String _syncDeviceLimitText([int max = kSyncMaxDevices]) => tr(
    'This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.',
    {'max': max});

/// A device limit in words: the server's for one sync ([SyncDeviceLimit.max]
/// as it said it), or the household's across its syncs ([SyncHouseholdFull]).
String syncLimitText(SyncDeviceLimit e) => e is SyncHouseholdFull
    ? tr(
        'Your sync is at its limit of {max} devices. Remove one in Devices to make room.',
        {'max': e.max})
    : _syncDeviceLimitText(e.max);

/// [server]: where the sync lives (a Tuliprox is named when it can't be
/// reached).
String _syncError(TransferException error, {SyncServer? server}) =>
    switch (error.kind) {
      TransferError.tooBig => tr(
          'This setup is too big to upload. Use the same-Wi-Fi transfer instead.'),
      TransferError.notFound || TransferError.closed => tr(
          'Nothing was found for that code. Check it — the upload may also have expired or been deleted.'),
      TransferError.wrongCode ||
      TransferError.invalid =>
        tr('That code isn\'t right. Check it on the other device.'),
      _ when server != null && server.dispatcharr => tr(
          'Couldn\'t reach your Dispatcharr server ({host}). Check this device\'s internet connection and try again.',
          {'host': server.host}),
      _ when server != null => tr(
          'Couldn\'t reach your Tuliprox server ({host}). Check this device\'s internet connection and try again.',
          {'host': server.host}),
      _ => tr(
          'Couldn\'t reach the VesperTV transfer server. Check this device\'s internet connection and try again.'),
    };

/// "96 KB" ("?" when unknown).
String _kb(int? bytes) => bytes == null ? '?' : '${(bytes / 1024).ceil()} KB';

/// The sync's Tuliprox or Dispatcharr refused it ([SyncServerRefused]).
/// [server]: the one that refused (the move's target while moving).
String _serverProblemText(SyncServerRefused refusal, SyncServer? server) {
  final problem = refusal.problem;
  if (server != null && server.dispatcharr) {
    final words = {
      'host': server.host,
      'size': _kb(refusal.size),
      'limit': _kb(refusal.limit),
    };
    return switch (problem) {
      SyncServerProblem.off => tr(
          'Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV\'s server.',
          words),
      SyncServerProblem.signIn => tr(
          'Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV\'s server, then move it to Dispatcharr again.',
          words),
      SyncServerProblem.network => tr(
          'Your Dispatcharr server ({host}) doesn\'t let this device\'s network in (Dispatcharr\'s Network Access settings). Allow it there, or keep the sync on VesperTV\'s server.',
          words),
      SyncServerProblem.full => tr(
          'Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app\'s data in Dispatcharr (Users, App Data), or keep the sync on VesperTV\'s server.',
          words),
      SyncServerProblem.tooBig => tr(
          'Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV\'s server. Dispatcharr\'s admin may be able to raise the limit.',
          words),
    };
  }
  final host = {'host': server?.host ?? 'Tuliprox'};
  return switch (problem) {
    SyncServerProblem.off => tr(
        'Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV\'s server, or ask the server\'s owner to turn it on again.',
        host),
    SyncServerProblem.signIn || SyncServerProblem.network => tr(
        'Your Tuliprox server ({host}) refused the playlist\'s sign-in. Check the playlist\'s user name and password, or move the sync back to VesperTV\'s server.',
        host),
    SyncServerProblem.full || SyncServerProblem.tooBig => tr(
        'Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV\'s server.',
        host),
  };
}

/// "In sync · 2 min ago": how long ago, in words ([TimeFormat] past a day).
String _syncAge(DateTime at, {DateTime? now}) {
  final d = (now ?? DateTime.now()).difference(at);
  if (d.inMinutes < 1) return tr('just now');
  if (d.inMinutes < 60) return tr('{n} min ago', {'n': d.inMinutes});
  if (d.inHours < 24) return tr('{n} h ago', {'n': d.inHours});
  return TimeFormat.dateTime(at.toLocal());
}

/// The sync's state in a few words: Settings > Sync's first row and the
/// top of the Sync page. [detail]: one more line (where it is kept, why the
/// last sync failed), or null.
({String title, String? detail}) syncStatusText(CloudSyncService sync,
    {DateTime? now}) {
  switch (sync.status) {
    case SyncStatus.off:
      return (
        title: tr('Sync is off'),
        detail: tr(
            'Keep your setup and watch progress together across devices. No account needed.'),
      );
    case SyncStatus.revoked:
      return (
        title: tr('Sync is off'),
        detail: tr(
            'The sync code was reset on another device. Link this device again.'),
      );
    case SyncStatus.removed:
      return (
        title: tr('Sync is off'),
        detail: tr(
            'Another device removed this one from the sync. Link it again to sync.'),
      );
    case SyncStatus.full:
      return (title: tr('Sync is full'), detail: _syncDeviceLimitText());
    case SyncStatus.on:
      break;
  }
  final home = sync.server;
  final where = home == null
      ? tr('Kept on VesperTV\'s server (up to {max} devices).',
          {'max': kSyncMaxDevices})
      : home.dispatcharr
          ? tr('Kept on your Dispatcharr server ({host}), no device limit.',
              {'host': home.host})
          : tr('Kept on your Tuliprox server ({host}), no device limit.',
              {'host': home.host});
  if (sync.syncing) return (title: tr('Syncing…'), detail: where);
  if (sync.serverRefusal case final refusal?) {
    return (
      title: tr('The last sync didn\'t go through'),
      detail: _serverProblemText(refusal, home),
    );
  }
  if (sync.lastError case final error?) {
    final offline = error.kind == TransferError.unreachable ||
        error.kind == TransferError.noNetwork;
    return (
      title: offline
          ? tr('Waiting for the internet')
          : tr('The last sync didn\'t go through'),
      detail: _syncError(error, server: home),
    );
  }
  final last = sync.lastSync;
  return (
    title: last == null
        ? tr('Not synced yet')
        : tr('In sync · {time}', {'time': _syncAge(last, now: now)}),
    detail: where,
  );
}

/// Settings > Sync > the status row: OK = Sync now. A failure is said at the
/// top of the screen (the row's own line says it too after the refresh).
Future<void> syncNowFromSettings(BuildContext context) async {
  final sync = context.read<CloudSyncService>();
  if (sync.status != SyncStatus.on || sync.syncing) return;
  try {
    await sync.syncNow();
  } on TransferException catch (e) {
    TopNotice.show(_syncError(e, server: sync.server));
  } on SyncServerRefused catch (e) {
    TopNotice.show(_serverProblemText(e, sync.server));
  }
}

/// Settings > Sync > Add a device: a one-time code + QR, Done focused.
Future<void> openSyncAddDevice(BuildContext context) async {
  final sync = context.read<CloudSyncService>();
  if (sync.status != SyncStatus.on) return;
  try {
    final link = await sync.createLinkCode();
    if (!context.mounted || link == null) return;
    await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => _SyncCodeScreen(link: link)));
  } on SyncDeviceLimit catch (e) {
    TopNotice.show(syncLimitText(e));
  } on TransferException catch (e) {
    TopNotice.show(_syncError(e, server: sync.server));
  } on SyncServerRefused catch (e) {
    TopNotice.show(_serverProblemText(e, sync.server));
  }
}

/// "2 min ago", "3 h ago", or the date (a profile's own sync too).
String syncAge(DateTime at) => _syncAge(at);

/// What a failed sync action says ([TransferException], a server that
/// refused, the device limit); null for anything else.
String? syncErrorText(Object error, CloudSyncService sync) => switch (error) {
      SyncDeviceLimit e => syncLimitText(e),
      TransferException e => _syncError(e, server: sync.server),
      SyncServerRefused e => _serverProblemText(e, sync.server),
      _ => null,
    };

/// One sentence on what happens, Cancel focused; true = go ahead.
Future<bool> confirmSync(
        BuildContext context, String title, String detail) async =>
    await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => _SyncConfirmScreen(title: title, detail: detail))) ??
    false;

/// Settings > Sync > Devices.
Widget syncDevicesPage() => const _SyncDevicesScreen();

/// Settings > Sync > I have a code from another device.
Widget syncJoinPage() => const _SyncJoinScreen();

/// Settings > Sync > Add a profile from another home.
Widget syncAddProfilePage() => const _SyncJoinScreen(profile: true);

/// A profile's Share on another TV: the one-time code (no QR: a TV types it).
Future<void> showProfileShareCode(BuildContext context, CloudTransfer link) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => _SyncCodeScreen(link: link, share: true)));

/// Settings > Sync > This device is offered: what it syncs (it has its place
/// on the sync) or which profiles it shows (2+ profiles).
bool syncThisDeviceOffered(
        CloudSyncService sync, ViewerProfileService? viewers) =>
    sync.status == SyncStatus.on &&
    (sync.ownSlot != null ||
        (viewers != null && ProfilesHereScreen.offered(viewers)));

/// Who Set up sync is for (Settings > Sync > Who uses VesperTV on this
/// device?). Both start the same sync today; profile syncs (plan step 7)
/// will branch on it.
enum SyncHousehold { justMe, household }

/// The pages of Settings > Sync. [home]: the whole of it in one page (a
/// scanned QR, First launch > From another device, Settings search); the
/// Settings category opens the others itself.
enum SyncPage { home, start, thisDevice, advanced }

/// The Sync page's tabs (owner, 2026-12-18): Devices / Profiles / Advanced
/// only while the sync is on.
enum SyncTab { overview, devices, profiles, advanced }

/// Settings > Sync. The app owns lifecycle and live apply; this route only
/// observes the service and performs explicit user actions.
class SyncScreen extends StatefulWidget {
  const SyncScreen(
      {super.key,
      this.notice,
      this.page = SyncPage.home,
      this.tab = SyncTab.overview,
      this.entry,
      this.help});

  /// Shown first (a scanned QR on a device that already syncs).
  final String? notice;

  final SyncPage page;

  /// The tab the page opens on ([SyncPage.home]).
  final SyncTab tab;

  /// In Settings' right pane (box 1348, owner: one Sync layout): the node
  /// Settings' Right from the categories focuses (the page hands it to the
  /// tab showing). Null = the page on its own (a phone, a link).
  final FocusNode? entry;

  /// Settings' help line: the focused control's explanation goes there.
  final ValueNotifier<String?>? help;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _nodes = <String, FocusNode>{};
  final _back = FocusNode();
  bool _busy = false;
  String? _error;
  SyncStatus? _shown;
  bool _restartShown = false;

  /// Where focus goes once an action ends (the row pressed, or the page's
  /// first row when that one is gone).
  String? _focusAfter;

  /// This page has nothing left to show (Stop on Advanced, a sync set up
  /// from the question): it closes once, back to where it was opened.
  bool _leaving = false;

  /// Tuliprox servers of this device's playlists that keep the sync
  /// (Tuliprox 3.3.215+, uzumaki): Set up sync asks where, Move offers it.
  List<SyncServer> _homes = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadHomes());
    widget.entry?.addListener(_onEntryFocus);
  }

  Future<void> _loadHomes() async {
    try {
      final homes = await context.read<CloudSyncService>().tuliproxHomes();
      if (mounted) setState(() => _homes = homes);
    } catch (e) {
      debugPrint('Sync: no Tuliprox to keep the sync on ($e)');
    }
  }

  FocusNode _node(String id) => _nodes.putIfAbsent(id, FocusNode.new);

  void _focus(String id) => WidgetsBinding.instance.addPostFrameCallback((_) {
        // A failed join changes status while its code-entry route is still
        // open. The banner underneath must not steal that route's focus.
        if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
          (id.isEmpty ? _back : _node(id)).requestFocus();
        }
      });

  /// What a failed action says on screen.
  String? _errorText(Object error) => switch (error) {
        SyncDeviceLimit e => syncLimitText(e),
        TransferException e =>
          _syncError(e, server: context.read<CloudSyncService>().server),
        SyncServerRefused e => _serverProblemText(
            e, _moving ?? context.read<CloudSyncService>().server),
        _ => null,
      };

  Future<void> _run(String returnTo, Future<void> Function() action) async {
    if (_busy) return;
    final before = context.read<CloudSyncService>().status;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on SyncDeviceLimit catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } on TransferException catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } on SyncServerRefused catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      _moving = null;
      if (mounted) {
        // The sync turned on or off meanwhile: the page's first row.
        final same = context.read<CloudSyncService>().status == before;
        setState(() {
          _busy = false;
          _focusAfter = same ? returnTo : '';
        });
      }
    }
  }

  /// Where a move is going while it runs: a refusal names that server.
  SyncServer? _moving;

  /// uzumaki / owner, 2026-12-01: the sync on the viewer's own Tuliprox (no
  /// device limit), or back to VesperTV's server. Owner, 2026-12-02: or the
  /// viewer's Dispatcharr ([dispatcharr]: its App Data).
  Widget _moveTile(CloudSyncService sync, {SyncServer? dispatcharr}) {
    final back = sync.server != null;
    final id = dispatcharr != null ? 'move-dispatcharr' : 'move';
    final title = back
        ? tr('Move the sync back to VesperTV\'s server')
        : dispatcharr != null
            ? tr('Move the sync to your Dispatcharr server')
            : tr('Move the sync to your Tuliprox server');
    return _tile(
        id,
        back ? Icons.cloud_outlined : Icons.dns_outlined,
        title,
        () => _run(id, () async {
              final target = back ? null : dispatcharr ?? _homes.first;
              final ok = await _confirm(
                  title,
                  back
                      ? tr(
                          'VesperTV\'s server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.',
                          {
                              'max': kSyncMaxDevices
                            })
                      : target!.dispatcharr
                          ? tr(
                              'Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can\'t read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV\'s server on its own. Devices on an older VesperTV stay on the old copy until they\'re updated.',
                              {
                                  'host': target.host
                                })
                          : tr(
                              'Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can\'t read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they\'re updated.',
                              {'host': target.host}));
              if (!ok || !mounted) return;
              _moving = target;
              await sync.moveTo(target);
            }));
  }

  /// Reddit user, 2026-11-29: which devices hold the places, and free one.
  Widget _devicesTile() => _tile(
      'devices',
      Icons.devices_other,
      tr('Devices'),
      subtitle: tr('Every device on this sync. Remove one you no longer use.'),
      () => _run('devices', () async {
            await Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const _SyncDevicesScreen()));
          }));

  Future<bool> _unlock() async {
    if (!context.read<ParentalPin>().isSet) return true;
    return promptForPin(context);
  }

  Future<void> _showCode(String code, {bool first = false}) async {
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => _SyncCodeScreen(recovery: code, first: first)));
  }

  Future<bool> _confirm(String title, String detail) async =>
      await Navigator.of(context).push<bool>(MaterialPageRoute(
          builder: (_) => _SyncConfirmScreen(title: title, detail: detail))) ??
      false;

  Future<void> _join(String id) => _run(
      id,
      () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const _SyncJoinScreen())));

  /// Just me / My household: today's Set up sync, then straight to Add a
  /// device with Done focused (the recovery code waits in Advanced).
  Future<void> _setUp(SyncHousehold who) => _run(who.name, () async {
        final sync = context.read<CloudSyncService>();
        SyncServer? where;
        if (_homes.isNotEmpty) {
          final tuliprox = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                  builder: (_) => _SyncWhereScreen(home: _homes.first)));
          if (tuliprox == null || !mounted) return;
          if (tuliprox) where = _homes.first;
        }
        await sync.setUp();
        Object? notMoved;
        if (where != null) {
          try {
            await sync.moveTo(where);
          } catch (e) {
            notMoved = e;
          }
        }
        if (!mounted) return;
        // Synced on VesperTV's server: say why.
        if (notMoved != null) {
          final text = _errorText(notMoved);
          if (text != null) TopNotice.show(text);
        }
        final link = await sync.createLinkCode();
        if (link == null || !mounted) return;
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => _SyncCodeScreen(link: link, first: true)));
      });

  Widget _tile(String id, IconData icon, String title, VoidCallback tap,
      {String? subtitle}) {
    final tile = TvMenuTile(
      key: ValueKey('sync-$id'),
      focusNode: _node(id),
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: () {
        if (!_busy) tap();
      },
    );
    if (widget.page != SyncPage.home) return tile;
    // The Sync page: Settings' own compact rows (Playlist Manager's cards),
    // one line each.
    return SettingRow(
      key: ValueKey('sync-$id'),
      focusNode: _node(id),
      icon: icon,
      title: title,
      onFocusChange: (f) {
        if (f) _helpOut.value = subtitle;
      },
      onTap: () {
        if (!_busy) tap();
      },
    );
  }

  // ------------------------------------------- the Sync page: tabs + cards
  //
  // Owner, 2026-12-18 (a photo of Playlist Manager's detail pane): the
  // settings weren't plain enough for someone new to sync. Tabs along the
  // top (Overview · Devices · Profiles · Advanced), glass cards under them.
  // Box 1348: one layout only (the page sits in Settings' right pane beside
  // the categories; a phone opens it as a page) and compact, so each tab
  // fits a 960x540 pane whole: Playlist Manager's sizes, small icon actions
  // on the device / profile cards, a row's explanation in the help line at
  // the bottom instead of under it.

  late SyncTab _tab = widget.tab;
  final _tabNodes = {
    for (final t in SyncTab.values)
      t: FocusNode(debugLabel: 'Sync tab ${t.name}'),
  };
  final _bodyNode = FocusNode(
      debugLabel: 'Sync tab body', canRequestFocus: false, skipTraversal: true);
  final _bodyScroll = ScrollController();

  /// The page on its own (a phone, a link): the focused control's
  /// explanation in its own line at the bottom. In Settings' pane it goes to
  /// Settings' help line ([SyncScreen.help]).
  final _ownHelp = ValueNotifier<String?>(null);
  ValueNotifier<String?> get _helpOut => widget.help ?? _ownHelp;

  /// In Settings' right pane ([SyncScreen.entry]): Left at the left edge
  /// goes back to the categories, nothing takes the remote until Right.
  bool get _embedded => widget.entry != null;

  void _onEntryFocus() {
    // Settings' Right from the categories focuses [SyncScreen.entry]: the
    // tab showing takes it.
    final entry = widget.entry;
    if (entry == null || !entry.hasPrimaryFocus) return;
    final on = context.read<CloudSyncService>().status == SyncStatus.on;
    if (on) {
      _tabNodes[_tab]!.requestFocus();
    } else {
      _intoBody();
    }
  }

  /// The devices on this sync (Devices tab, the Overview's count, which
  /// devices show a profile), loaded when the page opens with sync on.
  SyncDeviceSlots? _slots;
  String? _slotsError;
  bool _slotsLoading = false;
  bool _slotsAsked = false;

  Future<void> _loadSlots() async {
    final sync = context.read<CloudSyncService>();
    if (sync.status != SyncStatus.on || _slotsLoading) return;
    _slotsAsked = true;
    setState(() {
      _slotsLoading = true;
      _slotsError = null;
    });
    try {
      final slots = await sync.devices();
      if (mounted) setState(() => _slots = slots);
    } on TransferException catch (e) {
      if (mounted) {
        setState(() => _slotsError = _syncError(e, server: sync.server));
      }
    } on SyncServerRefused catch (e) {
      if (mounted) {
        setState(() => _slotsError = _serverProblemText(e, sync.server));
      }
    } catch (e) {
      debugPrint('Sync: devices not listed ($e)');
    } finally {
      if (mounted) setState(() => _slotsLoading = false);
    }
  }

  List<SyncTab> _tabsFor(bool on, ViewerProfileService? viewers) => on
      ? [
          SyncTab.overview,
          SyncTab.devices,
          if (viewers != null) SyncTab.profiles,
          SyncTab.advanced,
        ]
      : const [SyncTab.overview];

  String _tabLabel(SyncTab t) => switch (t) {
        SyncTab.overview => tr('Overview'),
        SyncTab.devices => tr('Devices'),
        SyncTab.profiles => tr('Profiles'),
        SyncTab.advanced => tr('Advanced'),
      };

  IconData _tabIcon(SyncTab t) => switch (t) {
        SyncTab.overview => Icons.dashboard_outlined,
        SyncTab.devices => Icons.devices_other,
        SyncTab.profiles => Icons.people_alt_outlined,
        SyncTab.advanced => Icons.settings_outlined,
      };

  void _showTab(SyncTab t) {
    if (_tab == t) return;
    setState(() => _tab = t);
    if (_bodyScroll.hasClients) _bodyScroll.jumpTo(0);
  }

  /// The tab's controls that can take the remote now.
  List<FocusNode> _controls() => [
        for (final n in _bodyNode.descendants)
          if (n.canRequestFocus &&
              !n.skipTraversal &&
              (n.context?.mounted ?? false))
            n
      ];

  /// The control highest (then leftmost): where Down from a tab lands.
  FocusNode? _firstControl() {
    FocusNode? best;
    Rect? bestRect;
    for (final node in _controls()) {
      final rect = node.rect;
      if (bestRect == null ||
          rect.top < bestRect.top - .5 ||
          ((rect.top - bestRect.top).abs() <= .5 &&
              rect.left < bestRect.left - .5)) {
        best = node;
        bestRect = rect;
      }
    }
    return best;
  }

  void _focusControl(FocusNode node) {
    node.requestFocus();
    final ctx = node.context;
    if (ctx != null && ctx.mounted) revealOnScreenSoon(ctx);
  }

  void _intoBody() {
    final first = _firstControl();
    if (first != null) _focusControl(first);
  }

  KeyEventResult _tabKey(KeyEvent event, SyncTab tab, List<SyncTab> tabs) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final i = tabs.indexOf(tab);
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowLeft) {
      final j = key == LogicalKeyboardKey.arrowRight ? i + 1 : i - 1;
      if (j >= 0 && j < tabs.length) {
        _showTab(tabs[j]);
        _tabNodes[tabs[j]]!.requestFocus();
        return KeyEventResult.handled;
      }
      // Left on the first tab, in Settings: back to the categories.
      return _embedded && j < 0
          ? KeyEventResult.ignored
          : KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _intoBody();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (!_embedded) _back.requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// The remote inside a tab: each arrow goes to the nearest control that
  /// way, by where the controls sit on screen (cards side by side, a row of
  /// icon actions; default traversal is unreliable across them, CLAUDE.md
  /// §10). Up from the top = the tab; Left at the left edge in Settings =
  /// back to the categories; nothing further = stay.
  KeyEventResult _bodyKey(FocusNode _, KeyEvent event, bool tabs) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final up = key == LogicalKeyboardKey.arrowUp,
        down = key == LogicalKeyboardKey.arrowDown,
        left = key == LogicalKeyboardKey.arrowLeft,
        right = key == LogicalKeyboardKey.arrowRight;
    if (!up && !down && !left && !right) return KeyEventResult.ignored;
    final at = FocusManager.instance.primaryFocus;
    final controls = _controls();
    FocusNode? from;
    for (final n in controls) {
      if (n == at || (at != null && at.ancestors.contains(n))) from = n;
    }
    if (from == null) return KeyEventResult.ignored;
    final r = from.rect;
    FocusNode? best;
    var bestScore = double.infinity;
    for (final n in controls) {
      if (identical(n, from)) continue;
      final c = n.rect;
      final across = c.left < r.right - 1 && c.right > r.left + 1;
      final level = c.top < r.bottom - 1 && c.bottom > r.top + 1;
      double? score;
      if (down && c.top >= r.bottom - 1 && across) {
        score = c.top - r.bottom + (c.center.dx - r.center.dx).abs() / 100;
      } else if (up && c.bottom <= r.top + 1 && across) {
        score = r.top - c.bottom + (c.center.dx - r.center.dx).abs() / 100;
      } else if (right && c.left >= r.right - 1) {
        score = c.left -
            r.right +
            (level ? 0 : 10000 + (c.center.dy - r.center.dy).abs());
      } else if (left && c.right <= r.left + 1) {
        score = r.left -
            c.right +
            (level ? 0 : 10000 + (c.center.dy - r.center.dy).abs());
      }
      if (score != null && score < bestScore) {
        best = n;
        bestScore = score;
      }
    }
    if (best != null) {
      _focusControl(best);
      return KeyEventResult.handled;
    }
    if (up) {
      if (tabs) {
        _tabNodes[_tab]!.requestFocus();
      } else if (!_embedded) {
        _back.requestFocus();
      }
      if (_bodyScroll.hasClients) _bodyScroll.jumpTo(0);
      return KeyEventResult.handled;
    }
    if (left && _embedded) return KeyEventResult.ignored;
    return KeyEventResult.handled;
  }

  Widget _columns(bool wide, List<Widget> left, List<Widget> right) {
    if (right.isEmpty) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: left);
    }
    if (!wide) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [...left, ...right]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: left)),
      const SizedBox(width: 12),
      Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: right)),
    ]);
  }

  /// [cards] [perRow] to a row, the same width each.
  Widget _grid(List<Widget> cards, int perRow) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i += perRow)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var j = i; j < i + perRow; j++) ...[
                if (j > i) const SizedBox(width: 10),
                Expanded(child: j < cards.length ? cards[j] : const SizedBox()),
              ],
            ]),
        ],
      );

  /// A glass card (Playlist Manager's `_PlaylistPanel`): ink above the fill.
  Widget _card(List<Widget> children, {Key? key}) => Padding(
        key: key,
        padding: const EdgeInsets.only(bottom: 8),
        child: SettingsPanel(padding: const EdgeInsets.all(8), children: [
          Material(
              type: MaterialType.transparency,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children))
        ]),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: SectionLabel(text),
      );

  static const _title =
      TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.25);
  static const _dim =
      TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.3);
  static const _dimmer =
      TextStyle(fontSize: 12, color: Colors.white54, height: 1.3);

  Widget _line(String text, {TextStyle style = _dim, int lines = 1}) =>
      Text(text,
          style: style, maxLines: lines, overflow: TextOverflow.ellipsis);

  /// A small round action on a card (What it syncs, Remove): the remote's
  /// stop, its words in the help line and the tooltip.
  Widget _iconAction(String id, IconData icon, String label, VoidCallback tap,
          {String? help}) =>
      Focus(
        key: ValueKey('sync-$id'),
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (f) {
          if (f) _helpOut.value = help ?? label;
        },
        child: Semantics(
          label: label,
          button: true,
          child: TvAppBarButton.icon(
            icon: icon,
            tooltip: label,
            focusNode: _node(id),
            onTap: () {
              if (!_busy) tap();
            },
          ),
        ),
      );

  String _whereKept(SyncServer? home) => home == null
      ? tr('Kept on VesperTV\'s server (up to {max} devices).',
          {'max': kSyncMaxDevices})
      : home.dispatcharr
          ? tr('Kept on your Dispatcharr server ({host}), no device limit.',
              {'host': home.host})
          : tr('Kept on your Tuliprox server ({host}), no device limit.',
              {'host': home.host});

  /// This device first, then the others as the relay lists them.
  List<SyncDeviceSlot> get _devicesInOrder {
    final all = _slots?.devices ?? const <SyncDeviceSlot>[];
    return [...all.where((d) => d.you), ...all.where((d) => !d.you)];
  }

  Future<void> _openDevice(SyncDeviceSlot d) => _run('dev-${d.id}', () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => SyncDeviceScreen(
                slot: d.id,
                name: d.you ? tr('This device') : _slotName(d),
                onRemove: d.you ? null : () => _removeDevice(d))));
        if (mounted) unawaited(_loadSlots());
      });

  Future<void> _removeDevice(SyncDeviceSlot d) =>
      _run('dev-${d.id}-remove', () async {
        if (d.you) return;
        final ok = await _confirm(tr('Remove {name}', {'name': _slotName(d)}),
            tr('It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.'));
        if (!ok || !mounted) return;
        await context.read<CloudSyncService>().removeDevice(d.id);
        if (mounted) await _loadSlots();
      });

  Widget _addDeviceTile(CloudSyncService sync, String id) => _tile(
      id,
      Icons.add_to_queue,
      tr('Add a device'),
      subtitle: tr('Show a code to type or scan on the other device.'),
      () => _run(id, () async {
            final link = await sync.createLinkCode();
            if (!mounted || link == null) return;
            await Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => _SyncCodeScreen(link: link)));
            if (mounted) unawaited(_loadSlots());
          }));

  Widget _howTile(String id, String title, {String? help}) => _tile(
      id,
      Icons.slideshow_outlined,
      title,
      subtitle: help ?? tr('Five short slides, for someone new to sync.'),
      () => unawaited(openSyncHowItWorks(context)));

  // ------------------------------------------------------------- Overview

  (List<Widget>, List<Widget>) _overview(CloudSyncService sync,
      ViewerProfileService? viewers, bool restart, bool profilesHere) {
    final status = syncStatusText(sync);
    final accent = Theme.of(context).colorScheme.primary;
    // The page's header says how the sync is doing; the card adds why.
    final head = [
      if (sync.status != SyncStatus.on) _line(status.title, style: _title),
      if (status.detail != null) _line(status.detail!, lines: 2),
      if (sync.status != SyncStatus.on || status.detail != null)
        const SizedBox(height: 6),
    ];
    if (sync.status != SyncStatus.on) {
      return (
        [
          _label(tr('Start syncing')),
          _card([
            ...head,
            _line(tr('Who uses VesperTV on this device?'),
                style: _title.copyWith(fontSize: 14)),
            _justMeTile(),
            _householdTile(),
            _joinTile(),
            _howTile('how', tr('New to sync? See how it works')),
            if (sync.canListDevices) _devicesTile(),
            if (viewers != null) _addProfileTile(),
          ]),
        ],
        const <Widget>[],
      );
    }
    final home = sync.server;
    final devices = _slots?.devices.length;
    final profiles = viewers?.profiles.length;
    final last = sync.lastSync;
    return (
      [
        _label(tr('This device')),
        _card([
          ...head,
          if (sync.movedBack case final moved? when home == null)
            _line(
                tr(
                    'The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV\'s server. Your devices follow at their next sync.',
                    {
                      'host': moved.from.host,
                      'limit': _kb(moved.why.limit),
                    }),
                style: _dim.copyWith(color: accent),
                lines: 3),
          if (restart) ...[
            _line(
                tr('Your playlists and sources from your other devices are ready. Restart VesperTV to load them.'),
                style: _dim.copyWith(color: accent),
                lines: 2),
            _tile('restart', Icons.restart_alt, tr('Restart now'),
                () => unawaited(restartApp())),
          ],
          _tile(
              'now',
              Icons.sync,
              tr('Sync now'),
              subtitle:
                  tr('Send this device\'s changes and get the others\' now.'),
              () => _run('now', () async {
                    if (!sync.syncing) await sync.syncNow();
                  })),
          if (sync.ownSlot != null)
            _tile(
                'this-device',
                Icons.tune,
                tr('What this device syncs'),
                subtitle: tr('Turn off a part this device keeps to itself.'),
                () => _run(
                    'this-device', () => SyncDeviceScreen.openOwn(context))),
          if (profilesHere)
            _tile(
                'profiles-here',
                Icons.people_outline,
                tr('Profiles on this device'),
                subtitle: tr('Which profiles this device shows.'),
                () => _run(
                    'profiles-here', () => ProfilesHereScreen.open(context))),
        ]),
      ],
      [
        _label(tr('Your sync')),
        _card([
          if (devices != null || profiles != null)
            _line(
                [
                  if (devices != null)
                    devices == 1
                        ? tr('1 device')
                        : tr('{n} devices', {'n': devices}),
                  if (profiles != null)
                    profiles == 1
                        ? tr('1 profile')
                        : tr('{n} profiles', {'n': profiles}),
                ].join(' · '),
                style: _title),
          _line(_whereKept(home), lines: 2),
          if (last != null)
            _line(tr('Last sync: {time}', {'time': _syncAge(last)})),
          const SizedBox(height: 6),
          _addDeviceTile(sync, 'link'),
          if (viewers != null) _addProfileTile(),
        ]),
      ],
    );
  }

  // -------------------------------------------------------------- Devices

  String _kindText(String? kind) => switch (kind) {
        'tv' => tr('TV'),
        'phone' => tr('Phone'),
        'computer' => tr('Computer'),
        _ => tr('Device'),
      };

  /// Today's sync at its time ("09:45"), another day's with the date.
  String _seenText(DateTime seen) {
    final at = seen.toLocal(), now = DateTime.now();
    return at.year == now.year && at.month == now.month && at.day == now.day
        ? TimeFormat.hm.format(at)
        : TimeFormat.dateTime(at);
  }

  Widget _devicesTab(CloudSyncService sync, double width) {
    final accent = Theme.of(context).colorScheme.primary;
    final cards = <Widget>[
      for (final d in _devicesInOrder)
        _card(key: ValueKey('sync-device-card-${d.id}'), [
          Row(children: [
            Icon(_slotIcon(d), size: 20),
            const SizedBox(width: 8),
            Expanded(
                child: _line(d.you ? tr('This device') : _slotName(d),
                    style: _title)),
          ]),
          const SizedBox(height: 2),
          _line([
            _kindText(d.label?.kind),
            if (d.label?.app.isNotEmpty ?? false) d.label!.app,
            if (!d.you) _seenText(d.seen),
          ].join(' · ')),
          if (sync.mothership?.slot == d.id)
            _line(tr('Mother ship'), style: _dim.copyWith(color: accent)),
          if (sync.choiceOf(d.id).off.isNotEmpty)
            _line(
                tr('Keeps its own: {parts}', {
                  'parts': [
                    for (final p in SyncPart.values)
                      if (sync.choiceOf(d.id).off.contains(p))
                        syncPartText(p).$1
                  ].join(', ')
                }),
                style: _dimmer,
                lines: 2),
          if (!d.you &&
              d.label != null &&
              !(d.label!.syncFeatures?.contains(kProfileSyncFeature) ?? false))
            _line(tr('Needs the newer VesperTV for profile syncs'),
                style: _dimmer.copyWith(color: accent), lines: 2),
          if (d.label == null)
            _line(tr('Its name shows once it has VesperTV 1.0.74 or newer.'),
                style: _dimmer, lines: 2),
          const SizedBox(height: 4),
          Row(children: [
            _iconAction('dev-${d.id}', Icons.tune, tr('What it syncs'),
                () => unawaited(_openDevice(d))),
            if (!d.you) ...[
              const SizedBox(width: 6),
              _iconAction('dev-${d.id}-remove', Icons.delete_outline,
                  tr('Remove'), () => unawaited(_removeDevice(d))),
            ],
          ]),
        ]),
    ];
    final perRow = width >= 600
        ? 3
        : width >= 400
            ? 2
            : 1;
    final slots = _slots;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_slotsLoading && slots == null) const LinearProgressIndicator(),
      if (_slotsError != null)
        _card([
          _line(_slotsError!,
              style: _dim.copyWith(color: Theme.of(context).colorScheme.error),
              lines: 3),
          _tile('devices-retry', Icons.refresh, tr('Try again'),
              () => unawaited(_loadSlots())),
        ]),
      _grid(cards, perRow),
      if (slots != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _line(
              slots.max == 0 && (sync.server?.dispatcharr ?? false)
                  ? tr(
                      '{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.',
                      {
                          'used': slots.devices.length
                        })
                  : slots.max == 0
                      ? tr(
                          '{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.',
                          {
                              'used': slots.devices.length
                            })
                      : tr(
                          '{used} of {max} places used. A device unused for 30 days frees its place on its own.',
                          {'used': slots.devices.length, 'max': slots.max}),
              style: _dimmer,
              lines: 2),
        ),
      _addDeviceTile(sync, 'add-device'),
    ]);
  }

  // ------------------------------------------------------------- Profiles

  Widget _profilesTab(
      CloudSyncService sync, ViewerProfileService viewers, double width) {
    final slots = _slots;
    final alone = viewers.profiles.length < 2 &&
        slots != null &&
        !slots.devices.any((d) => !d.you);
    final accent = Theme.of(context).colorScheme.primary;
    final cards = <Widget>[];
    for (final p in viewers.profiles) {
      final shared = sync.isSharedHere(p.id);
      final own = sync.hasOwnSync(p.id);
      final tag = shared
          ? tr('Shared from another home')
          : own
              ? tr('Its own sync')
              : alone
                  ? tr('With your devices')
                  : tr('With the household');
      final meaning = shared
          ? tr('It syncs with the home that shared it.')
          : own
              ? tr(
                  'Their favourites, history and look sync on their own, to the devices that show this profile.')
              : alone
                  ? tr(
                      'Their favourites, history and look sync to all your devices.')
                  : tr(
                      'Their favourites, history and look sync with the rest of the household.');
      final on = slots == null || shared
          ? null
          : [
              for (final d in _devicesInOrder)
                if (!(sync.choiceOf(d.id).profilesHidden?.contains(p.id) ??
                    false))
                  d.you ? tr('this device') : _slotName(d),
            ];
      final change = tr('Change how {name} syncs', {'name': p.displayName});
      cards.add(_card(key: ValueKey('sync-profile-tab-card-${p.id}'), [
        Row(children: [
          ProfilePortrait(profile: p, width: 26, height: 34),
          const SizedBox(width: 8),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _line(p.displayName, style: _title),
              _line(tag,
                  style: _dim.copyWith(
                      color: accent, fontWeight: FontWeight.w600)),
            ]),
          ),
          _iconAction(
              'prof-${p.id}',
              Icons.tune,
              change,
              () => _run('prof-${p.id}', () async {
                    await openSyncProfile(context, p);
                    if (mounted) unawaited(_loadSlots());
                  }),
              // What the tag means: in the help line (the tab fits whole).
              help: meaning),
        ]),
        const SizedBox(height: 4),
        if (on != null && on.isNotEmpty)
          _line(tr('On {devices}', {'devices': on.join(', ')})),
      ]));
    }
    // Why Share and their own sync aren't on the profile pages (owner on
    // box 1349: "I don't see how to share my profile"): the devices still on
    // an older VesperTV, as the Devices tab names them. One line for the
    // tab: it's the same for every profile.
    final older = slots == null
        ? const <String>[]
        : [
            for (final d in slots.devices)
              if (!d.you &&
                  !(d.label?.syncFeatures?.contains(kProfileSyncFeature) ??
                      false))
                d.label?.name ?? '',
          ];
    final waits = older.isNotEmpty &&
        viewers.profiles
            .any((p) => !sync.isSharedHere(p.id) && !sync.hasOwnSync(p.id));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (waits)
        Padding(
          key: const ValueKey('sync-profiles-wait'),
          padding: const EdgeInsets.only(bottom: 8),
          child: _line(profileSyncWaitsFor(older),
              style: _dim.copyWith(color: accent), lines: 2),
        ),
      _grid(cards, width >= 480 ? 2 : 1),
      _addProfileTile(),
    ]);
  }

  // ------------------------------------------------------------- Advanced

  (List<Widget>, List<Widget>) _advancedTab(
      CloudSyncService sync, bool canMove, SyncServer? dispatcharr) {
    final home = sync.server;
    return (
      [
        _label(tr('Where it\'s kept')),
        _card([
          _line(_whereKept(home), lines: 2),
          if (sync.serverRefusal != null)
            _line(_serverProblemText(sync.serverRefusal!, home),
                style:
                    _dim.copyWith(color: Theme.of(context).colorScheme.error),
                lines: 3),
          if (canMove) _moveTile(sync),
          if (dispatcharr != null) _moveTile(sync, dispatcharr: dispatcharr),
        ]),
        _label(tr('Recovery')),
        _card([_recoveryTile(sync), _resetTile(sync)]),
      ],
      [
        _label(tr('This device')),
        _card([_stopTile(sync)]),
        _card([
          _howTile('how', tr('How sync works'),
              help: tr(
                  'Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.')),
        ]),
      ],
    );
  }

  // ------------------------------------------------------------- the page

  Widget _home(BuildContext context, CloudSyncService sync, bool restart,
      bool canMove, SyncServer? dispatcharr) {
    final on = sync.status == SyncStatus.on;
    final viewers = context.watch<ViewerProfileService?>();
    final profilesHere = viewers != null && ProfilesHereScreen.offered(viewers);
    final tabs = _tabsFor(on, viewers);
    final tab = tabs.contains(_tab) ? _tab : SyncTab.overview;
    final showTabs = tabs.length > 1;
    if (on && !_slotsAsked) {
      _slotsAsked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_loadSlots());
      });
    } else if (!on && _slotsAsked) {
      _slotsAsked = false;
      _slots = null;
    }
    // Where focus goes: the pressed row after an action, the page's first
    // control when the sync turned on or off (or on opening). In Settings'
    // pane only while the remote is in the page: highlighting Sync among
    // the categories must not pull it in.
    final first = !on
        ? 'justMe'
        : tab != SyncTab.overview
            ? '#tab'
            : restart
                ? 'restart'
                : 'now';
    void focusSoon(String id) =>
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
            return;
          }
          if (_embedded && !widget.entry!.hasFocus) return;
          FocusNode? node(String id) =>
              id == '#tab' ? _tabNodes[tab] : _nodes[id];
          final target = node(id);
          final pick =
              (target?.context?.mounted ?? false) ? target : node(first);
          if (pick?.context?.mounted ?? false) {
            pick!.requestFocus();
          } else if (!_embedded) {
            _back.requestFocus();
          }
        });
    if (_focusAfter case final after?) {
      _focusAfter = null;
      focusSoon(after.isEmpty ? first : after);
    } else if (_shown != sync.status || restart != _restartShown) {
      focusSoon(first);
    }
    _shown = sync.status;
    _restartShown = restart;

    final status = syncStatusText(sync);
    final page = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, _embedded ? 12 : 4, 16, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (_embedded) ...[
              Text(tr('Sync'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(status.title,
                  key: const ValueKey('sync-status'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _dim.copyWith(fontSize: 13)),
            ),
          ]),
        ),
        if (widget.notice != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: _line(widget.notice!,
                style: _dim.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600),
                lines: 2),
          ),
        if (showTabs)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
            child: Row(children: [
              for (final t in tabs)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GlassFilterChip(
                    key: ValueKey('sync-tab-${t.name}'),
                    focusNode: _tabNodes[t]!,
                    label: _tabLabel(t),
                    icon: _tabIcon(t),
                    selected: t == tab,
                    onSelect: () => _showTab(t),
                    onKey: (event) => _tabKey(event, t, tabs),
                  ),
                ),
            ]),
          ),
        if (_busy || sync.syncing) const LinearProgressIndicator(),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: _line(_error!,
                style:
                    _dim.copyWith(color: Theme.of(context).colorScheme.error),
                lines: 3),
          ),
        Expanded(
          child: Focus(
            focusNode: _bodyNode,
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (node, event) => _bodyKey(node, event, showTabs),
            child: LayoutBuilder(builder: (context, c) {
              final width = c.maxWidth - 24;
              final wide = width >= 600;
              final body = switch (tab) {
                SyncTab.overview => () {
                    final (l, r) =
                        _overview(sync, viewers, restart, profilesHere);
                    return _columns(wide, l, r);
                  }(),
                SyncTab.devices => _devicesTab(sync, width),
                SyncTab.profiles => viewers == null
                    ? const SizedBox()
                    : _profilesTab(sync, viewers, width),
                SyncTab.advanced => () {
                    final (l, r) = _advancedTab(sync, canMove, dispatcharr);
                    return _columns(wide, l, r);
                  }(),
              };
              return SingleChildScrollView(
                key: ValueKey('sync-tab-body-${tab.name}'),
                controller: _bodyScroll,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: body,
              );
            }),
          ),
        ),
        if (!_embedded)
          ValueListenableBuilder<String?>(
            valueListenable: _ownHelp,
            builder: (context, help, _) => help == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: _line(help, lines: 2),
                  ),
          ),
      ],
    );
    if (_embedded) {
      return Focus(
        focusNode: widget.entry,
        skipTraversal: true,
        child: page,
      );
    }
    return withTvThemeIfNeeded(
      context,
      (context) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) {
          // Down from Back: the tab showing (no tabs: the first control).
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowDown &&
              _back.hasPrimaryFocus) {
            if (showTabs) {
              _tabNodes[tab]!.requestFocus();
            } else {
              _intoBody();
            }
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: SettingsScaffold(
          title: tr('Sync'),
          wide: true,
          backFocusNode: _back,
          body: page,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _back.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    for (final n in _tabNodes.values) {
      n.dispose();
    }
    _bodyNode.dispose();
    _bodyScroll.dispose();
    _ownHelp.dispose();
    widget.entry?.removeListener(_onEntryFocus);
    super.dispose();
  }

  String get _pageTitle => switch (widget.page) {
        SyncPage.home => tr('Sync'),
        SyncPage.start => tr('Who uses VesperTV on this device?'),
        SyncPage.thisDevice => tr('This device'),
        SyncPage.advanced => tr('Advanced'),
      };

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final on = sync.status == SyncStatus.on;
    final restart = on && sync.restartNeeded;
    final home = sync.server;
    final canMove = home != null || _homes.isNotEmpty;
    // Settings > Dispatcharr signed in: the sync can live there too.
    final dispatcharr = home == null ? sync.dispatcharrHome() : null;
    // Two or more profiles: which ones this device offers.
    final viewers = context.watch<ViewerProfileService?>();
    final profilesHere = viewers != null && ProfilesHereScreen.offered(viewers);
    if (widget.page == SyncPage.home) {
      return _home(context, sync, restart, canMove, dispatcharr);
    }
    final ids = switch (widget.page) {
      SyncPage.home => const <String>[],
      SyncPage.start => ['justMe', 'household', 'join'],
      SyncPage.thisDevice => [
          if (sync.ownSlot != null) 'this-device',
          if (profilesHere) 'profiles-here',
        ],
      SyncPage.advanced => [
          if (canMove) 'move',
          if (dispatcharr != null) 'move-dispatcharr',
          'recovery',
          'reset',
          'stop',
        ],
    };
    final first = ids.firstOrNull ?? '';
    // A sub-page whose rows need sync on, with sync now off (Stop), or the
    // question once a sync is set up / joined: back to where it came from.
    final done = switch (widget.page) {
      SyncPage.home => false,
      SyncPage.start => on && _error == null,
      SyncPage.thisDevice || SyncPage.advanced => !on,
    };
    if (done && !_busy && !_leaving) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_leaving ||
            !mounted ||
            !(ModalRoute.of(context)?.isCurrent ?? false)) {
          return;
        }
        _leaving = true;
        Navigator.of(context).maybePop();
      });
    }
    if (_focusAfter case final after?) {
      _focusAfter = null;
      _focus(ids.contains(after) ? after : first);
    } else if (_shown != sync.status || restart != _restartShown) {
      _focus(first);
    }
    _shown = sync.status;
    _restartShown = restart;
    final accent = Theme.of(context).colorScheme.primary;
    final children = <Widget>[
      if (widget.notice != null) ...[
        Text(widget.notice!,
            style: TextStyle(color: accent, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
      ],
      ...switch (widget.page) {
        SyncPage.home => const <Widget>[],
        SyncPage.start => [
            Text(
                tr('Keep your setup and watch progress together across devices. No account needed.'),
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            _justMeTile(),
            _householdTile(),
            _joinTile(),
          ],
        SyncPage.thisDevice => [
            if (sync.ownSlot != null)
              _tile(
                  'this-device',
                  Icons.tune,
                  tr('What this device syncs'),
                  subtitle: tr('Turn off a part this device keeps to itself.'),
                  () => _run(
                      'this-device', () => SyncDeviceScreen.openOwn(context))),
            if (profilesHere)
              _tile(
                  'profiles-here',
                  Icons.people_outline,
                  tr('Profiles on this device'),
                  subtitle: tr('Which profiles this device shows.'),
                  () => _run(
                      'profiles-here', () => ProfilesHereScreen.open(context))),
          ],
        SyncPage.advanced => [
            if (on) ...[
              Text(tr('Where the sync is stored'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                  home == null
                      ? tr('Kept on VesperTV\'s server (up to {max} devices).',
                          {'max': kSyncMaxDevices})
                      : home.dispatcharr
                          ? tr(
                              'Kept on your Dispatcharr server ({host}), no device limit.',
                              {
                                  'host': home.host
                                })
                          : tr(
                              'Kept on your Tuliprox server ({host}), no device limit.',
                              {'host': home.host}),
                  style: const TextStyle(color: Colors.white54)),
              if (sync.serverRefusal != null) ...[
                const SizedBox(height: 8),
                Text(_serverProblemText(sync.serverRefusal!, home),
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 8),
              if (canMove) _moveTile(sync),
              if (dispatcharr != null)
                _moveTile(sync, dispatcharr: dispatcharr),
              _recoveryTile(sync),
              _resetTile(sync),
              _stopTile(sync),
            ],
          ],
      },
      if (_busy || sync.syncing) const LinearProgressIndicator(),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
    ];
    return _page(children, ids);
  }

  Widget _page(List<Widget> children, List<String> ids) => withTvThemeIfNeeded(
        context,
        (context) => SyncNavigation(
          nodes: [_back, for (final id in ids) _node(id)],
          child: SettingsScaffold(
            title: _pageTitle,
            backFocusNode: _back,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children),
            ),
          ),
        ),
      );

  Widget _justMeTile() => _tile(
      'justMe',
      Icons.person_outline,
      tr('Just me'),
      subtitle: tr(
          'Only you use VesperTV here. Your setup follows you to your other devices.'),
      () => unawaited(_setUp(SyncHousehold.justMe)));

  Widget _householdTile() => _tile(
      'household',
      Icons.groups_outlined,
      tr('My household'),
      subtitle: tr(
          'Several people use VesperTV here. Everyone\'s profiles follow to your other devices.'),
      () => unawaited(_setUp(SyncHousehold.household)));

  Widget _recoveryTile(CloudSyncService sync) => _tile(
      'recovery',
      Icons.key,
      tr('Show recovery code'),
      subtitle: tr(
          'The way back in if you lose all your devices. Keep it somewhere safe.'),
      () => _run('recovery', () async {
            if (!await _unlock() || !mounted) {
              return;
            }
            final code = await sync.recoveryCode();
            if (code != null) await _showCode(code);
          }));

  Widget _resetTile(CloudSyncService sync) => _tile(
      'reset',
      Icons.lock_reset,
      tr('Reset sync code'),
      subtitle: tr('Every other device stops syncing until you add it again.'),
      () => _run('reset', () async {
            if (!await _unlock() || !mounted) {
              return;
            }
            if (!await _confirm(tr('Reset sync code'),
                tr('Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.'))) {
              return;
            }
            if (!mounted) return;
            await _showCode(await sync.resetCode(), first: true);
          }));

  Widget _stopTile(CloudSyncService sync) => _tile(
      'stop',
      Icons.sync_disabled,
      tr('Stop syncing on this device'),
      subtitle:
          tr('Your data stays on this device. Other devices keep syncing.'),
      () => _run('stop', () async {
            if (!await _confirm(tr('Stop syncing on this device'),
                tr('Your data stays on this device. Other devices keep syncing.'))) {
              return;
            }
            if (mounted) await sync.stop();
          }));

  Widget _addProfileTile() => _tile(
      'add-profile',
      Icons.person_add_alt,
      tr('Add a profile from another home'),
      subtitle: tr('Someone shared their profile with this TV: type its code.'),
      () => _run(
          'add-profile',
          () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const _SyncJoinScreen(profile: true)))));

  Widget _joinTile() => _tile(
      'join',
      Icons.input,
      tr('I have a code from another device'),
      subtitle: tr('Another device already syncs: join it with its code.'),
      () => unawaited(_join('join')));
}

/// A scanned Link a device QR ([SyncLinks]): Sync, and over it the join
/// screen with the code filled in. It still asks first: a QR from someone
/// else would otherwise put this device's setup into their sync.
Future<void> openSyncLink(NavigatorState nav, String code) async {
  final sync = nav.context.read<CloudSyncService>();
  if (sync.status == SyncStatus.on) {
    await nav.push(MaterialPageRoute<void>(
        builder: (_) => SyncScreen(
            notice: tr(
                'This device already syncs. To link it with the scanned code, stop syncing here first.'))));
    return;
  }
  unawaited(
      nav.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
  await nav.push(MaterialPageRoute<void>(
      builder: (_) => _SyncJoinScreen(initialCode: code)));
}

/// First launch > From another device > Sync: Sync, and over it I have a
/// code. A new device joins the other one's sync: its Set up sync row
/// would start a second, empty sync (BallerMC, Discord, 2026-11-22).
Future<void> openSyncJoin(NavigatorState nav) async {
  final on = nav.context.read<CloudSyncService>().status == SyncStatus.on;
  unawaited(
      nav.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
  if (!on) {
    await nav
        .push(MaterialPageRoute<void>(builder: (_) => const _SyncJoinScreen()));
  }
}

/// Explicit traversal also includes the header Back button. Non-lazy content
/// keeps every destination mounted; ensureVisible uses an immediate jump.
class SyncNavigation extends StatelessWidget {
  const SyncNavigation({super.key, required this.nodes, required this.child});
  final List<FocusNode> nodes;
  final Widget child;

  void _move(int step) {
    final available =
        nodes.where((n) => n.context != null && n.canRequestFocus).toList();
    if (available.isEmpty) return;
    final current = available.indexWhere((n) => n.hasFocus);
    final next = (current + step).clamp(0, available.length - 1);
    final node = available[next];
    node.requestFocus();
    final ctx = node.context;
    if (ctx != null) Scrollable.ensureVisible(ctx);
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).maybePop(),
        },
        child: child,
      );
}

/// Settings > Sync > Devices on this sync: the relay's places with the names
/// the devices sealed (`SyncDeviceLabel`), most recently seen first; OK on
/// another device = Remove (it stops at its next sync). On a device refused
/// for the limit it makes room, then joins.
/// A device's name on the sync, or the words for one without.
String _slotName(SyncDeviceSlot d) =>
    d.label?.name ?? tr('A device without a name');

IconData _slotIcon(SyncDeviceSlot d) => switch (d.label?.kind) {
      'tv' => Icons.tv,
      'phone' => Icons.smartphone,
      'computer' => Icons.computer,
      _ => Icons.devices_other,
    };

class _SyncDevicesScreen extends StatefulWidget {
  const _SyncDevicesScreen();

  @override
  State<_SyncDevicesScreen> createState() => _SyncDevicesScreenState();
}

class _SyncDevicesScreenState extends State<_SyncDevicesScreen> {
  final _back = FocusNode();
  final _retry = FocusNode();
  final _rows = <String, FocusNode>{};
  SyncDeviceSlots? _slots;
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

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final slots = await context.read<CloudSyncService>().devices();
      if (!mounted) return;
      setState(() => _slots = slots);
      final first = slots.devices.where((d) => !d.you).firstOrNull ??
          slots.devices.firstOrNull;
      _focusLater(first == null ? _back : _row(first.id));
    } on TransferException catch (e) {
      if (!mounted) return;
      setState(() => _error =
          _syncError(e, server: context.read<CloudSyncService>().server));
      _focusLater(_retry);
    } on SyncServerRefused catch (e) {
      if (!mounted) return;
      setState(() => _error =
          _serverProblemText(e, context.read<CloudSyncService>().server));
      _focusLater(_retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _name(SyncDeviceSlot d) =>
      d.label?.name ?? tr('A device without a name');

  IconData _icon(SyncDeviceSlot d) => switch (d.label?.kind) {
        'tv' => Icons.tv,
        'phone' => Icons.smartphone,
        'computer' => Icons.computer,
        _ => Icons.devices_other,
      };

  /// OK on a device: what it syncs (its own page for this device); another
  /// one's page offers Remove. Without a sync (refused for the limit),
  /// Remove at once.
  Future<void> _open(SyncDeviceSlot d) async {
    final sync = context.read<CloudSyncService>();
    if (sync.status != SyncStatus.on || sync.ownSlot == null) {
      return _remove(d);
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SyncDeviceScreen(
            slot: d.id,
            name: d.you ? tr('This device') : _name(d),
            onRemove: d.you ? null : () => _remove(d))));
    if (mounted) setState(() {});
  }

  Future<void> _remove(SyncDeviceSlot d) async {
    if (d.you || _busy) return;
    final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(
            builder: (_) => _SyncConfirmScreen(
                title: tr('Remove {name}', {'name': _name(d)}),
                detail: tr(
                    'It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.')))) ??
        false;
    if (!ok || !mounted) return;
    final sync = context.read<CloudSyncService>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await sync.removeDevice(d.id);
      if (sync.status == SyncStatus.full) {
        // This device was the one refused: take the place just freed.
        try {
          await sync.joinAgain();
        } on SyncDeviceLimit {
          // Still full (another device took it): the list says so.
        }
        if (!mounted) return;
        if (sync.status == SyncStatus.on) {
          Navigator.of(context).pop();
          return;
        }
      }
      if (mounted) await _load();
    } on TransferException catch (e) {
      if (mounted) {
        setState(() => _error = _syncError(e, server: sync.server));
      }
    } on SyncServerRefused catch (e) {
      if (mounted) {
        setState(() => _error = _serverProblemText(e, sync.server));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final slots = _slots;
    final devices = slots?.devices ?? const <SyncDeviceSlot>[];
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: [
          _back,
          for (final d in devices) _row(d.id),
          if (_error != null) _retry,
        ],
        child: SettingsScaffold(
          title: tr('Devices on this sync'),
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (slots != null)
                    Text(
                        slots.max == 0 && (sync.server?.dispatcharr ?? false)
                            ? tr(
                                '{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.',
                                {
                                    'used': devices.length
                                  })
                            : slots.max == 0
                                ? tr(
                                    '{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.',
                                    {
                                        'used': devices.length
                                      })
                                : tr(
                                    '{used} of {max} places used. A device unused for 30 days frees its place on its own.',
                                    {'used': devices.length, 'max': slots.max}),
                        style: const TextStyle(color: Colors.white70)),
                  if (sync.status == SyncStatus.full) ...[
                    const SizedBox(height: 8),
                    Text(tr('Remove one to make room for this device.'),
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 12),
                  for (final d in devices)
                    TvMenuTile(
                      key: ValueKey('sync-device-${d.id}'),
                      focusNode: _row(d.id),
                      icon: _icon(d),
                      title: _name(d),
                      subtitle: [
                        d.you
                            ? tr('This device')
                            : tr('Last synced: {time}', {
                                'time': TimeFormat.dateTime(d.seen.toLocal())
                              }),
                        if (sync.mothership?.slot == d.id) tr('Mother ship'),
                        if (sync.choiceOf(d.id).off.isNotEmpty)
                          tr('Keeps its own: {parts}', {
                            'parts': [
                              for (final p in SyncPart.values)
                                if (sync.choiceOf(d.id).off.contains(p))
                                  syncPartText(p).$1
                            ].join(', ')
                          }),
                        if (d.label == null)
                          tr('Its name shows once it has VesperTV 1.0.74 or newer.'),
                      ].join('\n'),
                      onTap: () => unawaited(_open(d)),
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
                ]),
          ),
        ),
      ),
    );
  }
}

/// Set up sync with a Tuliprox that keeps it: where the sync lives. Pops
/// true = [home], false = VesperTV's server, null = Back.
class _SyncWhereScreen extends StatefulWidget {
  const _SyncWhereScreen({required this.home});
  final SyncServer home;
  @override
  State<_SyncWhereScreen> createState() => _SyncWhereScreenState();
}

class _SyncWhereScreenState extends State<_SyncWhereScreen> {
  final _tuliprox = FocusNode();
  final _relay = FocusNode();
  final _back = FocusNode();

  @override
  void dispose() {
    _tuliprox.dispose();
    _relay.dispose();
    _back.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => withTvThemeIfNeeded(
        context,
        (context) => SyncNavigation(
          nodes: [_back, _tuliprox, _relay],
          child: SettingsScaffold(
            title: tr('Where should the sync live?'),
            backFocusNode: _back,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TvMenuTile(
                        key: const ValueKey('sync-where-tuliprox'),
                        focusNode: _tuliprox,
                        autofocus: true,
                        icon: Icons.dns_outlined,
                        title: tr('Your Tuliprox server'),
                        subtitle: tr(
                            '{host} · no device limit. It stores your data sealed: it can\'t read it.',
                            {'host': widget.home.host}),
                        onTap: () => Navigator.of(context).pop(true)),
                    TvMenuTile(
                        key: const ValueKey('sync-where-relay'),
                        focusNode: _relay,
                        icon: Icons.cloud_outlined,
                        title: tr('VesperTV\'s server'),
                        subtitle: tr(
                            'Up to {max} devices.', {'max': kSyncMaxDevices}),
                        onTap: () => Navigator.of(context).pop(false)),
                  ]),
            ),
          ),
        ),
      );
}

class _SyncConfirmScreen extends StatefulWidget {
  const _SyncConfirmScreen({required this.title, required this.detail});
  final String title, detail;
  @override
  State<_SyncConfirmScreen> createState() => _SyncConfirmScreenState();
}

class _SyncConfirmScreenState extends State<_SyncConfirmScreen> {
  final _cancel = FocusNode();
  final _confirm = FocusNode();
  final _back = FocusNode();

  @override
  void dispose() {
    _cancel.dispose();
    _confirm.dispose();
    _back.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SyncNavigation(
        nodes: [_back, _cancel, _confirm],
        child: SettingsScaffold(
          title: widget.title,
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.detail),
                  TvMenuTile(
                      focusNode: _cancel,
                      autofocus: true,
                      icon: Icons.close,
                      title: tr('Cancel'),
                      onTap: () => Navigator.of(context).pop(false)),
                  TvMenuTile(
                      focusNode: _confirm,
                      icon: Icons.check,
                      title: widget.title,
                      onTap: () => Navigator.of(context).pop(true)),
                ]),
          ),
        ),
      );
}

class _SyncCodeScreen extends StatefulWidget {
  const _SyncCodeScreen(
      {this.recovery, this.link, this.first = false, this.share = false});
  final String? recovery;
  final CloudTransfer? link;
  final bool first;

  /// A profile shared to another home's TV ([showProfileShareCode]): its
  /// own words, and a QR of the plain code (a phone's camera must never
  /// open it as a sync link).
  final bool share;

  @override
  State<_SyncCodeScreen> createState() => _SyncCodeScreenState();
}

class _SyncCodeScreenState extends State<_SyncCodeScreen> {
  Timer? _timer;
  final _done = FocusNode();
  final _back = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.link != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _done.dispose();
    _back.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = widget.link;
    final remaining = link?.expires.difference(DateTime.now()).inSeconds ?? 0;
    final active = link == null || remaining > 0;
    final code = widget.recovery ?? link!.code;
    return SyncNavigation(
      nodes: [_back, _done],
      child: SettingsScaffold(
        title: link == null
            ? tr('Recovery code')
            : widget.share
                ? tr('Share on another TV')
                : tr('Add a device'),
        backFocusNode: _back,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Text(link == null
                ? tr(
                    'Save this code. It\'s the only way back in if you lose all your devices. We can\'t recover it.')
                : widget.share
                    ? tr(
                        'On the other TV: Settings > Sync > Add a profile from another home, then type this code.')
                    : tr(
                        'On the other device, open Settings > Sync > I have a code from another device.')),
            if (link != null) ...[
              const SizedBox(height: 12),
              Text(
                  tr('This code works for one device, once. Create a new code to add another device.'),
                  style: const TextStyle(color: Colors.white70)),
              // A sync just set up goes straight here: where its recovery
              // code waits.
              if (widget.first) ...[
                const SizedBox(height: 8),
                Text(
                    tr('Sync is on. Your recovery code is in Settings > Sync > Advanced.'),
                    style: const TextStyle(color: Colors.white70)),
              ],
            ],
            const SizedBox(height: 20),
            if (active) ...[
              // A link code's QR is a link a phone's camera opens VesperTV
              // with, the code after the # (never sent to a server:
              // syncLinkUrl). The recovery code's stays plain text.
              ExcludeFocus(
                  child: SelectableText(
                link == null ? code : formatCloudCode(code),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary),
              )),
              // Share on another TV: the code alone. The other side is a TV
              // typing digits, and a QR that a phone reads as plain digits
              // only confused (owner, 2026-12-18).
              if (!widget.share) ...[
                const SizedBox(height: 16),
                ColoredBox(
                    color: Colors.white,
                    child: Builder(builder: (context) {
                      final data = link == null ? code : syncLinkUrl(code);
                      return QrImageView(
                          key: ValueKey('sync-qr:$data'),
                          data: data,
                          size: 180);
                    })),
              ],
              if (link != null) ...[
                const SizedBox(height: 8),
                if (!widget.share) ...[
                  Text(tr('Sync a phone? Scan the QR code'),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                ],
                Text(tr('Expires in {time}', {
                  'time':
                      '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}'
                })),
              ],
            ] else
              Text(tr('This code has expired. Go back and start again.')),
            const SizedBox(height: 16),
            TvMenuTile(
                focusNode: _done,
                autofocus: true,
                icon: Icons.check,
                title: widget.first && link == null
                    ? tr('I saved my recovery code')
                    : tr('Done'),
                onTap: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}

class _SyncJoinScreen extends StatefulWidget {
  const _SyncJoinScreen({this.initialCode, this.profile = false});

  /// Add a profile from another home: its 16-digit share code, then the
  /// offer to switch to it.
  final bool profile;

  /// From a scanned QR ([openSyncLink]): filled in, Join focused.
  final String? initialCode;
  @override
  State<_SyncJoinScreen> createState() => _SyncJoinScreenState();
}

class _SyncJoinScreenState extends State<_SyncJoinScreen> {
  final _controller = TextEditingController();
  final _field = FocusNode();
  final _mode = FocusNode();
  final _join = FocusNode();
  final _back = FocusNode();
  final _keys = List.generate(12, (_) => FocusNode());
  bool _recovery = false, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final code = widget.initialCode;
    if (code != null) _controller.text = code;
  }

  String get _clean => _controller.text.replaceAll(RegExp(r'[\s-]'), '');
  bool get _valid =>
      _recovery ? _clean.length == 26 : RegExp(r'^\d{16}$').hasMatch(_clean);

  Future<void> _submit() async {
    if (_busy || !_valid) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final sync = context.read<CloudSyncService>();
    if (widget.profile) return _addProfile(sync);
    try {
      if (_recovery) {
        if (!await sync.joinWithRecoveryCode(_controller.text)) {
          throw const TransferException(TransferError.wrongCode);
        }
      } else {
        await sync.joinWithLinkCode(_clean);
      }
      if (!mounted) return;
      // A join can return normally with a network error: keep the code here
      // so the user can retry, rather than presenting success.
      if (sync.lastError != null) throw sync.lastError!;
      if (sync.status != SyncStatus.on) {
        throw const TransferException(TransferError.invalid);
      }
      Navigator.of(context).pop();
    } on SyncDeviceLimit catch (e) {
      if (mounted) setState(() => _error = syncLimitText(e));
    } on TransferException catch (e) {
      if (mounted) setState(() => _error = _syncError(e));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _join.requestFocus();
      }
    }
  }

  Future<void> _addProfile(CloudSyncService sync) async {
    final viewers = context.read<ViewerProfileService?>();
    try {
      final profile = await sync.addSharedProfile(_clean);
      await viewers?.reloadProfiles();
      if (!mounted) return;
      final name = profile.displayName;
      final nav = Navigator.of(context);
      final go = viewers != null &&
          await confirmSync(context, tr('Switch to {name}', {'name': name}),
              tr('{name} is on this TV now.', {'name': name}));
      if (!mounted) return;
      if (go) await viewers.switchTo(context, profile.id);
      // A switch can rebuild the screens under this one: only a page still
      // here closes itself.
      if (mounted) nav.pop();
    } on SyncDeviceLimit catch (e) {
      if (mounted) {
        setState(() => _error = tr(
            'That profile is already on {max} devices. Remove it from one of them first.',
            {'max': e.max}));
      }
    } on TransferException catch (e) {
      if (mounted) {
        setState(() => _error = e.kind == TransferError.notFound
            ? tr(
                'That code is wrong or has expired. Ask for a new one on the other TV.')
            : _syncError(e, server: sync.server));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (_join.context != null) _join.requestFocus();
      }
    }
  }

  void _type(String value) {
    if (_busy) return;
    if (value == 'ok') {
      unawaited(_submit());
      return;
    }
    final old = _clean;
    if (value == 'back') {
      _controller.text = old.isEmpty ? '' : old.substring(0, old.length - 1);
    } else if (old.length < 16) {
      _controller.text = old + value;
    }
    setState(() => _error = null);
  }

  void _moveKey(int index, int dr, int dc) {
    final row = (index ~/ 3 + dr).clamp(0, 3);
    if (index < 3 && dr < 0) {
      _field.requestFocus();
      return;
    }
    if (index >= 9 && dr > 0) {
      _join.requestFocus();
      return;
    }
    _keys[row * 3 + (index % 3 + dc).clamp(0, 2)].requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    for (final node in [_field, _mode, _join, _back, ..._keys]) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = [
      _back,
      if (!widget.profile) _mode,
      _field,
      if (!_recovery) ..._keys,
      _join
    ];
    const labels = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      'back',
      '0',
      'ok'
    ];
    return SyncNavigation(
      nodes: order,
      child: SettingsScaffold(
        title: widget.profile
            ? tr('Add a profile from another home')
            : tr('I have a code'),
        backFocusNode: _back,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.profile
                ? tr(
                    'Type the 16-digit code shown on the other home\'s TV (its Settings > Sync > the Profiles tab > Change how … syncs > Share on another TV).')
                : _recovery
                    ? tr('Enter your 26-character recovery code')
                    : widget.initialCode != null
                        ? tr(
                            'Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.')
                        : tr(
                            'Enter the 16-digit link code shown on the other device')),
            if (!widget.profile)
              TvMenuTile(
                  focusNode: _mode,
                  icon: Icons.swap_horiz,
                  title: _recovery
                      ? tr('Use a link code')
                      : tr('Use a recovery code'),
                  onTap: () {
                    if (_busy) return;
                    setState(() {
                      _recovery = !_recovery;
                      _controller.clear();
                      _error = null;
                    });
                    _field.requestFocus();
                  }),
            TvTextFieldGate(
                focusNode: _field,
                builder: (context, readOnly) => TextField(
                      key: const ValueKey('sync-code-entry'),
                      controller: _controller,
                      focusNode: _field,
                      autofocus: widget.initialCode == null,
                      readOnly: readOnly || _busy,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType:
                          _recovery ? TextInputType.text : TextInputType.number,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: _recovery
                          ? [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z0-9\s-]')),
                              LengthLimitingTextInputFormatter(40)
                            ]
                          : [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(16)
                            ],
                      decoration: InputDecoration(
                          labelText: widget.profile
                              ? tr('Code')
                              : _recovery
                                  ? tr('Recovery code')
                                  : tr('Link code')),
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: (_) => _join.requestFocus(),
                    )),
            if (!_recovery) ...[
              const SizedBox(height: 12),
              Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (var row = 0; row < 4; row++)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var col = 0; col < 3; col++)
                      Builder(builder: (context) {
                        final i = row * 3 + col;
                        return CallbackShortcuts(
                            bindings: {
                              const SingleActivator(LogicalKeyboardKey.arrowUp):
                                  () => _moveKey(i, -1, 0),
                              const SingleActivator(
                                      LogicalKeyboardKey.arrowDown):
                                  () => _moveKey(i, 1, 0),
                              const SingleActivator(
                                      LogicalKeyboardKey.arrowLeft):
                                  () => _moveKey(i, 0, -1),
                              const SingleActivator(
                                      LogicalKeyboardKey.arrowRight):
                                  () => _moveKey(i, 0, 1),
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: TransferCodeKey(
                                    focusNode: _keys[i],
                                    label: labels[i],
                                    enabled:
                                        !_busy && (labels[i] != 'ok' || _valid),
                                    onPressed: () => _type(labels[i]))));
                      }),
                  ]),
              ])),
            ],
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            TvMenuTile(
                focusNode: _join,
                autofocus: widget.initialCode != null,
                icon: widget.profile ? Icons.person_add_alt : Icons.sync,
                title: widget.profile ? tr('Add the profile') : tr('Join sync'),
                onTap: _submit),
          ]),
        ),
      ),
    );
  }
}

/// The name and one line of help of each part (What this device syncs).
(String, String) syncPartText(SyncPart part) => switch (part) {
      SyncPart.playlists => (
          tr('Playlists & guide'),
          tr('Your playlists, their guides, channel links and content updates.')
        ),
      SyncPart.favourites => (
          tr('Favourites & groups'),
          tr('Favourites, hidden and own groups, group colours and channel order.')
        ),
      SyncPart.history => (
          tr('Watch history'),
          tr('Where you stopped, Continue Watching, the watch list and recent searches.')
        ),
      SyncPart.appearance => (
          tr('Appearance'),
          tr('The look, tabs, Home rows, the guide and every setting not listed here.')
        ),
      SyncPart.playback => (
          tr('Playback'),
          tr('Audio and subtitle choices, the player, Multiview and startup.')
        ),
      SyncPart.mediaHub => (
          tr('Media Hub'),
          tr('Media Hub sources, rows and favourites, and your TMDB key.')
        ),
      SyncPart.sports => (
          tr('Sports Trak'),
          tr('Leagues, My Teams, channel picks and alerts.')
        ),
      SyncPart.music => (
          tr('V-Musik'),
          tr('Your music library and V-Musik settings.')
        ),
    };

/// Settings > Sync > What this device syncs, and Devices on this sync > a
/// device (owner, 2026-12-17: "select a device and toggle what is being
/// sync for it and directly on the device also ... a Mother ship device
/// that can control all"). A part that is off keeps that device's own copy
/// (SyncEngine.skipKey). The device changes its own unless the mother ship
/// locked it; the mother ship changes any device and locks it.
class SyncDeviceScreen extends StatefulWidget {
  const SyncDeviceScreen(
      {super.key, required this.slot, required this.name, this.onRemove});

  /// The device's place (Devices on this sync's id).
  final String slot;
  final String name;

  /// Another device: Remove it from the sync (Devices on this sync).
  final Future<void> Function()? onRemove;

  static Future<void> openOwn(BuildContext context) async {
    final sync = context.read<CloudSyncService>();
    final slot = sync.ownSlot;
    if (slot == null) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SyncDeviceScreen(slot: slot, name: tr('This device'))));
  }

  @override
  State<SyncDeviceScreen> createState() => _SyncDeviceScreenState();
}

class _SyncDeviceScreenState extends State<SyncDeviceScreen> {
  final _back = FocusNode();
  final _nodes = <String, FocusNode>{};
  FocusNode _node(String id) => _nodes.putIfAbsent(id, FocusNode.new);

  @override
  void dispose() {
    _back.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  Future<bool> _confirm(String title, String detail) async =>
      await Navigator.of(context).push<bool>(MaterialPageRoute(
          builder: (_) => _SyncConfirmScreen(title: title, detail: detail))) ??
      false;

  bool get _own => widget.slot == context.read<CloudSyncService>().ownSlot;

  String _lockedText(CloudSyncService sync) {
    final ship = sync.mothership;
    final shipName = ship == null ? '' : sync.choiceOf(ship.slot).name;
    return shipName.isEmpty
        ? tr('Locked by the mother ship.')
        : tr('Locked by the mother ship ({name}).', {'name': shipName});
  }

  void _refused(CloudSyncService sync) => TopNotice.show(_own
      ? _lockedText(sync)
      : tr('Only the mother ship can change another device.'));

  Future<void> _togglePart(
      CloudSyncService sync, SyncPart part, bool on) async {
    if (!sync.canEdit(widget.slot)) return _refused(sync);
    final off = {...sync.choiceOf(widget.slot).off};
    if (on) {
      final name = syncPartText(part).$1;
      final ok = await _confirm(
          tr('Sync {part} again', {'part': name}),
          _own
              ? tr(
                  'This device\'s own {part} will be replaced by the synced one.',
                  {
                      'part': name
                    })
              : tr(
                  'The own {part} of {device} will be replaced by the synced one.',
                  {'part': name, 'device': widget.name}));
      if (!ok || !mounted) return;
      off.remove(part);
    } else {
      off.add(part);
    }
    await sync.setPartsOff(widget.slot, off);
  }

  Future<void> _toggleProfile(CloudSyncService sync,
      ViewerProfileService viewers, String id, bool shown) async {
    if (!sync.canEdit(widget.slot)) return _refused(sync);
    // Not known until that device has synced once since the update: a
    // change made now would show the profiles it hides itself.
    if (sync.choiceOf(widget.slot).profilesHidden == null) {
      TopNotice.show(_profilesUnknown);
      return;
    }
    final hidden = {...?sync.choiceOf(widget.slot).profilesHidden};
    if (shown) {
      hidden.remove(id);
    } else {
      hidden.add(id);
      if (viewers.profiles.every((p) => hidden.contains(p.id))) {
        TopNotice.show(tr('At least one profile stays on {device}.',
            {'device': widget.name}));
        return;
      }
    }
    await sync.setProfilesHiddenOn(widget.slot, hidden);
  }

  String get _profilesUnknown => tr(
      'Its profiles show here once it has synced with this version of VesperTV.');

  Future<void> _makeMothership(CloudSyncService sync) async {
    final pin = context.read<ParentalPin>();
    final ok = pin.isSet
        ? await promptForPin(context)
        : await _confirm(tr('Make this the mother ship'),
            tr('The mother ship can change what every device syncs and lock it. Each device can still change its own unless it is locked.'));
    if (!ok || !mounted) return;
    await sync.makeMothership();
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CloudSyncService>();
    final viewers = context.watch<ViewerProfileService?>();
    final choice = sync.choiceOf(widget.slot);
    final own = widget.slot == sync.ownSlot;
    final editable = sync.canEdit(widget.slot);
    final showProfiles = viewers != null && viewers.profiles.length > 1;
    final ids = [
      for (final p in SyncPart.values) 'part-${p.id}',
      if (showProfiles && own) 'profiles-here',
      if (showProfiles && !own)
        for (final p in viewers.profiles) 'profile-${p.id}',
      if (!own && sync.isMothership) 'lock',
      if (own && !sync.isMothership) 'mothership',
      if (widget.onRemove != null) 'remove',
    ];
    return withTvThemeIfNeeded(
      context,
      (context) => SyncNavigation(
        nodes: [_back, for (final id in ids) _node(id)],
        child: SettingsScaffold(
          title: own
              ? tr('What this device syncs')
              : tr('What {device} syncs', {'device': widget.name}),
          backFocusNode: _back,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    tr('A part that is off keeps the device\'s own copy: it isn\'t sent to your other devices and their changes don\'t arrive there. Profiles, the parental PIN and sync itself always sync.'),
                    style: const TextStyle(color: Colors.white70)),
                if (own && sync.isMothership) ...[
                  const SizedBox(height: 8),
                  Text(tr('This device is the mother ship'),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600)),
                  Text(tr('This device can change what every device syncs.'),
                      style: const TextStyle(color: Colors.white70)),
                ],
                if (!editable) ...[
                  const SizedBox(height: 8),
                  Text(
                      own
                          ? _lockedText(sync)
                          : tr(
                              'Only the mother ship can change another device.'),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 12),
                for (final p in SyncPart.values)
                  TvSwitchListTile(
                    key: ValueKey('sync-part-${p.id}'),
                    focusNode: _node('part-${p.id}'),
                    title: Text(syncPartText(p).$1),
                    subtitle: Text([
                      syncPartText(p).$2,
                      if (p == SyncPart.playlists && choice.off.contains(p))
                        tr('Favourites, groups and history then only match playlists added the same way on each device.'),
                    ].join('\n')),
                    value: !choice.off.contains(p),
                    onChanged: (on) => unawaited(_togglePart(sync, p, on)),
                  ),
                if (showProfiles && own)
                  TvMenuTile(
                      focusNode: _node('profiles-here'),
                      icon: Icons.people_outline,
                      title: tr('Profiles on this device'),
                      onTap: () => unawaited(ProfilesHereScreen.open(context))),
                if (showProfiles && !own) ...[
                  const SizedBox(height: 16),
                  Text(tr('Profiles on {device}', {'device': widget.name}),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (choice.profilesHidden == null)
                    Text(_profilesUnknown,
                        style: const TextStyle(color: Colors.white70)),
                  for (final p in viewers.profiles)
                    TvSwitchListTile(
                      key: ValueKey('sync-profile-${p.id}'),
                      focusNode: _node('profile-${p.id}'),
                      title: Text(p.displayName),
                      value: !(choice.profilesHidden?.contains(p.id) ?? false),
                      onChanged: (on) =>
                          unawaited(_toggleProfile(sync, viewers, p.id, on)),
                    ),
                ],
                if (!own && sync.isMothership)
                  TvSwitchListTile(
                    key: const ValueKey('sync-lock'),
                    focusNode: _node('lock'),
                    title: Text(tr('Lock this device\'s choices')),
                    subtitle: Text(tr('It can\'t change them itself.')),
                    value: choice.locked,
                    onChanged: (on) =>
                        unawaited(sync.setLocked(widget.slot, on)),
                  ),
                if (own && !sync.isMothership)
                  TvMenuTile(
                      key: const ValueKey('sync-mothership'),
                      focusNode: _node('mothership'),
                      icon: Icons.hub_outlined,
                      title: tr('Make this the mother ship'),
                      subtitle:
                          tr('This device can change what every device syncs.'),
                      onTap: () => unawaited(_makeMothership(sync))),
                if (widget.onRemove != null)
                  TvMenuTile(
                      focusNode: _node('remove'),
                      icon: Icons.link_off,
                      title: tr('Remove {name}', {'name': widget.name}),
                      onTap: () async {
                        await widget.onRemove!();
                        if (context.mounted) Navigator.of(context).maybePop();
                      }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
