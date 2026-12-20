import '../utils/constants.dart';

/// One playlist's login/config, part of the app's list of playlists (see
/// `PlaylistManager`, `StorageService.getPlaylists`/`setPlaylists`).
/// Replaces what used to be a handful of single global scalar prefs
/// (`keyM3uUrl`, `keyXtreamServer`/`Username`/`Password`, etc.) — those
/// only ever supported exactly one playlist app-wide.
class PlaylistProfile {
  PlaylistProfile({
    required this.id,
    required this.name,
    required this.mode,
    this.m3uUrl,
    this.epgUrl,
    this.xtreamServer,
    this.xtreamUsername,
    this.xtreamPassword,
    this.enabled = true,
    required this.sortOrder,
    this.liveSortOrder,
    this.vodSortOrder,
    this.seriesSortOrder,
    this.syncFrequencyDays = AppConstants.defaultSyncFrequencyDays,
    this.syncFrequencyHours,
    this.autoSync = false,
    this.liveHls = false,
    required this.createdAt,
    this.expiresAt,
    this.maxConnections,
    this.unlimitedConnections = false,
    this.serverTimeOffsetMinutes,
    List<String>? backupServers,
    this.lastWorkingServer,
    List<String>? extraEpgUrls,
    this.playlistEpgUrls,
    this.localFile = false,
    this.userAgentPreset,
    this.userAgentCustom,
    this.owner,
  })  : backupServers = backupServers ?? <String>[],
        extraEpgUrls = extraEpgUrls ?? <String>[];

  /// Stable identifier, generated once and never reused — every
  /// per-playlist prefs key, cache-file name, and catalog-database row
  /// this playlist owns is namespaced by this id (see `Channel
  /// .playlistId`'s doc comment). `'migrated_default'` is reserved for the
  /// one playlist an upgrade from the old single-playlist version
  /// synthesizes — see `PlaylistManager._migrateLegacySinglePlaylist`.
  final String id;

  final String name;

  /// 'm3u' or 'xtream' — same values `StorageService.getPlaylistMode`
  /// used to store as a single global scalar.
  final String mode;

  final String? m3uUrl;
  final String? epgUrl;
  final String? xtreamServer;
  final String? xtreamUsername;
  final String? xtreamPassword;

  bool enabled;

  /// Display/load order in every merged list (Live TV groups, Movies/TV
  /// Shows categories) — lower sorts first, so "Playlist A's groups, then
  /// a separator, then Playlist B's groups" has a stable, user-visible
  /// order instead of whatever order a Map/Set happens to iterate in. The
  /// base/fallback order — see [liveSortOrder]/[vodSortOrder]/
  /// [seriesSortOrder] for the per-tab overrides that take priority over
  /// this when set.
  int sortOrder;

  /// Per-tab overrides of [sortOrder] — requested directly: two playlists
  /// (an OTT and a TREX account) where the preferred order for Live TV
  /// ("TREX's groups first") was the *opposite* of the preferred order
  /// for Movies/TV Shows ("OTT's first"), which a single shared order
  /// could never express at all. Null (the default for every playlist
  /// until a user explicitly reprioritizes one of these three tabs) means
  /// "use [sortOrder]" — nothing changes for anyone who's never touched
  /// this, and setting one tab's priority never affects the other two.
  int? liveSortOrder;
  int? vodSortOrder;
  int? seriesSortOrder;

  /// [sortOrder], unless a 'tv'/'vod'/'series' override is set for
  /// [tabCategory] — see [liveSortOrder]'s doc comment.
  int sortOrderFor(String tabCategory) => switch (tabCategory) {
        'tv' => liveSortOrder ?? sortOrder,
        'vod' => vodSortOrder ?? sortOrder,
        'series' => seriesSortOrder ?? sortOrder,
        _ => sortOrder,
      };

  /// "Update content every N days" — used to live as one global setting
  /// (`AppConstants.keySyncFrequencyDays`); now per-playlist, since two
  /// playlists can reasonably want different refresh cadences.
  int syncFrequencyDays;

  /// Hour intervals override the legacy days field. Missing on older saved
  /// profiles/backups, which keep their exact day-based cadence.
  int? syncFrequencyHours;
  int get syncIntervalHours =>
      syncFrequencyHours != null && syncFrequencyHours! > 0
          ? syncFrequencyHours!
          : syncFrequencyDays * 24;
  Duration get syncInterval => Duration(hours: syncIntervalHours);

  /// A due full sync runs at launch without the "Update content now?"
  /// question (user request: "option to auto-update content"). Off keeps
  /// asking, as before.
  bool autoSync;

  /// Playlist Manager > Stream format: Xtream live channels open as HLS
  /// (`…/live/user/pass/id.m3u8`) instead of the default MPEG-TS `.ts`.
  /// HLS starts ~3 segments behind live, which hides servers that send TS
  /// in bursts with long gaps (Blcktv, 2026-11-03); TiviMate has the same
  /// choice. Off by default (see the `.ts` comment in xtream_api_service).
  bool liveHls;

  final DateTime createdAt;

  /// From the Xtream account's own `user_info.exp_date` (an epoch-seconds
  /// string) — null for M3U playlists (no such concept), and also null
  /// for an Xtream account that hasn't reported one yet, or reports "0"/
  /// no expiry at all (some panels use that for a lifetime/reseller-
  /// unlimited account) — never a fabricated placeholder date either way.
  /// Refreshed every time `PlaylistSession.loadFromXtream` successfully
  /// re-authenticates, not just once at add time, so a provider that
  /// extends/changes an account's expiry shows the current value on the
  /// next connect rather than whatever it was when first added.
  DateTime? expiresAt;

  /// From the Xtream account's own `user_info.max_connections` — null for
  /// M3U playlists, and also null for an account that hasn't reported one
  /// yet or reports "0" (conventionally "unlimited" on Xtream panels; see
  /// [XtreamApiService.maxConnections]'s own doc comment). Refreshed on
  /// every successful connect, same reasoning as [expiresAt]: a provider
  /// can change an account's concurrent-stream allowance after it was
  /// first added. Shown in Playlist Manager and Multiview specifically
  /// because of a real, confirmed-on-hardware source of confusion: a
  /// provider's own backend enforcing its connection cap *per stream*
  /// (not per device) looks identical to a local playback bug — Multiview
  /// slots beyond the account's limit stall a few seconds in, with no
  /// error, no matter how healthy the device or network is.
  int? maxConnections;

  /// The Xtream account reported `max_connections` "0" = unlimited
  /// ([XtreamApiService.unlimitedConnections]); [maxConnections] stays null.
  /// Refreshed with it on every connect.
  bool unlimitedConnections;

  /// The Xtream server clock's offset from UTC in minutes
  /// (`XtreamApiService.serverTimeOffset`), kept so catch-up links can be
  /// built before the next login. Null = unknown (M3U, or never reported).
  int? serverTimeOffsetMinutes;

  /// Alternate server URLs for this same account, tried in order when
  /// [xtreamServer] itself can't be reached (see
  /// `PlaylistSession.connectWithFallback`). Same username/password —
  /// providers that hand out more than one server hand out extra
  /// hostnames for one subscription, not extra subscriptions.
  ///
  /// Deliberately only editable from the playlist's own manager screen
  /// after it exists, never from the initial add form: a first-time add
  /// is already the step most likely to be fumbled, and nobody knows
  /// their backup hostnames before they've got the playlist working.
  List<String> backupServers;

  /// More XMLTV guides for this playlist's channels, added in the
  /// playlist editor (a channel with no guide in [epgUrl] gets linked to
  /// one of their channels). Loaded alongside [epgUrl].
  /// [maxExtraGuides] at most.
  List<String> extraEpgUrls;

  /// Extra guides one playlist can have: 15 since the free guides by country
  /// (owner, 2026-11-30: "the more countries the better"; was 5).
  static const maxExtraGuides = 15;

  /// The guides an M3U names in its own `#EXTM3U` line (`url-tvg="a,b"`,
  /// `x-tvg-url`), read at each download of the list and once from its
  /// first line for a playlist added before this was read
  /// (`PlaylistSession`). Used while [epgUrl] is blank, like an Xtream
  /// panel's own xmltv.php: M3UPT's list named its guides there and
  /// VesperTV showed none (2026-11-22). Null = not read yet.
  final List<String>? playlistEpgUrls;

  /// Read from a file copied onto this device ([m3uUrl] is that copy in the
  /// app's `imported_playlists` folder: Add Playlist > File, Import from
  /// storage), not from a link. Cloud sync leaves such a playlist out
  /// (`StorageService.exportForSync`): the copy never leaves this device, so
  /// on another one it would be a broken entry. Transfer and backups take the
  /// copy along (`LocalPlaylistFiles`). Older builds drop the flag when they
  /// save the list; `LocalPlaylistFiles.isFilePlaylist` also knows the copy
  /// by its folder.
  final bool localFile;

  /// Settings > Playlist Manager > a playlist > User agent (Discord
  /// suggestion, 2026-12-07: some providers only play, or only play
  /// without ads, in apps they know): what this playlist's list, Xtream,
  /// guide and stream requests say they are (`PlaylistUserAgent`). A
  /// `UserAgentPreset` name, `custom` (the text in [userAgentCustom]), or
  /// null = VesperTV's own, as before. A channel's own User-Agent from the
  /// M3U still wins. It describes the provider, so it travels with the
  /// playlist (sync, Transfer, backups); a name this build doesn't know
  /// (a newer build's preset) is kept and acts as the default. Older builds
  /// ignore both fields, and drop them when they save the list.
  final String? userAgentPreset;

  /// The typed User-Agent when [userAgentPreset] is `custom`.
  final String? userAgentCustom;

  /// The profile this playlist belongs to (profile-first sync step 5: Add
  /// Playlist asks "Just me, or everyone"); null = the household's, as
  /// before. Only that profile sees it, and when that profile has its own
  /// sync the playlist travels in it (profile_sync.dart) instead of the
  /// household's. A viewer id of this household. Older builds ignore it
  /// (they show it to everyone) and drop it when they save the list.
  final String? owner;

  /// This playlist's own guides: the [epgUrl] the user typed, else the
  /// ones its list names ([playlistEpgUrls]).
  List<String> get mainEpgUrls => (epgUrl?.isNotEmpty ?? false)
      ? [epgUrl!]
      : (playlistEpgUrls ?? const <String>[]);

  /// Every guide, in priority order: [mainEpgUrls], then [extraEpgUrls].
  List<String> get guideUrls => {...mainEpgUrls, ...extraEpgUrls}.toList();

  /// Whichever of [xtreamServer]/[backupServers] actually answered last
  /// time, re-tried first on the next connect. Without this, a primary
  /// that's been down for a week costs every single launch the full
  /// failed-attempt-plus-delay cycle before falling back to the server
  /// that's been doing the work all along.
  ///
  /// Not a reordering of the user's own list — the primary they
  /// configured stays the primary they see. This is runtime memory of
  /// what worked, nothing more, and is simply ignored if it no longer
  /// appears in either field (e.g. they edited the server since).
  String? lastWorkingServer;

  /// Every server worth trying for this playlist, in the order to try
  /// them: last-known-good first (if it's still one of the configured
  /// ones), then the primary, then the backups. Duplicates removed —
  /// the last-known-good server is normally also the primary or one of
  /// the backups, and trying it twice would just double the wait.
  List<String> get serverCandidates {
    final configured = <String>[
      if (xtreamServer != null && xtreamServer!.isNotEmpty) xtreamServer!,
      ...backupServers.where((s) => s.isNotEmpty),
    ];
    final last = lastWorkingServer;
    return <String>{
      if (last != null && configured.contains(last)) last,
      ...configured,
    }.toList();
  }

  PlaylistProfile copyWith({
    String? name,
    String? mode,
    String? m3uUrl,
    String? epgUrl,
    String? xtreamServer,
    String? xtreamUsername,
    String? xtreamPassword,
    bool? enabled,
    int? sortOrder,
    // Nullable fields that need their own "was this even passed" flag —
    // a plain `?? this.liveSortOrder` can't distinguish "caller wants
    // this cleared back to null (fall back to sortOrder)" from "caller
    // didn't mention it at all", unlike every other field above where
    // null-means-unset was never a meaningful distinct state to begin
    // with.
    int? liveSortOrder,
    bool clearLiveSortOrder = false,
    int? vodSortOrder,
    bool clearVodSortOrder = false,
    int? seriesSortOrder,
    bool clearSeriesSortOrder = false,
    int? syncFrequencyDays,
    int? syncFrequencyHours,
    bool? autoSync,
    bool? liveHls,
    DateTime? expiresAt,
    int? maxConnections,
    bool? unlimitedConnections,
    List<String>? backupServers,
    String? lastWorkingServer,
    List<String>? extraEpgUrls,
    List<String>? playlistEpgUrls,
    bool? localFile,
    String? userAgentPreset,
    String? userAgentCustom,
    // Back to VesperTV's own User-Agent (both fields null).
    bool clearUserAgent = false,
    String? owner,
    // Everyone's again ([owner] null).
    bool clearOwner = false,
  }) =>
      PlaylistProfile(
        id: id,
        name: name ?? this.name,
        mode: mode ?? this.mode,
        m3uUrl: m3uUrl ?? this.m3uUrl,
        epgUrl: epgUrl ?? this.epgUrl,
        xtreamServer: xtreamServer ?? this.xtreamServer,
        xtreamUsername: xtreamUsername ?? this.xtreamUsername,
        xtreamPassword: xtreamPassword ?? this.xtreamPassword,
        enabled: enabled ?? this.enabled,
        sortOrder: sortOrder ?? this.sortOrder,
        liveSortOrder:
            clearLiveSortOrder ? null : (liveSortOrder ?? this.liveSortOrder),
        vodSortOrder:
            clearVodSortOrder ? null : (vodSortOrder ?? this.vodSortOrder),
        seriesSortOrder: clearSeriesSortOrder
            ? null
            : (seriesSortOrder ?? this.seriesSortOrder),
        syncFrequencyDays: syncFrequencyDays ?? this.syncFrequencyDays,
        syncFrequencyHours: syncFrequencyHours ??
            (syncFrequencyDays != null ? null : this.syncFrequencyHours),
        autoSync: autoSync ?? this.autoSync,
        liveHls: liveHls ?? this.liveHls,
        createdAt: createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        maxConnections: maxConnections ?? this.maxConnections,
        unlimitedConnections: unlimitedConnections ?? this.unlimitedConnections,
        serverTimeOffsetMinutes: serverTimeOffsetMinutes,
        backupServers: backupServers ?? List<String>.from(this.backupServers),
        lastWorkingServer: lastWorkingServer ?? this.lastWorkingServer,
        extraEpgUrls: extraEpgUrls ?? List<String>.from(this.extraEpgUrls),
        playlistEpgUrls: playlistEpgUrls ?? this.playlistEpgUrls,
        localFile: localFile ?? this.localFile,
        userAgentPreset:
            clearUserAgent ? null : (userAgentPreset ?? this.userAgentPreset),
        userAgentCustom:
            clearUserAgent ? null : (userAgentCustom ?? this.userAgentCustom),
        owner: clearOwner ? null : (owner ?? this.owner),
      );

  /// This playlist with the Add Playlist form's values (Edit login). Every
  /// other setting stays: it starts from the saved fields, so a new one is
  /// kept without being listed here (the form used to build a new profile
  /// and lost backup servers, extra guides and tab priorities). Only what
  /// described the old login goes: an Xtream account's expiry, connection
  /// limit, clock and last server that answered (read again at the next
  /// connect) when the server or user changes, and the guides an M3U named
  /// when its link changes.
  PlaylistProfile withLogin({
    required String name,
    required String mode,
    String? m3uUrl,
    String? epgUrl,
    String? xtreamServer,
    String? xtreamUsername,
    String? xtreamPassword,
    bool localFile = false,
  }) {
    final sameAccount = mode == this.mode &&
        xtreamServer == this.xtreamServer &&
        xtreamUsername == this.xtreamUsername;
    final sameList = mode == this.mode && m3uUrl == this.m3uUrl;
    return PlaylistProfile.fromJson({
      ...toJson(),
      'name': name,
      'mode': mode,
      'm3uUrl': m3uUrl,
      'epgUrl': epgUrl,
      'xtreamServer': xtreamServer,
      'xtreamUsername': xtreamUsername,
      'xtreamPassword': xtreamPassword,
      'localFile': localFile,
      if (!sameAccount) ...{
        'expiresAt': null,
        'maxConnections': null,
        'unlimitedConnections': false,
        'serverTimeOffsetMinutes': null,
        'lastWorkingServer': null,
      },
      if (!sameList) 'playlistEpgUrls': null,
    });
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mode': mode,
        'm3uUrl': m3uUrl,
        'epgUrl': epgUrl,
        'xtreamServer': xtreamServer,
        'xtreamUsername': xtreamUsername,
        'xtreamPassword': xtreamPassword,
        'enabled': enabled,
        'sortOrder': sortOrder,
        'liveSortOrder': liveSortOrder,
        'vodSortOrder': vodSortOrder,
        'seriesSortOrder': seriesSortOrder,
        'syncFrequencyDays': syncFrequencyDays,
        if (syncFrequencyHours != null)
          'syncFrequencyHours': syncFrequencyHours,
        'autoSync': autoSync,
        if (liveHls) 'liveHls': true,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'maxConnections': maxConnections,
        if (unlimitedConnections) 'unlimitedConnections': true,
        if (serverTimeOffsetMinutes != null)
          'serverTimeOffsetMinutes': serverTimeOffsetMinutes,
        'backupServers': backupServers,
        'lastWorkingServer': lastWorkingServer,
        if (extraEpgUrls.isNotEmpty) 'extraEpgUrls': extraEpgUrls,
        if (playlistEpgUrls != null) 'playlistEpgUrls': playlistEpgUrls,
        // Only when set: every other playlist's JSON stays as it was.
        if (localFile) 'localFile': true,
        if (userAgentPreset != null) 'userAgentPreset': userAgentPreset,
        if (userAgentCustom != null) 'userAgentCustom': userAgentCustom,
        if (owner != null) 'owner': owner,
      };

  factory PlaylistProfile.fromJson(Map<String, dynamic> json) =>
      PlaylistProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        mode: json['mode'] as String,
        m3uUrl: json['m3uUrl'] as String?,
        epgUrl: json['epgUrl'] as String?,
        xtreamServer: json['xtreamServer'] as String?,
        xtreamUsername: json['xtreamUsername'] as String?,
        xtreamPassword: json['xtreamPassword'] as String?,
        enabled: json['enabled'] as bool? ?? true,
        sortOrder: json['sortOrder'] as int? ?? 0,
        liveSortOrder: json['liveSortOrder'] as int?,
        vodSortOrder: json['vodSortOrder'] as int?,
        seriesSortOrder: json['seriesSortOrder'] as int?,
        syncFrequencyDays: json['syncFrequencyDays'] as int? ??
            AppConstants.defaultSyncFrequencyDays,
        syncFrequencyHours: json['syncFrequencyHours'] as int?,
        autoSync: json['autoSync'] as bool? ?? false,
        liveHls: json['liveHls'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.tryParse(json['expiresAt'] as String),
        maxConnections: json['maxConnections'] as int?,
        unlimitedConnections: json['unlimitedConnections'] == true,
        serverTimeOffsetMinutes: json['serverTimeOffsetMinutes'] as int?,
        backupServers: (json['backupServers'] as List?)
                ?.map((e) => e.toString())
                .where((s) => s.isNotEmpty)
                .toList() ??
            <String>[],
        lastWorkingServer: json['lastWorkingServer'] as String?,
        extraEpgUrls: (json['extraEpgUrls'] as List?)
                ?.map((e) => e.toString())
                .where((s) => s.isNotEmpty)
                .toList() ??
            <String>[],
        playlistEpgUrls: (json['playlistEpgUrls'] as List?)
            ?.map((e) => e.toString())
            .where((s) => s.isNotEmpty)
            .toList(),
        localFile: json['localFile'] == true,
        userAgentPreset: _text(json['userAgentPreset']),
        userAgentCustom: _text(json['userAgentCustom']),
        owner: _text(json['owner']),
      );

  /// A non-empty string, else null (anything else in the JSON is ignored).
  static String? _text(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  bool get isXtream => mode == 'xtream';
}
