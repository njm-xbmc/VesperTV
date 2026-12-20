import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/cyberpunk_palette.dart';
import '../utils/app_store.dart';
import '../utils/constants.dart';
import '../utils/data_overlay_options.dart';
import '../utils/poster_look.dart';
import '../utils/live_group_sort.dart';
import '../utils/time_format.dart';
import '../utils/video_fit.dart';
import 'audio_delay.dart';
import 'auto_start.dart';
import 'content_updates.dart';
import 'desktop_audio.dart';
import 'aether/player_engine.dart';
import 'apple_tv_display.dart';
import 'display_match.dart';
import 'device_defaults.dart';
import 'playback_service.dart';
import 'storage_service.dart';
import '../utils/desktop_platform.dart';
import '../utils/subtitle_style.dart';
import 'music/music_catalog.dart';

/// App-wide UI/behavior preferences (theme, clock, layout mode, whether
/// this device is allowed to play anything right now).
///
/// Replaces manually threading 8 separate value/callback constructor
/// params through every screen that touches a setting — with the growing
/// number of settings screens, that had become the classic "prop drilling"
/// problem Provider exists to solve. Screens just `watch<AppPreferences>()`
/// and call a setter; everything persists itself.
class AppPreferences extends ChangeNotifier {
  AppPreferences(this._storage);

  /// For Settings rows that save straight to storage.
  StorageService get storage => _storage;

  final StorageService _storage;

  late bool showClock;

  /// The time in a small pill in the full-screen player (PlayerClockPill).
  late bool playerClock;
  late CyberpunkPalette palette;
  late String layoutMode; // 'auto', 'tv'
  late String guideViewMode; // 'live', 'timeline'

  /// Timeline guide: video full screen behind a translucent guide.
  late bool guideFullVideo;

  /// Fill the full-video Timeline area instead of limiting it to three rows.
  late bool guideExpanded;

  /// Full-video Timeline: a programme's details open under its row after
  /// the remote rests on it for 1 s.
  late bool guideRowDetails;

  /// The number before each channel in the TV guide's channel list
  /// (Discord, 2026-11-20: some viewers never use numbers).
  late bool guideChannelNumbers;

  /// The provider's channel numbers in the guide and the remote's number
  /// keys (per viewer, off: services/channel_numbers.dart).
  late bool providerChannelNumbers;

  /// Long channel names wrap onto a second line in the Timeline.
  late bool guideTwoLineNames;

  /// The guide shows channel logos without their names (the Timeline's
  /// channel column narrowed to them); a channel without a logo keeps its
  /// name.
  late bool guideLogosOnly;

  /// Programme pictures from TMDB (per viewer; only with a key).
  late bool programmeArt;

  /// The Timeline's channel column: 'normal', 'wide' (1.3x) or 'wider'
  /// (1.6x), for long channel names.
  late String guideNameWidth;
  late bool guideCompact;

  /// Interface size in the TV home (per viewer): 'compact' (smaller tabs,
  /// groups and channel rows), 'normal' or 'large' (bigger text and rows,
  /// for viewers who need it easier to read).
  late String uiSize;

  /// The lines between the TV home's columns (per viewer): '' = the
  /// theme's, else `columnLineColorOf`'s ids.
  late String columnLines;

  /// The TV home on pure black, its rows without a box until the remote is
  /// on them (per viewer, off; `OledBlack`). Off until loaded.
  bool oledBlack = false;

  /// Settings > Appearance > Look > Frost theme (`FrostScope`). Per viewer,
  /// off until loaded.
  bool frostTheme = false;

  /// Settings > Appearance > Look > Deep blue (`DeepBlue`): the original
  /// look on a night-sky blue with golden stars. Per viewer, off until
  /// loaded. Never with Frost or OLED black ([deepBlueOn]).
  bool deepBlue = false;

  /// Deep blue as it shows: on, and neither Frost nor OLED black.
  bool get deepBlueOn => deepBlue && !frostTheme && !oledBlack;

  /// Deep blue on turns Frost / OLED black off and remembers which; off puts
  /// it back (like Frost over OLED black).
  void setDeepBlue(bool value) {
    deepBlue = value;
    _storage.setDeepBlue(value);
    if (value) {
      final before = frostTheme
          ? 'frost'
          : oledBlack
              ? 'oled'
              : '';
      if (frostTheme) {
        frostTheme = false;
        _storage.setFrostTheme(false);
      }
      if (oledBlack) {
        oledBlack = false;
        _storage.setOledBlack(false);
      }
      _storage.setDeepBlueBefore(before);
    } else {
      final before = _storage.getDeepBlueBefore();
      if (before == 'frost') {
        frostTheme = true;
        _storage.setFrostTheme(true);
      } else if (before == 'oled') {
        oledBlack = true;
        _storage.setOledBlack(true);
      }
      _storage.setDeepBlueBefore('');
    }
    notifyListeners();
  }

  /// Frost / OLED black turned on while Deep blue is on: Deep blue goes off
  /// (nothing to put back).
  void _deepBlueOff() {
    if (!deepBlue) return;
    deepBlue = false;
    _storage.setDeepBlue(false);
    _storage.setDeepBlueBefore('');
  }

  /// Frost and OLED black never show together (OLED black hid Frost: the
  /// owner turned Frost on and saw nothing, 2026-12-15). Frost on turns OLED
  /// black off and remembers it was on; Frost off puts it back.
  void setFrostTheme(bool value) {
    frostTheme = value;
    _storage.setFrostTheme(value);
    if (value) _deepBlueOff();
    if (value && oledBlack) {
      oledBlack = false;
      _storage.setOledBlack(false);
      _storage.setOledBeforeFrost(true);
    } else if (!value && _storage.getOledBeforeFrost()) {
      oledBlack = true;
      _storage.setOledBlack(true);
      _storage.setOledBeforeFrost(false);
    }
    notifyListeners();
  }

  /// The Timeline guide's programme titles and channel names (per viewer):
  /// '' = white, else `guideTextColorOf`'s ids.
  late String guideTextColor;

  /// The Timeline guide's NOW PLAYING tag (per viewer): '' = the theme's
  /// colour, else `nowPlayingTagColorOf`'s ids.
  late String nowPlayingTagColor;

  /// Phones: the bottom tab pills as see-through frosted glass, the page
  /// scrolling on under them (per viewer, off; `FrostedTabBar`).
  // Off until loaded: read on phones before init() in a few paths (and tests).
  bool frostedTabBar = false;
  bool get compactUi => uiSize == 'compact';
  bool get largeUi => uiSize == 'large';

  /// Where the TV home's main tabs sit (per viewer): 'column', 'pill' or
  /// 'pill_auto' ([AppConstants.keyMainTabs]).
  late String mainTabs;

  /// The tabs in a pill along the top instead of the left column.
  bool get topPill => mainTabs == 'pill' || mainTabs == 'pill_auto';

  /// The top pill slides away while the remote is below it.
  bool get topPillSlides => mainTabs == 'pill_auto';

  /// Live list / Timeline guide: the channel the remote stops on plays in
  /// the preview (opt-in, per viewer like the other guide settings).
  late bool guideFocusPreview;
  late bool expandedBrowse;

  /// Movies / TV Shows rows as 16:9 backdrop cards (Settings > Interface >
  /// Tabs > Wide cards).
  late bool wideCards;

  /// Posters > Make it your own (per viewer): size, corners, spacing, Show
  /// titles. Also kept in [PosterLook.current], which PosterCard reads.
  PosterLook posterLook = PosterLook.standard;

  void _readPosterLook() {
    posterLook = PosterLook.decode(_storage.getPosterLook());
    PosterLook.current = posterLook;
  }

  void setPosterLook(PosterLook value) {
    posterLook = value;
    PosterLook.current = value;
    _storage.setPosterLook(value.isStandard ? null : value.encode());
    notifyListeners();
  }

  /// Movies / TV Shows tabs (and their search results) hidden, each on its
  /// own switch (Settings > General > Tabs).
  late bool hideMovies;
  late bool hideShows;
  late bool hideLiveTv;
  late bool hideSportsTrak;

  /// Sports Trak off on this device ([AppConstants.keySportsOff]).
  late bool sportsOff;

  /// No Sports Trak tab: hidden by its tab switch or Sports Trak off.
  bool get sportsTabHidden => hideSportsTrak || sportsOff;

  /// Movies / TV Shows without their What's New carousel and row: they open
  /// on All (Settings > Appearance > Tabs, owner 2026-11-17).
  late bool hideWhatsNew;

  /// The Extras row (the Archive tab; tabs column / phone "More" page)
  /// hidden.
  late bool hideArchive;

  /// V-Musik's tab hidden (per viewer, Settings > General > Tabs).
  late bool hideMusic;

  /// No V-Musik tab: hidden, or no music here (Apple: no V-Musik server in
  /// Media Hub yet).
  bool get musicTabHidden => hideMusic || !MusicCatalog.available;

  /// Apple: Media Hub's V-Musik server came or went (the tab follows).
  void musicSourceChanged() => notifyListeners();

  /// The Recordings row hidden.
  late bool hideRecordings;

  /// The TV tab's Catch-up row (every channel with catch-up).
  late bool hideCatchupGroup;

  /// The TV tab's History row (owner, 2026-11-29), per viewer.
  late bool hideHistoryGroup;

  /// Movies and TV Shows' History row (the titles watched, owner
  /// 2026-12-11), per viewer.
  late bool hideBrowseHistory;

  /// The TV tab's "Recently added" channels group (opt in).
  late bool recentChannelsGroup;

  /// The Multiview row and the player's "Open in Multiview" hidden.
  late bool hideMultiview;

  /// The Home row (tabs column, phone pill, Sports Mode rail) hidden.
  /// Home stays when it is the only page left ([homeHidden]).
  late bool hideHome;
  bool get homeHidden => hideHome && fallbackTab != 'Home';

  /// Settings > Appearance > Tabs > Favourites (owner, 2026-12-05: "a
  /// toggle to put movies and tv shows favorites to the main tab"): a tab
  /// after TV Shows with a row of favourite movies and one of favourite
  /// shows. Off by default, per viewer like the other Tabs switches.
  late bool showFavouritesTab;

  /// The opt-in News tab (per viewer, off; never on App Store builds, never
  /// on a Kids profile).
  late bool showNewsTab;

  bool get newsTabHidden =>
      kAppStoreBinary || !showNewsTab || _storage.activeViewerRestricted;

  /// That tab's id in the TV home ([isTabHidden]). Not 'Favorites': that's
  /// a group id (CLAUDE.md §10); its label is tr('Favourites').
  static const favouritesTab = 'Favourites tab';

  /// Home's profiles strip is optional, like that viewer's other Home rows.
  bool get hideProfiles => _storage.getHideProfiles();

  void setHideProfiles(bool value) {
    _storage.setHideProfiles(value);
    notifyListeners();
  }

  /// Home's mini player: the live channel the remote stops on plays at the
  /// top right, and a channel playing when Home opens keeps playing there
  /// (off = Home parks it, as before). Per viewer, on by default.
  bool get homeMiniPlayer => _storage.getHomeMiniPlayer();

  void setHomeMiniPlayer(bool value) {
    _storage.setHomeMiniPlayer(value);
    notifyListeners();
  }

  /// A live channel keeps playing when the viewer leaves the guide for Home
  /// (in its mini player) or Sports Trak. Off: those two stop it like Media
  /// Hub does, and it plays again when the guide comes back (Reddit,
  /// 2026-12-11: "anyway to stop as soon as I go back from that livetv").
  /// Per viewer, on by default (owner, 2026-10-20: Sports Trak keeps the
  /// channel).
  bool get keepLiveOnPages => _storage.getKeepLiveOnPages();

  void setKeepLiveOnPages(bool value) {
    _storage.setKeepLiveOnPages(value);
    notifyListeners();
  }

  /// Media Hub's What's New slideshow at the top of Home (films just out
  /// on digital + new seasons). Per viewer, off by default.
  bool get homeWhatsNew => _storage.getHomeWhatsNew();

  void setHomeWhatsNew(bool value) {
    _storage.setHomeWhatsNew(value);
    notifyListeners();
  }

  /// Home's Continue Watching as one row (default) or two: the playlists'
  /// and Media Hub's apart. Per viewer.
  bool get homeContinueApart => _storage.getHomeContinueApart();

  void setHomeContinueApart(bool value) {
    _storage.setHomeContinueApart(value);
    notifyListeners();
  }

  /// Media Hub's What's New slideshow at the top of Movies / TV Shows, on
  /// every device (phones since 2026-12-01). Per viewer, on by default.
  bool get hubWhatsNew => _storage.getHubWhatsNew();

  void setHubWhatsNew(bool value) {
    _storage.setHubWhatsNew(value);
    notifyListeners();
  }

  /// How the full-screen player sizes the picture (the options row's
  /// cycling button; device-only).
  late VideoFit videoFit;

  /// The picture fills the screen one way or another (anything but Fit):
  /// the phone hides its system bars then.
  bool get videoFill => videoFit != VideoFit.fit;

  /// Favourites (TV, Movies, TV Shows) mixed across playlists, A-Z,
  /// instead of one block per playlist (Settings > General > Favourites).
  late bool mixFavoritePlaylists;

  /// Settings > Appearance > Live TV > Mix playlists in groups (per viewer):
  /// `PlaylistManager.mixGroupPlaylists`. Read from storage each time: the
  /// playlist editor's All playlists turns it on too.
  bool get mixGroupPlaylists => _storage.getMixGroupPlaylists();

  /// Settings > Interface > Tabs > Show group counts: how many channels,
  /// movies or shows each group holds, beside its name (off by default).
  late bool showGroupCounts;

  /// Settings > Interface > Live TV: the TV tab's groups column stays open
  /// beside the channels after a pick ([keepGroupsOpen]); moving through
  /// the groups shows each one's channels without OK ([groupsFollowFocus]).
  late bool keepGroupsOpen;
  late bool groupsFollowFocus;

  /// HD / FHD / 4K + frame rate on the guide's preview (on by default).
  late bool previewBadges;

  /// The full-screen player's side panel stays open after a pick
  /// ([panelKeepOpen]); the channel switches as its highlight moves
  /// ([panelZapOnMove], which keeps it open too).
  late bool panelKeepOpen;
  late bool panelZapOnMove;

  /// OK on a live channel also opens the Data pool card (stream details,
  /// `widgets/data_pool_card.dart`). Settings > General, off by default.
  late bool dataPool;

  /// The Data pool overlay ([DataOverlayOptions]): on/off, the ticked
  /// lines, the corner and the background's transparency (0-100 %).
  /// Device-only, off by default.
  late bool dataOverlay;
  late Set<String> dataOverlayItems;
  late String dataOverlayCorner;
  late int dataOverlayTransparency;

  /// Text size in percent ([DataOverlayOptions.sizes]).
  late int dataOverlaySize;

  /// The player's Show / Hide overlay button (only there while [dataOverlay]
  /// is on): false = the overlay is switched on but hidden for now.
  late bool dataOverlayShown;

  /// The overlay is on screen in the players: the Settings switch, the
  /// player's button, at least one line ticked.
  bool get dataOverlayVisible =>
      dataOverlay && dataOverlayShown && dataOverlayItems.isNotEmpty;

  /// Multiview's Stream info (AMD, Discord suggestion, 2026-12-06): the
  /// ticked lines on every Multiview screen, each with its own stream's
  /// numbers. Its own switch (Multiview's top bar, each screen's menu,
  /// Settings), separate from the full-screen player's [dataOverlay].
  /// Device-only, off by default.
  late bool dataOverlayMultiview;

  /// Sports Trak / Settings / Search hide the background live channel's
  /// picture while open (stream and sound keep going) — see
  /// `TvHomeScreen._pushOverLiveVideo`. Off unless the user turned it on
  /// or this device is on the DeviceDefaults list.
  bool get hideVideoOnSports =>
      _storage.getHideVideoOnSports() ??
      DeviceDefaults.values[DeviceDefaults.hideVideoOnSports] ??
      false;

  /// True when [setting] (a DeviceDefaults name) is on only because this
  /// device is on the list — Settings says "Automatic" under it.
  bool isAutomaticOn(String setting) {
    if (DeviceDefaults.values[setting] != true) return false;
    return switch (setting) {
          DeviceDefaults.hideVideoOnSports => _storage.getHideVideoOnSports(),
          DeviceDefaults.compatVideo => _storage.getCompatVideo(),
          _ => true,
        } ==
        null;
  }

  /// Downloads the current device list in the background; a change applies
  /// at once (compatVideo from the next channel).
  Future<void> refreshDeviceDefaults() async {
    final json = await DeviceDefaults.fetch();
    if (json == null || json == _storage.getDeviceDefaults()) return;
    await _storage.setDeviceDefaults(json);
    DeviceDefaults.apply(json);
    PlaybackService.textureVideo = compatVideo;
    notifyListeners();
  }

  /// Both Movies and TV Shows hidden.
  bool get hideMoviesShows => hideMovies && hideShows;

  /// Whether a content tab is hidden. Home and Settings always remain available.
  /// The Favourites tab only shows when it's turned on, and not with both
  /// Movies and TV Shows hidden (it would have nothing to show).
  bool isTabHidden(String tab) => switch (tab) {
        'TV' => hideLiveTv,
        'Movies' => hideMovies,
        'TV Shows' => hideShows,
        AppPreferences.favouritesTab => !showFavouritesTab || hideMoviesShows,
        _ => false,
      };

  /// A visible root tab, including Home when all three content tabs are hidden.
  String get fallbackTab =>
      ['TV', 'Movies', 'TV Shows']
          .where((tab) => !isTabHidden(tab))
          .firstOrNull ??
      'Home';

  String get fallbackStartSection => switch (fallbackTab) {
        'Movies' => 'movies',
        'TV Shows' => 'series',
        'Home' => 'home',
        _ => 'tv',
      };

  /// Set once at startup from Android's own UI mode (see
  /// DeviceTypeService) — what 'auto' actually keys off now. Not
  /// persisted: it's a property of the device, re-detected every launch,
  /// and a stale stored value would be worse than asking again.
  bool isTelevision = false;

  /// Android API level, set at startup like [isTelevision] (0 = unknown).
  int androidSdk = 0;

  /// Compatibility video: the main player draws into a texture instead of
  /// a native view (see PlaybackService.textureVideo). Default on for
  /// Android 7 and older: a 1st-gen Fire TV Stick 4K (Fire OS 6.7) showed
  /// the picture twice (a small copy top-left over the full one) and
  /// striped garbage with the native view (user photos, 2026-10-20).
  bool get compatVideo =>
      _storage.getCompatVideo() ??
      DeviceDefaults.values[DeviceDefaults.compatVideo] ??
      (androidSdk > 0 && androidSdk < 26);

  void setCompatVideo(bool value) {
    _storage.setCompatVideo(value);
    PlaybackService.textureVideo = value;
    notifyListeners();
  }

  /// HDMI audio passthrough on the main player (Android, off by default):
  /// Dolby Digital / Atmos / DTS go to the soundbar or receiver undecoded
  /// (vendored `AudioPassthrough`). Off since 2026-10-07 for every player
  /// because passthrough audio ignores the app's volume, which let muted
  /// Multiview screens keep playing; Multiview stays decoded either way.
  /// Opt-in after a user missed Atmos (Discord, 2026-10-22). Device-only.
  bool get audioPassthrough => _storage.getAudioPassthrough();

  /// Settings > Vesper AI > Vesper shortcut (device-only, on by default).
  bool get vesperShortcut => _storage.getAiShortcut();
  Future<void> setVesperShortcut(bool value) async {
    await _storage.setAiShortcut(value);
    notifyListeners();
  }

  /// Audio delay / A/V sync (Android + Windows, device-only, 0 by default): positive =
  /// sound later, negative = sooner, in ms (vendored `AudioDelay`). Applies
  /// at once while playing. Shield + soundbar user, sound ahead on some
  /// sports channels (2026-11-05).
  int get audioDelayMs => _storage.getAudioDelayMs();

  /// Green-flicker fix (Android, off by default, device-only): the main
  /// player's video surface as a media overlay (vendored `VideoLayering`),
  /// for NVIDIA Shield green frames under the translucent guide without
  /// losing HDR the way Compatibility video does (Shield user, 2026-10-23).
  bool get videoMediaOverlay => _storage.getVideoMediaOverlay();

  /// Native video surface (beta, Android, device-only): the main player in a
  /// plain SurfaceView behind a transparent Flutter view
  /// (`widgets/native_video_hole.dart`). Read at launch: applies after a
  /// restart. For HDR / green flicker through the platform view (Fire TV
  /// Cube, NVIDIA Shield, 2026-10-24). Untouched = on for a TV box, off for a
  /// phone or tablet: there the surface moved under each scrolled frame made
  /// the page jump back to the top (Sports Trak with a game in the small
  /// player, 2026-12-05). MainActivity decides the same way at launch; read
  /// after [isTelevision] is set (main.dart).
  bool get nativeVideoSurface =>
      _storage.getNativeVideoSurface(onByDefault: isTelevision);

  void setNativeVideoSurface(bool value) {
    _storage.setNativeVideoSurface(value);
    debugPrint('NativeSurface: setting turned ${value ? 'on' : 'off'} '
        '(applies after a restart)');
    notifyListeners();
  }

  void setVideoMediaOverlay(bool value) {
    _storage.setVideoMediaOverlay(value);
    unawaited(PlaybackService.setVideoMediaOverlay(value));
    notifyListeners();
  }

  void setAudioDelayMs(int value) {
    final ms = value.clamp(-AudioDelay.maxMs, AudioDelay.maxMs);
    _storage.setAudioDelayMs(ms);
    unawaited(PlaybackService.setAudioDelay(ms));
    if (usesMediaKit) DesktopAudio.set(delayMs: ms);
    notifyListeners();
  }

  void setAudioPassthrough(bool value) {
    _storage.setAudioPassthrough(value);
    unawaited(PlaybackService.setAudioPassthrough(value));
    if (usesMediaKit) DesktopAudio.set(passthrough: value);
    notifyListeners();
  }

  /// Settings > Playback > Frame rate & resolution (device-only): switch the TV to the
  /// video's frame rate / resolution ([DisplayMatch] on Android, off by default;
  /// [AppleTvDisplayMatch] on Apple TV, frame rate only, on by default).
  bool get matchFrameRate => _storage.getMatchFrameRate();

  /// Settings > Playback > Video player (iPhone / iPad / Apple TV on 18+,
  /// device-only): which engine plays full screen ([PlayerEngine]).
  PlayerEngineChoice get playerEngine =>
      PlayerEngineChoice.parse(_storage.getPlayerEngine());

  void setPlayerEngine(PlayerEngineChoice value) {
    unawaited(_storage.setPlayerEngine(value.id));
    PlayerEngine.choice = value;
    debugPrint('PlayerEngine: choice ${value.id} (from the next stream)');
    notifyListeners();
  }

  bool get match5060Only => _storage.getMatch5060Only();
  bool get matchResolution => _storage.getMatchResolution();

  void setMatchFrameRate(bool value) {
    _storage.setMatchFrameRate(value);
    if (!DisplayMatch.enabled(_storage)) unawaited(DisplayMatch.reset());
    if (!value) AppleTvDisplayMatch.reset(now: true);
    notifyListeners();
  }

  void setMatch5060Only(bool value) {
    _storage.setMatch5060Only(value);
    notifyListeners();
  }

  void setMatchResolution(bool value) {
    _storage.setMatchResolution(value);
    if (!DisplayMatch.enabled(_storage)) unawaited(DisplayMatch.reset());
    notifyListeners();
  }

  /// Live TV groups column order (filter icon above Favourites): display-only,
  /// device-only. Moving a group switches back to provider order.
  LiveGroupSort get liveGroupSort =>
      LiveGroupSort.values
          .where((s) => s.name == _storage.getLiveGroupSort())
          .firstOrNull ??
      LiveGroupSort.provider;

  void setLiveGroupSort(LiveGroupSort value) {
    _storage.setLiveGroupSort(value.name);
    notifyListeners();
  }

  /// Where the app opens after the splash (user request: "load on Sports
  /// Trak"): `tv` (default), `movies`, `series`, `hub` (Media Hub),
  /// `sports` or `music` (V-Musik, owner 2026-12-05: "I'd use my VesperTV
  /// app on my phone for the music 90% of the time"). A hidden tab falls
  /// back to a visible section. With "Resume last channel in full screen"
  /// on and another section chosen, the channel resumes in the background
  /// instead (main.dart `_autoResumeLastChannel`): the chosen section wins;
  /// V-Musik resumes no channel at all (music and live TV never play
  /// together). Device-only: never synced (`_syncSkipExact`), though a
  /// Transfer or backup takes it to the new device.
  String get startSection => _storage.getStartSection() ?? 'tv';

  void setStartSection(String value) {
    _storage.setStartSection(value);
    notifyListeners();
  }

  /// The choices and their (untranslated) names.
  static const startSections = [
    ('home', 'Home'),
    ('tv', 'TV'),
    ('movies', 'Movies'),
    ('series', 'TV Shows'),
    ('hub', 'Media Hub'),
    ('sports', AppConstants.sportsTabName),
    ('music', 'V-Musik'),
  ];

  /// V-Musik exists in this build on this platform (set by main.dart:
  /// never on Apple or in App Store builds).
  static bool musicSupported = false;

  /// Apple (iPhone, iPad, Apple TV): V-Musik plays from a V-Musik server
  /// added in Media Hub (set by main.dart).
  static bool musicFromServer = false;

  /// V-Musik can be opened here: its own (Android, computers), or Apple's
  /// while a V-Musik server is added (owner, 2026-12-07: no "Open on
  /// V-Musik" on the iPhone with the box added).
  static bool get musicOpens =>
      musicSupported || (musicFromServer && MusicCatalog.available);

  /// V-Musik settings > App > Music only, as this run started (set by
  /// main.dart at launch; a change restarts the app). On: VesperTV is
  /// V-Musik alone (its screen is the root, Back leaves the app) and the
  /// live TV / catalog / guide work never starts. The V-Musik server,
  /// profiles, sync, backups and updates keep working. Android and
  /// computers (where V-Musik plays itself); never Apple.
  static bool musicOnly = false;

  /// The saved choice (this device only, never synced).
  bool get musicOnlyChosen => _storage.getMusicOnly();

  Future<void> setMusicOnly(bool value) => _storage.setMusicOnly(value);

  /// [startSections] this device can open on (V-Musik only where it
  /// opens and isn't hidden).
  List<(String, String)> get availableStartSections => [
        for (final s in startSections)
          if (s.$1 != 'music' || (musicOpens && !hideMusic)) s
      ];

  /// [startSection] unless what it names is hidden.
  String get effectiveStartSection => musicOnly
      ? 'music'
      : switch (startSection) {
          'home' when homeHidden => fallbackStartSection,
          'tv' when hideLiveTv => fallbackStartSection,
          'movies' when hideMovies => fallbackStartSection,
          'series' when hideShows => fallbackStartSection,
          'hub' when hideArchive => fallbackStartSection,
          'sports' when sportsTabHidden => fallbackStartSection,
          'music' when !musicOpens || hideMusic => fallbackStartSection,
          final s => s,
        };

  /// Subtitle text size, a factor on the player's own size (two users asked
  /// for bigger/smaller subtitles). Picked in the player's Subtitles menu;
  /// read by `SubtitleOverlay` (Android) and the Windows player's
  /// `SubtitleViewConfiguration`. Device-only: a TV and a phone differ.
  double get subtitleScale => _storage.getSubtitleScale();

  void setSubtitleScale(double value) {
    _storage.setSubtitleScale(value);
    notifyListeners();
  }

  /// Subtitle background, colour and font ([SubtitleStyle]): Settings >
  /// Playback > Audio & subtitles or the player's Subtitles menu > Subtitle
  /// style. Device-only, like the size.
  SubtitleStyle get subtitleStyle => SubtitleStyle(
      background: _storage.getSubtitleBackground(),
      colour: _storage.getSubtitleColour(),
      font: _storage.getSubtitleFont());

  void setSubtitleBackground(String value) {
    _storage.setSubtitleBackground(value);
    notifyListeners();
  }

  void setSubtitleColour(String value) {
    _storage.setSubtitleColour(value);
    notifyListeners();
  }

  void setSubtitleFont(String value) {
    _storage.setSubtitleFont(value);
    notifyListeners();
  }

  /// The choices, smallest first, and their (untranslated) names.
  static const subtitleSizes = [
    (0.6, 'Extra small'),
    (0.8, 'Small'),
    (1.0, 'Normal'),
    (1.25, 'Large'),
    (1.5, 'Extra large'),
  ];

  /// The name of [scale] (nearest choice).
  static String subtitleSizeName(double scale) => subtitleSizes
      .reduce((a, b) => (a.$1 - scale).abs() <= (b.$1 - scale).abs() ? a : b)
      .$2;

  bool get sportsMode => !sportsTabHidden && _storage.getSportsMode();
  Future<void> setSportsMode(bool value) async {
    if (value && hideSportsTrak) {
      hideSportsTrak = false;
      await _storage.setHideSportsTrak(false);
    }
    if (value && sportsOff) {
      sportsOff = false;
      await _storage.setSportsOff(false);
    }
    await _storage.setSportsMode(value);
    notifyListeners();
  }

  bool get sportsHideScores => _storage.getSportsHideScores();
  Future<void> setSportsHideScores(bool value) async {
    await _storage.setSportsHideScores(value);
    notifyListeners();
  }

  bool get transparentPopups => _storage.getTransparentPopups();
  void setTransparentPopups(bool value) {
    _storage.setTransparentPopups(value);
    notifyListeners();
  }

  bool get goalsAlert => _storage.getGoalsAlert();
  void setGoalsAlert(bool value) {
    _storage.setGoalsAlert(value);
    notifyListeners();
  }

  /// Fast startup: see [AppConstants.keyFastStartup]. Read once by the
  /// splash, so a change applies from the next launch.
  bool get fastStartup => _storage.getFastStartup();

  void setFastStartup(bool value) {
    _storage.setFastStartup(value);
    notifyListeners();
  }

  /// VesperTV's own on-screen keyboard on a TV box: see
  /// [AppConstants.keyTvKeyboard] ([TvTextFieldGate]).
  bool get tvKeyboard => _storage.getTvKeyboard();

  /// A keyboard chosen (Settings, or Use on the offer): the offer of
  /// VesperTV's keyboard never comes again ([tvKeyboardAsked]).
  void setTvKeyboard(bool value) {
    _storage.setTvKeyboard(value);
    _storage.setTvKeyboardAsked();
    notifyListeners();
  }

  /// The offer of VesperTV's keyboard was answered, or a keyboard was
  /// picked by hand: [AppConstants.keyTvKeyboardAsked].
  bool get tvKeyboardAsked => _storage.getTvKeyboardAsked();

  void markTvKeyboardAsked() => _storage.setTvKeyboardAsked();

  /// Ask before exiting: see [AppConstants.keyAskBeforeExit] ([AppExit.back]).
  bool get askBeforeExit => _storage.getAskBeforeExit();

  void setAskBeforeExit(bool value) {
    _storage.setAskBeforeExit(value);
    notifyListeners();
  }

  /// TV home screen rows: see [AppConstants.keyLauncherRows].
  bool get launcherRows => _storage.getLauncherRows();

  void setLauncherRows(bool value) {
    _storage.setLauncherRows(value);
    notifyListeners();
  }

  /// The launcher's live games row: see [AppConstants.keyLauncherLive].
  bool get launcherLive => _storage.getLauncherLive();

  /// The launcher's search: see [AppConstants.keyLauncherSearch].
  bool get launcherSearch => _storage.getLauncherSearch();

  void setLauncherSearch(bool value) {
    _storage.setLauncherSearch(value);
    notifyListeners();
  }

  void setLauncherLive(bool value) {
    _storage.setLauncherLive(value);
    notifyListeners();
  }

  /// Update in the background: see [AppConstants.keyBackgroundSync]. Read
  /// once at launch, when a full catalog sync is due.
  bool get backgroundSync => _storage.getBackgroundSync();

  void setBackgroundSync(bool value) {
    _storage.setBackgroundSync(value);
    notifyListeners();
  }

  /// Update while VesperTV is closed (Android): see [ContentUpdates].
  bool get contentUpdates => _storage.getContentUpdates();

  Future<void> setContentUpdates(bool value) async {
    await _storage.setContentUpdates(value);
    notifyListeners();
    await ContentUpdates.schedule(_storage);
  }

  /// Settings > Startup > Open by itself (Android TV boxes): see [AutoStart].
  String get autoStart => _storage.getAutoStart();

  Future<void> setAutoStart(String value) async {
    await _storage.setAutoStart(value);
    notifyListeners();
    await AutoStart.changed();
  }

  /// Read once after the splash; changing it applies on the next launch.
  bool get launchWithProfiles => _storage.getLaunchWithProfiles();

  void setLaunchWithProfiles(bool value) {
    _storage.setLaunchWithProfiles(value);
    notifyListeners();
  }

  /// Locked profiles: minutes away before Who's watching shows again
  /// (0 = every time VesperTV is left). Device-only.
  int get profileRelockMinutes => _storage.getProfileRelockMinutes();

  void setProfileRelockMinutes(int minutes) {
    _storage.setProfileRelockMinutes(minutes);
    notifyListeners();
  }

  bool refinedFinish = false;

  /// Focus style Quiet (`FocusLook`): no glow / gold ring, a light lift and
  /// tint instead. Per viewer.
  bool quietFocus = false;

  void setQuietFocus(bool value) {
    quietFocus = value;
    _storage.setQuietFocus(value);
    notifyListeners();
  }

  void setRefinedFinish(bool value) {
    refinedFinish = value;
    _storage.setRefinedFinish(value);
    notifyListeners();
  }

  Future<void> init() async {
    refinedFinish = _storage.getRefinedFinish();
    quietFocus = _storage.getQuietFocus();
    showClock = _storage.getShowClock();
    playerClock = _storage.getPlayerClock();
    palette = _paletteById(_storage.getPaletteId());
    layoutMode = _storage.getLayoutMode();
    guideViewMode = _storage.getGuideViewMode();
    guideFullVideo = _storage.getGuideFullVideo();
    guideExpanded = _storage.getGuideExpanded();
    guideRowDetails = _storage.getGuideRowDetails();
    guideChannelNumbers = _storage.getGuideChannelNumbers();
    providerChannelNumbers = _storage.getProviderChannelNumbers();
    guideTwoLineNames = _storage.getGuideTwoLineNames();
    guideLogosOnly = _storage.getGuideLogosOnly();
    programmeArt = _storage.getProgrammeArt();
    guideNameWidth = _storage.getGuideNameWidth();
    guideCompact = _storage.getGuideCompact();
    uiSize = _storage.getUiSize();
    mainTabs = _storage.getMainTabs();
    columnLines = _storage.getColumnLines();
    oledBlack = _storage.getOledBlack();
    frostTheme = _storage.getFrostTheme();
    deepBlue = _storage.getDeepBlue();
    guideTextColor = _storage.getGuideTextColor();
    nowPlayingTagColor = _storage.getNowPlayingTagColor();
    frostedTabBar = _storage.getFrostedTabBar();
    guideFocusPreview = _storage.getGuideFocusPreview();
    expandedBrowse = _storage.getExpandedBrowse();
    wideCards = _storage.getWideCards();
    _readPosterLook();
    hideMovies = _storage.getHideMovies();
    hideShows = _storage.getHideShows();
    hideLiveTv = _storage.getHideLiveTv();
    hideSportsTrak = _storage.getHideSportsTrak();
    sportsOff = _storage.getSportsOff();
    hideWhatsNew = _storage.getHideWhatsNew();
    hideArchive = _storage.getHideArchive();
    hideMusic = _storage.getHideMusic();
    hideRecordings = _storage.getHideRecordings();
    hideCatchupGroup = _storage.getHideCatchupGroup();
    hideHistoryGroup = _storage.getHideHistoryGroup();
    hideBrowseHistory = _storage.getHideBrowseHistory();
    recentChannelsGroup = _storage.getRecentChannelsGroup();
    hideMultiview = _storage.getHideMultiview();
    hideHome = _storage.getHideHome();
    showFavouritesTab = _storage.getShowFavouritesTab();
    showNewsTab = _storage.getShowNewsTab();
    onDemandDefault = _tabOfOnDemandId(_storage.getOnDemandDefault());
    _readTabLayout();
    _readColumnTabOrder();
    videoFit = VideoFit.byName(_storage.getVideoFit());
    mixFavoritePlaylists = _storage.getMixFavoritePlaylists();
    showGroupCounts = _storage.getShowGroupCounts();
    keepGroupsOpen = _storage.getKeepGroupsOpen();
    groupsFollowFocus = _storage.getGroupsFollowFocus();
    previewBadges = _storage.getPreviewBadges();
    panelKeepOpen = _storage.getPanelKeepOpen();
    panelZapOnMove = _storage.getPanelZapOnMove();
    dataPool = _storage.getDataPool();
    dataOverlay = _storage.getDataOverlay();
    dataOverlayItems =
        DataOverlayOptions.parseItems(_storage.getDataOverlayItems());
    dataOverlayCorner =
        DataOverlayOptions.corner(_storage.getDataOverlayCorner());
    dataOverlayTransparency =
        DataOverlayOptions.transparency(_storage.getDataOverlayTransparency());
    dataOverlaySize = DataOverlayOptions.size(_storage.getDataOverlaySize());
    dataOverlayShown = _storage.getDataOverlayShown();
    dataOverlayMultiview = _storage.getDataOverlayMultiview();
    TimeFormat.use24h = _storage.getTime24h();
  }

  /// 24-hour vs 12-hour times (see TimeFormat).
  bool get use24h => TimeFormat.use24h;

  void setUse24h(bool value) {
    TimeFormat.use24h = value;
    _storage.setTime24h(value);
    notifyListeners();
  }

  CyberpunkPalette _paletteById(String id) {
    // Blue replaces Habs and its older Green / Orange alias. Resolve on
    // read so existing viewer-scoped keys and backups stay untouched.
    final resolved = id == 'green_orange' || id == 'habs' ? 'blue' : id;
    return AppConstants.cyberpunkPalettes.firstWhere((p) => p.id == resolved,
        orElse: () => AppConstants.cyberpunkPalettes.first);
  }

  void setShowClock(bool value) {
    showClock = value;
    _storage.setShowClock(value);
    notifyListeners();
  }

  void setPlayerClock(bool value) {
    playerClock = value;
    _storage.setPlayerClock(value);
    notifyListeners();
  }

  /// A profile switch only reloads viewer-specific appearance: colours, the
  /// guide layout and the Tabs switches. Device settings (layout, video
  /// compatibility, clock, etc.) stay as they are.
  void reloadPaletteForViewer() {
    palette = _paletteById(_storage.getPaletteId());
    refinedFinish = _storage.getRefinedFinish();
    quietFocus = _storage.getQuietFocus();
    guideViewMode = _storage.getGuideViewMode();
    guideFullVideo = _storage.getGuideFullVideo();
    guideExpanded = _storage.getGuideExpanded();
    guideRowDetails = _storage.getGuideRowDetails();
    guideChannelNumbers = _storage.getGuideChannelNumbers();
    providerChannelNumbers = _storage.getProviderChannelNumbers();
    guideTwoLineNames = _storage.getGuideTwoLineNames();
    guideLogosOnly = _storage.getGuideLogosOnly();
    programmeArt = _storage.getProgrammeArt();
    guideNameWidth = _storage.getGuideNameWidth();
    guideCompact = _storage.getGuideCompact();
    uiSize = _storage.getUiSize();
    mainTabs = _storage.getMainTabs();
    columnLines = _storage.getColumnLines();
    oledBlack = _storage.getOledBlack();
    frostTheme = _storage.getFrostTheme();
    deepBlue = _storage.getDeepBlue();
    guideTextColor = _storage.getGuideTextColor();
    nowPlayingTagColor = _storage.getNowPlayingTagColor();
    frostedTabBar = _storage.getFrostedTabBar();
    guideFocusPreview = _storage.getGuideFocusPreview();
    // Posters (Vertical / Wide + Make it your own) are per viewer.
    wideCards = _storage.getWideCards();
    _readPosterLook();
    // The Tabs switches (and Minimalist, read from storage) are per viewer.
    hideMovies = _storage.getHideMovies();
    hideShows = _storage.getHideShows();
    hideLiveTv = _storage.getHideLiveTv();
    hideSportsTrak = _storage.getHideSportsTrak();
    hideWhatsNew = _storage.getHideWhatsNew();
    hideArchive = _storage.getHideArchive();
    hideMusic = _storage.getHideMusic();
    hideRecordings = _storage.getHideRecordings();
    hideMultiview = _storage.getHideMultiview();
    hideHome = _storage.getHideHome();
    showFavouritesTab = _storage.getShowFavouritesTab();
    showNewsTab = _storage.getShowNewsTab();
    onDemandDefault = _tabOfOnDemandId(_storage.getOnDemandDefault());
    _readTabLayout();
    _readColumnTabOrder();
    hideHistoryGroup = _storage.getHideHistoryGroup();
    hideBrowseHistory = _storage.getHideBrowseHistory();
    notifyListeners();
  }

  void setPalette(CyberpunkPalette newPalette) {
    palette = newPalette;
    _storage.setPaletteId(newPalette.id);
    notifyListeners();
  }

  void setLayoutMode(String mode) {
    layoutMode = mode;
    _storage.setLayoutMode(mode);
    notifyListeners();
  }

  /// 'auto' or a language code ('en', 'fr', 'es', 'it', 'el') (see L10n). Applied before `runApp` in main.dart;
  /// changing it here re-resolves the language and notifies, and main.dart
  /// remounts the home screen so every string is rebuilt.
  String get language => L10n.setting;

  Future<void> setLanguage(String value) async {
    await L10n.apply(value);
    await _storage.setLanguage(value);
    notifyListeners();
  }

  void setGuideViewMode(String mode) {
    guideViewMode = mode;
    _storage.setGuideViewMode(mode);
    notifyListeners();
  }

  void setGuideFullVideo(bool value) {
    guideFullVideo = value;
    _storage.setGuideFullVideo(value);
    notifyListeners();
  }

  /// Full-video Timeline guide background: 0% solid, 100% clear.
  int get guideTransparency => _storage.getGuideTransparency();
  double get guideOverlayOpacity => 1 - guideTransparency / 100;

  void setGuideTransparency(int value) {
    _storage.setGuideTransparency(value);
    notifyListeners();
  }

  /// The player's menus, each on its own (owner, 2026-11-21: the info bar
  /// may look right while the options row is too light): 0 % solid, 100 %
  /// clear; [defaultPlayerMenuTransparency] is their look before the
  /// settings. Bar = the live info bar + the movie / episode bar; options
  /// row = the row of buttons under it.
  static const int defaultPlayerMenuTransparency = 15;
  int get playerBarTransparency => _storage.getPlayerBarTransparency();
  int get playerOptionsTransparency => _storage.getPlayerOptionsTransparency();

  void setPlayerBarTransparency(int value) {
    _storage.setPlayerBarTransparency(value);
    notifyListeners();
  }

  void setPlayerOptionsTransparency(int value) {
    _storage.setPlayerOptionsTransparency(value);
    notifyListeners();
  }

  /// Device-only: trailer playback while browsing movie/show details, opt-in.
  bool get autoTrailers => _storage.getAutoTrailers();

  void setAutoTrailers(bool value) {
    _storage.setAutoTrailers(value);
    notifyListeners();
  }

  /// Device-only: Media Hub's focused card plays the title's trailer, with
  /// sound (owner, 2026-11-26, after ARVIO's rows).
  bool get cardTrailers => _storage.getCardTrailers();

  void setCardTrailers(bool value) {
    _storage.setCardTrailers(value);
    notifyListeners();
  }

  void setExpandedBrowse(bool value) {
    expandedBrowse = value;
    _storage.setExpandedBrowse(value);
    notifyListeners();
  }

  void setWideCards(bool value) {
    wideCards = value;
    _storage.setWideCards(value);
    notifyListeners();
  }

  void setUiSize(String value) {
    uiSize = value;
    _storage.setUiSize(value);
    notifyListeners();
  }

  void setMainTabs(String value) {
    mainTabs = value;
    _storage.setMainTabs(value);
    notifyListeners();
  }

  void setColumnLines(String value) {
    columnLines = value;
    _storage.setColumnLines(value);
    notifyListeners();
  }

  /// OLED black on while Frost is on: Frost goes off (it would draw nothing).
  void setOledBlack(bool value) {
    oledBlack = value;
    _storage.setOledBlack(value);
    _storage.setOledBeforeFrost(false);
    if (value) _deepBlueOff();
    if (value && frostTheme) {
      frostTheme = false;
      _storage.setFrostTheme(false);
    }
    notifyListeners();
  }

  void setGuideTextColor(String value) {
    guideTextColor = value;
    _storage.setGuideTextColor(value);
    notifyListeners();
  }

  void setNowPlayingTagColor(String value) {
    nowPlayingTagColor = value;
    _storage.setNowPlayingTagColor(value);
    notifyListeners();
  }

  void setFrostedTabBar(bool value) {
    frostedTabBar = value;
    _storage.setFrostedTabBar(value);
    notifyListeners();
  }

  /// The old switch (Vesper AI's compact_ui): off leaves Large alone.
  void setCompactUi(bool value) {
    if (value) {
      setUiSize('compact');
    } else if (compactUi) {
      setUiSize('normal');
    }
  }

  void setGuideCompact(bool value) {
    guideCompact = value;
    _storage.setGuideCompact(value);
    notifyListeners();
  }

  void setGuideFocusPreview(bool value) {
    guideFocusPreview = value;
    _storage.setGuideFocusPreview(value);
    notifyListeners();
  }

  void setGuideChannelNumbers(bool value) {
    guideChannelNumbers = value;
    _storage.setGuideChannelNumbers(value);
    notifyListeners();
  }

  void setProviderChannelNumbers(bool value) {
    providerChannelNumbers = value;
    _storage.setProviderChannelNumbers(value);
    notifyListeners();
  }

  void setGuideTwoLineNames(bool value) {
    guideTwoLineNames = value;
    _storage.setGuideTwoLineNames(value);
    notifyListeners();
  }

  void setGuideLogosOnly(bool value) {
    guideLogosOnly = value;
    _storage.setGuideLogosOnly(value);
    notifyListeners();
  }

  void setProgrammeArt(bool value) {
    programmeArt = value;
    _storage.setProgrammeArt(value);
    notifyListeners();
  }

  void setGuideNameWidth(String value) {
    guideNameWidth = value;
    _storage.setGuideNameWidth(value);
    notifyListeners();
  }

  void setGuideRowDetails(bool value) {
    guideRowDetails = value;
    _storage.setGuideRowDetails(value);
    notifyListeners();
  }

  void setGuideExpanded(bool value) {
    guideExpanded = value;
    _storage.setGuideExpanded(value);
    notifyListeners();
  }

  /// B2B VESPER TV: the panel turned On Demand on / off (re-read Movies /
  /// TV Shows, which StorageService answers for it).
  void refreshOnDemand() {
    hideMovies = _storage.getHideMovies();
    hideShows = _storage.getHideShows();
    notifyListeners();
  }

  void setHideMovies(bool value) {
    hideMovies = value;
    _storage.setHideMovies(value);
    notifyListeners();
  }

  void setHideLiveTv(bool value) {
    hideLiveTv = value;
    _storage.setHideLiveTv(value);
    notifyListeners();
  }

  void setSportsOff(bool value) {
    sportsOff = value;
    _storage.setSportsOff(value);
    if (value) _storage.setSportsMode(false);
    notifyListeners();
  }

  void setHideSportsTrak(bool value) {
    hideSportsTrak = value;
    _storage.setHideSportsTrak(value);
    if (value) _storage.setSportsMode(false);
    notifyListeners();
  }

  void setHideShows(bool value) {
    hideShows = value;
    _storage.setHideShows(value);
    notifyListeners();
  }

  void setHideWhatsNew(bool value) {
    hideWhatsNew = value;
    _storage.setHideWhatsNew(value);
    notifyListeners();
  }

  /// On = Crop (the old Fill), off = Fit: Vesper AI's switch.
  void setVideoFill(bool value) =>
      setVideoFit(value ? VideoFit.crop : VideoFit.fit);

  void setVideoFit(VideoFit value) {
    videoFit = value;
    _storage.setVideoFit(value.name);
    notifyListeners();
  }

  void setHideVideoOnSports(bool value) {
    _storage.setHideVideoOnSports(value);
    notifyListeners();
  }

  void setDataPool(bool value) {
    dataPool = value;
    _storage.setDataPool(value);
    notifyListeners();
  }

  void setDataOverlay(bool value) {
    dataOverlay = value;
    _storage.setDataOverlay(value);
    notifyListeners();
  }

  /// Ticks or unticks one line of the overlay.
  void setDataOverlayItem(String id, bool shown) {
    final items = {...dataOverlayItems};
    shown ? items.add(id) : items.remove(id);
    dataOverlayItems = items;
    _storage.setDataOverlayItems(DataOverlayOptions.joinItems(items));
    notifyListeners();
  }

  void setDataOverlayCorner(String corner) {
    dataOverlayCorner = DataOverlayOptions.corner(corner);
    _storage.setDataOverlayCorner(dataOverlayCorner);
    notifyListeners();
  }

  void setDataOverlayTransparency(int percent) {
    dataOverlayTransparency = DataOverlayOptions.transparency(percent);
    _storage.setDataOverlayTransparency(dataOverlayTransparency);
    notifyListeners();
  }

  void setDataOverlaySize(int percent) {
    dataOverlaySize = DataOverlayOptions.size(percent);
    _storage.setDataOverlaySize(dataOverlaySize);
    notifyListeners();
  }

  /// The player's Show / Hide overlay button.
  void toggleDataOverlayShown() {
    dataOverlayShown = !dataOverlayShown;
    _storage.setDataOverlayShown(dataOverlayShown);
    notifyListeners();
  }

  void setDataOverlayMultiview(bool value) {
    dataOverlayMultiview = value;
    _storage.setDataOverlayMultiview(value);
    notifyListeners();
  }

  void setMixGroupPlaylists(bool value) {
    _storage.setMixGroupPlaylists(value);
    notifyListeners();
  }

  void setMixFavoritePlaylists(bool value) {
    mixFavoritePlaylists = value;
    _storage.setMixFavoritePlaylists(value);
    notifyListeners();
  }

  void setShowGroupCounts(bool value) {
    showGroupCounts = value;
    _storage.setShowGroupCounts(value);
    notifyListeners();
  }

  void setKeepGroupsOpen(bool value) {
    keepGroupsOpen = value;
    _storage.setKeepGroupsOpen(value);
    notifyListeners();
  }

  void setGroupsFollowFocus(bool value) {
    groupsFollowFocus = value;
    _storage.setGroupsFollowFocus(value);
    notifyListeners();
  }

  void setPreviewBadges(bool value) {
    previewBadges = value;
    _storage.setPreviewBadges(value);
    notifyListeners();
  }

  void setPanelKeepOpen(bool value) {
    panelKeepOpen = value;
    _storage.setPanelKeepOpen(value);
    notifyListeners();
  }

  void setPanelZapOnMove(bool value) {
    panelZapOnMove = value;
    _storage.setPanelZapOnMove(value);
    notifyListeners();
  }

  void setHideArchive(bool value) {
    hideArchive = value;
    _storage.setHideArchive(value);
    notifyListeners();
  }

  void setHideMusic(bool value) {
    hideMusic = value;
    _storage.setHideMusic(value);
    notifyListeners();
  }

  void setHideRecordings(bool value) {
    hideRecordings = value;
    _storage.setHideRecordings(value);
    notifyListeners();
  }

  void setRecentChannelsGroup(bool value) {
    recentChannelsGroup = value;
    _storage.setRecentChannelsGroup(value);
    notifyListeners();
  }

  void setHideCatchupGroup(bool value) {
    hideCatchupGroup = value;
    _storage.setHideCatchupGroup(value);
    notifyListeners();
  }

  void setHideHistoryGroup(bool value) {
    hideHistoryGroup = value;
    _storage.setHideHistoryGroup(value);
    notifyListeners();
  }

  void setHideBrowseHistory(bool value) {
    hideBrowseHistory = value;
    _storage.setHideBrowseHistory(value);
    notifyListeners();
  }

  void setHideMultiview(bool value) {
    hideMultiview = value;
    _storage.setHideMultiview(value);
    notifyListeners();
  }

  void setHideHome(bool value) {
    hideHome = value;
    _storage.setHideHome(value);
    notifyListeners();
  }

  void setShowNewsTab(bool value) {
    showNewsTab = value;
    _storage.setShowNewsTab(value);
    notifyListeners();
  }

  void setShowFavouritesTab(bool value) {
    showFavouritesTab = value;
    _storage.setShowFavouritesTab(value);
    notifyListeners();
  }

  /// The On Demand tab's default choice (`AppConstants.keyOnDemandDefault`),
  /// per viewer, as a TV home tab id ('Movies', 'TV Shows', the Favourites
  /// tab's). [onDemandOpens] is what OK on On Demand opens.
  late String onDemandDefault;

  void setOnDemandDefault(String tab) {
    onDemandDefault = tab;
    _storage.setOnDemandDefault(onDemandIdOf(tab));
    notifyListeners();
  }

  /// The saved id ('movies' / 'series' / 'favourites') of an On Demand tab.
  static String onDemandIdOf(String tab) => switch (tab) {
        'TV Shows' => 'series',
        AppPreferences.favouritesTab => 'favourites',
        _ => 'movies',
      };

  static String _tabOfOnDemandId(String id) => switch (id) {
        'series' => 'TV Shows',
        'favourites' => AppPreferences.favouritesTab,
        _ => 'Movies',
      };

  // ---- The main tabs' order and More (owner, 2026-12-08) -----------------

  /// Every movable main tab, in the default order: the destinations. More
  /// itself stays last and never moves; Settings, Update Content, Vesper AI,
  /// Sort groups, the window rows and Exit always live in More.
  static const mainTabIds = [
    'Home',
    'search',
    'multiview',
    'sports',
    'TV',
    'ondemand',
    'hub',
    'news',
    'music',
    'recordings',
  ];

  /// In More by default.
  static const defaultMoreTabs = ['recordings'];

  /// The tabs in the pill / column, in order (hidden ones keep their place).
  List<String> tabOrder = [
    for (final id in mainTabIds)
      if (!defaultMoreTabs.contains(id)) id
  ];

  /// The tabs moved into More's menu, in order (after Settings).
  List<String> moreTabs = [...defaultMoreTabs];

  /// The saved layout is the default one.
  bool get tabLayoutIsDefault =>
      _listEquals(tabOrder, _defaultTabs) &&
      _listEquals(moreTabs, defaultMoreTabs);

  static final _defaultTabs = [
    for (final id in mainTabIds)
      if (!defaultMoreTabs.contains(id)) id
  ];

  static bool _listEquals(List<String> a, List<String> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

  /// The layout as saved / given to AI apps: `{"tabs": [...], "more": [...]}`.
  String get tabLayoutJson => jsonEncode({'tabs': tabOrder, 'more': moreTabs});

  /// [raw] (`{"tabs": [...], "more": [...]}`) cleaned up: unknown ids out,
  /// each id once, an id in neither list added at the end of its default
  /// list.
  static (List<String>, List<String>) parseTabLayout(Object? raw) {
    Object? decoded = raw;
    if (raw is String) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        decoded = null;
      }
    }
    final map = decoded is Map ? decoded : const {};
    List<String> ids(Object? list) {
      final seen = <String>{};
      return [
        if (list is List)
          for (final id in list)
            if (mainTabIds.contains('$id') && seen.add('$id')) '$id'
      ];
    }

    final tabs = ids(map['tabs']);
    final more = [
      for (final id in ids(map['more']))
        if (!tabs.contains(id)) id
    ];
    // An id in neither list (a newer tab, a partial list from an AI app):
    // last in its default place's list.
    for (final id in mainTabIds) {
      if (tabs.contains(id) || more.contains(id)) continue;
      (defaultMoreTabs.contains(id) ? more : tabs).add(id);
    }
    return (tabs, more);
  }

  void _readTabLayout() {
    final saved = _storage.getTabOrder();
    if (saved == null) {
      tabOrder = [..._defaultTabs];
      moreTabs = [...defaultMoreTabs];
      return;
    }
    final (tabs, more) = parseTabLayout(saved);
    tabOrder = tabs;
    moreTabs = more;
  }

  /// A new layout ([tabs] in the pill / column, [more] in More's menu),
  /// cleaned up like a saved one.
  void setTabLayout(List<String> tabs, List<String> more) {
    final (cleanTabs, cleanMore) = parseTabLayout({'tabs': tabs, 'more': more});
    tabOrder = cleanTabs;
    moreTabs = cleanMore;
    _storage.setTabOrder(tabLayoutIsDefault ? null : tabLayoutJson);
    notifyListeners();
  }

  /// Reset tab order: the default order, Recordings back in More.
  void resetTabLayout() => setTabLayout(_defaultTabs, defaultMoreTabs);

  // ---- The tabs column's own order (owner, 2026-12-10) -------------------

  /// The left tabs column's movable rows in 1.0.75's order: no On Demand
  /// (Movies, TV Shows and the Favourites tab are rows of their own) and no
  /// More. Vesper, Update Content, Settings, the window rows and Exit stay
  /// fixed under them.
  static const columnTabIds = [
    'Home',
    'search',
    'multiview',
    'sports',
    'TV',
    'Movies',
    'TV Shows',
    favouritesTab,
    'hub',
    'news',
    'music',
    'recordings',
  ];

  /// The column's rows in order (hidden ones keep their place). Apart from
  /// the pill's [tabOrder]: moving one never moves the other.
  List<String> columnTabOrder = [...columnTabIds];

  bool get columnTabOrderIsDefault => _listEquals(columnTabOrder, columnTabIds);

  /// [raw] (a JSON list or a list) cleaned up: unknown ids out, each once,
  /// a missing one (a newer tab) at its default place's end.
  static List<String> parseColumnTabOrder(Object? raw) {
    Object? decoded = raw;
    if (raw is String) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        decoded = null;
      }
    }
    final seen = <String>{};
    final out = [
      if (decoded is List)
        for (final id in decoded)
          if (columnTabIds.contains('$id') && seen.add('$id')) '$id'
    ];
    for (final id in columnTabIds) {
      if (!seen.contains(id)) out.add(id);
    }
    return out;
  }

  void _readColumnTabOrder() {
    final saved = _storage.getColumnTabOrder();
    columnTabOrder =
        saved == null ? [...columnTabIds] : parseColumnTabOrder(saved);
  }

  /// A new order for the tabs column (Move in the column).
  void setColumnTabOrder(List<String> order) {
    columnTabOrder = parseColumnTabOrder(order);
    _storage.setColumnTabOrder(
        columnTabOrderIsDefault ? null : jsonEncode(columnTabOrder));
    notifyListeners();
  }

  /// Reset tab order in the column: 1.0.75's order.
  void resetColumnTabOrder() => setColumnTabOrder(columnTabIds);

  /// The On Demand tab's choices still shown (Settings > Appearance > Tabs):
  /// Movies, Series (id 'TV Shows'), the opt-in Favourites tab. TV is its
  /// own tab.
  List<String> get onDemandTabs => [
        'Movies',
        'TV Shows',
        AppPreferences.favouritesTab,
      ].where((t) => !isTabHidden(t)).toList();

  /// What OK on On Demand opens: [onDemandDefault] when it's still shown,
  /// else the first choice left; null = no choice left (no On Demand tab).
  String? get onDemandOpens {
    final tabs = onDemandTabs;
    return tabs.contains(onDemandDefault) ? onDemandDefault : tabs.firstOrNull;
  }

  /// Settings > Appearance > Minimalist (owner, 2026-11-14): a plain IPTV
  /// player like TiviMate in one switch. No Refined finish; the classic
  /// Timeline guide (preview at the top), compact; groups fold away; no
  /// Home, profiles, Sports Trak or Media Hub; the app opens on TV. Each
  /// one stays its own setting (a tab can be turned back on by itself).
  /// Off puts back what these settings were before it was turned on.
  /// Per viewer (2026-11-25): with other profiles on the device it leaves
  /// the device's own settings alone (Launch with profiles selector, Open
  /// on, Keep groups open), so the others keep theirs; the tabs it hides
  /// already send this viewer's start to TV ([effectiveStartSection]).
  bool get minimalist => _storage.getMinimalist();

  bool get _onlyViewer => _storage.getViewerProfiles().length < 2;

  Future<void> setMinimalist(bool on) async {
    if (on == minimalist) return;
    if (on) {
      final device = _onlyViewer;
      await _storage.setMinimalistBefore(jsonEncode({
        'refinedFinish': refinedFinish,
        'guideViewMode': guideViewMode,
        'guideFullVideo': guideFullVideo,
        'guideCompact': guideCompact,
        if (device) 'keepGroupsOpen': keepGroupsOpen,
        'hideHome': hideHome,
        'hideProfiles': hideProfiles,
        'hideSportsTrak': hideSportsTrak,
        'sportsMode': _storage.getSportsMode(),
        'hideArchive': hideArchive,
        'hideMusic': hideMusic,
        if (device) 'launchWithProfiles': launchWithProfiles,
        if (device) 'startSection': _storage.getStartSection(),
      }));
      await _storage.setMinimalist(true);
      refinedFinish = false;
      await _storage.setRefinedFinish(false);
      guideViewMode = 'timeline';
      await _storage.setGuideViewMode('timeline');
      guideFullVideo = false;
      await _storage.setGuideFullVideo(false);
      guideCompact = true;
      await _storage.setGuideCompact(true);
      if (device) {
        keepGroupsOpen = false;
        await _storage.setKeepGroupsOpen(false);
      }
      hideHome = true;
      await _storage.setHideHome(true);
      await _storage.setHideProfiles(true);
      hideSportsTrak = true;
      await _storage.setHideSportsTrak(true);
      await _storage.setSportsMode(false);
      hideArchive = true;
      await _storage.setHideArchive(true);
      hideMusic = true;
      await _storage.setHideMusic(true);
      if (device) {
        await _storage.setLaunchWithProfiles(false);
        if (const {'home', 'hub', 'sports', 'music'}.contains(startSection)) {
          await _storage.setStartSection('tv');
        }
      }
      notifyListeners();
      return;
    }
    Map<String, dynamic> before = const {};
    try {
      final raw = _storage.getMinimalistBefore();
      if (raw != null) before = Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {}
    T was<T>(String key, T fallback) =>
        before[key] is T ? before[key] as T : fallback;
    refinedFinish = was('refinedFinish', refinedFinish);
    await _storage.setRefinedFinish(refinedFinish);
    guideViewMode = was('guideViewMode', guideViewMode);
    await _storage.setGuideViewMode(guideViewMode);
    guideFullVideo = was('guideFullVideo', guideFullVideo);
    await _storage.setGuideFullVideo(guideFullVideo);
    guideCompact = was('guideCompact', guideCompact);
    await _storage.setGuideCompact(guideCompact);
    if (before.containsKey('keepGroupsOpen')) {
      keepGroupsOpen = was('keepGroupsOpen', keepGroupsOpen);
      await _storage.setKeepGroupsOpen(keepGroupsOpen);
    }
    hideHome = was('hideHome', false);
    await _storage.setHideHome(hideHome);
    await _storage.setHideProfiles(was('hideProfiles', false));
    hideSportsTrak = was('hideSportsTrak', false);
    await _storage.setHideSportsTrak(hideSportsTrak);
    await _storage.setSportsMode(!hideSportsTrak && was('sportsMode', false));
    hideArchive = was('hideArchive', false);
    await _storage.setHideArchive(hideArchive);
    hideMusic = was('hideMusic', false);
    await _storage.setHideMusic(hideMusic);
    if (before.containsKey('launchWithProfiles')) {
      await _storage.setLaunchWithProfiles(was('launchWithProfiles', false));
    }
    final start = before['startSection'];
    if (start is String) {
      await _storage.setStartSection(start);
    } else if (before.containsKey('startSection')) {
      await _storage.clearStartSection();
    }
    await _storage.setMinimalistBefore(null);
    await _storage.setMinimalist(false);
    notifyListeners();
  }
}
