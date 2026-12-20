import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show ClientException;

import '../models/channel.dart';
import '../models/m3u_group.dart';
import '../models/playlist_profile.dart';
import '../models/series_details.dart';
import '../models/vod_details.dart';
import '../models/xtream_category.dart';
import '../models/xtream_series.dart';
import '../utils/adult_groups.dart';
import '../utils/catalog_sort.dart';
import '../utils/channel_name_matching.dart';
import '../utils/constants.dart';
import '../utils/group_hides.dart';
import 'catalog_database.dart';
import 'gone_series.dart';
import 'channel_name_events.dart';
import 'm3u_import.dart';
import 'm3u_parser.dart';
import 'm3u_refusal.dart';
import 'startup_jobs.dart';
import 'storage_service.dart';
import 'xtream_api_service.dart';
import 'xtream_bulk_list.dart';
import '../l10n/l10n.dart';
import 'perf_diagnostics.dart';
import 'playlist_edits.dart';
import 'playlist_user_agent.dart';
import 'saved_live_channels.dart';
import 'tuliprox.dart';

/// One playlist's own load/cache state — extracted from what used to be
/// `PlaylistManager`'s entire body, back when only one playlist could
/// exist. `PlaylistManager` now holds a `List<PlaylistSession>` (one per
/// `PlaylistProfile`) and is a thin merge/dispatch layer over these; every
/// doc comment on the methods below explaining a hard-won real-hardware
/// bug fix (worker-pool starvation, failure backoff, throttled warm-up
/// notifications, the debug-mode-assertion-caught notifyListeners-during-
/// build bug, ...) is unchanged from the original single-playlist code —
/// none of that logic changed, it just now runs once per playlist instead
/// of once globally.
class PlaylistSession {
  PlaylistSession({
    required this.profile,
    required this.storage,
    required this.catalogDb,
    required this.favoriteIds,
    required this.favoriteSeriesIds,
    required this.isRestrictedViewer,
    required this.onNotify,
    this.myGroupOf,
  }) {
    // A kids profile is closed from the start: before the list loads, an
    // empty "known minus allowed" set showed it every group.
    if (isRestrictedViewer()) hiddenGroups = _kidsHidden();
    // Locked from the first moment: the startup resume reads History before
    // the lists load (a locked channel must not come back by itself).
    groupLocks = storage.getGroupLocks(profile.id);
    _refreshLocks();
  }

  /// The viewer's own group a live channel was moved into (see
  /// `UserGroups`, owned by `PlaylistManager`), or null.
  final String? Function(Channel)? myGroupOf;

  /// Whether [title] is one of the viewer's own groups (set by the
  /// manager): a kids profile lists one only from groups it may see
  /// (`PlaylistManager._myGroupOf`), so its title needs no allowing.
  bool Function(String title)? isOwnGroup;

  /// Whether the viewer in use sees this playlist (set by the manager): the
  /// `LiveLoad:` / `LiveRefresh:` Send-log lines say it, every profile's
  /// playlists load (PlaylistManager.ensureLiveChannelsLoaded).
  bool Function()? isShown;

  String get _shownWord => (isShown?.call() ?? true) ? 'yes' : 'no';

  PlaylistProfile profile;
  final StorageService storage;
  final CatalogDatabase catalogDb;

  /// Read-only access to `PlaylistManager`'s global favorite id sets —
  /// favorites stay shared across every playlist (unlike hidden/favorited
  /// *groups*, which are per-playlist), so this session only ever reads
  /// them (to stamp `isFavorite` while loading), never owns or writes them.
  final Set<String> Function() favoriteIds;
  final Set<String> Function() favoriteSeriesIds;

  /// Whether the *currently active* viewer is restricted — read live
  /// (called, never cached) the same way [favoriteIds]/[favoriteSeriesIds]
  /// are, so it always reflects whichever viewer is active right now
  /// without this session needing to be told explicitly every time a
  /// switch happens. See [_loadViewerScopedState]'s doc comment for what
  /// this actually changes.
  final bool Function() isRestrictedViewer;

  /// Forwards to the owning `PlaylistManager`'s own `notifyListeners()` —
  /// screens listen to that single `ChangeNotifier`, not to this session
  /// directly.
  final VoidCallback onNotify;

  /// A list load running ([loadFromUrl], [loadFromXtream]).
  bool _listLoading = false;

  /// [ensureCategoryLoaded] calls in flight.
  int _categoryLoads = 0;

  /// The header's "Updating…". Derived, never stored: the stored flag went
  /// stale. A row load ending while the catalog warm-up still had a row in
  /// [loadingCategoryNames] left it true, and the warm-up's own loads never
  /// reset it, so "Updating…" stayed after a background update (owner,
  /// 2026-11-07).
  bool get isLoading => _listLoading || _categoryLoads > 0;
  String? error;
  DateTime? lastLoaded;
  String? loadingPhase;
  Map<String, int>? lastLoadSummary;

  /// Background catalog warm-up progress (Xtream mode only) — walks every
  /// VOD/series category that hasn't been loaded yet so nothing requires
  /// manually opening every category to populate it. Tracked per content
  /// type (not just combined) so the UI can show "Movies: 45/159" and
  /// "TV Shows: 22/80" separately, matching how the user actually thinks
  /// about the three content types.
  bool isWarmingCatalog = false;
  int warmCatalogDone = 0;
  int warmCatalogTotal = 0;
  int vodCatalogDone = 0;
  int vodCatalogTotal = 0;
  int seriesCatalogDone = 0;
  int seriesCatalogTotal = 0;

  /// What the viewer hid, as saved ([StorageService.getHiddenGroups]; a
  /// kids profile: everything off its allowlist). Save paths use this one,
  /// never [hiddenGroups]: a lock must not turn into a hide.
  Set<String> _savedHidden = {};
  Set<String> get savedHiddenGroups => _savedHidden;

  /// Hidden right now: [savedHiddenGroups] plus the groups locked with the
  /// PIN and not opened ([lockedNow]), under any title the TV shows them
  /// by. Every list, search, row and count that leaves hidden groups out
  /// leaves locked ones out too; only the groups columns list them, with
  /// a lock (`PlaylistManager.listsLockedGroup`). Adding or removing
  /// changes the saved set.
  Set<String> get hiddenGroups => lockedNow.isEmpty
      ? _savedHidden
      : (_hiddenView ??= _HiddenAndLocked(this, _savedHidden));
  set hiddenGroups(Set<String> value) {
    final before = _savedHidden;
    _savedHidden = value;
    _hiddenView = null;
    // Hide lower-quality copies ranks the copies in shown groups only
    // ([_inHiddenGroup]): another hide changes which copy stays listed.
    if (edits.hideLowerCopies &&
        allLiveChannels.isNotEmpty &&
        !identical(before, value) &&
        !setEquals(before, value)) {
      applyEdits();
    }
  }

  /// Bumped when [editHidden] really changes (a hide that re-ranks copies,
  /// new edits): `PlaylistManager.liveViewSignature` reads it. A re-apply
  /// with the same answer (every load path runs [applyEdits]) leaves it, so
  /// the TV tab isn't rebuilt for nothing (300-850 ms on the Homatics:
  /// CLAUDE.md §10 (18)).
  int editHiddenVersion = 0;

  void _setEditHidden(Set<String> next) {
    if (!setEquals(next, editHidden)) editHiddenVersion++;
    editHidden = next;
  }

  /// [c]'s group, as the TV lists it ([liveGroupOf]), is one the viewer hid
  /// (the PIN's locks aside: opening one doesn't re-rank the copies).
  bool _inHiddenGroup(Channel c) => isSavedHiddenIn('tv', liveGroupOf(c));

  /// What the isolate reading the live list needs for [_inHiddenGroup]: the
  /// viewer's hidden live groups and the channels moved to another group
  /// (own groups, the editor's Move to group), id -> that group's title.
  ({List<String> hidden, Map<String, String> moved}) get _groupView => (
        hidden: _savedHidden.toList(),
        moved: movedGroupsOf?.call() ?? const {},
      );

  /// Set by the manager: this playlist's channels moved to another group
  /// (Channel.id -> the group's title as [liveGroupOf] gives it).
  Map<String, String> Function()? movedGroupsOf;

  Set<String>? _hiddenView;

  /// What [savedHiddenGroups] holds for [title] hidden on [type] (a kids
  /// profile's allowlist names groups by title alone).
  String _hideKey(String type, String title) =>
      isRestrictedViewer() ? title : GroupHides.key(type, title);

  /// [title] on tab [type] ('tv', 'vod', 'series') is hidden by the viewer
  /// (not a PIN lock). Movies / TV Shows categories are per tab
  /// ([GroupHides]).
  bool isSavedHiddenIn(String type, String title) =>
      _savedHidden.contains(_hideKey(type, title));

  /// [title] on tab [type] is hidden right now: by the viewer
  /// ([isSavedHiddenIn]) or locked with the PIN and not opened.
  bool isHiddenIn(String type, String title) {
    if (type == 'tv' || isRestrictedViewer()) {
      return hiddenGroups.contains(title);
    }
    return _savedHidden.contains(GroupHides.key(type, title)) ||
        isGroupLockedNow(title);
  }

  /// The titles the viewer hid on tab [type].
  Iterable<String> savedHiddenTitlesOn(String type) => isRestrictedViewer()
      ? _savedHidden
      : GroupHides.titlesIn(type, _savedHidden);

  Set<String> favoritedGroups = {};

  /// Live group title -> colour id (hold OK > Colour…, `GroupColor`), the
  /// active viewer's. A new map on every change: the TV tab's signature
  /// hashes it.
  Map<String, String> groupColors = {};

  /// User-chosen group order per content type ('tv'/'vod'/'series') — see
  /// [moveGroup]. Missing/empty = provider order.
  Map<String, List<String>> groupOrder = {};

  /// User-chosen live channel order per group title (ordered rawIds) — see
  /// [moveChannel]. Missing = provider order.
  Map<String, List<String>> channelOrder = {};

  /// Bumped on every [channelOrder] change (a move, the editor's order, a
  /// viewer's load): `PlaylistManager.liveViewSignature` reads it, or the TV
  /// tab kept drawing the old order until something else rebuilt it (a
  /// moved channel stayed in place until OK, owner 2026-11-23).
  int channelOrderVersion = 0;

  /// Live TV only — see [AppConstants.keyHiddenChannels]'s doc comment
  /// for why this exists alongside whole-group hiding. Keyed by
  /// [Channel.rawId].
  Set<String> hiddenChannels = {};

  /// Playlist editor layer (renames, logos, rules, Collapse copies), see
  /// [PlaylistEdits]. Per viewer, reloaded with [hiddenChannels].
  PlaylistEdits edits = PlaylistEdits();

  /// The viewer's own saved state (channel order, hides, editor layer) is
  /// loaded. A load applies the editor layer once before that state is
  /// read, so `PlaylistManager._checkSavedLive` waits for it: checked then,
  /// the order, hides and edits looked unsaved and their line ids'
  /// identities were dropped (review of MattTheTekie's fix, 2026-12-06).
  bool viewerStateLoaded = false;

  /// The editor layer's ids as last loaded / saved: [saveEdits] compares
  /// with it (the layer is often changed in place before it is saved).
  _EditsIds _editsSeen = _EditsIds.of(PlaylistEdits());

  /// Composite ids the saves since the last look touched ([takeTouched]).
  final Set<String> _touched = {};

  /// What the editor saves since the last call touched: rawIds (with this
  /// playlist's prefix) whose name, logo, hide, always-shown or backups
  /// changed, and the channels newly named as a backup. `PlaylistManager`
  /// gives those line ids the identity of the channel the viewer saw.
  Set<String> takeTouched() {
    final out = {..._touched};
    _touched.clear();
    return out;
  }

  /// Live rawIds the editor hides, recomputed by [applyEdits] on every
  /// load. Kept apart from [hiddenChannels] (the TV's own Hide channel).
  Set<String> editHidden = {};

  /// Hidden by "Combine playlists" (a higher playlist shows the same
  /// channel), set by `PlaylistManager.recomputeMerge`.
  Set<String> mergeHidden = {};

  /// Groups left with nothing to show after [mergeHidden].
  Set<String> mergeHiddenGroups = {};

  /// After every [applyEdits]: lets the manager redo "Combine playlists".
  void Function()? onEditsApplied;

  /// Hidden by the TV's Hide channel or by the editor (not by merging).
  bool isOwnHidden(String rawId) =>
      hiddenChannels.contains(rawId) || editHidden.contains(rawId);

  /// Hidden by the TV's Hide channel, the editor or Combine playlists.
  bool isLiveHidden(String rawId) =>
      isOwnHidden(rawId) || mergeHidden.contains(rawId);

  /// Every live channel of this playlist, hidden ones included.
  Iterable<Channel> get allLiveChannels =>
      isXtream ? liveChannels : m3uEntriesOf('tv');

  /// An M3U playlist's entries of one tab ('tv', 'vod' or 'series', by
  /// group: [M3uParser.entryCategory]), in playlist order.
  List<Channel> m3uEntriesOf(String category) =>
      _m3uList.byTab[category] ?? const [];

  /// [m3uEntriesOf], [allGroups]' buckets and each group's tab, built once
  /// per loaded M3U list instead of on every call: each call scanned every
  /// entry (320k for LOG-QKPTCP's playlist; several calls per TV home build
  /// made every rebuild ~1.4 s on an onn 4K Pro). [channels] is only ever
  /// replaced, never edited in place, so its identity keys it. A load hands
  /// over the split it built on the background isolate.
  M3uList get _m3uList {
    final split = _split;
    if (split != null && identical(split.channels, channels)) return split;
    return _split = M3uList(channels);
  }

  M3uList? _split;

  /// Live rawId -> first time this device saw it (ms); 0 = it was already
  /// there when tracking started. See [AppConstants.cacheFileLiveFirstSeen].
  Map<String, int> _firstSeen = {};
  bool _firstSeenLoaded = false;

  /// When [c] was added: the provider's date, else the first time this
  /// device saw it; null when unknown (it was there from the start).
  DateTime? addedAtOf(Channel c) {
    if (c.addedAt != null) return c.addedAt;
    final ms = _firstSeen[c.rawId];
    return ms == null || ms == 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// After a live list load: remembers channels without a provider date
  /// the first time they show up. The very first run only takes a
  /// baseline (nothing counts as new).
  Future<void> _trackFirstSeen() async {
    final live = allLiveChannels.where((c) => c.addedAt == null).toList();
    if (live.isEmpty) return;
    final name = _cacheName(AppConstants.cacheFileLiveFirstSeen);
    if (!_firstSeenLoaded) {
      _firstSeenLoaded = true;
      try {
        // Read + decoded on an isolate: one entry per channel (26,718 on
        // the owner's playlist), decoded on the main thread it stalled the
        // remote just as the live list arrived after launch (LOG-GEFTKH).
        final path = await storage.cacheFilePath(name);
        if (path != null) _firstSeen = await compute(_readFirstSeen, path);
      } catch (_) {
        _firstSeen = {};
      }
    }
    final baseline = _firstSeen.isEmpty;
    final now = DateTime.now().millisecondsSinceEpoch;
    var changed = false;
    for (final c in live) {
      if (_firstSeen.containsKey(c.rawId)) continue;
      _firstSeen[c.rawId] = baseline ? 0 : now;
      changed = true;
    }
    if (changed) {
      try {
        await storage.writeCacheFile(
            name, await compute(_encodeFirstSeen, _firstSeen));
      } catch (_) {}
    }
  }

  /// Re-stamps editor names/logos and recomputes [editHidden].
  /// Never lets a bad saved layer stop the playlist from loading (it runs
  /// inside every load path): on any error the channels show unedited.
  /// [hidden]: [PlaylistEdits.apply]'s result for the current channels and
  /// edits, already worked out (on the isolate that read the live list).
  void applyEdits({Set<String>? hidden}) {
    final sw = Stopwatch()..start();
    try {
      _setEditHidden(hidden ??
          edits.apply(allLiveChannels, inHiddenGroup: _inHiddenGroup));
    } catch (e) {
      debugPrint('PlaylistSession[${profile.id}]: editor layer skipped: $e');
      _setEditHidden({});
    }
    final applied = sw.elapsedMilliseconds;
    onEditsApplied?.call();
    // Which edits cost what on a big playlist (LOG-PJTTML: 5.4 s per save
    // on a 57k-channel list, the edits it held unknown).
    if (sw.elapsedMilliseconds >= 200) {
      final e = edits;
      final rules = e.rules.where((r) => r.enabled);
      debugPrint('EditsApply: playlist=${profile.id} '
          'n=${allLiveChannels.length} '
          'apply=${applied}ms after=${sw.elapsedMilliseconds - applied}ms '
          'hidden=${editHidden.length} names=${e.names.length} '
          'rules=${rules.where((r) => r.type == 'replace').length}r/'
          '${rules.where((r) => r.type == 'hide').length}h '
          'lower=${e.hideLowerCopies} separators=${e.hideSeparators} '
          'groupNames=${e.groupNames.length}');
    }
    unawaited(_trackFirstSeen());
  }

  /// Playlist editor: the TV groups' order (shown titles) and which are
  /// hidden. Movies / TV Shows groups in the same hidden set are kept.
  Future<void> setTvGroupLayout(
      {List<String>? order, Set<String>? hidden}) async {
    if (order != null) {
      groupOrder['tv'] = order;
      await storage.setGroupOrder(profile.id, 'tv', order);
    }
    if (hidden != null && !isRestrictedViewer()) {
      final tvTitles = {for (final g in _providerTvGroups) g.title};
      hiddenGroups = {
        ..._savedHidden.where((t) => !tvTitles.contains(t)),
        ...hidden.where(tvTitles.contains),
      };
      await storage.setHiddenGroups(
          profile.id, GroupHides.forSaving(_savedHidden));
    }
    onNotify();
  }

  /// Hold OK on a live group > Rename… (owner, 2026-11-23), and Vesper's
  /// "rename the group X to Y": the editor's Groups-tab rename for one
  /// group. Every provider group the TV lists as [shown] (a merged group
  /// renames as one) is shown as [name]; '' = back to the provider's own
  /// names (a merge splits again). A name another group of this playlist
  /// has merges the two, as in the editor. Returns the group's title now,
  /// or null when [shown] isn't one of this playlist's live groups.
  Future<String?> renameLiveGroup(String shown, String name) async {
    final providers = [
      for (final t in sourceTvGroupTitles.toSet())
        if (edits.groupTitle(t) == shown) t
    ];
    if (providers.isEmpty) return null;
    var wanted = name.trim();
    if (wanted.length > 120) wanted = wanted.substring(0, 120);
    // '' = the name it has without a rename: the provider's, or what the
    // group rename rules make of it.
    final to = wanted.isEmpty ? edits.ruleGroupTitle(providers.first) : wanted;
    // Into a group this playlist shows (a merge): it stays shown.
    final staysShown = to != shown &&
        !hiddenGroups.contains(to) &&
        tvGroups.any((g) => g.title == to);
    // A new object: the TV tab's signature reads the edits' identity.
    final next = PlaylistEdits.fromJson(edits.toJson());
    for (final t in providers) {
      final target = wanted.isEmpty ? next.ruleGroupTitle(t) : wanted;
      if (target == next.ruleGroupTitle(t)) {
        next.groupNames.remove(t);
      } else {
        next.groupNames[t] = target;
      }
    }
    await saveEdits(next);
    await carryLiveGroupState(shown, to, staysShown: staysShown);
    return to;
  }

  /// Hold OK on a Movies / TV Shows category > Rename… (di5cord20, Discord,
  /// 2026-12-10) and the editor's Groups tab: [title] (the provider's name)
  /// of [type] ('vod', 'series') shows as [name]; '' or the provider's own
  /// name = back to it (Use the provider's name). Display only and one tab
  /// only: everything stored under the category (hidden, order, star,
  /// colour, PIN lock) stays keyed by [title].
  Future<void> renameCategory(String type, String title, String name) {
    final names = {...?edits.categoryNames(type)};
    var wanted = name.trim();
    if (wanted.length > 120) wanted = wanted.substring(0, 120);
    if (wanted.isEmpty || wanted == title) {
      names.remove(title);
    } else {
      names[title] = wanted;
    }
    return setCategoryNames(type, names);
  }

  /// Every rename of [type]'s categories at once (the editor's Save
  /// groups): provider name -> name shown; blank or the same name = none.
  Future<void> setCategoryNames(String type, Map<String, String> names) async {
    final current = edits.categoryNames(type);
    if (current == null) return;
    final clean = <String, String>{};
    for (final e in names.entries) {
      var v = e.value.trim();
      if (v.length > 120) v = v.substring(0, 120);
      if (v.isNotEmpty && v != e.key) clean[e.key] = v;
    }
    if (mapEquals(clean, current)) return;
    // A new object: the editor layer is compared by identity.
    final next = PlaylistEdits.fromJson(edits.toJson());
    next.categoryNames(type)!
      ..clear()
      ..addAll(clean);
    await saveEdits(next);
  }

  /// A renamed live group keeps what is stored under its title: its place
  /// in the order, its star, hidden state and channel order (the editor's
  /// Save groups sends order and hidden by the new titles itself). Into a
  /// title that already has its own (a merge), that one's stay.
  /// [staysShown]: a shown group is part of the result (a merge with a shown
  /// group): it is never hidden, even when [from] was.
  Future<void> carryLiveGroupState(String from, String to,
      {bool staysShown = false}) async {
    if (from == to) return;
    final order = groupOrder['tv'];
    if (order != null && order.contains(from)) {
      final next = [...order];
      final at = next.indexOf(from);
      if (next.contains(to)) {
        next.removeAt(at);
      } else {
        next[at] = to;
      }
      groupOrder['tv'] = next;
      await storage.setGroupOrder(profile.id, 'tv', next);
    }
    // Shown or hidden as the renamed group was: merged into a hidden group,
    // a shown one must not vanish. A kid profile's hidden set is the
    // opposite of its allowlist: not rewritten from here (the TV offers no
    // Rename… there).
    if (!isRestrictedViewer()) {
      final hidden = _savedHidden.contains(from) && !staysShown;
      if (_savedHidden.contains(from) || _savedHidden.contains(to)) {
        final next = {..._savedHidden}..remove(from);
        if (hidden) {
          next.add(to);
        } else {
          next.remove(to);
        }
        hiddenGroups = next;
        await storage.setHiddenGroups(
            profile.id, GroupHides.forSaving(_savedHidden));
      }
    }
    if (favoritedGroups.remove(from)) {
      favoritedGroups.add(to);
      await storage.setFavoritedGroups(profile.id, favoritedGroups);
    }
    if (groupColors[from] case final color?) {
      groupColors = {...groupColors}..remove(from);
      groupColors.putIfAbsent(to, () => color);
      await storage.setGroupColors(profile.id, groupColors);
    }
    if (channelOrder.remove(from) case final ids?) {
      channelOrder.putIfAbsent(to, () => ids);
      channelOrderVersion++;
      await storage.setChannelOrder(profile.id, channelOrder);
    }
    // Mix playlists in groups: its place in the list across playlists.
    await storage.renameMixedGroup(profile.id, from, to);
    onNotify();
  }

  /// Group rename rules ([PlaylistEdits.ruleGroupTitle]) changed between
  /// [before] and [edits]: the live groups they retitled keep what is
  /// stored under their old titles (order place, hidden, star, colour,
  /// channel order), like [carryLiveGroupState] for a rename. Titles a
  /// rule made the same are merged, and a merged group is hidden only when
  /// all of its groups were (a shown one never vanishes into a hidden
  /// one). Changes from explicit names ([PlaylistEdits.groupNames]) are
  /// left to their own paths. Returns old title -> new title.
  Future<Map<String, String>> carryRuleRenames(PlaylistEdits before) async {
    final olds = <String, List<String>>{};
    var changed = false;
    for (final t in sourceTvGroupTitles.toSet()) {
      if (before.groupNames[t] != edits.groupNames[t]) continue;
      final o = before.groupTitle(t), n = edits.groupTitle(t);
      if (o != n) changed = true;
      final list = olds.putIfAbsent(n, () => []);
      if (!list.contains(o)) list.add(o);
    }
    if (!changed) return const {};
    olds.removeWhere((n, list) => list.length == 1 && list.first == n);
    final newTitles = {for (final g in _providerTvGroups) g.title};
    final moves = <String, String>{
      for (final e in olds.entries)
        for (final o in e.value)
          if (!newTitles.contains(o)) o: e.key,
    };
    final order = groupOrder['tv'];
    if (order != null) {
      final next = <String>[];
      for (final x in order) {
        final t = newTitles.contains(x) ? x : (moves[x] ?? x);
        if (!next.contains(t)) next.add(t);
      }
      groupOrder['tv'] = next;
      await storage.setGroupOrder(profile.id, 'tv', next);
    }
    if (!isRestrictedViewer()) {
      final hidden = {..._savedHidden}..removeAll(moves.keys);
      for (final e in olds.entries) {
        if (e.value.every(_savedHidden.contains)) {
          hidden.add(e.key);
        } else {
          hidden.remove(e.key);
        }
      }
      if (hidden.length != _savedHidden.length ||
          !hidden.containsAll(_savedHidden)) {
        hiddenGroups = hidden;
        await storage.setHiddenGroups(
            profile.id, GroupHides.forSaving(_savedHidden));
      }
    }
    if (moves.keys.any(favoritedGroups.contains)) {
      for (final e in moves.entries) {
        if (favoritedGroups.remove(e.key)) favoritedGroups.add(e.value);
      }
      await storage.setFavoritedGroups(profile.id, favoritedGroups);
    }
    if (moves.keys.any(groupColors.containsKey)) {
      final colors = {...groupColors};
      for (final e in moves.entries) {
        if (colors.remove(e.key) case final c?) {
          colors.putIfAbsent(e.value, () => c);
        }
      }
      groupColors = colors;
      await storage.setGroupColors(profile.id, groupColors);
    }
    if (moves.keys.any(channelOrder.containsKey)) {
      for (final e in moves.entries) {
        if (channelOrder.remove(e.key) case final ids?) {
          channelOrder.putIfAbsent(e.value, () => ids);
        }
      }
      channelOrderVersion++;
      await storage.setChannelOrder(profile.id, channelOrder);
    }
    for (final e in moves.entries) {
      await storage.renameMixedGroup(profile.id, e.key, e.value);
    }
    onNotify();
    return moves;
  }

  Future<void> saveEdits(PlaylistEdits next) async {
    _touched.addAll(_editsSeen.touched(next, '${profile.id}::'));
    _editsSeen = _EditsIds.of(next);
    edits = next;
    applyEdits();
    await storage.setPlaylistEditsJson(profile.id, next.encode());
    onNotify();
  }

  /// The M3U line ids ([SavedLiveKey.isLineId]) this playlist's own saved
  /// state names: its channel order, hidden channels, and the editor's
  /// names, logos, hides, always-shown and backups. What must follow its
  /// channel when the provider's lines move (`PlaylistManager
  /// ._checkSavedLive`).
  Iterable<String> lineIdsInUse() sync* {
    for (final ids in channelOrder.values) {
      for (final id in ids) {
        if (SavedLiveKey.isFollowedId(id)) yield id;
      }
    }
    final e = edits;
    for (final ids in [
      hiddenChannels,
      e.names.keys,
      e.logos.keys,
      e.numbers.keys,
      e.hidden,
      e.shown,
      e.fallbacks.keys,
    ]) {
      for (final id in ids) {
        if (SavedLiveKey.isFollowedId(id)) yield id;
      }
    }
  }

  /// The provider's lines moved (`PlaylistManager._checkSavedLive`): what
  /// this playlist keeps by those ids follows its channel, all at once (two
  /// lines trading places both land right). [raw] = this playlist's old
  /// rawId -> new rawId; [ids] = composite ids (any playlist's), for the
  /// channels the editor's backups name. Returns how many entries moved,
  /// per store, for the Send log.
  ({int order, int hidden, int edits}) followIds(
      {Map<String, String> raw = const {},
      Map<String, String> ids = const {}}) {
    if (!viewerStateLoaded) {
      // Still starting, or turned off: its stored layer's backups follow;
      // the rest loads from there later (its own ids never move here).
      if (ids.isEmpty) return (order: 0, hidden: 0, edits: 0);
      final stored =
          PlaylistEdits.decode(storage.getPlaylistEditsJson(profile.id));
      var changed = 0;
      for (final f in stored.fallbacks.entries.toList()) {
        final list = SavedLiveChannels.followList(f.value, ids);
        if (identical(list, f.value)) continue;
        stored.fallbacks[f.key] = list;
        changed++;
      }
      if (changed > 0) {
        unawaited(storage.setPlaylistEditsJson(profile.id, stored.encode()));
      }
      return (order: 0, hidden: 0, edits: changed);
    }
    var ordered = 0, hid = 0, edited = 0;
    if (raw.isNotEmpty) {
      final next = <String, List<String>>{};
      for (final e in channelOrder.entries) {
        ordered += e.value.where(raw.containsKey).length;
        next[e.key] = SavedLiveChannels.followList(e.value, raw);
      }
      if (ordered > 0) {
        channelOrder = next;
        channelOrderVersion++;
        unawaited(storage.setChannelOrder(profile.id, channelOrder));
      }
      hid = hiddenChannels.where(raw.containsKey).length;
      if (hid > 0) {
        hiddenChannels = SavedLiveChannels.followSet(hiddenChannels, raw);
        unawaited(storage.setHiddenChannels(profile.id, hiddenChannels));
      }
    }
    final e = edits;
    int moved(Iterable<String> keys) => keys.where(raw.containsKey).length;
    edited = moved(e.names.keys) +
        moved(e.logos.keys) +
        moved(e.numbers.keys) +
        moved(e.hidden) +
        moved(e.shown) +
        moved(e.probes.keys) +
        moved(e.fallbacks.keys);
    final fallbacks = <String, List<String>>{};
    for (final f in SavedLiveChannels.followKeys(e.fallbacks, raw).entries) {
      final list = SavedLiveChannels.followList(f.value, ids);
      if (!identical(list, f.value)) edited++;
      fallbacks[f.key] = list;
    }
    if (edited > 0) {
      edits = PlaylistEdits(
        names: SavedLiveChannels.followKeys(e.names, raw),
        logos: SavedLiveChannels.followKeys(e.logos, raw),
        numbers: SavedLiveChannels.followKeys(e.numbers, raw),
        hidden: SavedLiveChannels.followSet(e.hidden, raw),
        shown: SavedLiveChannels.followSet(e.shown, raw),
        fallbacks: fallbacks,
        rules: e.rules,
        probes: SavedLiveChannels.followKeys(e.probes, raw),
        groupNames: e.groupNames,
        vodGroupNames: e.vodGroupNames,
        seriesGroupNames: e.seriesGroupNames,
        hideLowerCopies: e.hideLowerCopies,
        hideSeparators: e.hideSeparators,
      );
      // Moved, not changed by the viewer: never a touched id.
      _editsSeen = _EditsIds.of(edits);
      unawaited(storage.setPlaylistEditsJson(profile.id, edits.encode()));
      // Names, logos and the editor's hides on the channels they belong to.
      applyEdits();
    }
    return (order: ordered, hidden: hid, edits: edited);
  }

  /// See [AppConstants.keyEpgIdOverrides]'s doc comment. Keyed by
  /// [Channel.rawId] -> the assigned EPG id; stamped onto each matching
  /// `Channel.epgIdOverride` wherever this session (re)builds its channel
  /// lists (the same loops that stamp `isFavorite`).
  Map<String, String> epgIdOverrides = {};

  /// Bumped on every guide link change ([setEpgIdOverride] and its bulk
  /// forms), for `PlaylistManager.liveViewSignature`: the TV guide redraws
  /// at once (Discord, 2026-11-19: Unlink in the editor seemed to do
  /// nothing while the TV kept the old guide).
  int guideLinksVersion = 0;

  /// See [AppConstants.keyChannelLinks]'s doc comment. Keyed by
  /// [Channel.rawId] -> the linked channel elsewhere. Unlike
  /// [epgIdOverrides]/[hiddenChannels], not stamped onto the `Channel`
  /// objects themselves — nothing reads a link off a `Channel` directly,
  /// every lookup goes through `PlaylistManager.channelLinkFor` instead,
  /// so there's no per-channel field to keep in sync on every rebuild.
  Map<String, ChannelLink> channelLinks = {};

  /// See [AppConstants.keyAutoPairedChannelLinks]/
  /// [AppConstants.keyAutoPairedEpgOverrides]'s doc comment — which
  /// entries in [channelLinks]/[epgIdOverrides] were set by "Auto-Pair
  /// Channels" rather than picked by hand, so "Unpair Channels" knows
  /// exactly what it's allowed to undo.
  Set<String> autoPairedChannelLinks = {};
  Set<String> autoPairedEpgOverrides = {};

  // --- M3U-mode state ---------------------------------------------------
  List<Channel> channels = [];

  // --- Xtream-mode state --------------------------------------------------
  XtreamApiService? xtreamApi;
  List<Channel> liveChannels = [];
  List<XtreamCategory> liveCategories = [];
  List<XtreamCategory> vodCategories = [];
  List<XtreamCategory> seriesCategories = [];
  final Map<String, String> vodCategoryIdByName = {};
  final Map<String, String> seriesCategoryIdByName = {};
  final Map<String, List<Channel>> vodByCategoryName = {};
  final Map<String, List<XtreamSeries>> seriesByCategoryName = {};
  // A category's true item count, independent of _maxItemsPerCategory's
  // display cap — the full set is always fetched from the network and
  // saved to the database (see _persistVodCategory/_persistSeriesCategory)
  // regardless of the cap, but vodByCategoryName/seriesByCategoryName
  // themselves only ever hold up to the cap, so there was previously no
  // way for the UI to show a category's real size. See
  // vodCategoryTotalCount/seriesCategoryTotalCount.
  final Map<String, int> vodCategoryTotalCount = {};
  final Map<String, int> seriesCategoryTotalCount = {};
  final Set<String> loadingCategoryNames = {};
  // Which tab category ('vod'/'series') currently has a self-sustaining
  // ensureCategoriesLoaded worker pool running — see that method's doc
  // comment for the bug this exists to fix (a rebuild-dependent design
  // that could silently stall for minutes once the browse screen simply
  // stopped being rebuilt).
  final Set<String> categoriesLoadingActive = {};

  /// How many times each category (keyed the same way as
  /// [loadingCategoryNames]) has failed to load this session. Confirmed
  /// on real hardware as a genuine, previously-missing safety net: without
  /// this, a category that fails (e.g. HTTP 403 from exceeding the
  /// account's own connection limit — see [_categoryConcurrency]) got
  /// retried again on every single widget rebuild forever, hammering the
  /// server with rejected requests indefinitely for the rest of the
  /// session. [_maxCategoryFailures] failures and it's left alone until
  /// an explicit force refresh (manual "Update Content") clears this.
  final Map<String, int> categoryFailureCounts = {};
  static const int _maxCategoryFailures = 2;

  /// Caps how many items of a single category are held in memory/rendered
  /// at once — even with a real on-disk database, a single oversized
  /// category (some providers bundle thousands of items under one
  /// "24/7"-style category) can still be enough to strain a
  /// memory-constrained device by itself, since the whole category is
  /// still materialized into Dart objects the moment it's opened. This is
  /// a blunt cap (silently truncates), not real pagination (load-more-on-
  /// scroll) — a full pagination UI is a bigger follow-up; this at least
  /// puts a ceiling on the worst case. The *database* still stores the
  /// full category, so raising this cap later doesn't need a re-fetch
  /// from the network.
  static const int _maxItemsPerCategory = 300;

  bool get isXtream => profile.isXtream;

  /// An M3U playlist whose movies and episodes are in [catalogDb] (an
  /// [M3uImport]), browsed like an Xtream catalog: [channels] then holds
  /// its live channels only.
  bool m3uCatalogInDb = false;

  /// Shown under the splash while a launch stores an older build's saved
  /// M3U text in the catalog database, once (13 min for a 1.28M-entry list
  /// on a Formuler before multi-row inserts; a silent splash looked hung).
  static final ValueNotifier<String?> startupNote = ValueNotifier(null);

  /// Movies and shows come from [catalogDb] ([vodCategories] /
  /// [vodByCategoryName], [seriesCategories] / [seriesByCategoryName]).
  bool get catalogInDb => isXtream || m3uCatalogInDb;

  /// The list holds a Movies / TV Shows category of this name now ([type]
  /// 'vod' / 'series'), without building the groups.
  bool listsCategory(String type, String title) => catalogInDb
      ? (type == 'vod' ? vodCategories : seriesCategories)
          .any((c) => c.name == title)
      : (_m3uList.groupsOf[type] ?? const {}).containsKey(title);

  /// How many categories to fetch concurrently — capped at the account's
  /// own `max_connections` (from [XtreamApiService.authenticate]) when
  /// known, since firing more concurrent requests than an account allows
  /// gets the extras rejected outright rather than queued. Falls back to
  /// 3 (the concurrency level already confirmed safe/fast on accounts
  /// without a tight limit) when the account didn't report one.
  int get _categoryConcurrency {
    final accountLimit = xtreamApi?.maxConnections;
    return accountLimit == null ? 3 : accountLimit.clamp(1, 3);
  }

  /// The in-flight (or completed) [ensureLiveChannelsLoaded] load, shared
  /// across every caller — see that method's doc comment for why this
  /// needs to be a shared Future rather than a plain boolean guard.
  Future<void>? liveChannelsFuture;

  /// Live list loads that read the saved list or the provider (counted for
  /// PlaylistManager's `LiveLoad:` summary line).
  int liveLoads = 0;

  bool isGroupFavorited(String title) => favoritedGroups.contains(title);

  /// Every cache file this playlist owns is namespaced by its profile id
  /// — the whole reason a second playlist's cache can't collide with the
  /// first's (or, on upgrade, why a pre-multi-playlist cache file is never
  /// looked up again under its new suffixed name — see
  /// `Channel.fromJson`'s doc comment).
  String _cacheName(String base) => '${base}_${profile.id}';

  List<Channel> get allCachedVod =>
      vodByCategoryName.values.expand((l) => l).toList();
  List<XtreamSeries> get allCachedSeries =>
      seriesByCategoryName.values.expand((l) => l).toList();

  int? vodCategoryTotalCountFor(String categoryName) =>
      vodCategoryTotalCount[categoryName];
  int? seriesCategoryTotalCountFor(String categoryName) =>
      seriesCategoryTotalCount[categoryName];

  // --- Viewer-scoped state (favorited/hidden groups, hidden channels) ------
  // See `ViewerProfile`'s doc comment for the feature. Everything else in
  // this file (visibleChannels/visibleSeries/_warmCategories/
  // knownChannelIds, etc.) keeps reading the plain [hiddenGroups] field
  // exactly as it always has — only *how that field gets populated* changes
  // here, so none of those call sites needed to change at all.

  /// (Re)loads [favoritedGroups]/[hiddenChannels]/[hiddenGroups] for
  /// whichever viewer is active right now — called from [restoreOrLoad] at
  /// first load, and again from [reloadViewerState] on every viewer switch.
  /// A restricted viewer's effective [hiddenGroups] is computed from the
  /// *opposite* stored set ([StorageService.getShownGroups], an allowlist)
  /// instead of read directly — see [ViewerProfile.isRestricted]'s doc
  /// comment for why a restricted viewer needs "hidden unless explicitly
  /// shown" rather than every other viewer's "shown unless explicitly
  /// hidden" (so a category the provider adds tomorrow, which can't
  /// possibly be in a stored allowlist yet, defaults to hidden for them).
  void _loadViewerScopedState() {
    favoritedGroups = storage.getFavoritedGroups(profile.id);
    groupColors = storage.getGroupColors(profile.id);
    groupOrder = {
      for (final type in const ['tv', 'vod', 'series'])
        type: storage.getGroupOrder(profile.id, type),
    };
    channelOrder = storage.getChannelOrder(profile.id);
    channelOrderVersion++;
    hiddenChannels = storage.getHiddenChannels(profile.id);
    edits = PlaylistEdits.decode(storage.getPlaylistEditsJson(profile.id));
    _editsSeen = _EditsIds.of(edits);
    viewerStateLoaded = true;
    applyEdits();
    if (isRestrictedViewer()) {
      hiddenGroups = _kidsHidden();
    } else {
      // Movies / TV Shows hides per tab: an older set is read the way it
      // worked (a title hid every tab) and saved in the new form once.
      final saved = storage.getHiddenGroups(profile.id);
      final older = GroupHides.isOlder(saved);
      // The mark is only saved (GroupHides.forSaving), never listed.
      hiddenGroups = {...GroupHides.upgrade(saved)}..remove(GroupHides.mark);
      if (older) {
        unawaited(storage.setHiddenGroups(
            profile.id, GroupHides.forSaving(_savedHidden)));
      }
    }
    groupLocks = storage.getGroupLocks(profile.id);
    _refreshLocks();
    if (groupLocks.isNotEmpty) unawaited(_readLockedShows());
  }

  // --- Groups locked with the parental PIN (owner, 2026-12-04) ----------
  // From Nuvio One's list: "PIN on any group or category". A locked group
  // stays in its groups column with a lock; its channels / titles are out
  // of everything else ([hiddenGroups]) until the PIN opens it for this
  // run. The same for every profile (one PIN for the household).

  /// Locked groups and categories: a live group by its provider titles
  /// (all of a merged group's, so an editor rename keeps the lock), a
  /// Movies / TV Shows category by name. Synced.
  Set<String> groupLocks = const {};

  /// Locks the PIN opened in this run: closed again when VesperTV was left
  /// long enough, on a profile switch, or with Lock now.
  final Set<String> _openedLocks = {};

  /// [groupLocks] not opened in this run.
  Set<String> lockedNow = const {};

  final _lockTitles = _LockTitles();
  final _lockedNowTitles = _LockTitles();

  void _refreshLocks() {
    lockedNow =
        groupLocks.isEmpty ? const {} : groupLocks.difference(_openedLocks);
    _hiddenView = null;
  }

  /// [lockedNow] under every title it goes by: the stored ones and the
  /// names the TV shows them by (editor renames, merges).
  Set<String> get lockedNowTitles => _lockedNowTitles.of(lockedNow, edits);

  /// [title] (as a groups column shows it) has a PIN lock, opened or not.
  bool hasGroupLock(String title) =>
      groupLocks.isNotEmpty &&
      _lockTitles.of(groupLocks, edits).contains(title);

  /// [title] (as a groups column shows it) is locked and not opened.
  bool isGroupLockedNow(String title) =>
      lockedNow.isNotEmpty && lockedNowTitles.contains(title);

  /// [c] is in a locked group not opened: the provider's group (moving or
  /// copying a channel never takes it out of a lock) or the one it shows
  /// in; an episode, its show's TV Shows category.
  bool isChannelLockedNow(Channel c) {
    if (lockedNow.isEmpty) return false;
    final titles = lockedNowTitles;
    return titles.contains(c.group) ||
        titles.contains(edits.groupTitle(c.group)) ||
        titles.contains(liveGroupOf(c)) ||
        _showLocked(c, lockedNow);
  }

  /// [c] is in a group with a PIN lock, opened in this run or not.
  bool isChannelUnderLock(Channel c) {
    if (groupLocks.isEmpty) return false;
    final titles = _lockTitles.of(groupLocks, edits);
    return titles.contains(c.group) ||
        titles.contains(edits.groupTitle(c.group)) ||
        titles.contains(liveGroupOf(c)) ||
        _showLocked(c, groupLocks);
  }

  /// Locked TV Shows categories -> their shows' ids. An Xtream episode
  /// carries its show's name as its group, not the category: it is locked
  /// through its show (Continue Watching, History, the player).
  Map<String, Set<int>> _lockedShows = const {};

  bool _showLocked(Channel c, Set<String> categories) {
    final show = c.seriesId;
    if (show == null || _lockedShows.isEmpty) return false;
    for (final e in _lockedShows.entries) {
      if (categories.contains(e.key) && e.value.contains(show)) return true;
    }
    return false;
  }

  /// Reads [_lockedShows] again: the locks changed or the TV Shows
  /// categories loaded. Shows in memory and, with the catalog in the
  /// database, all of the category's.
  Future<void> _readLockedShows() async {
    final names = {
      for (final c in seriesCategories)
        if (groupLocks.contains(c.name)) c.name
    };
    final next = <String, Set<int>>{};
    for (final name in names) {
      final ids = <int>{
        for (final s in seriesByCategoryName[name] ?? const <XtreamSeries>[])
          s.seriesId
      };
      if (catalogInDb) {
        try {
          for (final s in await catalogDb.getSeriesCategory(profile.id, name)) {
            ids.add(s.seriesId);
          }
        } catch (e) {
          debugPrint('GroupLock: shows of a locked category not read: $e');
        }
      }
      next[name] = ids;
    }
    final before = _lockedShows;
    _lockedShows = next;
    final changed = before.length != next.length ||
        next.entries.any((e) =>
            before[e.key]?.length != e.value.length ||
            !(before[e.key]?.containsAll(e.value) ?? false));
    if (changed) onNotify();
  }

  /// Only the provider's group of [c] (where it came from) is locked now.
  bool isChannelNativeLockedNow(Channel c) {
    if (lockedNow.isEmpty) return false;
    final titles = lockedNowTitles;
    return titles.contains(c.group) ||
        titles.contains(edits.groupTitle(c.group));
  }

  /// The stored lock entries behind [title] as a groups column shows it.
  Set<String> _lockEntriesOf(String title, Set<String> entries) => {
        for (final e in entries)
          if (e == title || edits.groupTitle(e) == title) e
      };

  /// Locks [title] ([tab] 'tv' / 'vod' / 'series') with the PIN, or takes
  /// the lock off. A live group stores its provider titles.
  Future<void> setGroupLocked(String title, bool locked,
      {String tab = 'tv'}) async {
    final next = {...groupLocks};
    if (locked) {
      final providers = tab != 'tv'
          ? const <String>{}
          : {
              for (final t in sourceTvGroupTitles)
                if (edits.groupTitle(t) == title) t
            };
      final entries = providers.isEmpty ? {title} : providers;
      next.addAll(entries);
      _openedLocks.removeAll(entries);
    } else {
      final entries = _lockEntriesOf(title, groupLocks);
      next.removeAll(entries);
      _openedLocks.removeAll(entries);
    }
    groupLocks = next;
    await storage.setGroupLocks(profile.id, next);
    _refreshLocks();
    await _readLockedShows();
    onNotify();
  }

  /// The PIN opened [title] for this run. Returns whether it was locked.
  bool openGroupLock(String title) {
    final entries = _lockEntriesOf(title, lockedNow);
    if (entries.isEmpty) return false;
    _openedLocks.addAll(entries);
    _refreshLocks();
    onNotify();
    return true;
  }

  /// After the PIN (Play on TV): every lock keeping [c] out
  /// ([isChannelLockedNow]) opens for this run. Returns whether one did.
  bool openLocksOf(Channel c) {
    var any = false;
    for (final title in {c.group, edits.groupTitle(c.group), liveGroupOf(c)}) {
      if (openGroupLock(title)) any = true;
    }
    final show = c.seriesId;
    if (show != null) {
      for (final e in _lockedShows.entries.toList()) {
        if (e.value.contains(show) && openGroupLock(e.key)) any = true;
      }
    }
    return any;
  }

  /// Whether the PIN opened a lock in this run.
  bool get hasOpenedLocks => _openedLocks.isNotEmpty;

  /// Locks every group the PIN opened in this run again (no notify).
  /// Returns whether one was open.
  bool closeGroupLocks() {
    if (_openedLocks.isEmpty) return false;
    _openedLocks.clear();
    _refreshLocks();
    return true;
  }

  /// Every group title this session currently knows about, across whichever
  /// content types it has loaded so far — the universe a restricted
  /// viewer's shown-groups allowlist gets subtracted from in
  /// [_loadViewerScopedState]. Xtream mode's three category lists cover
  /// live/VOD/series; M3U mode has only [channels] to derive group titles
  /// from (no separate category list exists in that mode).
  Set<String> _allKnownGroupTitles() => catalogInDb
      ? {
          if (!isXtream) ...channels.map((c) => c.group),
          ...liveCategories.map((c) => c.name),
          ...vodCategories.map((c) => c.name),
          ...seriesCategories.map((c) => c.name),
        }
      : channels.map((c) => c.group).toSet();

  /// A kids profile's hidden groups: everything not on its allowlist
  /// ([shown], else the stored one). See [_KidsHiddenGroups].
  Set<String> _kidsHidden([Set<String>? shown]) =>
      _KidsHiddenGroups(this, shown ?? storage.getShownGroups(profile.id));

  /// Called by `PlaylistManager.applyActiveViewer` whenever the active
  /// viewer changes — reloads this playlist's favorited/hidden-groups/
  /// hidden-channels state for whichever viewer is active now, without
  /// touching anything network-related (categories/channels already loaded
  /// stay loaded; only which of them count as hidden changes).
  void reloadViewerState() => _loadViewerScopedState();

  /// Re-stamps every already-loaded [Channel]/[XtreamSeries]' `isFavorite`
  /// flag against [favoriteIds]/[favoriteSeriesIds]' *current* value —
  /// called by `PlaylistManager.applyActiveViewer` right after a viewer
  /// switch, since those two callbacks just started returning the
  /// newly-active viewer's own favorites, but every object already sitting
  /// in memory still carries whichever viewer's favorite state was true
  /// when it was first loaded (or last restamped).
  void restampFavorites() {
    final favs = favoriteIds();
    final seriesFavs = favoriteSeriesIds();
    for (final c in channels) {
      c.isFavorite = favs.contains(c.id);
    }
    for (final c in liveChannels) {
      c.isFavorite = favs.contains(c.id);
    }
    for (final list in vodByCategoryName.values) {
      for (final c in list) {
        c.isFavorite = favs.contains(c.id);
      }
    }
    for (final list in seriesByCategoryName.values) {
      for (final s in list) {
        s.isFavorite = seriesFavs.contains(s.id);
      }
    }
  }

  /// Persists a hide/show change for [titles] to whichever stored set the
  /// active viewer actually uses (the blocklist for a normal viewer, the
  /// allowlist for a restricted one — see [_loadViewerScopedState]'s doc
  /// comment), then recomputes [hiddenGroups] so every caller sees the
  /// effect immediately. Shared by [toggleGroupHidden]/[setGroupHidden]/
  /// [setGroupsHidden] so the restricted-viewer branch only needs writing
  /// once.
  Future<void> _applyGroupHiddenChange(Iterable<String> titles, bool hidden,
      {String type = 'tv'}) async {
    if (isRestrictedViewer()) {
      final shown = storage.getShownGroups(profile.id);
      for (final title in titles) {
        if (hidden) {
          shown.remove(title);
        } else if (!isAdultGroupName(title)) {
          // Never allowed on a kids profile (see [_KidsHiddenGroups]).
          shown.add(title);
        }
      }
      await storage.setShownGroups(profile.id, shown);
      hiddenGroups = _kidsHidden(shown);
    } else {
      var changed = false;
      for (final title in titles) {
        final key = GroupHides.key(type, title);
        changed |= hidden ? _savedHidden.add(key) : _savedHidden.remove(key);
      }
      _hiddenView = null;
      // Changed in place (not through the setter): re-rank the copies here
      // too ([_inHiddenGroup]).
      if (changed && type == 'tv' && edits.hideLowerCopies) applyEdits();
      await storage.setHiddenGroups(
          profile.id, GroupHides.forSaving(_savedHidden));
    }
  }

  // --- Startup: restore from cache, or do a fresh load ---------------------

  /// Restores this playlist from its on-disk cache, or does a fresh
  /// network load if there's no cache yet. Returns once *something* is
  /// showable (cache hit or fresh load finished/failed).
  Future<void> restoreOrLoad() async {
    epgIdOverrides = storage.getEpgIdOverrides(profile.id);
    channelLinks = storage.getChannelLinks(profile.id);
    autoPairedChannelLinks = storage.getAutoPairedChannelLinks(profile.id);
    autoPairedEpgOverrides = storage.getAutoPairedEpgOverrides(profile.id);

    // `_loadViewerScopedState()` runs in `finally`, AFTER whichever branch
    // below actually populates categories/channels — not before, the way
    // this used to unconditionally run first. A restricted viewer's
    // hiddenGroups is computed from `_allKnownGroupTitles()` (see that
    // method's doc comment), which is empty on a brand-new session before
    // anything's loaded; computing it too early was confirmed as a real
    // bug during this feature's own review: `_allKnownGroupTitles()` ==
    // {} makes `{}.difference(shown) == {}`, silently treating every
    // category as visible — for the rest of that session, on every cold
    // start (a routine occurrence on this app's target hardware, per this
    // file's own cold-start/low-memory-kill history), not just a brief
    // window. Running this after the branch below means the real category
    // list is always what a restricted viewer's hiddenGroups gets computed
    // against, cache hit or fresh load either way.
    try {
      if (isXtream) {
        final username = profile.xtreamUsername;
        final password = profile.xtreamPassword;
        // Whatever answered last time, not necessarily the configured
        // primary — a cache hit skips the authenticating connect below
        // entirely, so this is the server every on-demand category fetch
        // for the rest of the session would otherwise be pointed at.
        final server = profile.serverCandidates.firstOrNull;
        if (server == null ||
            server.isEmpty ||
            username == null ||
            password == null) return;
        xtreamApi = XtreamApiService(
            server: server,
            username: username,
            password: password,
            playlistId: profile.id);
        if (await _restoreXtreamCache()) return;
        await loadFromXtream();
        return;
      }

      final url = profile.m3uUrl;
      if (url == null || url.isEmpty) return;
      if (await _restoreM3uCache()) {
        _readGuidesOnce(url);
        return;
      }
      // No copy here yet (a playlist that came through sync): an Xtream
      // panel's get.php link goes through its Xtream login first
      // (PlaylistManager: this session is then replaced).
      if (await beforeM3uDownload?.call(this) ?? false) return;
      await loadFromUrl(url);
    } finally {
      _loadViewerScopedState();
    }
  }

  /// Before this M3U playlist's first download on this device: true =
  /// PlaylistManager read it another way (XtreamSwitch) and a new session
  /// took this one's place, so nothing downloads here.
  Future<bool> Function(PlaylistSession session)? beforeM3uDownload;

  // --- M3U mode -----------------------------------------------------------

  /// The guides the list's `#EXTM3U` line names, after each download
  /// (`PlaylistManager` keeps them in [PlaylistProfile.playlistEpgUrls]).
  void Function(List<String> urls)? onPlaylistGuides;

  /// A playlist added before VesperTV kept its list's guides, started from
  /// its saved copy: its first line read once, in the background. Not when
  /// the user typed a guide (theirs is used instead).
  void _readGuidesOnce(String url) {
    if (profile.playlistEpgUrls != null || profile.mainEpgUrls.isNotEmpty) {
      return;
    }
    final report = onPlaylistGuides;
    if (report == null) return;
    unawaited(M3uParser.fetchHeaderGuideUrls(url,
            userAgent: PlaylistUserAgent.of(profile))
        .then(report)
        .catchError((Object e) =>
            debugPrint('PlaylistGuides: first line not read ($e)')));
  }

  /// The saved M3U text ([AppConstants.cacheFileM3uSource]); null when
  /// storage has no cache folder (tests).
  Future<String?> _m3uSourcePath() async {
    try {
      return await storage.rawCachePath(
          _cacheName(AppConstants.cacheFileM3uSource), 'm3u');
    } catch (_) {
      return null;
    }
  }

  /// Where an [M3uImport] keeps this playlist's live channels and group
  /// lists; null when storage has no cache folder (tests).
  Future<String?> _m3uCatalogPath() async {
    try {
      return await storage.rawCachePath(
          _cacheName(AppConstants.cacheFileM3uCatalog), 'json');
    } catch (_) {
      return null;
    }
  }

  void _useM3uImport(M3uImported imported) {
    _useM3uList(imported.live);
    _m3uEntries = (imported.counts['tv'] ?? 0) +
        (imported.counts['vod'] ?? 0) +
        (imported.counts['series'] ?? 0);
    vodCategories = [
      for (final g in imported.vodGroups) XtreamCategory(id: g, name: g)
    ];
    seriesCategories = [
      for (final g in imported.seriesGroups) XtreamCategory(id: g, name: g)
    ];
    vodByCategoryName.clear();
    seriesByCategoryName.clear();
    vodCategoryTotalCount.clear();
    seriesCategoryTotalCount.clear();
    categoryFailureCounts.clear();
    m3uCatalogInDb = true;
    _noteM3uEntries();
  }

  Future<M3uImported> _importM3u(String url, String catalogPath,
          {void Function(int bytes)? onProgress,
          int? keepAtLeast,
          bool verifyReply = true}) =>
      M3uImport.run(url,
          playlistId: profile.id,
          catalog: catalogDb,
          catalogPath: catalogPath,
          favorites: favoriteIds(),
          favoriteSeries: favoriteSeriesIds(),
          epgOverrides: epgIdOverrides,
          onProgress: onProgress,
          userAgent: PlaylistUserAgent.of(profile),
          keepAtLeast: keepAtLeast,
          verifyReply: verifyReply);

  /// The copies of the whole list older builds kept (all text / all JSON).
  Future<void> _deleteOldM3uCopies() async {
    final source = await _m3uSourcePath();
    if (source != null && await File(source).exists()) {
      await File(source).delete();
    }
    await storage
        .deleteCacheFile(_cacheName(AppConstants.cacheFileM3uChannels));
  }

  /// This playlist's saved M3U files (it is being removed).
  Future<void> deleteM3uFiles() async {
    try {
      await _deleteOldM3uCopies();
      final catalog = await _m3uCatalogPath();
      if (catalog != null && await File(catalog).exists()) {
        await File(catalog).delete();
      }
    } catch (_) {}
  }

  Future<bool> _restoreM3uCache() async {
    // The live channels an import saved (movies and episodes are in the
    // catalog database): a few seconds, where re-reading a 1.28M-entry
    // list took ~2.5 min on a Formuler (LOG-9VRVMG).
    final catalog = await _m3uCatalogPath();
    if (catalog != null && await File(catalog).exists()) {
      try {
        final watch = Stopwatch()..start();
        final imported = await M3uImport.readCatalog(catalog,
            favorites: favoriteIds(), epgOverrides: epgIdOverrides);
        _useM3uImport(imported);
        applyEdits();
        debugPrint('M3uRestore: ${imported.live.channels.length} live, '
            '${imported.vodGroups.length} movie and '
            '${imported.seriesGroups.length} show groups in '
            '${watch.elapsedMilliseconds} ms');
        return true;
      } catch (e) {
        debugPrint('PlaylistSession[${profile.id}]: failed to read the '
            'saved M3U catalog: $e');
      }
    }
    // An older build saved the whole list as text: stored the new way
    // once, from that copy.
    final source = await _m3uSourcePath();
    if (catalog != null && source != null && await File(source).exists()) {
      try {
        final watch = Stopwatch()..start();
        final total = await File(source).length();
        void note(int bytes) => startupNote.value = tr(
                'Preparing {name} for faster starts. This happens once... {p}%',
                {
                  'name': profile.name,
                  'p': total == 0 ? 0 : (bytes * 100 ~/ total).clamp(0, 100),
                });
        note(0);
        try {
          _useM3uImport(await _importM3u(Uri.file(source).toString(), catalog,
              onProgress: note, verifyReply: false));
        } finally {
          startupNote.value = null;
        }
        applyEdits();
        await _deleteOldM3uCopies();
        debugPrint('M3uRestore: stored the saved list in the catalog in '
            '${watch.elapsedMilliseconds} ms');
        return true;
      } catch (e) {
        debugPrint('PlaylistSession[${profile.id}]: failed to store the '
            'saved M3U text: $e');
      }
    }
    // Read and parse on a background isolate — this used to do the lot on
    // the main thread, for a list that can run to tens of thousands of
    // channels. The saved M3U text first; the JSON cache of builds before
    // it is still read once, until the next load replaces it.
    final hasSource = source != null && await File(source).exists();
    final path = hasSource
        ? null
        : await storage
            .cacheFilePath(_cacheName(AppConstants.cacheFileM3uChannels));
    if (!hasSource && path == null) return false;
    try {
      if (hasSource) {
        final watch = Stopwatch()..start();
        _useM3uList(await M3uParser.fetchAndParseInBackground(
            Uri.file(source).toString(),
            playlistId: profile.id,
            favorites: favoriteIds(),
            epgOverrides: epgIdOverrides,
            verifyReply: false));
        _noteM3uEntries();
        debugPrint('M3uRestore: ${channels.length} entries from the saved '
            'copy in ${watch.elapsedMilliseconds} ms');
      } else {
        final loaded =
            Channel.withUniqueIds(await compute(_readM3uChannelsFile, path!));
        for (final channel in loaded) {
          channel.isFavorite = favoriteIds().contains(channel.id);
          channel.epgIdOverride = epgIdOverrides[channel.rawId];
        }
        channels = loaded;
      }
      applyEdits();
      return true;
    } catch (e) {
      debugPrint(
          'PlaylistSession[${profile.id}]: failed to restore M3U cache: $e');
      return false;
    }
  }

  /// An M3U link (not a file) is read again on a schedule, like an Xtream
  /// login's catalog: "Update content every" ([needsFullSync]).
  bool get updatesOnSchedule =>
      !isXtream &&
      !profile.localFile &&
      (profile.m3uUrl?.isNotEmpty ?? false) &&
      !(profile.m3uUrl?.startsWith('file:') ?? false);

  /// A due M3U playlist's update (launch question / closed-app job): the
  /// link again, kept only when a real list came back. True = the new list
  /// is in use; false = the saved one stays (and the playlist stays due).
  Future<bool> runScheduledM3uUpdate() async {
    if (!updatesOnSchedule) return false;
    return loadFromUrl(profile.m3uUrl!, scheduled: true);
  }

  /// Why a scheduled update kept the saved list, for Send log (no address).
  static String m3uFailReason(Object e) => switch (e) {
        M3uBadReplyError(reason: 'html') =>
          'the link answered a web page, not a playlist',
        M3uBadReplyError(reason: 'empty') =>
          'the link answered no playlist entries',
        M3uBadReplyError(reason: 'cut', :final detail) =>
          'the new list is much smaller ($detail entries)',
        M3uBadReplyError() => 'not a playlist',
        M3uLoadError(:final reason) => reason,
        M3uHttpError(:final code) => 'HTTP $code',
        M3uStalledError() => 'the download stopped',
        M3uNoAnswerError() => 'no answer',
        _ => e.runtimeType.toString(),
      };

  /// [scheduled]: an update of a list already in use (Update content every,
  /// at launch or with the app closed): it never replaces a good saved list
  /// with a bad answer, shows no progress steps and leaves the playlist's
  /// error and counts alone when it fails. Returns true when the new list
  /// is in use.
  Future<bool> loadFromUrl(String url, {bool scheduled = false}) async {
    _listLoading = true;
    if (!scheduled) {
      error = null;
      lastLoadSummary = null;
    }
    loadingPhase = tr('Connecting to server...');
    onNotify();
    final entriesBefore = _m3uEntries;
    final lastRefusal = scheduled ? storage.getM3uRefusal(profile.id) : null;
    final least = scheduled ? M3uRefusal.least(_cutLimit, lastRefusal) : null;
    var done = false;

    final watch = Stopwatch()..start();
    // The download's size so far, shown instead of "Connecting to
    // server..." for the whole download (a big list takes minutes and
    // looked stuck).
    var received = 0;
    var shownMb = -1;
    var downloading = true;
    void showProgress(int bytes) {
      received = bytes;
      final mb = bytes >> 20;
      if (!downloading || mb == shownMb) return;
      shownMb = mb;
      loadingPhase = tr('Downloading playlist... {mb} MB', {'mb': mb});
      onNotify();
    }

    try {
      // Stored on a background isolate while it downloads: live channels
      // in memory, movies and episodes in the catalog database (M3uImport).
      // Without a cache folder (tests), the whole list stays in memory.
      final catalog = await _m3uCatalogPath();
      final M3uImported? imported;
      final M3uList? parsed;
      try {
        imported = catalog == null
            ? null
            : await _importM3u(url, catalog,
                onProgress: showProgress,
                keepAtLeast: least);
        parsed = imported != null
            ? null
            : await M3uParser.fetchAndParseInBackground(url,
                playlistId: profile.id,
                favorites: favoriteIds(),
                epgOverrides: epgIdOverrides,
                onProgress: showProgress,
                userAgent: PlaylistUserAgent.of(profile));
        // The same cut check for a list read in memory (no cache folder).
        if (parsed != null && least != null && parsed.channels.length < least) {
          throw M3uBadReplyError('cut', '${parsed.channels.length}');
        }
      } finally {
        downloading = false;
      }

      final counts = imported != null
          ? {
              'tv': imported.counts['tv'] ?? 0,
              'vod': imported.counts['vod'] ?? 0,
              'series': imported.counts['shows'] ?? 0,
            }
          : {for (final e in parsed!.byTab.entries) e.key: e.value.length};
      debugPrint('M3uLoad: live ${counts['tv']}, movies ${counts['vod']}, '
          'shows ${counts['series']}'
          '${imported == null ? '' : ' (${imported.counts['series']} episodes)'}'
          ', ${(received / 1048576).toStringAsFixed(1)} MB, '
          '${watch.elapsedMilliseconds} ms'
          '${imported == null ? '' : ' (${imported.timings})'}');
      if (imported != null) await _deleteOldM3uCopies();

      // Brief staged reveal so the counts are readable, rather than flashing
      // by instantly — the parsing above is already done at this point.
      // (Not for a scheduled update: nobody is watching it.)
      if (!scheduled) {
        loadingPhase =
            tr('Finding live channels... ({p} found)', {'p': counts['tv']});
        onNotify();
        await Future.delayed(const Duration(milliseconds: 400));

        loadingPhase =
            tr('Finding movies... ({p} found)', {'p': counts['vod']});
        onNotify();
        await Future.delayed(const Duration(milliseconds: 400));

        loadingPhase =
            tr('Finding TV shows... ({p} found)', {'p': counts['series']});
        onNotify();
        await Future.delayed(const Duration(milliseconds: 400));
      }

      if (imported != null) {
        _useM3uImport(imported);
      } else {
        _useM3uList(parsed!);
        m3uCatalogInDb = false;
        _noteM3uEntries();
      }
      // A list this device downloaded: saved line ids may move on it.
      unawaited(storage.bumpLiveListGen(profile.id));
      applyEdits();
      lastLoadSummary = counts;
      lastLoaded = DateTime.now();
      profile = profile.copyWith(m3uUrl: url);
      onPlaylistGuides?.call(imported?.live.guideUrls ?? parsed!.guideUrls);
      final list = imported?.live ?? parsed!;
      final playerApi = list.playerApi;
      if (playerApi != null) {
        Tuliprox.instance.noteM3uServer(url, playerApi.path,
            streamUrl:
                list.byTab['tv']!.isEmpty ? null : list.byTab['tv']!.first.url);
      }

      // Every download of the link starts the next interval.
      await storage.setLastFullSyncAt(profile.id, DateTime.now());
      await storage.setM3uRefusal(profile.id, null);
      done = true;
      if (scheduled) {
        if (lastRefusal != null &&
            lastRefusal.kind == 'cut' &&
            _m3uEntries < (_cutLimitOf(entriesBefore) ?? 0)) {
          debugPrint('M3uUpdate: took the smaller list ($_m3uEntries '
              'entries): the same size came back ${lastRefusal.count + 1} '
              'times');
        }
        debugPrint('M3uUpdate: $entriesBefore -> $_m3uEntries entries, '
            'took ${(watch.elapsedMilliseconds / 1000).round()} s');
      } else {
        loadingPhase = tr('Playlist added');
        onNotify();
        await Future.delayed(const Duration(milliseconds: 600));
      }
    } catch (e) {
      if (scheduled) {
        // The saved list stays, and so does its last update time: the
        // playlist is due again at the next check.
        debugPrint('M3uUpdate: kept the saved list: ${m3uFailReason(e)}');
        // And not tried again at every check: after min(interval, 2 h).
        await storage.setM3uRefusal(
            profile.id,
            M3uRefusal.of(e, lastRefusal,
                saved: entriesBefore, at: DateTime.now()));
      } else {
        error = e.toString();
        debugPrint('PlaylistSession[${profile.id}] error: $e');
        debugPrint('M3uLoad: failed after ${watch.elapsedMilliseconds} ms, '
            '${(received / 1048576).toStringAsFixed(1)} MB received '
            '(${e.runtimeType})');
      }
    } finally {
      _listLoading = false;
      loadingPhase = null;
      onNotify();
    }
    // See the matching call/comment at the end of loadFromXtream.
    _loadViewerScopedState();
    return done;
  }

  /// All groups, in first-seen order, including hidden ones (used by the
  /// Group Management screen). M3U mode only.
  /// [channels] by `group-title`, in playlist order.
  // Map keys keep first-seen order (a List.contains per channel was
  // entries x groups work on every call for a big M3U).
  Map<String, List<Channel>> get _groupBuckets => _m3uList.byGroup;

  List<M3uGroup> get allGroups {
    final byTitle = _groupBuckets;
    return byTitle.keys
        .map((title) => M3uGroup(
              title: title,
              playlistId: profile.id,
              channels: byTitle[title]!,
              isHidden: hiddenGroups.contains(title),
            ))
        .toList();
  }

  /// An M3U playlist's groups on one content tab ('tv', 'vod', 'series'),
  /// each with that tab's entries only ([M3uList.groupsOf]). Xtream mode
  /// doesn't need this — it gets live/VOD/series as separate API
  /// categories directly.
  List<M3uGroup> _m3uGroupsOf(String tab) => [
        for (final e in (_m3uList.groupsOf[tab] ?? const {}).entries)
          M3uGroup(
            title: e.key,
            playlistId: profile.id,
            channels: e.value,
            isHidden: isHiddenIn(tab, e.key),
            type: tab,
            label: edits.categoryLabel(tab, e.key),
          )
      ];

  /// A freshly loaded list and the split the background isolate built.
  void _useM3uList(M3uList list) {
    channels = list.channels;
    _split = list;
    _m3uEntries = list.channels.length;
  }

  /// Entries in the M3U list in use (live, movies and episodes), 0 = not
  /// known: what a scheduled update is held against ([_cutLimit]).
  int _m3uEntries = 0;

  /// A scheduled update bringing fewer entries than this is a cut download,
  /// not the new list (a list rarely loses four fifths of itself at once).
  int? get _cutLimit => _cutLimitOf(_m3uEntries);

  static int? _cutLimitOf(int entries) => entries >= 100 ? entries ~/ 5 : null;

  /// The saved list's size, kept for the closed-app update (it leaves big
  /// lists to the launch).
  void _noteM3uEntries() {
    if (_m3uEntries > 0) {
      unawaited(storage.setM3uEntries(profile.id, _m3uEntries));
    }
  }

  // --- Xtream mode ----------------------------------------------------------

  /// True when written; false = [sig] says nothing changed.
  Future<bool> _persistVodCategory(String categoryName, List<Channel> items,
          {String? sig}) =>
      catalogDb.upsertVodCategory(profile.id, categoryName, items, sig: sig);

  Future<bool> _persistSeriesCategory(
          String categoryName, List<XtreamSeries> items,
          {String? sig}) =>
      catalogDb.upsertSeriesCategory(profile.id, categoryName, items, sig: sig);

  /// What a category's rows are made from: the provider's answer
  /// ([source]: its MD5) plus what else a row holds (the stream links'
  /// server and account, this viewer's favourites). The same as last time =
  /// the category isn't rewritten (`CatalogDatabase.upsertVodCategory`).
  static const _rowsSigVersion = '2';

  static String _rowsSig(XtreamApiService api, String source,
      String categoryName, Iterable<String> favorites) {
    final favs = favorites.toList()..sort();
    return md5
        .convert(utf8.encode([
          // Bumped when the rows gain a field read from the same list
          // (2: the provider's year): every category is written once more.
          _rowsSigVersion,
          source,
          categoryName,
          api.server,
          api.username,
          api.password,
          ...favs,
        ].join('\u0000')))
        .toString();
  }

  Future<bool> _restoreXtreamCache() async {
    try {
      final liveCatRaw = await storage
          .readCacheFile(_cacheName(AppConstants.cacheFileLiveCategories));
      final vodCatRaw = await storage
          .readCacheFile(_cacheName(AppConstants.cacheFileVodCategories));
      final seriesCatRaw = await storage
          .readCacheFile(_cacheName(AppConstants.cacheFileSeriesCategories));
      if (liveCatRaw == null || vodCatRaw == null || seriesCatRaw == null) {
        return false;
      }

      final decoded = await compute(
        _decodeXtreamCategoriesBatch,
        _XtreamCategoriesRaw(
            liveCatRaw: liveCatRaw,
            vodCatRaw: vodCatRaw,
            seriesCatRaw: seriesCatRaw),
      );
      liveCategories = decoded.liveCategories;
      vodCategories = decoded.vodCategories;
      seriesCategories = decoded.seriesCategories;

      vodCategoryIdByName
        ..clear()
        ..addEntries(vodCategories.map((c) => MapEntry(c.name, c.id)));
      seriesCategoryIdByName
        ..clear()
        ..addEntries(seriesCategories.map((c) => MapEntry(c.name, c.id)));

      // Deliberately NOT restoring every cached category's items into
      // memory here — vodByCategoryName/seriesByCategoryName simply start
      // empty every launch, exactly like a fresh install;
      // ensureCategoryLoaded queries the local catalog database on demand
      // the moment a category is actually opened. See CatalogDatabase's
      // doc comment for the memory-capacity problem this avoids.

      lastLoadSummary = {
        'tv': liveChannels.length,
        'vod': vodCategories.length,
        'series': seriesCategories.length,
      };
      return true;
    } catch (e) {
      debugPrint(
          'PlaylistSession[${profile.id}]: failed to restore Xtream cache: $e');
      return false;
    }
  }

  /// Loads the live channel list on first need instead of eagerly on every
  /// launch. Callers: `TvHomeScreen`/`HomeScreen`'s Live TV and Favorites
  /// views, `SearchScreen`, and `main.dart`'s auto-resume-last-channel
  /// (which awaits this directly, since it needs the list before it can
  /// look anything up). No-ops once loaded — safe to call unconditionally
  /// from any of them on every build.
  ///
  /// Returns the *same in-flight Future* to every caller while a load is
  /// already running, rather than just checking a boolean and returning
  /// immediately — main.dart's auto-resume awaits this specifically to
  /// wait for the list to exist, and if it lost a race to start the load
  /// against one of the fire-and-forget UI callers, a plain "already
  /// requested, return now" guard would let it fall through to searching
  /// a still-empty list instead of actually waiting for that other
  /// caller's load to finish.
  Future<void> ensureLiveChannelsLoaded() {
    if (!isXtream || liveChannels.isNotEmpty) return Future<void>.value();
    // A load that failed is not tried again at once: every build retried it,
    // ~100 requests in 40 s for a refused account (LOG-8VZE3G, Trex outage,
    // which can turn a provider's short block into a long one), 142 for a
    // reply that couldn't be read (LOG-JREGT4).
    final wait = liveRetryAfter;
    if (liveChannelsFuture == null && wait != null && clock().isBefore(wait)) {
      return Future<void>.value();
    }
    // A task: MainStall's jobs= names it.
    return liveChannelsFuture ??=
        PerfDiagnostics.task('liveLoad', _loadLiveChannelsOnce);
  }

  /// The wait after the first, second and every later failed load in a row.
  static const _liveRetrySteps = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
  ];

  /// No new live load before this, after one that failed.
  @visibleForTesting
  DateTime? liveRetryAfter;
  int _liveFailures = 0;

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  void _forgetLiveFailures() {
    _liveFailures = 0;
    liveRetryAfter = null;
  }

  /// A saved list that can't be read back: cut short or garbled.
  static bool _isDamaged(Object e) =>
      e is FormatException ||
      e is TypeError ||
      (e is FileSystemException && e.message.contains('decode'));

  Future<void> _loadLiveChannelsOnce() async {
    // Deliberately doesn't touch the shared `isLoading` above (used to,
    // see git history — removed for a real, reported bug). This method
    // runs completely independently of `loadFromXtream`/`loadFromUrl` —
    // it's triggered by `ensureLiveChannelsLoaded`'s callers (TvHomeScreen/
    // HomeScreen/SearchScreen), which run on *every* enabled session any
    // time PlaylistManager notifies, not just whichever one is currently
    // the foreground add/edit/sync. Since AddPlaylistScreen is pushed *on
    // top of* TvHomeScreen (which stays mounted underneath, not disposed),
    // adding a playlist made `addPlaylist`'s own notifyListeners() trigger
    // TvHomeScreen's build-time `ensureLiveChannelsLoaded()` call for the
    // brand-new session too — racing this method against the real
    // `loadFromXtream()` on the very same session object. This method's
    // own early-return below (`xtreamApi` isn't set yet this early)
    // finished in milliseconds, and its `finally` stomped the shared
    // `isLoading` back to false while the real connect was still several
    // seconds from done — which is exactly what made the Add Playlist
    // status box "flash once, then show nothing" even though
    // `loadingPhase` (only ever written by the real load) kept updating
    // correctly the whole time underneath it.
    //
    // See TvHomeScreen._buildLiveRegion / PlaylistManager's original
    // single-playlist history: deferring a frame before the first
    // notifyListeners avoids firing one synchronously during a caller's
    // own build.
    await Future<void>.delayed(Duration.zero);
    onNotify();
    try {
      List<Channel> loaded;
      // The editor layer worked out on the isolate, for these edits.
      ({String edits, Set<String> hidden, int groups})? appliedThere;
      // Path, not contents — see StorageService.cacheFilePath.
      final name = _cacheName(AppConstants.cacheFileLiveChannels);
      final path = await storage.cacheFilePath(name);
      final sent = edits.encode();
      final view = _groupView;
      ({
        List<Channel> channels,
        Set<String> hidden,
        Map<String, String> keys
      })? read;
      final isolate = Stopwatch()..start();
      if (path != null) {
        try {
          read = await compute(
              _readLiveChannelsFile, (path, sent, view.hidden, view.moved));
        } catch (e) {
          if (!_isDamaged(e)) rethrow;
          // It would fail the same way every time: fetched again instead.
          debugPrint('PlaylistSession[${profile.id}]: the saved live list is '
              'damaged (${e.runtimeType}), downloading it again');
          await storage.deleteCacheFile(name);
        }
      }
      if (read != null) {
        loaded = read.channels;
        rememberChannelCopyKeys(read.keys);
        appliedThere = (
          edits: sent,
          hidden: read.hidden,
          groups: Object.hash(Object.hashAllUnordered(view.hidden),
              Object.hashAllUnordered(view.moved.entries.map((e) => '${e.key}=${e.value}'))),
        );
        PerfDiagnostics.mark('liveDecoded');
        try {
          liveListFetchedAt = await File(path!).lastModified();
        } catch (_) {}
      } else {
        final api = xtreamApi;
        if (api == null) return;
        final categoryNames = {for (final c in liveCategories) c.id: c.name};
        loaded = await api.getLiveStreams(categoryNames: categoryNames);
        isolate.stop();
        _noteFetch(null);
        liveListFetchedAt = DateTime.now();
        await storage.writeCacheFile(
          _cacheName(AppConstants.cacheFileLiveChannels),
          await compute(
              _encodeJsonList, loaded.map((c) => c.toJson()).toList()),
        );
      }
      isolate.stop();
      liveLoads++;
      final fromFile = loaded;
      final main = Stopwatch()..start();
      PerfDiagnostics.timedSync('liveLoad n=${fromFile.length}', () {
        // Read from the file: the isolate already made the ids unique.
        final unique =
            appliedThere != null ? fromFile : Channel.withUniqueIds(fromFile);
        for (final channel in unique) {
          channel.isFavorite = favoriteIds().contains(channel.id);
          channel.epgIdOverride = epgIdOverrides[channel.rawId];
        }
        liveChannels = unique;
        final there = appliedThere;
        // Unless the edits or the hidden groups changed meanwhile, the
        // isolate's result stands (it also stamped the names and logos on
        // these channels).
        final now = _groupView;
        if (there != null &&
            there.edits == edits.encode() &&
            there.groups ==
                Object.hash(
                    Object.hashAllUnordered(now.hidden),
                    Object.hashAllUnordered(
                        now.moved.entries.map((e) => '${e.key}=${e.value}')))) {
          applyEdits(hidden: there.hidden);
        } else {
          applyEdits();
        }
      });
      main.stop();
      // Send log: ids and counts only. "isolate" = reading the saved list
      // (or the provider's, with its download), "main" = the UI thread's part.
      debugPrint('LiveLoad: playlist=${profile.id} shown=$_shownWord '
          'n=${liveChannels.length} '
          'from ${read != null ? 'file' : 'provider'}, '
          'isolate ${isolate.elapsedMilliseconds} ms, '
          'main ${main.elapsedMilliseconds} ms');
      lastLoadSummary = {...?lastLoadSummary, 'tv': liveChannels.length};
      _forgetLiveFailures();
    } catch (e) {
      var wait =
          _liveRetrySteps[math.min(_liveFailures, _liveRetrySteps.length - 1)];
      _liveFailures++;
      // A refused account waits a minute at least.
      if (wait < const Duration(minutes: 1) &&
          RegExp(r'HTTP (401|403|429)').hasMatch('$e')) {
        wait = const Duration(minutes: 1);
      }
      liveRetryAfter = clock().add(wait);
      debugPrint('PlaylistSession[${profile.id}]: failed to load live '
          'channels, not again for ${wait.inSeconds} s: $e');
      liveChannelsFuture = null; // allow a retry on a later access
    } finally {
      onNotify();
    }
  }

  /// When the live list on screen was fetched from the provider (the saved
  /// copy's file time after a launch). Null until a list is loaded.
  DateTime? liveListFetchedAt;

  bool liveListOlderThan(Duration age) {
    final at = liveListFetchedAt;
    return at != null && DateTime.now().difference(at) >= age;
  }

  int? _eventScanFor;
  bool _hasEventChannels = false;

  /// Whether any live channel's name announces an event and its start time
  /// (`NBA 01: Nuggets vs. Pacers @ 7 Nov 04:58 PM ET`): the provider
  /// renames those every day. Rescanned only when the list changes.
  bool get hasEventChannels {
    final key = identityHashCode(liveChannels);
    if (_eventScanFor != key) {
      _eventScanFor = key;
      _hasEventChannels = liveChannels.any(
          (c) => c.name.contains('@') && parseChannelNameEvent(c.name) != null);
    }
    return _hasEventChannels;
  }

  /// Fetches the live categories and channels again and swaps them in, for
  /// event channels: the saved list is otherwise replaced only by a full
  /// update every few days, and showed yesterday's games (Google TV
  /// Streamer user, 2026-11-07). Ids stay the same, so
  /// favourites, edits and guide ids carry over. False when nothing
  /// changed hands (no list yet, a full update running, server down,
  /// error, empty answer).
  Future<bool> refreshLiveList() async {
    final api = xtreamApi;
    if (!isXtream ||
        api == null ||
        liveChannels.isEmpty ||
        _listLoading ||
        isWarmingCatalog ||
        serverDown) {
      return false;
    }
    final watch = Stopwatch()..start();
    try {
      final categories = await api.getLiveCategories();
      final names = {for (final c in categories) c.id: c.name};
      final fresh = await api.getLiveStreams(categoryNames: names);
      _noteFetch(null);
      // A full update started meanwhile has the newer word.
      if (fresh.isEmpty || _listLoading) return false;
      // The UI thread's share (Send log): the swap below, the listeners, and
      // the maps handed to the cache's encoders (copied into the isolate).
      final main = Stopwatch()..start();
      final unique = Channel.withUniqueIds(fresh);
      for (final channel in unique) {
        channel.isFavorite = favoriteIds().contains(channel.id);
        channel.epgIdOverride = epgIdOverrides[channel.rawId];
      }
      liveCategories = categories;
      liveChannels = unique;
      liveListFetchedAt = DateTime.now();
      unawaited(storage.bumpLiveListGen(profile.id));
      applyEdits();
      _loadViewerScopedState();
      final swapped = watch.elapsedMilliseconds;
      onNotify();
      main.stop();
      try {
        await storage.writeCacheFile(
          _cacheName(AppConstants.cacheFileLiveCategories),
          await _encodeTimed(
              main, () => categories.map((c) => c.toJson()).toList()),
        );
        await storage.writeCacheFile(
          _cacheName(AppConstants.cacheFileLiveChannels),
          await _encodeTimed(
              main, () => unique.map((c) => c.toJson()).toList()),
        );
      } catch (e) {
        debugPrint('LiveRefresh: playlist=${profile.id} not saved: $e');
      }
      debugPrint('LiveRefresh: playlist=${profile.id} shown=$_shownWord '
          'n=${unique.length} in $swapped ms '
          '(main ${main.elapsedMilliseconds} ms)');
      return true;
    } catch (e) {
      _noteFetch(e);
      debugPrint('LiveRefresh: playlist=${profile.id} failed: $e');
      return false;
    }
  }

  /// [maps] built and handed to the JSON encoder's isolate, timed into
  /// [main] (both run on the UI thread: the list is copied at the call).
  static Future<String> _encodeTimed(
      Stopwatch main, List<Map<String, dynamic>> Function() maps) {
    main.start();
    try {
      return compute(_encodeJsonList, maps());
    } finally {
      main.stop();
    }
  }

  /// How long to wait before trying the next server in the list. Only
  /// ever waited *between* attempts, never before the first or after the
  /// last — the point is to not machine-gun a provider's whole set of
  /// hostnames in the same instant, not to add latency for its own sake.
  static const _backupServerDelay = Duration(seconds: 3);

  /// Authenticates against [PlaylistProfile.serverCandidates] in order,
  /// returning the first one that answers. With no backups configured
  /// this is exactly the old single-server behaviour, message for
  /// message; the per-attempt reporting only appears once there's
  /// actually more than one server to talk about.
  ///
  /// A server that answers and *rejects* the account (bad credentials,
  /// expired/disabled subscription) stops the walk immediately instead of
  /// cycling through every backup — that server was reachable, so the
  /// problem follows the account to every other hostname too, and
  /// burying "your subscription expired" under a minute of fallback
  /// attempts helps nobody.
  Future<XtreamApiService> _connectWithFallback() async {
    final candidates = profile.serverCandidates;
    final username = profile.xtreamUsername!;
    final password = profile.xtreamPassword!;
    Object? lastError;

    for (var i = 0; i < candidates.length; i++) {
      final server = candidates[i];
      final label = _hostLabel(server);
      if (candidates.length > 1) {
        loadingPhase = tr('Connecting to {label} ({p}/{candidates})...',
            {'label': label, 'p': i + 1, 'candidates': candidates.length});
        onNotify();
      }
      final api = XtreamApiService(
          server: server,
          username: username,
          password: password,
          playlistId: profile.id);
      try {
        await api.authenticate();
        _noteFetch(null);
        if (candidates.length > 1) {
          loadingPhase = tr('Connected to {label}', {'label': label});
          onNotify();
        }
        await _rememberWorkingServer(server);
        return api;
      } catch (e) {
        lastError = e;
        if (_isAccountRejection(e)) rethrow;
        if (candidates.length > 1) {
          loadingPhase = tr(
              'Connecting to {label} ({p}/{candidates})... failed',
              {'label': label, 'p': i + 1, 'candidates': candidates.length});
          onNotify();
        }
        final hasMore = i < candidates.length - 1;
        if (hasMore) await Future<void>.delayed(_backupServerDelay);
      }
    }
    throw lastError ?? Exception('No server configured for this playlist');
  }

  /// Persisted so the next launch starts from whatever actually answered
  /// rather than re-walking a primary that's been down for days. Direct
  /// field assignment for the same reason [PlaylistProfile.expiresAt] uses
  /// one — see that field's doc comment.
  Future<void> _rememberWorkingServer(String server) async {
    if (profile.lastWorkingServer == server) return;
    profile.lastWorkingServer = server;
    final updated = storage
        .getPlaylists()
        .map((p) => p.id == profile.id ? profile : p)
        .toList();
    await storage.setPlaylists(updated);
  }

  /// The catalog rows of categories the provider no longer lists, out
  /// ([CatalogDatabase.pruneUnlistedCategories]): [listed] is the whole list
  /// just fetched (a failed fetch throws before here; an empty one prunes
  /// nothing). Never fails the load. (rows, categories) removed.
  Future<(int, int)> _pruneUnlisted(
      String table, List<XtreamCategory> listed) async {
    if (listed.isEmpty) return (0, 0);
    try {
      return await catalogDb.pruneUnlistedCategories(
          table, profile.id, {for (final c in listed) c.name});
    } catch (e) {
      debugPrint('CatalogPrune: $table skipped: $e');
      return (0, 0);
    }
  }

  Future<void> loadFromXtream() async {
    _listLoading = true;
    error = null;
    lastLoadSummary = null;
    loadingPhase = tr('Connecting to server...');
    onNotify();

    try {
      final api = await _connectWithFallback();
      xtreamApi = api;
      // Connected (an update by hand, say): the live list may be asked now.
      _forgetLiveFailures();
      // Refreshed on every successful connect, not just once at add time —
      // a provider extending/changing an account's expiry should show
      // the current value on the next connect, not whatever it was when
      // this playlist was first added. See PlaylistProfile.expiresAt's
      // doc comment for why this can legitimately stay null.
      if (api.expiryDate != profile.expiresAt) {
        // Direct field assignment, not copyWith — expiresAt is mutable
        // for exactly this (like enabled/sortOrder elsewhere on this
        // class), and copyWith's `expiresAt ?? this.expiresAt` can't
        // distinguish "not specified" from "a provider stopped
        // reporting one," so it could never actually clear a stale value.
        profile.expiresAt = api.expiryDate;
        final updated = storage
            .getPlaylists()
            .map((p) => p.id == profile.id ? profile : p)
            .toList();
        await storage.setPlaylists(updated);
      }
      // Same reasoning/pattern as expiresAt just above — see
      // PlaylistProfile.maxConnections' own doc comment for why this is
      // worth persisting and surfacing to the user at all.
      if (api.maxConnections != profile.maxConnections ||
          api.unlimitedConnections != profile.unlimitedConnections) {
        profile.maxConnections = api.maxConnections;
        profile.unlimitedConnections = api.unlimitedConnections;
        final updated = storage
            .getPlaylists()
            .map((p) => p.id == profile.id ? profile : p)
            .toList();
        await storage.setPlaylists(updated);
      }
      // Catch-up links are written in the server's clock; kept so they
      // work before the next login. Never cleared by a login that didn't
      // report it.
      final offset = api.serverTimeOffset?.inMinutes;
      if (offset != null && offset != profile.serverTimeOffsetMinutes) {
        profile.serverTimeOffsetMinutes = offset;
        final updated = storage
            .getPlaylists()
            .map((p) => p.id == profile.id ? profile : p)
            .toList();
        await storage.setPlaylists(updated);
      }

      liveCategories = await api.getLiveCategories();
      final liveCategoryNames = {for (final c in liveCategories) c.id: c.name};
      await storage.writeCacheFile(
        _cacheName(AppConstants.cacheFileLiveCategories),
        await compute(
            _encodeJsonList, liveCategories.map((c) => c.toJson()).toList()),
      );

      loadingPhase = tr('Finding live channels...');
      onNotify();
      final loadedLive = Channel.withUniqueIds(
          await api.getLiveStreams(categoryNames: liveCategoryNames));
      for (final channel in loadedLive) {
        channel.isFavorite = favoriteIds().contains(channel.id);
        channel.epgIdOverride = epgIdOverrides[channel.rawId];
      }
      liveChannels = loadedLive;
      liveListFetchedAt = DateTime.now();
      unawaited(storage.bumpLiveListGen(profile.id));
      applyEdits();
      await storage.writeCacheFile(
        _cacheName(AppConstants.cacheFileLiveChannels),
        await compute(
            _encodeJsonList, loadedLive.map((c) => c.toJson()).toList()),
      );
      loadingPhase = tr('Finding live channels... ({loadedLive} found)',
          {'loadedLive': loadedLive.length});
      onNotify();
      await Future.delayed(const Duration(milliseconds: 400));

      loadingPhase = tr('Finding movie categories...');
      onNotify();
      vodCategories = await api.getVodCategories();
      vodCategoryIdByName
        ..clear()
        ..addEntries(vodCategories.map((c) => MapEntry(c.name, c.id)));
      final prunedVod = await _pruneUnlisted('vod_channels', vodCategories);
      vodByCategoryName
          .removeWhere((name, _) => !vodCategoryIdByName.containsKey(name));
      await storage.writeCacheFile(
        _cacheName(AppConstants.cacheFileVodCategories),
        await compute(
            _encodeJsonList, vodCategories.map((c) => c.toJson()).toList()),
      );
      loadingPhase = tr('Finding movies... ({vodCategories} categories found)',
          {'vodCategories': vodCategories.length});
      onNotify();
      await Future.delayed(const Duration(milliseconds: 400));

      loadingPhase = tr('Finding TV show categories...');
      onNotify();
      seriesCategories = await api.getSeriesCategories();
      seriesCategoryIdByName
        ..clear()
        ..addEntries(seriesCategories.map((c) => MapEntry(c.name, c.id)));
      final prunedSeries =
          await _pruneUnlisted('series_items', seriesCategories);
      if (prunedVod.$2 + prunedSeries.$2 > 0) {
        debugPrint('CatalogPrune: playlist ${profile.id}: removed '
            '${prunedVod.$1} movies / ${prunedSeries.$1} shows in '
            '${prunedVod.$2 + prunedSeries.$2} unlisted categories');
      }
      seriesByCategoryName
          .removeWhere((name, _) => !seriesCategoryIdByName.containsKey(name));
      await storage.writeCacheFile(
        _cacheName(AppConstants.cacheFileSeriesCategories),
        await compute(
            _encodeJsonList, seriesCategories.map((c) => c.toJson()).toList()),
      );
      loadingPhase = tr(
          'Finding TV shows... ({seriesCategories} categories found)',
          {'seriesCategories': seriesCategories.length});
      onNotify();
      await Future.delayed(const Duration(milliseconds: 400));

      lastLoadSummary = {
        'tv': loadedLive.length,
        'vod': vodCategories.length,
        'series': seriesCategories.length,
      };
      lastLoaded = DateTime.now();
      await storage.setXtreamInactiveAt(profile.id, null);

      loadingPhase = tr('Playlist added');
      onNotify();
      await Future.delayed(const Duration(milliseconds: 600));
    } catch (e) {
      error = e.toString();
      debugPrint('PlaylistSession[${profile.id}] error: $e');
      if (e is XtreamAccountInactive) {
        await storage.setXtreamInactiveAt(profile.id, DateTime.now());
        debugPrint('PlaylistSession[${profile.id}]: account not active '
            '(${e.status}): not asked to update for ${inactiveWait.inHours} h');
      }
    } finally {
      _listLoading = false;
      loadingPhase = null;
      onNotify();
    }

    // Re-run after a fresh category fetch, not just once at initial load
    // (restoreOrLoad's own call covers that) — this method also runs
    // again later for "Update Content"/full catalog sync
    // (runFullCatalogSync), which is exactly when a provider-added *new*
    // category would first appear. A restricted viewer's hiddenGroups is
    // computed against `_allKnownGroupTitles()` (see that method's doc
    // comment) — without recomputing here, a category discovered by this
    // call would simply be invisible to that computation (neither hidden
    // nor explicitly shown) and default to *visible*, exactly backwards
    // from the allowlist's whole point.
    _loadViewerScopedState();

    // Deliberately NOT auto-starting the catalog warm-up here — the caller
    // (AddPlaylistScreen) asks the user "download everything, or choose
    // groups first?" and starts it explicitly via [warmAllCategories] once
    // that's settled, so a "choose groups" pick actually takes effect
    // before any fetching begins rather than racing it.
  }

  /// Fetches a VOD or series category's items the first time it's opened,
  /// then caches them (in memory for the rest of the session, and to the
  /// local catalog database). No-ops for live (already loaded whole) and
  /// for categories already cached in memory this session.
  /// The Expand catalog sort saved for [tabCategory] (`vod`/`series`):
  /// the browse rows follow it too (see `CatalogSort`).
  CatalogSort _rowSort(String tabCategory) =>
      catalogSortFrom(storage.getCatalogSort(tabCategory));

  /// Drops [tabCategory]'s loaded rows so the next build reloads them in
  /// the newly saved sort ([PlaylistManager.applyCatalogSort]).
  void dropLoadedCategories(String tabCategory) {
    if (tabCategory == 'vod') vodByCategoryName.clear();
    if (tabCategory == 'series') seriesByCategoryName.clear();
  }

  Future<void> ensureCategoryLoaded(
      String categoryName, String tabCategory) async {
    if (tabCategory == 'tv') return;
    if (tabCategory == 'vod' && vodByCategoryName.containsKey(categoryName))
      return;
    if (tabCategory == 'series' &&
        seriesByCategoryName.containsKey(categoryName)) return;
    final key = _loadKey(tabCategory, categoryName);
    if (loadingCategoryNames.contains(key)) return;
    if ((categoryFailureCounts[key] ?? 0) >= _maxCategoryFailures) return;

    // Only the first load in flight changes what's on screen (the
    // spinner); each extra notify rebuilt the whole TV home, and a big
    // playlist opens hundreds of rows (300k-channel user, 2026-11-03).
    // A gentle (after-launch) load runs one category at a time, so every
    // category was "first": 57 extra TV home rebuilds in 31 s, ~220 ms each
    // on a Formuler, froze the remote after leaving Home (LOG-24KKHW). Its
    // rows arrive through the throttled [_notifyCategoryLoaded].
    final first = loadingCategoryNames.isEmpty;
    loadingCategoryNames.add(key);
    _categoryLoads++;
    if (first && _gentleLoads == 0) onNotify();

    try {
      if (tabCategory == 'vod') {
        final cached = await catalogDb.getVodCategory(profile.id, categoryName,
            limit: _maxItemsPerCategory, orderBy: _rowSort('vod').orderBy);
        if (cached.isNotEmpty) {
          vodByCategoryName[categoryName] = cached;
          vodCategoryTotalCount[categoryName] =
              await catalogDb.getVodCategoryCount(profile.id, categoryName);
          return;
        }
        final api = xtreamApi;
        final categoryId = vodCategoryIdByName[categoryName];
        if (!isXtream || api == null || categoryId == null || serverDown) {
          return;
        }
        final items = await api.getVodStreams(categoryId, categoryName);
        _noteFetch(null);
        for (final channel in items) {
          channel.isFavorite = favoriteIds().contains(channel.id);
          channel.epgIdOverride = epgIdOverrides[channel.rawId];
        }
        await _persistVodCategory(categoryName, items);
        vodByCategoryName[categoryName] =
            sortCatalogChannels(items, _rowSort('vod'))
                .take(_maxItemsPerCategory)
                .toList();
        vodCategoryTotalCount[categoryName] = items.length;
      } else {
        final cached = await catalogDb.getSeriesCategory(
            profile.id, categoryName,
            limit: _maxItemsPerCategory, orderBy: _rowSort('series').orderBy);
        if (cached.isNotEmpty) {
          seriesByCategoryName[categoryName] = cached;
          seriesCategoryTotalCount[categoryName] =
              await catalogDb.getSeriesCategoryCount(profile.id, categoryName);
          return;
        }
        final api = xtreamApi;
        final categoryId = seriesCategoryIdByName[categoryName];
        if (!isXtream || api == null || categoryId == null || serverDown) {
          return;
        }
        final items = await api.getSeriesForCategory(categoryId);
        _noteFetch(null);
        for (final series in items) {
          series.isFavorite = favoriteSeriesIds().contains(series.id);
        }
        await _persistSeriesCategory(categoryName, items);
        seriesByCategoryName[categoryName] =
            sortCatalogSeries(items, _rowSort('series'))
                .take(_maxItemsPerCategory)
                .toList();
        seriesCategoryTotalCount[categoryName] = items.length;
      }
    } catch (e) {
      error = e.toString();
      debugPrint(
          'PlaylistSession[${profile.id}] CatLoad[$tabCategory] "$categoryName" FAILED: $e');
      categoryFailureCounts[key] = (categoryFailureCounts[key] ?? 0) + 1;
      _noteFetch(e);
    } finally {
      loadingCategoryNames.remove(key);
      _categoryLoads--;
      _notifyCategoryLoaded();
    }
  }

  DateTime? _lastCategoryNotify;
  Timer? _categoryNotifyTimer;

  /// A loaded row at most every 400 ms; the last one always arrives (a
  /// trailing notify), so no row is left unshown.
  void _notifyCategoryLoaded() {
    if (_categoryNotifyTimer != null) return;
    final now = DateTime.now();
    final since = _lastCategoryNotify == null
        ? null
        : now.difference(_lastCategoryNotify!);
    final window = _gentleLoads > 0
        ? const Duration(seconds: 2)
        : const Duration(milliseconds: 400);
    if (since == null || since >= window) {
      _lastCategoryNotify = now;
      onNotify();
      return;
    }
    _categoryNotifyTimer = Timer(window - since, () {
      _categoryNotifyTimer = null;
      _lastCategoryNotify = DateTime.now();
      onNotify();
    });
  }

  String _loadKey(String tabCategory, String categoryName) =>
      '$tabCategory:$categoryName';

  /// Same first-load-on-demand behavior as [ensureCategoryLoaded], but for
  /// a whole browse screen's worth of categories at once, with a hard cap
  /// on how many load concurrently. A genuine self-sustaining worker pool
  /// ([categoriesLoadingActive] guards against starting a second one per
  /// tab while one's already running) — see the original single-playlist
  /// `PlaylistManager`'s history for why a rebuild-dependent "top up on
  /// each build" design isn't safe here (confirmed on real hardware: it
  /// could silently stall for 10+ seconds once nothing else happened to
  /// rebuild the screen).
  Future<void> ensureCategoriesLoaded(
      Iterable<String> categoryNames, String tabCategory,
      {bool gentle = false}) async {
    if (categoriesLoadingActive.contains(tabCategory)) return;
    final namesList = categoryNames.toList();
    if (namesList.isEmpty) return;

    categoriesLoadingActive.add(tabCategory);
    // gentle (the launch pre-load behind the UI): one category at a time
    // and a pause after each, so the remote keeps the main thread between
    // them. The database answers on the main thread too (each row set
    // crosses the platform channel there), so concurrency alone isn't it.
    final maxConcurrent = gentle ? 1 : _categoryConcurrency;
    if (gentle) _gentleLoads++;
    final watch = Stopwatch()..start();
    var loaded = 0, slowest = 0;
    try {
      final loadedMap =
          tabCategory == 'vod' ? vodByCategoryName : seriesByCategoryName;
      var index = 0;
      Future<void> worker() async {
        while (index < namesList.length) {
          final name = namesList[index++];
          final key = _loadKey(tabCategory, name);
          if (loadedMap.containsKey(name) ||
              (categoryFailureCounts[key] ?? 0) >= _maxCategoryFailures) {
            continue;
          }
          final one = Stopwatch()..start();
          await ensureCategoryLoaded(name, tabCategory);
          loaded++;
          if (one.elapsedMilliseconds > slowest) {
            slowest = one.elapsedMilliseconds;
          }
          if (gentle) {
            await Future<void>.delayed(const Duration(milliseconds: 80));
            // The remote is being used: the next category waits a moment.
            await StartupJobs.whenRemoteRests(max: const Duration(seconds: 3));
          }
        }
      }

      await Future.wait(List.generate(
          maxConcurrent.clamp(1, namesList.length), (_) => worker()));
    } finally {
      categoriesLoadingActive.remove(tabCategory);
      if (gentle) {
        _gentleLoads--;
        debugPrint('Preload: $tabCategory $loaded categories in '
            '${watch.elapsedMilliseconds} ms (slowest $slowest ms)');
      }
    }
  }

  /// Launch pre-loads running ([ensureCategoriesLoaded] gentle): their
  /// category notifies go out at most every 2 s, not every 0.4 s. Each one
  /// rebuilds every PlaylistManager listener — the whole TV screen with its
  /// guide included — for rows nobody is looking at yet (26 rebuilds in
  /// 10 s on the owner's Formuler, LOG-H63MUE).
  int _gentleLoads = 0;

  /// [list]: Update Content's whole movie list, when it came; a category
  /// it has is read from it, any other is asked for on its own.
  Future<void> _loadOneVodCategory(XtreamApiService api, XtreamCategory cat,
      {bool force = false, XtreamBulkList? list}) async {
    final key = _loadKey('vod', cat.name);
    final fromList = list != null && list.countOf(cat.id) > 0;
    if ((!force && vodByCategoryName.containsKey(cat.name)) ||
        loadingCategoryNames.contains(key) ||
        (categoryFailureCounts[key] ?? 0) >= _maxCategoryFailures ||
        (serverDown && !fromList)) {
      return;
    }
    loadingCategoryNames.add(key);
    try {
      final fetch = Stopwatch()..start();
      final List<Channel> items;
      final String source;
      if (fromList) {
        items = await api.vodFromList(list, cat.id, cat.name);
        source = 'list ${list.sigOf(cat.id)}';
      } else {
        final (got, sig) = await api.getVodStreamsSigned(cat.id, cat.name);
        items = got;
        source = 'one $sig';
        _noteFetch(null);
      }
      _syncFetchMs += fetch.elapsedMilliseconds;
      _syncItems += items.length;
      for (final channel in items) {
        channel.isFavorite = favoriteIds().contains(channel.id);
        channel.epgIdOverride = epgIdOverrides[channel.rawId];
      }
      final save = Stopwatch()..start();
      final written = await _persistVodCategory(cat.name, items,
          sig: _rowsSig(api, source, cat.name, [
            for (final c in items)
              if (c.isFavorite) c.id
          ]));
      if (!written) _syncUnchanged++;
      _syncSaveMs += save.elapsedMilliseconds;
      vodByCategoryName[cat.name] = sortCatalogChannels(items, _rowSort('vod'))
          .take(_maxItemsPerCategory)
          .toList();
      vodCategoryTotalCount[cat.name] = items.length;
    } catch (e) {
      debugPrint(
          'PlaylistSession[${profile.id}]: background load failed for movies "${cat.name}": $e');
      categoryFailureCounts[key] = (categoryFailureCounts[key] ?? 0) + 1;
      _noteFetch(e);
    } finally {
      loadingCategoryNames.remove(key);
    }
  }

  /// [list]: as in [_loadOneVodCategory], the whole show list.
  Future<void> _loadOneSeriesCategory(XtreamApiService api, XtreamCategory cat,
      {bool force = false, XtreamBulkList? list}) async {
    final key = _loadKey('series', cat.name);
    final fromList = list != null && list.countOf(cat.id) > 0;
    if ((!force && seriesByCategoryName.containsKey(cat.name)) ||
        loadingCategoryNames.contains(key) ||
        (categoryFailureCounts[key] ?? 0) >= _maxCategoryFailures ||
        (serverDown && !fromList)) {
      return;
    }
    loadingCategoryNames.add(key);
    try {
      final fetch = Stopwatch()..start();
      final List<XtreamSeries> items;
      final String source;
      if (fromList) {
        items = await api.seriesFromList(list, cat.id);
        source = 'list ${list.sigOf(cat.id)}';
      } else {
        final (got, sig) = await api.getSeriesForCategorySigned(cat.id);
        items = got;
        source = 'one $sig';
        _noteFetch(null);
      }
      _syncFetchMs += fetch.elapsedMilliseconds;
      _syncItems += items.length;
      for (final series in items) {
        series.isFavorite = favoriteSeriesIds().contains(series.id);
      }
      final save = Stopwatch()..start();
      final written = await _persistSeriesCategory(cat.name, items,
          sig: _rowsSig(api, source, cat.name, [
            for (final s in items)
              if (s.isFavorite) s.id
          ]));
      if (!written) _syncUnchanged++;
      _syncSaveMs += save.elapsedMilliseconds;
      seriesByCategoryName[cat.name] =
          sortCatalogSeries(items, _rowSort('series'))
              .take(_maxItemsPerCategory)
              .toList();
      seriesCategoryTotalCount[cat.name] = items.length;
    } catch (e) {
      debugPrint(
          'PlaylistSession[${profile.id}]: background load failed for TV shows "${cat.name}": $e');
      categoryFailureCounts[key] = (categoryFailureCounts[key] ?? 0) + 1;
      _noteFetch(e);
    } finally {
      loadingCategoryNames.remove(key);
    }
  }

  DateTime? _lastWarmupNotify;

  /// Notifying on every single category (up to 200+ times in a row) forces
  /// a full rebuild of whatever's on screen that many times in rapid
  /// succession — on weaker TV-box hardware that's enough rebuild pressure
  /// to make the UI thread choke badly enough to get killed. Progress at
  /// a few updates per second is visually indistinguishable from every
  /// single one, so throttle it; [force] still always notifies.
  void _notifyWarmupProgress({bool force = false}) {
    final now = DateTime.now();
    if (!force &&
        _lastWarmupNotify != null &&
        now.difference(_lastWarmupNotify!) <
            const Duration(milliseconds: 400)) {
      return;
    }
    _lastWarmupNotify = now;
    onNotify();
  }

  /// No answer from the server at all (DNS, refused, reset, TLS, timeout),
  /// as opposed to an HTTP error or a bad reply for one category.
  static bool _isHostUnreachable(Object e) =>
      e is SocketException ||
      e is ClientException ||
      e is TimeoutException ||
      e is HandshakeException;

  /// Retry once, then leave a server that doesn't answer alone for a while:
  /// a 13-playlist user whose provider domains didn't resolve made 2,471
  /// failed row requests in 2 minutes, each one also queueing on the
  /// catalog database (LOG-6LYY3R, 2026-11-03); another playlist answered
  /// 607 requests in 17 s with HTTP 429 (LOG-MP44ZB). Kept short and lifted
  /// as soon as the server answers anything else (sign-in, live list,
  /// episodes): a box that starts the app before its Wi-Fi is up must not
  /// lose its movie rows for long. Cached rows still show; "Update
  /// content" also lifts it.
  static const _pauseFor = Duration(minutes: 2);
  DateTime? _serverDownUntil;
  int _failedInARow = 0;

  bool get serverDown =>
      _serverDownUntil != null && DateTime.now().isBefore(_serverDownUntil!);

  static bool _isRefused(Object e) =>
      RegExp(r'HTTP (401|403|429)').hasMatch('$e');

  /// [error] null = the server answered (lifts a pause).
  void _noteFetch(Object? error) {
    if (error == null) {
      _failedInARow = 0;
      _serverDownUntil = null;
      return;
    }
    final unreachable = _isHostUnreachable(error);
    if (!unreachable && !_isRefused(error)) {
      _failedInARow = 0;
      return;
    }
    if (++_failedInARow < 2) return;
    _failedInARow = 0;
    _serverDownUntil = DateTime.now().add(_pauseFor);
    debugPrint('PlaylistSession[${profile.id}]: server '
        '${unreachable ? 'unreachable' : 'refused'}, '
        'catalog requests paused for ${_pauseFor.inMinutes} min');
  }

  /// Walks every VOD/series category that isn't cached yet and isn't
  /// hidden, one at a time, fetching its items in the background.
  Future<void> warmAllCategories() => _warmCategories(force: false);

  /// Re-fetches every non-hidden VOD/series category's items, including
  /// ones already cached — the "Update content" action. [stop] ends it
  /// between categories (content updates with the app closed); a stopped
  /// pass isn't a full sync. True when every category was fetched.
  Future<bool> refreshAllCategories({bool Function()? stop}) =>
      _warmCategories(force: true, stop: stop);

  /// True when this playlist hasn't had a *full* sync (every non-hidden
  /// category's items, not just category names/live channels) recently
  /// enough. [early]: due that much sooner (the closed-app job,
  /// `ContentDue.earlyFor`).
  /// How long an account the panel called not active isn't due.
  static const inactiveWait = Duration(hours: 24);

  bool needsFullSync({Duration? early}) {
    if (!isXtream && !updatesOnSchedule) return false;
    // An M3U link's interval starts the first time it is looked at; an
    // Xtream login with no time yet is due.
    final last = isXtream
        ? storage.getLastFullSyncAt(profile.id)
        : storage.m3uScheduleStart(profile.id);
    final now = DateTime.now();
    // An account the panel said isn't active: Update Content can't help
    // until the provider renews it, so not due for [inactiveWait].
    if (isXtream) {
      final inactive = storage.getXtreamInactiveAt(profile.id);
      if (inactive != null && now.difference(inactive) < inactiveWait) {
        return false;
      }
    }
    if (last == null) return true;
    if (now.add(early ?? Duration.zero).difference(last) <
        profile.syncInterval) {
      return false;
    }
    // A refused update is tried again after a while, not at every check.
    final refusal = isXtream ? null : storage.getM3uRefusal(profile.id);
    return refusal == null || !now.isBefore(refusal.nextTry(profile.syncInterval));
  }

  /// The blocking "Updating..." pass established players like TiviMate and
  /// MyTVOnline3 do a few times a week rather than on every launch. True
  /// when it ran to the end ([stop]: see [refreshAllCategories]).
  Future<bool> runFullCatalogSync({bool Function()? stop}) async {
    if (!isXtream) return false;
    GoneSeries.forget(profile.id);
    await loadFromXtream();
    if (stop?.call() ?? false) return false;
    return refreshAllCategories(stop: stop);
  }

  /// Update Content / Add Playlist's movie + show pass, for Send log
  /// (`CatalogSync:`): time downloading vs saving, summed over the
  /// categories loading side by side (uzumaki, Linux, 2026-11-22: "loading
  /// is extremely slow"; which half was it?).
  int _syncFetchMs = 0;
  int _syncSaveMs = 0;
  int _syncItems = 0;

  /// Categories that came back the same (not rewritten), and what the
  /// one-request lists did (`CatalogSync:`).
  int _syncUnchanged = 0;
  String _syncLists = '';

  /// A pass with this many categories asks for each whole list in one
  /// request ([XtreamBulkList]); fewer (a few categories missing) are asked
  /// one by one.
  static const _listMinCategories = 10;

  /// After a list failed on this server: per category for a week.
  static const _listOffFor = Duration(days: 7);

  /// Update Content's whole movie or show list ([action] `get_vod_streams` /
  /// `get_series`) in one request, or null: lists off here for now (one
  /// failed lately), stopped, or it didn't work (an error status, not a
  /// list, empty, timed out). Null = one request per category, as before.
  Future<XtreamBulkList?> _downloadList(
      XtreamApiService api, String action, bool Function() stopped) async {
    final failed = storage.getXtreamListFailedAt(profile.id);
    if (failed != null && DateTime.now().difference(failed) < _listOffFor) {
      _syncLists += ' $action=off';
      return null;
    }
    if (stopped()) return null;
    final watch = Stopwatch()..start();
    var shownMb = -1;
    try {
      final list =
          await api.downloadList(action, stop: stopped, progress: (bytes) {
        final mb = bytes >> 20;
        if (mb == shownMb) return;
        shownMb = mb;
        loadingPhase = tr('Downloading playlist... {mb} MB', {'mb': mb});
        onNotify();
      });
      _noteFetch(null);
      _syncLists += ' $action=${list.entries} in '
          '${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s '
          '(${list.bytes >> 20} MB, ${list.categories} categories)';
      if (failed != null) await storage.setXtreamListFailedAt(profile.id, null);
      return list;
    } on XtreamListStopped {
      return null;
    } on XtreamListUnavailable catch (e) {
      _syncLists += ' $action=failed(${e.reason})';
      // A full disk or no folder isn't the server's doing.
      if (!e.reason.contains('FileSystem') &&
          !e.reason.startsWith('no folder')) {
        await storage.setXtreamListFailedAt(profile.id, DateTime.now());
      }
      return null;
    } catch (e) {
      // Never the update's end: one request per category instead.
      _syncLists += ' $action=failed(${e.runtimeType})';
      return null;
    } finally {
      loadingPhase = null;
      onNotify();
    }
  }

  Future<bool> _warmCategories(
      {required bool force, bool Function()? stop}) async {
    bool stopped() => stop?.call() ?? false;
    if (isWarmingCatalog) {
      if (!force) return false;
      // Update Content / the hourly job while the launch's warm-up still
      // loads (it goes on behind a hidden app): wait for it, then update.
      // Giving up here returned at once without updating anything.
      while (isWarmingCatalog) {
        if (stopped()) return false;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }

    final api = xtreamApi;
    if (api == null) return false;

    if (force) {
      categoryFailureCounts.clear();
      _serverDownUntil = null;
    }

    try {
      final vodTodo = vodCategories
          .where((c) =>
              (force || !vodByCategoryName.containsKey(c.name)) &&
              !isHiddenIn('vod', c.name))
          .toList();
      final seriesTodo = seriesCategories
          .where((c) =>
              (force || !seriesByCategoryName.containsKey(c.name)) &&
              !isHiddenIn('series', c.name))
          .toList();
      final total = vodTodo.length + seriesTodo.length;
      final pass = Stopwatch()..start();
      _syncFetchMs = 0;
      _syncSaveMs = 0;
      _syncItems = 0;
      _syncUnchanged = 0;
      _syncLists = '';
      if (total > 0) {
        isWarmingCatalog = true;
        warmCatalogDone = 0;
        warmCatalogTotal = total;
        vodCatalogDone = 0;
        vodCatalogTotal = vodTodo.length;
        seriesCatalogDone = 0;
        seriesCatalogTotal = seriesTodo.length;
        _notifyWarmupProgress(force: true);

        // A big pass asks for each whole list in one request: 445 movie
        // categories took ~20 min one by one on the owner's Tuliprox (an
        // account with 1 connection), the whole list 5.3 s. Anything wrong
        // with a list = one request per category, as before; a category a
        // list doesn't have is asked on its own.
        final vodList = vodTodo.length >= _listMinCategories
            ? await _downloadList(api, 'get_vod_streams', stopped)
            : null;
        final seriesList = seriesTodo.length >= _listMinCategories
            ? await _downloadList(api, 'get_series', stopped)
            : null;
        // A pass that writes a lot goes without Search's indexes.
        await catalogDb.beginBulkWrite();
        try {
          final maxConcurrent = _categoryConcurrency;
          // From a list on disk: no connection used, so two at a time
          // (one decodes while the other saves) whatever the account
          // allows.
          final vodWorkers =
              vodList != null ? math.max(2, maxConcurrent) : maxConcurrent;
          final seriesWorkers =
              seriesList != null ? math.max(2, maxConcurrent) : maxConcurrent;
          var vodIndex = 0;
          Future<void> vodWorker() async {
            while ((vodList != null || !serverDown) &&
                !stopped() &&
                vodIndex < vodTodo.length) {
              final cat = vodTodo[vodIndex++];
              await _loadOneVodCategory(api, cat, force: force, list: vodList);
              vodCatalogDone++;
              warmCatalogDone++;
              _notifyWarmupProgress();
            }
          }

          var seriesIndex = 0;
          Future<void> seriesWorker() async {
            while ((seriesList != null || !serverDown) &&
                !stopped() &&
                seriesIndex < seriesTodo.length) {
              final cat = seriesTodo[seriesIndex++];
              await _loadOneSeriesCategory(api, cat,
                  force: force, list: seriesList);
              seriesCatalogDone++;
              warmCatalogDone++;
              _notifyWarmupProgress();
            }
          }

          await Future.wait([
            ...List.generate(
                vodTodo.isEmpty ? 0 : vodWorkers.clamp(1, vodTodo.length),
                (_) => vodWorker()),
            ...List.generate(
                seriesTodo.isEmpty
                    ? 0
                    : seriesWorkers.clamp(1, seriesTodo.length),
                (_) => seriesWorker()),
          ]);
          debugPrint('CatalogSync: $warmCatalogDone/$total categories, '
              '$_syncItems titles in ${(pass.elapsedMilliseconds / 1000).toStringAsFixed(1)} s '
              '(${vodWorkers.clamp(1, 3)} at a time; downloads '
              '${(_syncFetchMs / 1000).toStringAsFixed(1)} s, saves '
              '${(_syncSaveMs / 1000).toStringAsFixed(1)} s, summed; '
              'unchanged $_syncUnchanged; lists:'
              '${_syncLists.isEmpty ? ' none' : _syncLists})'
              '${serverDown ? ' server down' : ''}${stopped() ? ' stopped' : ''}');
        } finally {
          await vodList?.dispose();
          await seriesList?.dispose();
          await catalogDb.endBulkWrite();
        }
      }
      // Not a full sync when the server was down or it was stopped: try
      // again next launch.
      if (serverDown || stopped()) return false;
      await storage.setLastFullSyncAt(profile.id, DateTime.now());
      return true;
    } catch (e) {
      debugPrint('PlaylistSession[${profile.id}]: catalog warm-up failed: $e');
      return false;
    } finally {
      isWarmingCatalog = false;
      _notifyWarmupProgress(force: true);
    }
  }

  /// Fetches episodes for one series, grouped by season number.
  Future<SeriesEpisodesResult> loadSeriesEpisodes(XtreamSeries series,
      {bool plotOnly = false}) async {
    if (!isXtream && m3uCatalogInDb) {
      // An M3U show: its episode lines, grouped by M3uImport.
      final episodes = plotOnly
          ? <int, List<Channel>>{}
          : await catalogDb.getM3uEpisodes(profile.id, series.seriesId);
      for (final list in episodes.values) {
        for (final channel in list) {
          channel.isFavorite = favoriteIds().contains(channel.id);
          channel.seriesId = series.seriesId;
          channel.seriesName = series.name;
          channel.seriesCoverUrl = series.coverUrl;
        }
      }
      return (episodes: episodes, plot: null, details: null);
    }
    final api = xtreamApi;
    if (api == null) {
      return (episodes: <int, List<Channel>>{}, plot: null, details: null);
    }
    final result = await api.getSeriesEpisodes(series.seriesId, series.name,
        plotOnly: plotOnly);
    _noteFetch(null);
    for (final list in result.episodes.values) {
      for (final channel in list) {
        channel.isFavorite = favoriteIds().contains(channel.id);
        channel.epgIdOverride = epgIdOverrides[channel.rawId];
        channel.seriesId = series.seriesId;
        channel.seriesName = series.name;
        channel.seriesCoverUrl = series.coverUrl;
      }
    }
    return result;
  }

  /// Movie plot/description — [rawStreamId] is `Channel.rawId` with its
  /// `xt_vod_` prefix already stripped by the caller (`PlaylistManager
  /// .getVodDescription`).
  Future<String?> getVodDescription(String rawStreamId) async {
    final api = xtreamApi;
    if (api == null) return null;
    return api.getVodDescription(rawStreamId);
  }

  /// [getVodDescription] plus the provider's HD poster/backdrop from the
  /// same `get_vod_info` response.
  Future<VodDetails> getVodInfo(String rawStreamId) async {
    final api = xtreamApi;
    if (api == null) return VodDetails.empty;
    return api.getVodInfo(rawStreamId);
  }

  /// Playlist editor (Groups > Movies / TV Shows, Group Management's "Use
  /// your phone"): the order of the [type] ('vod' / 'series') categories
  /// and which of them are hidden; other types' hidden titles are kept.
  /// [loadNewlyShown] false = a category shown again waits for the next
  /// catalog load (Add Playlist's "Choose groups first" downloads after
  /// Confirm). 'tv' = [setTvGroupLayout].
  Future<void> setGroupLayout(String type,
      {List<String>? order,
      Set<String>? hidden,
      bool loadNewlyShown = true}) async {
    if (type == 'tv') return setTvGroupLayout(order: order, hidden: hidden);
    final titles = {
      for (final g
          in type == 'vod' ? _providerVodGroups : _providerSeriesGroups)
        g.title
    };
    if (order != null) {
      final kept = [
        for (final t in order)
          if (titles.contains(t)) t
      ];
      groupOrder[type] = kept;
      await storage.setGroupOrder(profile.id, type, kept);
    }
    final shownAgain = <String>[];
    if (hidden != null && !isRestrictedViewer()) {
      for (final t in titles) {
        if (isSavedHiddenIn(type, t) && !hidden.contains(t)) shownAgain.add(t);
      }
      final keys = {for (final t in titles) GroupHides.key(type, t)};
      hiddenGroups = {
        ..._savedHidden.where((k) => !keys.contains(k)),
        for (final t in hidden.where(titles.contains)) GroupHides.key(type, t),
      };
      await storage.setHiddenGroups(
          profile.id, GroupHides.forSaving(_savedHidden));
    }
    onNotify();
    if (loadNewlyShown) {
      for (final t in shownAgain) {
        unawaited(_loadIfNewlyShown(t, type));
      }
    }
  }

  /// Applies [groupOrder] for [type]: titles the user has ordered come
  /// first in that order, anything not in it yet (e.g. a category the
  /// provider added since) follows in provider order.
  List<M3uGroup> _ordered(String type, List<M3uGroup> groups) {
    final order = groupOrder[type];
    if (order == null || order.isEmpty) return groups;
    final byTitle = <String, List<M3uGroup>>{};
    for (final g in groups) {
      (byTitle[g.title] ??= []).add(g);
    }
    final result = <M3uGroup>[];
    for (final title in order) {
      final matches = byTitle.remove(title);
      if (matches != null) result.addAll(matches);
    }
    for (final g in groups) {
      if (byTitle.containsKey(g.title)) result.add(g);
    }
    return result;
  }

  /// Moves [title] by [delta] places among the *visible* (non-hidden)
  /// groups of [type] — a hidden neighbour in between would otherwise make
  /// a press look like it did nothing. Clamped to the ends, so a big
  /// negative delta means "move to top". Returns the new visible index, or
  /// null if [title] isn't a visible group of [type]. [shown], when given,
  /// is the exact list of titles on screen (the Movies/TV Shows rail also
  /// leaves out categories that haven't loaded anything yet) and is used
  /// as the "visible" list instead.
  /// Every [type] ('tv' / 'vod' / 'series') group title in the order the
  /// tab lists them, hidden ones included: the list [moveGroup] and
  /// [setGroupLayout] save.
  List<String> groupTitlesInOrder(String type) => switch (type) {
        'tv' => tvGroups,
        'vod' => vodGroups,
        _ => seriesGroups,
      }
          .map((g) => g.title)
          .toSet()
          .toList();

  Future<int?> moveGroup(String type, String title, int delta,
      {List<String>? shown}) async {
    final all = switch (type) {
      'tv' => tvGroups,
      'vod' => vodGroups,
      _ => seriesGroups,
    }
        .map((g) => g.title)
        .toSet()
        .toList();
    // Order always comes from [all] (the current saved order); [shown] only
    // decides membership, so a stale copy from a quick double-press is fine.
    final shownSet = shown?.toSet();
    final visible = all
        .where((t) =>
            shownSet != null ? shownSet.contains(t) : !isHiddenIn(type, t))
        .toList();
    final from = visible.indexOf(title);
    if (from < 0) return null;
    final to = (from + delta).clamp(0, visible.length - 1);
    if (to == from) return from;
    final anchor = visible[to];
    all.remove(title);
    final anchorIndex = all.indexOf(anchor);
    all.insert(delta < 0 ? anchorIndex : anchorIndex + 1, title);
    groupOrder[type] = all;
    await storage.setGroupOrder(profile.id, type, all);
    onNotify();
    return to;
  }

  List<M3uGroup> get tvGroups {
    final groups = _ordered('tv', _providerTvGroups);
    if (mergeHiddenGroups.isEmpty) return groups;
    return [
      for (final g in groups)
        mergeHiddenGroups.contains(g.title) && !g.isHidden
            ? M3uGroup(
                title: g.title,
                playlistId: g.playlistId,
                channels: g.channels,
                isHidden: true)
            : g
    ];
  }

  /// Playlist editor group renames / merges ([PlaylistEdits.groupNames]):
  /// the provider's groups under their shown titles, merged groups at the
  /// first one's place.
  List<M3uGroup> get _providerTvGroups {
    final groups = _sourceTvGroups;
    if (!edits.renamesGroups) return groups;
    final byTitle = <String, M3uGroup>{};
    for (final g in groups) {
      final title = edits.groupTitle(g.title);
      final prev = byTitle[title];
      byTitle[title] = M3uGroup(
        title: title,
        playlistId: profile.id,
        channels: prev == null ? g.channels : [...prev.channels, ...g.channels],
        isHidden: hiddenGroups.contains(title),
      );
    }
    return byTitle.values.toList();
  }

  /// The provider's live group titles, before editor renames.
  List<String> get sourceTvGroupTitles =>
      [for (final g in _sourceTvGroups) g.title];

  List<M3uGroup> get _sourceTvGroups {
    if (isXtream) {
      // No category list (not cached, and the provider refusing a fresh
      // one: Trex 403 on the owner's home IP, 2026-11-02) but channels
      // are there: build the groups from the channels' own group names,
      // in provider order, instead of an empty groups column.
      if (liveCategories.isEmpty && liveChannels.isNotEmpty) {
        final titles = <String>{for (final c in liveChannels) c.group};
        return [
          for (final t in titles)
            if (t.isNotEmpty)
              M3uGroup(
                title: t,
                playlistId: profile.id,
                channels: const [],
                isHidden: hiddenGroups.contains(t),
              )
        ];
      }
      return liveCategories
          .map((c) => M3uGroup(
                title: c.name,
                playlistId: profile.id,
                channels: const [],
                isHidden: hiddenGroups.contains(c.name),
              ))
          .toList();
    }
    return _m3uGroupsOf('tv');
  }

  List<M3uGroup> get vodGroups => _ordered('vod', _providerVodGroups);

  List<M3uGroup> get _providerVodGroups {
    if (catalogInDb) {
      return vodCategories
          .map((c) => M3uGroup(
                title: c.name,
                playlistId: profile.id,
                channels: vodByCategoryName[c.name] ?? const [],
                isHidden: isHiddenIn('vod', c.name),
                type: 'vod',
                label: edits.categoryLabel('vod', c.name),
              ))
          .toList();
    }
    return _m3uGroupsOf('vod');
  }

  List<M3uGroup> get seriesGroups => _ordered('series', _providerSeriesGroups);

  List<M3uGroup> get _providerSeriesGroups {
    if (catalogInDb) {
      return seriesCategories
          .map((c) => M3uGroup(
                title: c.name,
                playlistId: profile.id,
                channels: const [],
                isHidden: isHiddenIn('series', c.name),
                type: 'series',
                label: edits.categoryLabel('series', c.name),
              ))
          .toList();
    }
    return _m3uGroupsOf('series');
  }

  List<Channel> visibleChannels(
      {String? groupTitle, required String category}) {
    // A group locked with the PIN: nothing, even asked for by name, until
    // the PIN opens it (its groups column row asks).
    if (groupTitle != null && isGroupLockedNow(groupTitle)) return const [];
    // Movies of an M3U list in the catalog database read like Xtream's;
    // its shows are [visibleSeries], its live channels the M3U path below.
    if (m3uCatalogInDb && category == 'vod') return _vodRows(groupTitle);
    if (m3uCatalogInDb && category == 'series') return const [];
    if (isXtream) {
      switch (category) {
        case 'tv':
          final list = groupTitle != null
              ? _orderedChannels(groupTitle, _liveChannelsOfGroup(groupTitle))
              : liveChannels
                  .where((c) => !hiddenGroups.contains(liveGroupOf(c)));
          // Applied even when a specific group was asked for (unlike
          // hiddenGroups above) — a hidden channel is usually a
          // duplicate *within* an otherwise-wanted group, so hiding the
          // whole group isn't the option the user actually wants.
          return list.where((c) => !isLiveHidden(c.rawId)).toList();
        case 'vod':
          return _vodRows(groupTitle);
        default:
          return const [];
      }
    }

    if (groupTitle != null) {
      final inGroup = _m3uGroupEntries(groupTitle, category).where(
          (c) => (category == 'tv' ? liveGroupOf(c) : c.group) == groupTitle);
      final list =
          category == 'tv' ? _orderedChannels(groupTitle, inGroup) : inGroup;
      return (category == 'tv'
              ? list.where((c) => !isLiveHidden(c.rawId))
              : list)
          .toList();
    }
    return m3uEntriesOf(category)
        .where((c) =>
            !isHiddenIn(
                category, category == 'tv' ? liveGroupOf(c) : c.group) &&
            (category != 'tv' || !isLiveHidden(c.rawId)))
        .toList();
  }

  /// Movies loaded from [catalogDb]: one category's, or every shown one's.
  List<Channel> _vodRows(String? groupTitle) => groupTitle != null
      ? (vodByCategoryName[groupTitle] ?? const [])
      : vodByCategoryName.entries
          .where((e) => !isHiddenIn('vod', e.key))
          .expand((e) => e.value)
          .toList();

  /// The entries that can be in [groupTitle]: its own `group-title` bucket
  /// instead of every entry (a scan of 320k per group, each Movies row and
  /// live group after every notify). A live group can also gain channels
  /// from an editor rename (same title from another group) or an own-group
  /// move, which keep every live entry. Moves only go to own groups, whose
  /// names never equal a provider group's, so a provider group gains none
  /// here; what the editor moved or copied into a provider group is added
  /// by `PlaylistManager._withPlaced`.
  Iterable<Channel> _m3uGroupEntries(String groupTitle, String category) {
    final bucket = _m3uList.groupsOf[category]?[groupTitle];
    if (category != 'tv') return bucket ?? const [];
    if (bucket == null || edits.renamesGroups) {
      return m3uEntriesOf('tv');
    }
    return bucket;
  }

  /// The live channels [visibleChannels] leaves out (hidden groups and
  /// channels): Sports Trak says when a game is only on one of them.
  /// [groups] false: only the channels hidden one by one (Sports Trak
  /// searching hidden groups).
  List<Channel> hiddenLiveChannels({bool groups = true}) {
    final live = isXtream ? liveChannels : m3uEntriesOf('tv');
    return live
        .where((c) =>
            (groups && hiddenGroups.contains(liveGroupOf(c))) ||
            isLiveHidden(c.rawId))
        .toList();
  }

  /// The live channels of the hidden groups, minus channels hidden one by
  /// one and merge duplicates: Sports Trak > Find games in hidden groups.
  List<Channel> liveChannelsOfHiddenGroups() {
    if (_savedHidden.isEmpty) return const [];
    return allLiveChannels
        .where((c) =>
            _savedHidden.contains(liveGroupOf(c)) &&
            !isLiveHidden(c.rawId) &&
            !isChannelLockedNow(c))
        .toList();
  }

  /// Applies [channelOrder] for [groupTitle] — same rule as [_ordered]:
  /// ordered rawIds first, channels the provider added since follow in
  /// provider order.
  Iterable<Channel> _orderedChannels(
      String groupTitle, Iterable<Channel> inGroup) {
    final order = channelOrder[groupTitle];
    if (order == null || order.isEmpty) return inGroup;
    final byRawId = {for (final c in inGroup) c.rawId: c};
    return [
      for (final rawId in order)
        if (byRawId.remove(rawId) case final c?) c,
      ...inGroup.where((c) => byRawId.containsKey(c.rawId)),
    ];
  }

  /// Moves the live channel [rawId] by [delta] places among [groupTitle]'s
  /// visible channels (a hidden one in between would make a press look
  /// like it did nothing), clamped to the ends. Returns the new visible
  /// index, or null if it isn't a visible channel of that group.
  Future<int?> moveChannel(String groupTitle, String rawId, int delta) async {
    final source = isXtream ? liveChannels : channels;
    final all = _orderedChannels(
            groupTitle, source.where((c) => liveGroupOf(c) == groupTitle))
        .map((c) => c.rawId)
        .toList();
    final visible = all.where((id) => !isLiveHidden(id)).toList();
    final from = visible.indexOf(rawId);
    if (from < 0) return null;
    final to = (from + delta).clamp(0, visible.length - 1);
    if (to == from) return from;
    final anchor = visible[to];
    all.remove(rawId);
    final anchorIndex = all.indexOf(anchor);
    all.insert(delta < 0 ? anchorIndex : anchorIndex + 1, rawId);
    channelOrder[groupTitle] = all;
    channelOrderVersion++;
    await storage.setChannelOrder(profile.id, channelOrder);
    onNotify();
    return to;
  }

  /// The playlist editor's channel order for [groupTitle]: [rawIds] first,
  /// the group's other channels (hidden ones too) after them in their
  /// current order.
  Future<void> setChannelOrder(String groupTitle, List<String> rawIds) async {
    final source = isXtream ? liveChannels : channels;
    final current = _orderedChannels(
            groupTitle, source.where((c) => liveGroupOf(c) == groupTitle))
        .map((c) => c.rawId)
        .toList();
    final inGroup = current.toSet();
    final first = <String>[
      for (final id in rawIds.toSet())
        if (inGroup.contains(id)) id,
    ];
    final firstSet = first.toSet();
    channelOrder[groupTitle] = [
      ...first,
      ...current.where((id) => !firstSet.contains(id)),
    ];
    channelOrderVersion++;
    await storage.setChannelOrder(profile.id, channelOrder);
    onNotify();
  }

  /// A live channel's group as shown: the viewer's own group it was moved
  /// into, else the provider's.
  String liveGroupOf(Channel c) =>
      myGroupOf?.call(c) ?? edits.groupTitle(c.group);

  /// Set by the manager: changes whenever a live channel's group can change
  /// (own groups, moves, viewer, edits; `PlaylistManager
  /// ._liveCountsSignature`). Keys [_liveChannelsOfGroup]'s index.
  int Function()? liveGroupsToken;
  Map<String, List<Channel>>? _liveByGroup;
  int? _liveByGroupToken;

  /// [_liveChannelsOfGroup] for the manager (Favourites' favourited
  /// groups). Xtream lists only: an M3U playlist's live entries aren't in
  /// [liveChannels].
  List<Channel> liveChannelsInGroup(String groupTitle) =>
      _liveChannelsOfGroup(groupTitle);

  /// [liveChannels] in [groupTitle] ([liveGroupOf]), playlist order, from an
  /// index built once per [liveGroupsToken]: a group used to scan all ~27k
  /// channels of each playlist (~120-320 ms per group change on the
  /// Homatics, owner 2026-11-18).
  List<Channel> _liveChannelsOfGroup(String groupTitle) {
    final token = Object.hash(identityHashCode(liveChannels),
        liveChannels.length, identityHashCode(edits), liveGroupsToken?.call());
    var index = _liveByGroup;
    if (index == null || _liveByGroupToken != token) {
      final sw = Stopwatch()..start();
      index = <String, List<Channel>>{};
      for (final c in liveChannels) {
        (index[liveGroupOf(c)] ??= <Channel>[]).add(c);
      }
      PerfDiagnostics.part('groupIndex', sw.elapsedMicroseconds);
      _liveByGroup = index;
      _liveByGroupToken = token;
    }
    return index[groupTitle] ?? const <Channel>[];
  }

  /// Hides (or shows) many channels with one save (Select… > Hide these
  /// channels). Returns how many changed.
  Future<int> setChannelsHidden(Iterable<String> rawIds, bool hidden) async {
    var changed = 0;
    for (final id in rawIds) {
      if (hidden ? hiddenChannels.add(id) : hiddenChannels.remove(id)) {
        changed++;
      }
    }
    if (changed == 0) return 0;
    await storage.setHiddenChannels(profile.id, hiddenChannels);
    onNotify();
    return changed;
  }

  Future<void> toggleChannelHidden(String rawId) async {
    if (hiddenChannels.contains(rawId)) {
      hiddenChannels.remove(rawId);
    } else {
      hiddenChannels.add(rawId);
    }
    await storage.setHiddenChannels(profile.id, hiddenChannels);
    onNotify();
  }

  /// [epgId] null clears the override (back to this channel's own rawId).
  /// Patches every already-loaded `Channel` with this [rawId] in place
  /// (both `channels` and `liveChannels` — one of them is always empty
  /// depending on mode, so this is safe to run unconditionally on both
  /// rather than needing to know which mode this session is in) rather
  /// than requiring a full reload for the change to show up anywhere.
  /// [isAuto] marks this as "Auto-Pair Channels"' own doing rather than a
  /// manual pick — see [autoPairedEpgOverrides]'s doc comment. A manual
  /// call (the ordinary picker screen's own default) always clears that
  /// mark, whether it's setting a fresh value or clearing one outright —
  /// either way this rawId is no longer "just an auto guess" once a
  /// person has looked at it.
  Future<void> setEpgIdOverride(String rawId, String? epgId,
      {bool isAuto = false}) async {
    if (epgId == null || epgId.isEmpty) {
      epgIdOverrides.remove(rawId);
    } else {
      epgIdOverrides[rawId] = epgId;
    }
    if (isAuto && epgId != null && epgId.isNotEmpty) {
      autoPairedEpgOverrides.add(rawId);
    } else {
      autoPairedEpgOverrides.remove(rawId);
    }
    await storage.setEpgIdOverrides(profile.id, epgIdOverrides);
    await storage.setAutoPairedEpgOverrides(profile.id, autoPairedEpgOverrides);
    for (final channel in channels) {
      if (channel.rawId == rawId) channel.epgIdOverride = epgIdOverrides[rawId];
    }
    for (final channel in liveChannels) {
      if (channel.rawId == rawId) channel.epgIdOverride = epgIdOverrides[rawId];
    }
    guideLinksVersion++;
    onNotify();
  }

  /// See [setChannelLinksBulk]'s doc comment — same fix, for EPG
  /// assignments instead of cross-playlist links. Also patches every
  /// affected `Channel.epgIdOverride` in one pass over each list (not
  /// once per entry in [newOverrides] — the same quadratic trap
  /// [setChannelLinksBulk] describes applies here just as much, since
  /// [setEpgIdOverride] above re-scans the *entire* channel list on
  /// every single call).
  Future<void> setEpgIdOverridesBulk(Map<String, String> newOverrides) async {
    if (newOverrides.isEmpty) return;
    epgIdOverrides.addAll(newOverrides);
    autoPairedEpgOverrides.addAll(newOverrides.keys);
    await storage.setEpgIdOverrides(profile.id, epgIdOverrides);
    await storage.setAutoPairedEpgOverrides(profile.id, autoPairedEpgOverrides);
    for (final channel in channels) {
      final id = newOverrides[channel.rawId];
      if (id != null) channel.epgIdOverride = id;
    }
    for (final channel in liveChannels) {
      final id = newOverrides[channel.rawId];
      if (id != null) channel.epgIdOverride = id;
    }
    guideLinksVersion++;
    onNotify();
  }

  /// Sets (a value, marked automatic like [setEpgIdOverridesBulk]) or clears
  /// (null) many guide links with one write: the AI's EPG matching unlink
  /// and undo. [isAuto] false = picked by hand (the editor's Link guide for
  /// several ticked channels): Unpair Channels leaves them alone.
  Future<void> restoreEpgIdOverrides(Map<String, String?> values,
      {bool isAuto = true}) async {
    if (values.isEmpty) return;
    for (final e in values.entries) {
      final id = e.value;
      if (id == null || id.isEmpty) {
        epgIdOverrides.remove(e.key);
        autoPairedEpgOverrides.remove(e.key);
      } else {
        epgIdOverrides[e.key] = id;
        if (isAuto) {
          autoPairedEpgOverrides.add(e.key);
        } else {
          autoPairedEpgOverrides.remove(e.key);
        }
      }
    }
    await storage.setEpgIdOverrides(profile.id, epgIdOverrides);
    await storage.setAutoPairedEpgOverrides(profile.id, autoPairedEpgOverrides);
    for (final channel in [...channels, ...liveChannels]) {
      if (values.containsKey(channel.rawId)) {
        channel.epgIdOverride = epgIdOverrides[channel.rawId];
      }
    }
    guideLinksVersion++;
    onNotify();
  }

  /// [link] null clears it. No per-`Channel` field to patch afterward —
  /// see [channelLinks]'s own doc comment for why this is simpler than
  /// [setEpgIdOverride] just above it. [isAuto]: see that same method's
  /// own doc comment.
  Future<void> setChannelLink(String rawId, ChannelLink? link,
      {bool isAuto = false}) async {
    if (link == null) {
      channelLinks.remove(rawId);
    } else {
      channelLinks[rawId] = link;
    }
    if (isAuto && link != null) {
      autoPairedChannelLinks.add(rawId);
    } else {
      autoPairedChannelLinks.remove(rawId);
    }
    await storage.setChannelLinks(profile.id, channelLinks);
    await storage.setAutoPairedChannelLinks(profile.id, autoPairedChannelLinks);
    onNotify();
  }

  /// "Auto-Pair Channels"' own way of applying many links at once — see
  /// [PlaylistManager.autoPairChannelLinks]. [setChannelLink] above is
  /// exactly right for a single manual pick, but was also (wrongly) being
  /// called once per match from that bulk pass: each call there does a
  /// full disk write of the *entire* accumulated map, an O(size) cost
  /// that grows with every match added — reported directly as "still
  /// running after 5 minutes" against a catalog with a few thousand
  /// channels. This does the same update, but writes to disk and patches
  /// every affected `Channel` exactly once, regardless of how many
  /// [newLinks] there are.
  Future<void> setChannelLinksBulk(Map<String, ChannelLink> newLinks) async {
    if (newLinks.isEmpty) return;
    channelLinks.addAll(newLinks);
    autoPairedChannelLinks.addAll(newLinks.keys);
    await storage.setChannelLinks(profile.id, channelLinks);
    await storage.setAutoPairedChannelLinks(profile.id, autoPairedChannelLinks);
    onNotify();
  }

  List<XtreamSeries> visibleSeries(String? categoryName) {
    // A category locked with the PIN: nothing until it is opened.
    if (categoryName != null && isGroupLockedNow(categoryName)) {
      return const [];
    }
    if (categoryName != null) {
      return GoneSeries.without(
          seriesByCategoryName[categoryName] ?? const [], (s) => s.id);
    }
    return GoneSeries.without(
        seriesByCategoryName.entries
            .where((e) => !isHiddenIn('series', e.key))
            .expand((e) => e.value)
            .toList(),
        (s) => s.id);
  }

  /// Hold OK > Colour…: [colorId] null = no colour.
  Future<void> setGroupColor(String title, String? colorId) =>
      setGroupColorMany([title], colorId);

  /// [setGroupColor] for several groups at once (Colour… > Select more
  /// groups, Vesper AI): one save, one redraw.
  Future<void> setGroupColorMany(
      Iterable<String> titles, String? colorId) async {
    final next = {...groupColors};
    for (final title in titles) {
      if (colorId == null) {
        next.remove(title);
      } else {
        next[title] = colorId;
      }
    }
    groupColors = next;
    await storage.setGroupColors(profile.id, next);
    onNotify();
  }

  Future<void> setGroupFavorited(String title, bool favorited) async {
    if (favorited) {
      favoritedGroups.add(title);
    } else {
      favoritedGroups.remove(title);
    }
    await storage.setFavoritedGroups(profile.id, favoritedGroups);
    onNotify();
  }

  /// [type]: the tab the group is on ('tv', 'vod', 'series'): a Movies /
  /// TV Shows category hides on its own tab only ([GroupHides]).
  Future<void> toggleGroupHidden(String groupTitle,
      {String type = 'tv'}) async {
    final hidden = !isSavedHiddenIn(type, groupTitle);
    await _applyGroupHiddenChange([groupTitle], hidden, type: type);
    onNotify();
  }

  Future<void> setGroupHidden(String groupTitle, bool hidden,
      {String type = 'tv', bool loadImmediately = true}) async {
    await _applyGroupHiddenChange([groupTitle], hidden, type: type);
    onNotify();
    if (!hidden && loadImmediately) {
      unawaited(_loadIfNewlyShown(groupTitle, type));
    }
  }

  Future<void> setGroupsHidden(Iterable<String> groupTitles, bool hidden,
      {String type = 'tv', bool loadImmediately = true}) async {
    await _applyGroupHiddenChange(groupTitles, hidden, type: type);
    onNotify();
    if (!hidden && loadImmediately) {
      for (final title in groupTitles) {
        unawaited(_loadIfNewlyShown(title, type));
      }
    }
  }

  Future<void> _loadIfNewlyShown(String groupTitle, [String? type]) async {
    if (!isXtream) return;
    if (type != 'series' && vodCategoryIdByName.containsKey(groupTitle)) {
      await ensureCategoryLoaded(groupTitle, 'vod');
    } else if (type != 'vod' &&
        seriesCategoryIdByName.containsKey(groupTitle)) {
      await ensureCategoryLoaded(groupTitle, 'series');
    }
  }
}

// Top-level — required by `compute`, which runs this on a separate isolate
// with no access to instance state.
/// The ids the editor layer names, as last loaded / saved (copies: the
/// layer is often changed in place before [PlaylistSession.saveEdits]).
class _EditsIds {
  _EditsIds.of(PlaylistEdits e)
      : names = Map.of(e.names),
        logos = Map.of(e.logos),
        numbers = Map.of(e.numbers),
        hidden = Set.of(e.hidden),
        shown = Set.of(e.shown),
        fallbacks = {
          for (final f in e.fallbacks.entries) f.key: List.of(f.value)
        };

  final Map<String, String> names, logos;
  final Map<String, int> numbers;
  final Set<String> hidden, shown;
  final Map<String, List<String>> fallbacks;

  /// What [next] changes from these, as composite ids: rawIds (with
  /// [prefix]) whose name, logo, hide, always-shown or backups changed, and
  /// the channels newly named as a backup (any playlist's).
  Set<String> touched(PlaylistEdits next, String prefix) {
    final raw = <String>{};
    for (final pair in [(names, next.names), (logos, next.logos)]) {
      for (final k in {...pair.$1.keys, ...pair.$2.keys}) {
        if (pair.$1[k] != pair.$2[k]) raw.add(k);
      }
    }
    for (final k in {...numbers.keys, ...next.numbers.keys}) {
      if (numbers[k] != next.numbers[k]) raw.add(k);
    }
    for (final pair in [(hidden, next.hidden), (shown, next.shown)]) {
      raw
        ..addAll(pair.$1.difference(pair.$2))
        ..addAll(pair.$2.difference(pair.$1));
    }
    final ids = <String>{};
    for (final k in {...fallbacks.keys, ...next.fallbacks.keys}) {
      final a = fallbacks[k] ?? const <String>[];
      final b = next.fallbacks[k] ?? const <String>[];
      if (a.length != b.length ||
          [for (var i = 0; i < a.length; i++) a[i] != b[i]].any((x) => x)) {
        raw.add(k);
      }
      for (final id in b) {
        if (!a.contains(id)) ids.add(id);
      }
    }
    return {for (final r in raw) '$prefix$r', ...ids};
  }
}

class _XtreamCategoriesRaw {
  const _XtreamCategoriesRaw({
    required this.liveCatRaw,
    required this.vodCatRaw,
    required this.seriesCatRaw,
  });
  final String liveCatRaw;
  final String vodCatRaw;
  final String seriesCatRaw;
}

class _XtreamCategoriesDecoded {
  const _XtreamCategoriesDecoded({
    required this.liveCategories,
    required this.vodCategories,
    required this.seriesCategories,
  });
  final List<XtreamCategory> liveCategories;
  final List<XtreamCategory> vodCategories;
  final List<XtreamCategory> seriesCategories;
}

_XtreamCategoriesDecoded _decodeXtreamCategoriesBatch(
    _XtreamCategoriesRaw raw) {
  final liveCategories = (jsonDecode(raw.liveCatRaw) as List)
      .map((e) => XtreamCategory.fromJson(e as Map<String, dynamic>))
      .toList();
  final vodCategories = (jsonDecode(raw.vodCatRaw) as List)
      .map((e) => XtreamCategory.fromJson(e as Map<String, dynamic>))
      .toList();
  final seriesCategories = (jsonDecode(raw.seriesCatRaw) as List)
      .map((e) => XtreamCategory.fromJson(e as Map<String, dynamic>))
      .toList();
  return _XtreamCategoriesDecoded(
    liveCategories: liveCategories,
    vodCategories: vodCategories,
    seriesCategories: seriesCategories,
  );
}

/// Isolate entry point: reads a cached channel list straight from disk, so
/// the file read and its UTF-8 decode happen off the main thread as well as
/// the JSON parse. See StorageService.cacheFilePath for why that matters.
List<Channel> _readM3uChannelsFile(String path) =>
    _readChannelsFile(path).map(M3uParser.withCatalogType).toList();

Map<String, int> _readFirstSeen(String path) => {
      for (final e
          in (jsonDecode(File(path).readAsStringSync()) as Map).entries)
        if (e.value is int) e.key as String: e.value as int
    };

String _encodeFirstSeen(Map<String, int> seen) => jsonEncode(seen);

/// [_readChannelsFile], then the playlist editor layer ([PlaylistEdits.apply]
/// with the saved edits JSON: it stamps names and logos on the channels and
/// says which it hides) and every shown name's [channelCopyKey], for
/// Combine playlists. All of it here: on the main thread it froze a
/// Homatics for 5.5 s with a 57k-channel list, and a key press then made
/// Android close the app as not responding (LOG-PJTTML, 2026-11-19).
({List<Channel> channels, Set<String> hidden, Map<String, String> keys})
    _readLiveChannelsFile(
        (String, String, List<String>, Map<String, String>) args) {
  final (path, editsJson, hiddenGroups, moved) = args;
  final channels = _readChannelsFile(path);
  final edits = PlaylistEdits.decode(editsJson);
  final hidden = edits.apply(channels,
      inHiddenGroup: liveCopiesInHiddenGroup(edits, hiddenGroups.toSet(), moved));
  return (
    channels: channels,
    hidden: hidden,
    keys: channelCopyKeysOf(channels.map((c) => c.name)),
  );
}

/// The isolate's [PlaylistSession._inHiddenGroup]: [hidden] holds the live
/// groups the viewer hid (by title: `GroupHides.key('tv', t)` is the title),
/// [moved] the channels moved to another group.
@visibleForTesting
bool Function(Channel c) liveCopiesInHiddenGroup(
        PlaylistEdits edits, Set<String> hidden, Map<String, String> moved) =>
    (c) => hidden.contains(moved[c.id] ?? edits.groupTitle(c.group));

/// Also makes the ids unique here, on the isolate: on the main thread that
/// pass over a big list cost a visible stall right after the splash (the
/// caller's own pass is then a no-op, see Channel.withUniqueIds).
List<Channel> _readChannelsFile(String path) => Channel.withUniqueIds(
    _decodeLiveChannelsBatch(File(path).readAsStringSync()));

List<Channel> _decodeLiveChannelsBatch(String raw) => (jsonDecode(raw) as List)
    .map((e) => Channel.fromJson(e as Map<String, dynamic>))
    .toList();

/// Off the main isolate, matching the read-side decode path above and
/// `XtreamApiService._getJson`'s own `compute(_decodeJsonBody, ...)`.
/// Reported directly, live: a large account's live-channel cache write
/// (confirmed on one real test account: 28,388 channels) froze the UI
/// thread long enough that the Add Playlist status box appeared to
/// "flash and go blank" for several real seconds — traced via timestamped
/// logging to a gap between `getLiveStreams()` returning (already
/// isolate-backgrounded) and the next status update, which is exactly
/// where the un-computed `jsonEncode(...)` for this cache write sat,
/// synchronously serializing the whole list on the UI isolate before the
/// file write itself could even start.
String _encodeJsonList(List<Map<String, dynamic>> maps) => jsonEncode(maps);

/// Just the hostname for status messages — a full `http://host:8080` in
/// "Connecting to ..." reads as noise on a TV across the room.
String _hostLabel(String server) {
  final host = Uri.tryParse(server)?.host ?? '';
  return host.isEmpty ? server : host;
}

/// True when a server answered and turned the *account* away, as opposed
/// to not answering at all. See `PlaylistSession._connectWithFallback`
/// for why those two cases can't be treated the same way: matched on
/// `XtreamApiService.authenticate`'s own thrown messages, which are the
/// only place these two states are distinguishable by the time they
/// reach here.
bool _isAccountRejection(Object error) {
  final text = error.toString().toLowerCase();
  return text.contains('invalid xtream username') ||
      text.contains('account is not active');
}

/// A kids profile's hidden groups: every group its allowlist doesn't
/// name, whether or not this playlist lists that group. It used to be
/// "the groups this playlist lists, minus the allowed ones", so anything
/// unlisted counted as shown: movies left in the catalog under a category
/// the provider renamed or dropped, channels whose category the provider
/// doesn't list (Uncategorized), a group renamed in the editor, and every
/// group before the list had loaded. Global search found them on a kids
/// profile (Discord, 2026-11-23). Iterating gives the listed groups that
/// are hidden (signatures, counts); add / remove go through the allowlist
/// ([PlaylistSession._applyGroupHiddenChange]), never here.
///
/// A group named as adult ([isAdultGroupName]: XXX, Adult, Porn, 18+) stays
/// hidden even when allowed: a parent pressed Show All, hid the adult group
/// on the TV tab, and search still found the adult movies, which sit in
/// their own Movies / TV Shows groups (Discord, LOG-GT8TZG, 2026-11-24).
/// Lock entries (provider titles, category names) and the names the TV
/// shows them by, kept while neither the entries nor the edits change.
class _LockTitles {
  Set<String>? _entries;
  PlaylistEdits? _edits;
  Set<String> _titles = const {};

  Set<String> of(Set<String> entries, PlaylistEdits edits) {
    if (identical(entries, _entries) && identical(edits, _edits)) {
      return _titles;
    }
    _entries = entries;
    _edits = edits;
    return _titles = {
      ...entries,
      if (edits.renamesGroups)
        for (final e in entries) edits.groupTitle(e),
    };
  }
}

/// [PlaylistSession.hiddenGroups] while a group is locked: the saved hidden
/// set plus [PlaylistSession.lockedNowTitles]. Adding or removing changes
/// the saved set (a hide), never a lock.
class _HiddenAndLocked extends SetBase<String> {
  _HiddenAndLocked(this._session, this._saved);

  final PlaylistSession _session;
  final Set<String> _saved;

  Set<String> get _locked => _session.lockedNowTitles;

  @override
  bool contains(Object? element) =>
      _saved.contains(element) || _locked.contains(element);

  @override
  bool add(String value) => _saved.add(value);

  @override
  bool remove(Object? value) => _saved.remove(value);

  @override
  String? lookup(Object? element) =>
      contains(element) ? element as String : null;

  @override
  Iterator<String> get iterator => toSet().iterator;

  @override
  int get length => toSet().length;

  @override
  Set<String> toSet() => {..._saved, ..._locked};
}

class _KidsHiddenGroups extends SetBase<String> {
  _KidsHiddenGroups(this._session, Set<String> allowed)
      : _allowed = {
          for (final g in allowed)
            if (!isAdultGroupName(g)) g
        } {
    _known = _session._allKnownGroupTitles();
    _hidden = {
      for (final t in _known)
        if (contains(t)) t
    };
  }

  final PlaylistSession _session;
  final Set<String> _allowed;
  late final Set<String> _known;
  late final Set<String> _hidden;

  PlaylistEdits? _editsSeen;
  Set<String> _allowedRenamed = const {};

  /// An allowed group shown under its editor name (the TV and search use
  /// that title). A save replaces [PlaylistSession.edits].
  bool _allowedUnderEditorName(String title) {
    final edits = _session.edits;
    if (!identical(edits, _editsSeen)) {
      _editsSeen = edits;
      _allowedRenamed = !edits.renamesGroups
          ? const {}
          : {for (final g in _allowed) edits.groupTitle(g)};
    }
    return _allowedRenamed.contains(title);
  }

  @override
  bool contains(Object? element) {
    if (element is! String) return false;
    if (isAdultGroupName(element)) return true;
    if (_allowed.contains(element) || _allowedUnderEditorName(element)) {
      return false;
    }
    // Own groups and editor moves into another playlist's group (NUL
    // title): PlaylistManager._myGroupOf gives them only for a channel
    // from an allowed group. Never a group this playlist lists itself.
    if (_known.contains(element)) return true;
    if (element.startsWith('\u0000')) return false;
    return !(_session.isOwnGroup?.call(element) ?? false);
  }

  @override
  Iterator<String> get iterator => _hidden.iterator;

  @override
  int get length => _hidden.length;

  @override
  String? lookup(Object? element) =>
      contains(element) ? element as String : null;

  @override
  bool add(String value) =>
      throw UnsupportedError('A kids profile hides groups by its allowlist');

  @override
  bool remove(Object? value) =>
      throw UnsupportedError('A kids profile hides groups by its allowlist');

  @override
  Set<String> toSet() => {..._hidden};
}
