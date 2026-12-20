import '../utils/poster_look.dart';
import '../b2b/haven_look.dart';
import '../utils/title_search.dart';
import '../utils/typing_pause.dart';
import '../widgets/tv_text_field_gate.dart';
import '../widgets/desktop_row_scroller.dart';
import '../widgets/vesper_keyboard.dart';
import 'music/music_screen.dart';
import '../services/home_rows.dart';
import '../services/home_categories.dart';
import '../services/held_key_swallow.dart';
import '../services/music/music_catalog.dart';
import '../services/music/music_player.dart';
import '../widgets/channel_link_dialog.dart';
import '../widgets/game_poster.dart';
import '../widgets/programme_art_view.dart';
import '../widgets/glass_menu.dart';
import '../widgets/group_multi_pick.dart';
import '../utils/focus_look.dart';
import '../utils/frost_look.dart';
import '../widgets/frost_bake.dart';
import '../widgets/frost_glass.dart';
import '../utils/oled_black.dart';
import '../utils/deep_blue.dart';
import '../widgets/deep_blue_backdrop.dart';
import '../utils/name_order.dart';
import '../utils/refined_finish.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show
        RenderAbstractViewport,
        RenderSliverMultiBoxAdaptor,
        ScrollCacheExtent;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import '../models/channel.dart';
import '../models/epg_program.dart';
import '../models/m3u_group.dart';
import '../models/xtream_series.dart';
import '../services/app_preferences.dart';
import '../services/channel_numbers.dart';
import '../services/back_press_swallow.dart';
import '../services/perf_diagnostics.dart';
import '../services/app_exit.dart';
import '../services/apple_tv_menu.dart';
import '../services/desktop_live_recovery.dart';
import '../widgets/desktop_quality_badges.dart';
import '../widgets/desktop_reconnecting_badge.dart';
import '../widgets/desktop_video_status.dart';
import '../services/app_update_service.dart';
import '../services/launch_update.dart';
import '../services/desktop_window.dart';
import '../services/desktop_mini_player.dart';
import '../services/catchup_days.dart';
import '../services/catchup_resume.dart';
import '../widgets/top_notice_overlay.dart';
import '../widgets/pin_pad.dart';
import '../services/parental_pin.dart';
import '../services/epg_service.dart';
import '../services/external_player.dart';
import '../services/recording_service.dart';
import '../widgets/programme_actions.dart';
import 'recordings_screen.dart';
import 'external_player_open.dart';
import '../services/browse_history.dart';
import '../services/playback_service.dart';
import '../services/guide_key.dart';
import '../services/profile_gate.dart';
import '../services/play_on_tv/play_on_tv_items.dart';
import '../services/playlist_manager.dart';
import '../widgets/play_on_tv_sheet.dart';
import '../services/user_groups.dart';
import '../services/storage_service.dart';
import '../services/tracker_sync.dart';
import '../services/tuliprox.dart';
import '../services/tv_pip.dart';
import '../widgets/tv_pip_panel.dart';
import '../services/dispatcharr.dart';
import '../widgets/dispatcharr_record.dart';
import '../services/viewer_profile_service.dart';
import '../utils/scroll_safety.dart';
import '../utils/live_group_sort.dart';
import '../utils/favorite_live_sort.dart';
import '../utils/group_colors.dart';
import '../services/live_group_styles.dart';
import '../widgets/live_style_picker.dart';
import '../widgets/live_style_view.dart';
import '../utils/time_format.dart';
import '../utils/bulk_move.dart';
import '../utils/constants.dart';
import '../utils/display_title.dart';
import '../utils/route_observer.dart';
import '../utils/tv_theme.dart';
import '../utils/image_urls.dart';
import '../widgets/title_hold_menu.dart';
import '../widgets/sort_job_pill.dart';
import '../services/streaming_sort_job.dart';
import '../widgets/tv_dialog_option.dart';
import '../widgets/video_tap_layer.dart';
import '../widgets/catalog_warmup_banner.dart';
import '../widgets/detail_header.dart';
import '../widgets/gap_extent_list.dart';
import '../widgets/guide_updating_cue.dart';
import '../widgets/hd_network_image.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/live_resume_hint.dart';
import '../widgets/mode_button.dart';
import '../widgets/move_to_group_dialog.dart';
import '../widgets/vod_group_pick.dart';
import '../widgets/phone_pill_bar.dart';
import '../widgets/player_controls.dart';
import '../widgets/poster_card.dart';
import '../services/real_4k_channels.dart';
import '../widgets/real_4k_tag.dart';
import '../widgets/rec_cue.dart';
import '../widgets/roll_down_menu.dart';
import '../widgets/tv_top_pill.dart';
import '../widgets/section_label.dart';
import '../widgets/sports_trak_name.dart';
import '../widgets/watch_list_menu.dart';
import '../widgets/whole_words_text.dart';
import '../widgets/settings_scaffold.dart';
import 'catalog_sync_screen.dart';
import 'group_catalog_screen.dart';
import 'desktop_multiview_screen.dart';
import 'desktop_player_screen.dart';
import 'multiview_screen.dart';
import 'movie_detail_screen.dart';
import 'player_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'sports_screen.dart';
import 'archive_screen.dart';
import 'series_detail_screen.dart';
import 'settings/settings_menu_screen.dart';
import '../l10n/l10n.dart';
import '../services/vesper_ai/vesper_ai.dart';
import '../services/vesper_ai/watch_list.dart';
import '../utils/desktop_platform.dart';
import '../utils/app_store.dart';
import '../widgets/tv_canvas.dart';
import '../widgets/plane_video.dart';
import '../widgets/connection_badge.dart';
import '../utils/alpha_build.dart';
import 'vesper_remote/vesper_remote_screen.dart';
import 'vesper_remote/web_remote_qr_screen.dart';
import '../services/news/news_service.dart';
import 'news/news_screen.dart';

/// Directional D-pad focus movement between widgets (arrow keys via the
/// default `FocusTraversalPolicy`) does *not* automatically scroll a newly
/// focused widget into view the way Tab-based traversal does — several
/// rows in this screen's sidebars ended up effectively unreachable by
/// remote for exactly this reason (most recently: a new bottom-of-list
/// button that focus could reach but stayed below the visible viewport,
/// reading as "doesn't exist"). Called from every row's `onFocusChange`
/// rather than added once at the list level, since a `ListView` has no
/// single hook for "one of my descendants just got focused."
///
/// A jump, not an animation (§10 rule): a held arrow restarted the 150 ms
/// scroll on every row, and the groups column stuttered on the Homatics
/// (owner, 2026-11-12).
void _ensureVisible(BuildContext context) {
  Scrollable.ensureVisible(context, alignment: 0.5);
}

/// [node]'s widget is on screen now. Flutter's `FocusAttachment.detach`
/// leaves `FocusNode.context` set after the widget is gone (a lazy list
/// dropped it, a tab change, a carousel loading again), so a non-null
/// context is not enough; a focus request on such a detached node is kept
/// and runs once the node is attached again, taking the remote from
/// wherever it went meanwhile (§10, LOG-HH6T7J, LOG-RRYWKD).
bool _focusNodeBuilt(FocusNode node) => node.context?.mounted ?? false;

/// A 10-foot, remote-friendly alternate to [HomeScreen] for TV boxes/
/// Firesticks. Always dark (streaming-app convention, independent of the
/// phone's light/dark setting) with a Netflix/Apple-TV-style poster-row
/// browse for Movies/TV Shows, and a groups+list+preview layout for Live
/// TV — reusing the same providers/services and even the same
/// [VideoPlayerPane] the phone layout uses; this is a new presentation
/// layer only, not a second copy of the playback/catalog logic.
///
/// Columns collapse progressively as D-pad focus moves right, so a 4-column
/// layout (tabs, groups, channel list, preview) doesn't crowd out the video
/// preview once you're actually browsing the channel list — only the
/// column currently in use (and anything to its right, not yet visited)
/// stays full width.
class TvHomeScreen extends StatefulWidget {
  const TvHomeScreen({
    super.key,
    this.initialTab = 'TV',
    this.startupSportsCovered = false,
    this.startupBrowseCovered = false,
  });

  /// The app resolved the destination before constructing the first frame.
  final String initialTab;
  final bool startupSportsCovered;
  final bool startupBrowseCovered;

  /// The Startup resume's channel for [viewerId], played when the guide
  /// shows (see `_TvHomeScreenState._launchParked`).
  static void resumeWhenBack(Channel channel, String viewerId) =>
      _TvHomeScreenState._launchParked =
          (channel: channel, viewer: viewerId, at: DateTime.now());

  /// The channel [resumeWhenBack] left for [viewerId], taken once; null for
  /// another viewer (a profile switch: never their channel, which could be
  /// in a group hidden for this one) or after an hour.
  @visibleForTesting
  static Channel? takeLaunchParked(String viewerId, {DateTime? now}) {
    final parked = _TvHomeScreenState._launchParked;
    _TvHomeScreenState._launchParked = null;
    if (parked == null) return null;
    final old = (now ?? DateTime.now()).difference(parked.at) >
        const Duration(hours: 1);
    if (parked.viewer != viewerId || old) {
      debugPrint('StartupResume: dropped the launch channel waiting for the '
          'guide (${old ? 'too old' : 'another profile'})');
      return null;
    }
    return parked.channel;
  }

  /// Settings > Playback > Live TV > Keep playing on Home and Sports Trak
  /// off: Sports Trak opened another way than the guide's tabs (a game card
  /// on Home, a launcher row) stops a live channel playing behind it, as the
  /// tabs do; the guide plays it again on return. No TV home = nothing.
  static void parkLiveForPage() {
    final home = _TvHomeScreenState._current;
    if (home == null || !home.mounted) return;
    unawaited(home._parkLiveChannel(resumeOnReturn: true));
  }

  @override
  State<TvHomeScreen> createState() => _TvHomeScreenState();
}

class _TvHomeScreenState extends State<TvHomeScreen>
    with RouteAware
    implements GuideTarget, ChannelNumberTarget {
  String _tab = 'TV';

  @override
  ModalRoute<dynamic>? get guideRoute =>
      mounted ? ModalRoute.of(context) : null;

  /// The remote's Guide button ([GuideKey]): the TV tab with focus on the
  /// playing channel in the guide (the tabs column when nothing plays).
  @override
  void openGuide() {
    if (!mounted) return;
    if (context.read<AppPreferences>().hideLiveTv) return;
    if (_tab != 'TV') {
      _onTabChanged('TV');
      return;
    }
    if (_focusDepth >= 2) return;
    if (context.read<AppPreferences>().guideViewMode == 'timeline') {
      _focusPlayingInGuide();
    } else {
      unawaited(_restoreLiveFocus());
    }
  }

  @override
  void showPlayingGroup() {
    if (!mounted || _tab != 'TV') return;
    // No pick: [_effectiveLiveGroup] resolves the playing channel's group.
    _logGuideGroup('the playing channel\'s group');
    setState(() => _selectedGroup = null);
  }

  @override
  void guideLayoutBehindPlayer() {
    // After the frame: this can come while the home registers (initState).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tab != 'TV' || _focusDepth >= 2) return;
      // No fold animation: tickers are paused under the player, so it ran
      // only once Back showed the home (the tabs and groups flashed, owner
      // +880). Zero-length animations finish without a ticker.
      setState(() {
        _focusDepth = 2;
        _instantColumns = true;
        _holdGuideLayout = true;
      });
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Under the launch's resumed player the home never had guide focus, so
  /// Back's pop gives focus back to what it had (a group row or a tab) for
  /// a few frames before [_focusPlayingInGuide] lands: the columns opened
  /// and folded again (owner, +881). Folded until the guide has focus, or
  /// [didPopNext]'s deadline.
  bool _holdGuideLayout = false;
  DateTime? _holdGuideUntil;

  /// The columns jump to their widths (see [guideLayoutBehindPlayer]);
  /// cleared when the home is on screen again.
  bool _instantColumns = false;

  Duration get _columnSlide =>
      _instantColumns ? Duration.zero : const Duration(milliseconds: 200);

  /// Vesper AI's "open" ([GuideKey.openSection]), through the same openers
  /// as the tabs and the sidebar (Settings PIN, parking, Back to TV).
  @override
  bool openSection(String section, {String? query}) {
    if (!mounted) return false;
    _remoteDest = switch (section) {
      'home' => 'Home',
      'hub' || 'sports' || 'music' || 'search' || 'settings' => section,
      _ => _remoteDest,
    };
    final prefs = context.read<AppPreferences>();
    switch (section) {
      case 'tv' || 'guide':
        if (prefs.hideLiveTv) return false;
        openGuide();
        return true;
      case 'movies':
        if (prefs.hideMovies) return false;
        _onTabChanged('Movies');
        return true;
      case 'series':
        if (prefs.hideShows) return false;
        _onTabChanged('TV Shows');
        return true;
      case 'home':
        if (prefs.homeHidden) return false;
        _openHome();
        return true;
      case 'hub':
        if (prefs.hideArchive) return false;
        _returnToTv = true;
        _parkLiveChannel(resumeOnReturn: true);
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ArchiveScreen(initialQuery: query)));
        return true;
      case 'sports':
        if (prefs.sportsTabHidden) return false;
        unawaited(_openSports());
        return true;
      case 'music':
        if (prefs.musicTabHidden) return false;
        _openMusic(query: query);
        return true;
      case 'group':
        if (prefs.hideLiveTv || query == null) return false;
        unawaited(_openLiveGroup(query));
        return true;
      case 'favourites':
        // Remote buttons: the TV tab's Favourites row.
        if (prefs.hideLiveTv) return false;
        unawaited(_openLiveGroup(_favoritesGroupSentinel));
        return true;
      case 'search':
        unawaited(_pushOverLiveVideo(MaterialPageRoute(
            builder: (_) =>
                SearchScreen(initialScope: _tab, initialQuery: query))));
        return true;
      case 'settings':
        unawaited(_openSettings());
        return true;
    }
    return false;
  }

  /// Vesper's "open PPV": the TV tab on that live group ([title] as the
  /// groups column names it), focus in its channels like a touch pick
  /// (the remote's Back walks back to the groups as usual).
  Future<void> _openLiveGroup(String title) async {
    if (_tab != 'TV') _onTabChanged('TV', restoreLiveFocus: false);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _onGroupSelected(title);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (!(_timelineGuideKey.currentState?.focusEntry() ?? false) &&
        !_col2Scope.hasFocus) {
      _col2Scope.requestFocus();
    }
    if (_focusDepth != 2) setState(() => _focusDepth = 2);
  }

  bool _retrying = false;

  /// Settings > Theme "Full-screen video behind the guide", in effect right
  /// now: Timeline guide on the TV tab, landscape, Android — playing or
  /// not (a dark screen until a channel starts). Set each build. The video then lives in one
  /// full-screen layer behind everything (see [build]) and the corner box
  /// is left empty — never both, a second platform view of the same
  /// controller is the bug LiveResumeHint's doc comment describes.
  bool _fullVideo = false;

  /// Movies/TV Shows showing "What's New" (not on a portrait phone): the
  /// current slide's backdrop fills the whole screen behind everything,
  /// like the detail pages, and passed side columns hide completely on a
  /// TV (same as [_fullVideo]). Set each build.
  bool _fullArt = false;

  /// The What's New slide's landscape backdrop, published by
  /// `_WhatsNewCarousel` for the full-screen layer in [build]. Null = no
  /// backdrop (the carousel then shows the poster beside the text itself).
  final ValueNotifier<_WhatsNewArt?> _whatsNewArt = ValueNotifier(null);

  /// Phone held in portrait: the side-by-side columns don't fit, so only
  /// one is shown at a time (tabs -> groups -> content), [_phonePage]
  /// picks which, and Back walks back through them. Refreshed every build.
  bool _compact = false;

  /// Frost theme on for this screen (set in [build], see [FrostScope]).
  bool _frost = false;

  /// Deep blue on for this build (`AppPreferences.deepBlueOn`).
  bool _deepBlue = false;
  bool _frostWarmed = false;

  /// Frost: the backdrop and the panels lying still on it as one picture
  /// (widgets/frost_bake.dart).
  final FrostBake _frostBake = FrostBake();
  int _phonePage = 2;

  /// [_compact] with Settings > Appearance > Look > Frosted tab bar on
  /// (phones, [FrostedTabBar]): the pages run on down behind the
  /// see-through tab pill ([PhonePillLayout]). Refreshed every build.
  bool _frostedPill = false;

  /// The phone's On Demand sub-pill (Movies · Series · Favourites) is open:
  /// a tap on On Demand opens it, a pick, another slot, a scroll or leaving
  /// the tab closes it (owner, 1267: "the sub menu pill should disappear
  /// when a selection has been made. Clicking on demand again will reopen
  /// it").
  bool _phoneSubOpen = false;

  /// A phone held sideways: the TV layout, but under 500 points tall. The
  /// fixed TV sizes (16 px margins, the title bar, the 160 px preview row)
  /// left room for one guide row on an iPhone 8 / Android phone in
  /// landscape (owner's photos, 2026-11-09): tighter margins, a slim title
  /// bar, a 100 px preview row and Compact guide rows there instead.
  /// Refreshed every build; never on TV boxes or computers.
  bool _shortScreen = false;

  /// Group identity is `(playlistId, title)` now that more than one
  /// playlist can exist (two providers can share a category name), but
  /// this field itself stays a bare title — every place that reads it
  /// back either re-resolves its playlistId itself when it actually needs
  /// one (Favorites-tab selections, via `_favoriteGroupCategory`) or
  /// merges across playlists by title on purpose (Live TV's
  /// `visibleChannels`/`_effectiveLiveGroup`, an accepted edge case if two
  /// playlists ever share an exact live group name).
  String? _selectedGroup;
  String? _focusedTitle;
  String? _focusedImageUrl;

  /// A true landscape TMDB backdrop for whatever's currently focused, when
  /// one's already been enriched — see `_BrowseHero`'s doc comment for why
  /// this is kept separate from [_focusedImageUrl] (a portrait poster/logo)
  /// rather than folded into one fallback chain.
  String? _focusedBackdropUrl;

  /// True while the focused title's backdrop may still arrive (its info
  /// fetch hasn't finished): the hero shows no picture instead of the
  /// portrait poster, so it goes dark -> backdrop rather than poster ->
  /// backdrop (owner: "the old style appears first then the new one").
  /// Cleared once the fetch is done; only then does a title with no
  /// backdrop fall back to its poster.
  bool _focusedArtPending = false;

  /// The stable id of whatever's currently focused in the Movies/TV Shows
  /// browse grid — `_updateBrowseFocus`'s de-dupe key (title alone isn't
  /// unique enough across playlists) and the dwell timer's "is this
  /// still the same thing" guard once it fires.
  String? _focusedId;
  String? _focusedDescription;
  Timer? _descriptionDwellTimer;
  static const _kDescriptionDwell = Duration(milliseconds: 400);

  /// How far right D-pad focus currently is: 0=tabs, 1=groups, 2=list,
  /// 3=preview. Columns with an index below this collapse to an icon-only
  /// strip — "show only the tab you're on", as requested.
  int _focusDepth = 0;

  /// One [FocusScopeNode] per column: tabs, groups-or-browse-groups, and
  /// the last column (catalog browse, or the merged live-list-over-video
  /// region). Flutter's default arrow-key traversal picks the "nearest"
  /// focusable widget by on-screen geometry, which is unreliable once
  /// columns have collapsed to different widths and rows have different
  /// heights — reported as getting "stuck in the groups" unable to go back
  /// left. [_moveColumnFocus] replaces that guesswork with an explicit
  /// jump to the target column's scope, which Flutter then resolves to
  /// whatever was last focused there (or the first focusable item, if
  /// nothing was) — the same fix pattern as [DpadVerticalNav] elsewhere in
  /// this app.
  final FocusScopeNode _col0Scope = FocusScopeNode(debugLabel: 'tv-tabs');
  // Not final — see _onTabChanged, which replaces these with fresh
  // instances on every tab switch specifically (not just cleared) to
  // guarantee no stale focus memory survives, while every other use of
  // these two (_moveColumnFocus, column-to-column movement within the
  // *same* tab) keeps relying on FocusScopeNode's own restore-last-
  // focused-child behavior exactly as the doc comment above describes —
  // that's genuinely desirable there, just not across a tab switch.
  FocusScopeNode _col1Scope = FocusScopeNode(debugLabel: 'tv-col1');
  FocusScopeNode _col2Scope = FocusScopeNode(debugLabel: 'tv-col2');

  /// The initially selected tab row. Focused once at launch (see initState)
  /// so the D-pad cursor starts somewhere visible — before, nothing was
  /// focused until the first key press, which then landed at an arbitrary
  /// spot (top, bottom or inside the channel list).
  final Map<String, FocusNode> _tabFocusNodes = {};
  FocusNode _tabFocusNode(String tab) => _tabFocusNodes.putIfAbsent(
      tab, () => FocusNode(debugLabel: 'tv-tab-$tab'));
  bool _returnToTv = false;
  bool _returnHomeToFavorites = false;
  Timer? _returnBackGuard;

  /// A profile switch remounts this screen (main.dart keys it by viewer)
  /// while Home / Media Hub / Sports Trak can be open over it, and so can
  /// Home as this screen's own tab (phones). The new screen takes the old
  /// one's place: Back from that page returns to the tabs column with its
  /// guard against the press's tail, and Home stays the tab. Without it the
  /// tail of the Back closing Home opened Who's watching (wile.e.coyote,
  /// 2026-11-24). Set in [deactivate], which runs before the new screen's
  /// initState; cleared in [dispose] when no new screen took it.
  static ({bool returnToTv, bool favorites, bool home})? _remountHandOver;

  @override
  void deactivate() {
    if (_returnToTv || _tab == 'Home') {
      _remountHandOver = (
        returnToTv: _returnToTv,
        favorites: _returnHomeToFavorites,
        home: _tab == 'Home',
      );
    }
    super.deactivate();
  }

  /// Moved in the tree, not replaced: nothing to hand over.
  @override
  void activate() {
    super.activate();
    _remountHandOver = null;
  }

  bool _focusRecoveryScheduled = false;
  int _browseFocusRequest = 0;

  void _scheduleFocusRecovery() {
    if (!mounted || _focusRecoveryScheduled) return;
    _focusRecoveryScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusRecoveryScheduled = false;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true || _compact) {
        return;
      }
      final primary = FocusManager.instance.primaryFocus;
      if (primary != null &&
          primary is! FocusScopeNode &&
          _focusNodeBuilt(primary)) {
        return;
      }
      // A move asked for this frame ([_focusWhenBuilt]: after Move to More,
      // a tab moved...) is where the remote goes, not the fallback.
      final asked = _focusAsked;
      if (asked != null && _focusNodeBuilt(asked)) {
        asked.requestFocus();
        return;
      }
      // The section's search: its field, never the tabs (owner on 1291: the
      // keyboard's Search key "brought the focus to the top pill"). Not on
      // a touch screen, where a focused field brings its keyboard up.
      if (_tabSearchOpen && _tabSearchRemote && _focusDepth == 2) {
        if (_focusNodeBuilt(_tabSearchFieldNode)) {
          debugPrint('TabSearch: nothing focused = the field');
          _tabSearchFieldNode.requestFocus();
          return;
        }
      }
      debugPrint('GuideFocus: recovery (nothing focused, depth $_focusDepth)');
      if (_focusDepth == 1 && _focusNodeBuilt(_firstGroupRowFocusNode)) {
        _firstGroupRowFocusNode.requestFocus();
      } else {
        // Never leave a scope itself as the remote's invisible selector.
        _landingNode().requestFocus();
      }
    });
  }

  void _restoreTvTab({bool startOnFavorites = false}) {
    final tab = context.read<AppPreferences>().fallbackTab;
    final resetFavorites = startOnFavorites && tab == 'TV';
    // A Home visit starts TV browsing over, including the groups scope's
    // remembered selector. Hidden TV falls back to a visible tab instead.
    if (_tab != tab || resetFavorites) {
      _onTabChanged(tab, restoreLiveFocus: false);
    }
    // Back from Media Hub: its preview channel again.
    if (_tab == 'TV') {
      _resumeParkedDesktop();
      _resumeParkedLive();
    }
    _timelineFilterController.clear();
    setState(() {
      _focusDepth = 0;
      _phonePage = 1;
      _timelineFilterActive = false;
      _timelineFilterQuery = '';
      if (resetFavorites) {
        _selectedGroup = _favoritesGroupSentinel;
        _focusGroupKeyOnBuild = null;
        _guideFocus.value = (null, null);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        if (resetFavorites) {
          if (_groupsScroll.hasClients) {
            _groupsScroll.jumpTo(0);
          }
          if (_liveListController.hasClients) {
            _liveListController.jumpTo(0);
          }
        }
        _landingNode(tab).requestFocus();
      }
    });
  }

  late final String _initialTab;
  bool _startupSportsCovered = false;

  /// The groups column's first row (What's New, else Favourites): the
  /// magnifier tab hangs on it ([_tabSearchTab]), centred on it at any
  /// Interface size. The other link is the Favourites row's while it isn't
  /// first.
  final _firstGroupLink = LayerLink();
  final _secondGroupLink = LayerLink();

  /// The groups column's own top row — whichever of Favourites/"All"/
  /// "What's New" renders first for the currently active tab (only one of
  /// those three ever mounts at once, so one shared node is safe).
  /// Requested directly instead of trusting `_col1Scope.requestFocus()`'s
  /// own "fall back to the first focusable descendant" behavior (see
  /// [_moveColumnFocus]) — reported directly as unreliable for this
  /// column specifically: the first Right press from the tabs rail left
  /// no visible D-pad cursor anywhere in the groups list at all, and
  /// Up/Down afterward behaved as though focus had actually landed
  /// somewhere mid-list rather than at the top (Up moved further down,
  /// Down jumped to the top) — consistent with focus having landed on the
  /// scope node itself rather than any real row.
  final FocusNode _firstGroupRowFocusNode =
      FocusNode(debugLabel: 'first-group-row');

  /// The Favourites tab's TV Shows rail entry (Movies has
  /// [_firstGroupRowFocusNode]): the Expand catalog grid returns to it.
  final FocusNode _favouriteShowsRailNode =
      FocusNode(debugLabel: 'favourites-shows-rail');

  /// Movies / TV Shows' All row: its Expand catalog returns to it.
  final FocusNode _allRowFocusNode = FocusNode(debugLabel: 'browse-all-row');

  /// Sort groups, drawn in the top bar above the groups column (owner,
  /// 2026-11-11: above Favourites it pushed the groups lower than the
  /// tabs). Its focus belongs to the groups column (`parentNode`), and
  /// Up from Favourites / Down from it are wired by hand.
  final FocusNode _groupSortFocusNode = FocusNode(debugLabel: 'group-sort');

  /// The groups column's "Playlists" row (2+ playlists) — the jump menu's
  /// anchor, and where focus goes back when it's dismissed.
  final FocusNode _playlistsRowFocusNode =
      FocusNode(debugLabel: 'playlists-row');

  /// The groups column (Live TV) / groups rail (Movies, TV Shows) — only
  /// one of them is ever mounted (keyed by tab). Lets the Playlists jump
  /// scroll to rows the lazy list hasn't built yet.
  final ScrollController _groupsScroll = ScrollController();

  /// True once a Left press at the leftmost poster in the browse grid has
  /// found nowhere further left to go, but hasn't yet been confirmed by a
  /// second such press — see [_handleBrowseLeft]. Requiring two in a row
  /// stops one slightly-too-eager Left press from accidentally bouncing
  /// all the way out of the catalog and back to the tabs rail.
  bool _leftEdgeArmed = false;
  Timer? _leftEdgeArmTimer;

  /// Whichever programme block last took focus in the Timeline Guide —
  /// lifted up here (not kept inside [_TimelineGuide]) because the header
  /// that describes it, [_GuideNowPanel], sits above the guide as a
  /// sibling, not inside it. Null until the guide is first navigated,
  /// which is when [_GuideNowPanel] falls back to the playing channel's
  /// own live programme instead.
  /// The Timeline guide's highlighted channel and programme. A notifier,
  /// not State fields: only the programme card listens. A setState here
  /// rebuilt the whole TV home on every D-pad step in the guide (250-420 ms
  /// frames on the Homatics, 2026-11-12).
  final _guideFocus = ValueNotifier<(Channel?, EpgProgram?)>((null, null));

  /// The 3-row full-video guide grows upward by the height of a programme's
  /// details while they're open under a row ([_TimelineGuide.detailsGrow]),
  /// so its three rows stay on screen. Only that guide's box listens.
  final _guideDetailsGrow = _GuideDetailsGrow();
  Channel? get _guideFocusedChannel => _guideFocus.value.$1;
  EpgProgram? get _guideFocusedProgram => _guideFocus.value.$2;

  /// The "double ← for groups" hint's floating overlay — anchored to
  /// whichever poster is actually focused at the moment [_handleBrowseLeft]
  /// arms (via its `RenderBox`, captured once right then, not
  /// continuously tracked — the grid isn't scrolling during this exact
  /// interaction, so a live-tracking `CompositedTransformFollower` would
  /// be solving a problem that doesn't occur here). Requested directly,
  /// twice: first tried next to `_BrowseHero`'s title, corrected to "the
  /// actual poster title" instead — the focused poster's own on-screen
  /// position, not the hero banner's.
  OverlayEntry? _leftEdgeHintOverlay;

  /// Per-category-title [GlobalKey]s attached to each browse row (see
  /// [_buildMoviesBrowse]/[_buildShowsBrowse]) so the Movies/TV Shows
  /// groups column can jump straight to a category instead of filtering
  /// the whole view down to it — a shortcut into the existing catalog
  /// scroll, not a second way of browsing.
  final Map<String, GlobalKey> _groupRowKeys = {};
  final GlobalKey _continueWatchingRowKey = GlobalKey();
  final ScrollController _browseScrollController = ScrollController();

  /// Row identities in on-screen order for whichever browse tab last
  /// built (see [_buildMoviesBrowse]/[_buildShowsBrowse]) — null for the
  /// Continue Watching row when present, `(playlistId, title)` for each
  /// category row after it. Rebuilt on every call (cheap: a list of
  /// tuples), consumed by [_moveBrowseRowFocus] so Up/Down between rows is
  /// an explicit jump to the target row's known first-poster node instead
  /// of relying on Flutter's default directional search across every
  /// poster in every currently-built row. That default search is exactly
  /// what [_handleBrowseLeft] and the groups-column quick-jump
  /// deliberately avoid for the same reason — reported directly as the
  /// whole browse view becoming unresponsive to Up/Down (Back still
  /// worked) once a provider's real catalog — hundreds of categories,
  /// each its own row — replaced far smaller test data.
  List<({String playlistId, String title})?> _browseRowKeys = [];

  /// Index into [_browseRowKeys] for whichever row currently has D-pad
  /// focus — kept up to date by every poster's `onFocusGained` in
  /// [_buildMoviesBrowse]/[_buildShowsBrowse], not just each row's first
  /// card, so Up/Down still resolves correctly after moving right within
  /// a row.
  int? _focusedBrowseRowIndex;

  /// Whether Movies/TV Shows is currently showing the "What's New"
  /// carousel instead of the normal poster catalog. The default on
  /// entering either tab (see [_onTabChanged]) and via the pinned
  /// "What's New" row in the groups column; cleared by picking "All", a
  /// category or Favourites.
  bool _showWhatsNew = false;

  /// Movies/TV Shows showing only favourites (the "Favourites" row in the
  /// groups column): starred titles, then every favourited group — what
  /// the old Favorites tab held. Same lifecycle as [_showWhatsNew].
  bool _showFavorites = false;

  /// Movies / TV Shows showing their History group (owner, 2026-12-11: the
  /// watch history showed only in All's Continue Watching row): the titles
  /// played, newest first ([loadBrowseHistory]). Same lifecycle as
  /// [_showFavorites]. [_browseHistory] is read when the group opens and
  /// kept while it shows, like the TV tab's History ([_historySnapshot]):
  /// a title played from it doesn't jump under the remote. Null = loading.
  bool _showHistory = false;
  List<BrowseHistoryEntry>? _browseHistory;
  int _browseHistoryRun = 0;

  /// The carousel's Play button, owned here (like
  /// [_groupFirstPosterFocusNodes]/[_continueWatchingFirstFocusNode]) so
  /// [_enterBrowseColumn] can hand D-pad focus straight to it. Deliberately
  /// not `autofocus` inside the carousel itself: that fires as soon as the
  /// widget is built — i.e. the instant the tab is switched, while focus is
  /// still meant to be on the tabs rail — and would drag the cursor into
  /// the content column unasked.
  ///
  /// One node per content type, not shared — Movies' and TV Shows'
  /// carousels are two separate `_WhatsNewCarousel` widget instances (only
  /// one ever actually mounted at a time, but still two distinct Elements
  /// over the app's lifetime), and a single `FocusNode` is only ever meant
  /// to be attached to one `Focus`/`InkWell` Element at a time. Release
  /// builds strip the assertion that would catch a bad attach/detach
  /// ordering here, so this was a real, silent crash risk, not just a
  /// style nit.
  final FocusNode _moviesWhatsNewPlayFocusNode =
      FocusNode(debugLabel: 'whats-new-play-movies');
  final FocusNode _showsWhatsNewPlayFocusNode =
      FocusNode(debugLabel: 'whats-new-play-shows');

  /// Groups hidden in the last 30 s ([_pendingKey]): saved as hidden
  /// already (a hide that waited for the timer was lost when the app closed
  /// or the profile changed first, 2026-12-13), but the groups column still
  /// lists them, greyed, with Cancel Hide in their menu.
  final Set<String> _pendingHideGroups = {};
  final Map<String, Timer> _pendingHideTimers = {};

  static const _pendingHideDuration = Duration(seconds: 30);

  /// [_groupRowKeys] and the group rows are keyed by this composite instead
  /// of a bare title — two playlists can share a category name, and a
  /// bare-title key would let one playlist's browse-row-scroll-target state
  /// bleed into another's same-named group.
  String _groupKey(String playlistId, String title) => '$playlistId::$title';

  /// [_groupKey] with the tab: a Movies "Bollywood" and a TV Shows
  /// "Bollywood" are two groups, hidden (and brought back) apart.
  String _pendingKey(String playlistId, String title, String type) =>
      '$type::${_groupKey(playlistId, title)}';

  /// Hides the group now, and keeps its greyed row for
  /// [_pendingHideDuration]. [type]: the tab the group is on (a Movies / TV
  /// Shows category hides on its own tab only).
  void _startPendingHide(String playlistId, String title,
      [String type = 'tv']) {
    final key = _pendingKey(playlistId, title, type);
    _pendingHideTimers[key]?.cancel();
    // Before the hide: the row must never leave the column in between.
    setState(() => _pendingHideGroups.add(key));
    _pendingHideTimers[key] = Timer(_pendingHideDuration, () {
      _pendingHideTimers.remove(key);
      if (!mounted) return;
      setState(() => _pendingHideGroups.remove(key));
    });
    unawaited(context
        .read<PlaylistManager>()
        .setGroupHidden(playlistId, title, true, type: type));
  }

  /// Cancel Hide: the group shows again, saved at once too.
  Future<void> _cancelPendingHide(String playlistId, String title,
      [String type = 'tv']) async {
    final key = _pendingKey(playlistId, title, type);
    _pendingHideTimers.remove(key)?.cancel();
    final shown = context
        .read<PlaylistManager>()
        .setGroupHidden(playlistId, title, false, type: type);
    await shown;
    // After it shows again: the row must never leave the column in between.
    // A new Hide meanwhile (its timer runs) keeps its greyed row.
    if (mounted && !_pendingHideTimers.containsKey(key)) {
      setState(() => _pendingHideGroups.remove(key));
    }
  }

  /// The group's row is greyed: hidden in the last 30 s, and still hidden
  /// (Group Management, the editor or a sync can show it again meanwhile).
  bool _isPendingHide(
          PlaylistManager playlist, String playlistId, String title,
          [String type = 'tv']) =>
      _pendingHideGroups.contains(_pendingKey(playlistId, title, type)) &&
      playlist.isGroupSavedHidden(playlistId, type, title);

  /// The groups columns list [g]: shown, locked with the PIN (with a lock),
  /// or just hidden (greyed, in its place).
  bool _columnLists(PlaylistManager playlist, M3uGroup g) =>
      !g.isHidden ||
      playlist.listsLockedGroup(g) ||
      _isPendingHide(playlist, g.playlistId, g.title, g.type);

  /// Long-press menu for a real category row — "add/remove favorites"
  /// (the whole group's channels, not one at a time) and hide/cancel-hide.
  /// [category] is 'vod'/'series' for a Movies/TV Shows group (enables the
  /// "Expand catalog" option — see [GroupCatalogScreen]'s doc comment) or
  /// null for a Live TV group, which has no poster-grid concept to expand
  /// into.
  Future<void> _showGroupOptions(String playlistId, String title,
      {String? category}) async {
    final playlist = context.read<PlaylistManager>();
    final isFavorited = playlist.isGroupFavorited(playlistId, title);
    final isPending =
        _isPendingHide(playlist, playlistId, title, category ?? 'tv');
    final hasLock = playlist.hasGroupLock(playlistId, title);
    final opened = hasLock && !playlist.isGroupLockedNow(playlistId, title);
    // A Movies / TV Shows category's own name (renamed: display only).
    final label = category == null
        ? null
        : playlist.categoryLabel(playlistId, category, title);

    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 280,
        title:
            Text(label ?? title, maxLines: 1, overflow: TextOverflow.ellipsis),
        children: [
          if (category != null)
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop('expand'),
              child: Text(tr('Expand catalog')),
            ),
          // Movies / TV Shows: the category as its own row on Home.
          if (category != null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('home'),
              child: Text(
                  playlist.categoryOnHome(playlistId, category, title)
                      ? tr('Remove from Home')
                      : tr('Show on Home')),
            ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('favorite'),
            child: Text(isFavorited
                ? tr('Remove from Favourites')
                : tr('Add to Favourites')),
          ),
          // Live groups (the colour shows in the groups column).
          if (category == null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('color'),
              child: Text(tr('Colour…')),
            ),
          TvDialogOption(
            onPressed: () =>
                Navigator.of(context).pop(isPending ? 'cancel_hide' : 'hide'),
            child: Text(isPending ? tr('Cancel Hide') : tr('Hide Group')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('move'),
            child: Text(tr('Move Up / Down')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('move_top'),
            child: Text(tr('Move to Top')),
          ),
          // Live groups: tick several, then move or hide them together.
          if (category == null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('select'),
              child: Text(tr('Select…')),
            ),
          // Not on a kid profile: a rename is the playlist's, for every
          // viewer. Movies / TV Shows categories too (di5cord20, Discord,
          // 2026-12-10): renamed on their own tab only.
          if (!playlist.activeViewerRestricted) ...[
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('rename'),
              child: Text(tr('Rename…')),
            ),
            if (category == null
                ? playlist.isLiveGroupRenamed(playlistId, title)
                : label != null)
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('rename_reset'),
                child: Text(tr("Use the provider's name")),
              ),
          ],
          // Live: an own channel group; Movies / TV Shows: an own group of
          // titles (owner, 2026-12-19: by hand, not only by an AI).
          TvDialogOption(
            onPressed: () => Navigator.of(context)
                .pop(category == null ? 'new_group' : 'new_vod_group'),
            child: Text(tr('New group…')),
          ),
          // The parental PIN on this group (owner, 2026-12-04): its
          // channels / titles stay out of sight until the PIN opens it.
          if (!hasLock)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('lock'),
              child: Text(tr('Lock with PIN')),
            ),
          if (opened)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('lock_again'),
              child: Text(tr('Lock again now')),
            ),
          if (hasLock)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('unlock'),
              child: Text(tr('Remove the PIN lock')),
            ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('settings'),
            child: Text(tr('Settings')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if ((choice == 'move' || choice == 'move_top') && _tab == 'TV') {
      final manager = context.read<PlaylistManager>();
      // Mixed and sorted A-Z: the move starts from the list as shown.
      if (manager.mixGroupPlaylists &&
          context.read<AppPreferences>().liveGroupSort !=
              LiveGroupSort.provider) {
        await manager.setMixedGroupOrder([
          for (final g in _liveColumnGroups(manager))
            PlaylistManager.mixedGroupKey(g.playlistId, g.title)
        ]);
        if (!mounted) return;
      }
      context.read<AppPreferences>().setLiveGroupSort(LiveGroupSort.provider);
    }
    switch (choice) {
      case 'move':
        setState(() {
          _movingGroupKey = _groupKey(playlistId, title);
          _movingGroupType = category ?? 'tv';
        });
      case 'move_top':
        await _moveGroupToTop(playlistId, title, category ?? 'tv');
      case 'expand':
        // A locked category: the PIN first.
        if (playlist.isGroupLockedNow(playlistId, title)) {
          if (!await _askGroupPin() || !mounted) return;
          playlist.openGroupLock(playlistId, title);
        }
        if (!mounted) return;
        // Flutter's default "restore previous focus on pop" doesn't land
        // back correctly here — reported directly: back from the catalog
        // landed on the tabs column instead of staying on groups. Likely
        // the SimpleDialog-then-push combination (unlike _openMovie/
        // _openSeries, pushed directly from a tap with no dialog in
        // between) confuses it. Explicit beats default, same as every
        // other focus problem already fixed in this app: re-enter the
        // groups column on return rather than trusting restoration.
        Navigator.of(context)
            .push(MaterialPageRoute(
                builder: (_) => GroupCatalogScreen(
                    category: category!, playlistId: playlistId, title: title)))
            .then((_) {
          if (!mounted) return;
          setState(() => _focusDepth = 1);
          _col1Scope.requestFocus();
        });
      case 'home':
        await _toggleCategoryOnHome(
            HomeCategory(playlistId, category!, title));
      case 'favorite':
        playlist.setGroupFavorited(playlistId, title, !isFavorited);
      case 'color':
        await _pickGroupColor(playlistId, title);
      case 'hide':
        _startPendingHide(playlistId, title, category ?? 'tv');
      case 'cancel_hide':
        await _cancelPendingHide(playlistId, title, category ?? 'tv');
      case 'rename' when category != null:
        final name = await askGroupRename(context, label ?? title);
        if (name != null && mounted) {
          await playlist.renameCategory(playlistId, category, title, name);
        }
      case 'rename_reset' when category != null:
        await playlist.renameCategory(playlistId, category, title, '');
      case 'rename':
        final name = await askGroupRename(context, title);
        if (name != null && mounted) {
          await _renameLiveGroup(playlistId, title, name);
        }
      case 'rename_reset':
        await _renameLiveGroup(playlistId, title, '');
      case 'new_group':
        await _createMyGroup();
      case 'new_vod_group':
        await _createMyVodGroup();
      case 'select':
        final g = playlist.tvGroups
            .where((g) => g.playlistId == playlistId && g.title == title)
            .firstOrNull;
        if (g != null) _groupSelection.value = {_groupKey(playlistId, title): g};
      case 'settings':
        await _openSettings();
      case 'lock':
        await _lockGroup(playlistId, title, category ?? 'tv');
      case 'lock_again':
        playlist.closeGroupLocks();
        await _stopLockedPlayback();
      case 'unlock':
        if (!await _askGroupPin() || !mounted) return;
        await playlist.setGroupLocked(playlistId, title, false,
            tab: category ?? 'tv');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(tr('The PIN lock is off for {group}.', {'group': title})),
          duration: const Duration(seconds: 3),
        ));
    }
  }

  // --- Groups locked with the parental PIN (owner, 2026-12-04) ----------

  /// The parental PIN for a group lock. None set yet: locking ([create])
  /// sets it first (the same PIN as locked profiles); opening needs none.
  Future<bool> _askGroupPin({bool create = false}) async {
    final pin = context.read<ParentalPin>();
    if (!pin.isSet) {
      if (!create) return true;
      return setupPinFlow(context);
    }
    return promptForPin(context);
  }

  Future<void> _lockGroup(String playlistId, String title, String tab) async {
    if (!await _askGroupPin(create: true) || !mounted) return;
    await context
        .read<PlaylistManager>()
        .setGroupLocked(playlistId, title, true, tab: tab);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(
          '{group} is locked with the PIN. Its channels show again once the PIN opens it.',
          {'group': title})),
      duration: const Duration(seconds: 4),
    ));
    await _stopLockedPlayback();
  }

  /// [action] for [group]; locked with the PIN: the PIN first, then the
  /// group opens for this run (a Movies / TV Shows [category] loads its
  /// titles before [action]).
  Future<void> _ifGroupOpen(
      PlaylistManager playlist, M3uGroup group, VoidCallback action,
      {String? category}) async {
    if (!playlist.isGroupLockedNow(group.playlistId, group.title)) {
      action();
      return;
    }
    if (!await _askGroupPin() || !mounted) return;
    playlist.openGroupLock(group.playlistId, group.title);
    if (category != null) {
      await playlist.ensureCategoriesLoaded(
          group.playlistId, [group.title], category);
      if (!mounted) return;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    action();
  }

  /// A closed lock on a group locked now, an open one on a group the PIN
  /// opened; null without a lock.
  IconData? _groupLockIcon(PlaylistManager playlist, M3uGroup group) {
    if (!playlist.hasGroupLock(group.playlistId, group.title)) return null;
    return playlist.isGroupLockedNow(group.playlistId, group.title)
        ? Icons.lock
        : Icons.lock_open;
  }

  /// The live group picked is locked with the PIN: what the list or the
  /// guide shows in place of its channels.
  Widget? _lockedGroupNotice(PlaylistManager playlist) {
    final group = _effectiveLiveGroup(playlist);
    if (group == null || !playlist.isGroupTitleLockedNow(group)) return null;
    return const _LockedGroupNotice();
  }

  /// The channel playing is in a group locked now: it stops.
  Future<void> _stopLockedPlayback() async {
    final playlist = context.read<PlaylistManager>();
    final playback = context.read<PlaybackService>();
    final playing = _playingLive(playback) ?? playback.currentChannel;
    if (playing == null || !playlist.isChannelLocked(playing)) return;
    if (usesMediaKitTarget) {
      DesktopMiniPlayer.instance.clear();
    } else {
      await playback.stop();
    }
  }

  /// Hold OK on a live group (or an own group: [playlistId] null) >
  /// Colour… (owner, 2026-11-25): No colour + `GroupColor.presets`, the
  /// current one focused and ticked, and Select more groups… (several
  /// groups, one colour). The row wears it at rest.
  Future<void> _pickGroupColor(String? playlistId, String title) async {
    final playlist = context.read<PlaylistManager>();
    final picked = await _askGroupColor(
        playlist.groupColorOf(playlistId, title),
        selectMore: true);
    if (picked == null || !mounted) return;
    if (picked == _selectMoreGroups) {
      await _colorManyGroups(playlistId, title);
      return;
    }
    await playlist.setGroupColor(
        playlistId, title, picked.isEmpty ? null : picked);
  }

  static const _selectMoreGroups = '__more__';
  static const _liveStylesChoice = '__live__';

  /// Colour… on Favourites / History / Catch-up / Recently added: kept with
  /// the own groups' colours under these keys (the rows' sentinels). Also
  /// the History group's own sentinel since it opens in the guide like the
  /// others (owner, 2026-12-10; it was a popup of 10 names).
  static const _historyColorKey = '__history__';

  /// The History group's channels while it shows: read when it opens and
  /// kept until another group shows, so a channel played from it doesn't
  /// jump to the top under the remote. Remove from History and Delete
  /// watched history change it in place.
  List<Channel>? _historySnapshot;
  static const _historyGroupMax = 30;

  /// A saved colour id that names a live style ([LiveGroupStyles]), else
  /// null.
  static String? _liveStyleIdOf(String? colorId) =>
      LiveGroupStyles.isStyleId(colorId) ? colorId : null;

  /// One colour for a saved id (Select more groups' dots): a preset's, or
  /// a live style's main colour.
  static Color? _swatchOf(String? colorId) =>
      GroupColor.of(colorId) ??
      LiveGroupStyles.instance.styleOf(colorId)?.swatch;

  /// The colour menu: a preset id, a live style's `style:<id>` (Live
  /// styles… opens the bank), '' = No colour, [_selectMoreGroups], null =
  /// closed. [currentId] = the saved colour id.
  Future<String?> _askGroupColor(String? currentId,
      {bool selectMore = false, int? count}) async {
    final current = GroupColor.byId(currentId);
    final currentStyle = _liveStyleIdOf(currentId);
    final none = current == null && currentStyle == null;
    Widget choice(Color? color, String name, bool on) => Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: color == null
                    ? Border.all(color: Colors.white54, width: 1.5)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(name,
                  style: TextStyle(color: color ?? Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            if (on) const Icon(Icons.check, size: 18, color: Colors.white),
          ],
        );
    final picked = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 280,
        title: Text(count == null
            ? tr('Group colour')
            : tr('Colour for {count} groups', {'count': '$count'})),
        children: [
          TvDialogOption(
            autofocus: none,
            onPressed: () => Navigator.of(context).pop(''),
            child: choice(null, tr('No colour'), none),
          ),
          for (final c in GroupColor.presets)
            TvDialogOption(
              autofocus: c == current,
              onPressed: () => Navigator.of(context).pop(c.id),
              child: choice(c.color, tr(c.name), c == current),
            ),
          // Moving backgrounds from the bank on the site (owner,
          // 2026-11-26): snowflakes, shooting stars, sports...
          TvDialogOption(
            autofocus: currentStyle != null,
            onPressed: () => Navigator.of(context).pop(_liveStylesChoice),
            child: Row(children: [
              const Icon(Icons.auto_awesome,
                  size: 18, color: Color(0xFFFFD54F)),
              const SizedBox(width: 12),
              Expanded(child: Text(tr('Live styles…'))),
              if (currentStyle != null)
                const Icon(Icons.check, size: 18, color: Colors.white),
            ]),
          ),
          if (selectMore)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop(_selectMoreGroups),
              child: Row(children: [
                const Icon(Icons.checklist, size: 18, color: Colors.white70),
                const SizedBox(width: 12),
                Expanded(child: Text(tr('Select more groups…'))),
              ]),
            ),
        ],
      ),
    );
    if (picked != _liveStylesChoice || !mounted) return picked;
    return showLiveStylePicker(context, currentId: currentStyle, count: count);
  }

  /// The name Favourites / History / Catch-up / Recently added show.
  String _specialRowName(String key) => switch (key) {
        _favoritesGroupSentinel => tr('Favourites'),
        _historyColorKey => tr('History'),
        _catchupGroupSentinel => tr('Catch-up'),
        _ => tr('Recently added'),
      };

  /// Hold OK on Favourites / History / Catch-up / Recently added (owner,
  /// 2026-11-26: colours for them too): Colour… first, then what a hold
  /// did before (clear favourites, delete the history, the catch-up
  /// playlists).
  Future<void> _specialRowMenu(String key) async {
    final (String? action, Future<void> Function()? run) = switch (key) {
      _favoritesGroupSentinel => (
          tr('Clear favourites…'),
          _confirmClearFavorites
        ),
      _historyColorKey => (
          tr('Delete watched history…'),
          _confirmClearChannelHistory
        ),
      _catchupGroupSentinel => (
          tr('Catch-up playlists'),
          _showCatchupPlaylists
        ),
      _ => (null, null),
    };
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 280,
        title: Text(_specialRowName(key),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        children: [
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop('color'),
            child: Text(tr('Colour…')),
          ),
          if (action != null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('action'),
              child: Text(action),
            ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'color') await _pickGroupColor(null, key);
    if (choice == 'action') await run?.call();
  }

  /// Colour… > Select more groups… (owner, 2026-11-25): tick the groups of
  /// the groups column (own groups, then each playlist's, as shown; the
  /// group the menu was opened on ticked and focused), then one colour for
  /// all of them.
  Future<void> _colorManyGroups(String? playlistId, String title) async {
    final playlist = context.read<PlaylistManager>();
    final sort = context.read<AppPreferences>().liveGroupSort;
    final visible = _withoutHiddenPlaylists(
        playlist.tvGroups
            .where((g) => _columnLists(playlist, g))
            .toList(),
        'tv');
    final specials = {
      _favoritesGroupSentinel,
      if (_showHistoryGroup) _historyColorKey,
      if (_showCatchupGroup) _catchupGroupSentinel,
      if (_showRecentGroup) _recentGroupSentinel,
    };
    final groups = <(String?, String)>[
      for (final key in specials) (null, key),
      for (final t in sort.sorted(playlist.userGroups, (t) => t)) (null, t),
      for (final g in _orderLiveGroups(playlist, visible, sort))
          (g.playlistId, g.title),
    ];
    final manyPlaylists = visible.map((g) => g.playlistId).toSet().length > 1;
    final start = groups.indexOf((playlistId, title));
    final ticked = await showGroupMultiPick(
      context,
      title: tr('Select more groups…'),
      action: (n) => tr('Choose a colour ({count})', {'count': '$n'}),
      start: math.max(0, start),
      entries: [
        for (final (id, t) in groups)
          GroupPickEntry(
            title: id == null && specials.contains(t) ? _specialRowName(t) : t,
            detail: id == null
                ? (specials.contains(t) ? null : tr('My groups'))
                : manyPlaylists
                    ? playlist.playlistNameFor(id)
                    : null,
            color: _swatchOf(playlist.groupColorOf(id, t)),
            checked: id == playlistId && t == title,
          ),
      ],
    );
    if (ticked == null || ticked.isEmpty || !mounted) return;
    final picked = await _askGroupColor(
        playlist.groupColorOf(playlistId, title),
        count: ticked.length);
    if (picked == null || picked == _selectMoreGroups || !mounted) return;
    await playlist.setGroupColorMany(
        [for (final i in ticked) groups[i]], picked.isEmpty ? null : picked);
  }

  /// Hold OK on a live group > Rename… / Use the provider's name ('').
  /// Same as the playlist editor's Groups tab: a name another group of the
  /// playlist has merges them; Use the provider's name splits them again.
  Future<void> _renameLiveGroup(
      String playlistId, String title, String name) async {
    final playlist = context.read<PlaylistManager>();
    final wanted = name.trim();
    if (wanted == title) return;
    if (playlist.isUserGroup(wanted)) {
      _groupNameTaken(wanted);
      return;
    }
    final merges = wanted.isNotEmpty &&
        playlist.liveGroupTitles(playlistId).contains(wanted);
    // Renaming a group hidden a moment ago brings it back, as Cancel Hide
    // does: its greyed row goes by the old title.
    if (_isPendingHide(playlist, playlistId, title)) {
      await _cancelPendingHide(playlistId, title);
    }
    final to = await playlist.renameLiveGroup(playlistId, title, name);
    if (to == null || !mounted) return;
    setState(() {
      if (_selectedGroup == title) _selectedGroup = to;
      _focusGroupKeyOnBuild = _groupKey(playlistId, to);
    });
    if (merges) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
            '{group} now holds both groups. Hold OK on it > Use the provider\'s name to split them.',
            {'group': to})),
        duration: const Duration(seconds: 5),
      ));
    }
  }

  void _groupNameTaken(String name) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(tr('You already have a group named {group}.', {'group': name})),
      duration: const Duration(seconds: 4),
    ));
  }

  /// Settings > Interface > Tabs > "Open groups as expanded catalog": a
  /// Movies / TV Shows group opens the Expand catalog grid directly, and
  /// Back returns to the groups column (same as the hold menu's Expand).
  /// Hold OK on a Movies / TV Shows category > Show on Home / Remove from
  /// Home. Adding one also brings the "Your categories" row back if it was
  /// hidden.
  Future<void> _toggleCategoryOnHome(HomeCategory category) async {
    final playlist = context.read<PlaylistManager>();
    final storage = context.read<StorageService>();
    final on = !playlist.categoryOnHome(
        category.playlistId, category.type, category.title);
    await playlist.setCategoryOnHome(category, on);
    final rows = HomeRows.load(storage);
    if (on && rows.hidden.contains(HomeRowKind.iptvRows)) {
      rows.setHidden(HomeRowKind.iptvRows, false);
      await rows.save(storage);
    }
    HomeRows.editedElsewhere.value++;
  }

  void _openExpandedCatalog(String category, String playlistId, String title) {
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => GroupCatalogScreen(
                category: category, playlistId: playlistId, title: title)))
        .then((_) {
      if (!mounted) return;
      setState(() => _focusDepth = 1);
      _col1Scope.requestFocus();
    });
  }

  /// Stands in for a playlist id on the viewer's own groups' rows: they
  /// belong to no playlist (see `UserGroups`), so a playlist's hidden
  /// groups or a Playlists-menu hide never touch them.
  static const _myGroupsId = '__my_groups__';

  /// Same for the viewer's own Movies / TV Shows groups (`UserVodGroups`,
  /// owner 2026-12-18: an AI sorts the catalog into Netflix, Disney+...).
  static const _myVodGroupsId = '__my_vod_groups__';

  String get _vodKind => _tab == 'TV Shows' ? 'series' : 'vod';

  /// OK on an own Movies / TV Shows group in the groups column: its row,
  /// or its Expand catalog with Open groups as expanded catalog.
  void _openMyVodGroup(String title) {
    _endTabSearch();
    if (context.read<AppPreferences>().expandedBrowse &&
        context.read<PlaylistManager>().hasCatalogDb) {
      _expandMyVodGroup(title);
      return;
    }
    _leaveWhatsNewThen(() => _scrollToBrowseGroup(_myVodGroupsId, title));
  }

  /// An own group's Expand catalog: All's grid over its titles only (a
  /// sorted group holds tens of thousands), in the categories the viewer
  /// sees.
  void _expandMyVodGroup(String title) {
    final playlist = context.read<PlaylistManager>();
    final kind = _vodKind;
    final groups = <String, List<String>>{};
    for (final g in playlist.visibleCatalogCategories(kind)) {
      (groups[g.playlistId] ??= []).add(g.title);
    }
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => GroupCatalogScreen.all(
                category: kind,
                title: title,
                groups: groups,
                ids: playlist.vodGroupIds(kind, title))))
        .then((_) {
      if (!mounted) return;
      setState(() => _focusDepth = 1);
      _col1Scope.requestFocus();
    });
  }

  /// Hold OK on an own Movies / TV Shows group.
  Future<void> _showMyVodGroupOptions(String title) async {
    final playlist = context.read<PlaylistManager>();
    final kind = _vodKind;
    final group = playlist.vodGroupNamed(kind, title);
    if (group == null) return;
    final job = StreamingSortJob.instance;
    final sorting =
        group.auto != null && (job?.running ?? false) && job?.kind == kind;
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          maxWidth: 320,
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          children: [
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop('expand'),
              child: Text(tr('Expand catalog')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('rename'),
              child: Text(tr('Rename…')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('delete_group'),
              child: Text(tr('Delete this group')),
            ),
            if (playlist.vodCategoriesHidden(kind))
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('show_categories'),
                child: Text(tr("Show the provider's categories again")),
              ),
            if (sorting)
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('stop_sort'),
                child: Text(tr('Stop sorting titles')),
              ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Cancel')),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'expand':
        _expandMyVodGroup(title);
      case 'rename':
        final name = await askGroupRename(context, title);
        if (name == null || name.trim().isEmpty || !mounted) return;
        if (name.trim() == title) return;
        final to = await playlist.renameVodGroup(kind, title, name);
        if (!mounted) return;
        if (to == null) {
          _groupNameTaken(name.trim());
          return;
        }
        setState(() => _focusGroupKeyOnBuild = _groupKey(_myVodGroupsId, to));
      case 'delete_group':
        await playlist.deleteVodGroup(kind, title);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(
              '{group} deleted. Its titles stay in their categories.',
              {'group': title})),
          duration: const Duration(seconds: 3),
        ));
      case 'show_categories':
        await playlist.setVodCategoriesHidden(kind, null);
      case 'stop_sort':
        await job?.stop();
    }
  }

  /// The own groups in the Movies / TV Shows groups column, after All.
  List<Widget> _myVodGroupRailRows(PlaylistManager playlist,
      {required bool collapsed, required bool showCounts}) {
    // The saved groups are read on first use (off the UI isolate when big):
    // the column asks too, or after a restart it listed none until something
    // else read them (owner, 2026-12-19: "this morning they were wiped", back
    // after an AI listed them).
    unawaited(playlist.ensureVodGroupsRead());
    return [
        for (final g in playlist.vodGroupsOf(_vodKind))
          _GroupRow(
            key: ValueKey(_groupKey(_myVodGroupsId, g.title)),
            icon: Icons.bookmarks_rounded,
            label: g.title,
            count: showCounts ? g.count : null,
            selected: false,
            collapsed: collapsed,
            fontSize: _groupFontSize,
            onTap: () => _openMyVodGroup(g.title),
            onLongPress: () => _showMyVodGroupOptions(g.title),
            focusOnBuild:
                _focusGroupKeyOnBuild == _groupKey(_myVodGroupsId, g.title),
            onFocusedOnBuild: () => _focusGroupKeyOnBuild = null,
          ),
      ];
  }

  /// The own groups' rows after Favourites, posters like a category's
  /// (each group's first titles, `PlaylistManager.vodGroupItems`). Hold OK
  /// on a title: its menu with Remove from {group} first.
  ({List<Widget> rows, List<({String playlistId, String title})> keys})
      _buildMyVodGroupRows(PlaylistManager playlist,
          {required int firstRowIndex}) {
    final kind = _vodKind;
    unawaited(playlist.ensureVodGroupRows(kind));
    final storage = context.read<StorageService>();
    final rows = <Widget>[];
    final keys = <({String playlistId, String title})>[];
    for (final g in playlist.vodGroupsOf(kind)) {
      final items = playlist.vodGroupItems(kind, g.title);
      if (items.isEmpty) continue;
      final title = g.title;
      final rowKey = _keyForGroup(_myVodGroupsId, title);
      final rowIndex = firstRowIndex + rows.length;
      keys.add((playlistId: _myVodGroupsId, title: title));
      void focused() {
        _ensureRowVisible(rowKey);
        _setFocusedBrowseRow(rowIndex);
      }

      rows.add(KeyedSubtree(
        key: rowKey,
        child: _CategoryRow<Object>(
          title: '$title (${g.count})',
          items: items,
          itemBuilder: (o, index) {
            final focusNode = index == 0
                ? _firstPosterFocusNodeForGroup(_myVodGroupsId, title)
                : null;
            if (o is XtreamSeries) {
              return PosterCard(
                title: o.name,
                imageUrl: o.coverUrl,
                rating: o.rating,
                cardWidth: _browsePosterWidth,
                cardPosterHeight: _browsePosterHeight,
                wideStyle: _wideBrowseCards,
                backdropUrl: o.anyBackdropUrl,
                artKey: o.id,
                loadBackdrop: _seriesBackdropLoader(o),
                tapToPreview: _touchPreview,
                focusNode: focusNode,
                isFavorite: o.isFavorite,
                onToggleFavorite: () => _holdSeries(o, ownGroup: title),
                onTap: () => _openSeries(o,
                    groupPlaylistId: _myVodGroupsId, groupTitle: title),
                onFocusGained: () {
                  _updateBrowseFocus(
                    playlist: playlist,
                    id: o.id,
                    title: o.name,
                    imageUrl: o.coverUrl,
                    backdropUrl: o.anyBackdropUrl,
                    backdropOf: () => o.anyBackdropUrl,
                    fetchDescription: () =>
                        playlist.getHeroSeriesDescription(o),
                  );
                  focused();
                },
              );
            }
            final c = o as Channel;
            return PosterCard(
              title: c.name,
              imageUrl: c.logoUrl,
              rating: c.rating,
              watched: storage.isFullyWatched(c.id),
              progressFraction: storage.getWatchedFraction(c.id),
              cardWidth: _browsePosterWidth,
              cardPosterHeight: _browsePosterHeight,
              wideStyle: _wideBrowseCards,
              backdropUrl: c.anyBackdropUrl,
              artKey: c.id,
              loadBackdrop: _movieBackdropLoader(c),
              tapToPreview: _touchPreview,
              focusNode: focusNode,
              isFavorite: c.isFavorite,
              onToggleFavorite: () => _holdMovie(c, ownGroup: title),
              onTap: () => _openMovie(c,
                  groupPlaylistId: _myVodGroupsId, groupTitle: title),
              onFocusGained: () {
                _updateBrowseFocus(
                  playlist: playlist,
                  id: c.id,
                  title: c.name,
                  imageUrl: c.logoUrl,
                  backdropUrl: c.anyBackdropUrl,
                  backdropOf: () => c.anyBackdropUrl,
                  fetchDescription: () => playlist.getHeroVodDescription(c),
                );
                focused();
              },
            );
          },
        ),
      ));
    }
    return (rows: rows, keys: keys);
  }

  /// Playlist editor quick edit: '' (or the provider's own name) removes
  /// the override. Matching keeps using `Channel.sourceName`.
  Future<void> _renameChannel(Channel channel, String name) async {
    final session =
        context.read<PlaylistManager>().editorSession(channel.playlistId);
    if (session == null) return;
    final edits = session.edits;
    if (name.isEmpty || name == channel.sourceName) {
      edits.names.remove(channel.rawId);
    } else {
      edits.names[channel.rawId] = name;
    }
    await session.saveEdits(edits);
    if (mounted) setState(() {});
  }

  /// Group hold menu "New group…": an empty own group, on top.
  Future<void> _createMyGroup() async {
    final name = await askGroupName(context);
    if (name == null || !mounted) return;
    final title = await context.read<PlaylistManager>().createUserGroup(name);
    if (!mounted) return;
    setState(() => _focusGroupKeyOnBuild = _groupKey(_myGroupsId, title));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(
          '{group} created. Hold OK on a channel > Move to group… to add channels.',
          {'group': title})),
      duration: const Duration(seconds: 4),
    ));
  }

  /// Hold OK on one of the viewer's own groups.
  Future<void> _showMyGroupOptions(String title) async {
    final playlist = context.read<PlaylistManager>();
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 280,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        children: [
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop('move'),
            child: Text(tr('Move Up / Down')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('move_top'),
            child: Text(tr('Move to Top')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('rename'),
            child: Text(tr('Rename…')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('color'),
            child: Text(tr('Colour…')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('new_group'),
            child: Text(tr('New group…')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('delete_group'),
            child: Text(tr('Delete this group')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('settings'),
            child: Text(tr('Settings')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if ((choice == 'move' || choice == 'move_top') && _tab == 'TV') {
      context.read<AppPreferences>().setLiveGroupSort(LiveGroupSort.provider);
    }
    switch (choice) {
      case 'move':
        setState(() {
          _movingGroupKey = _groupKey(_myGroupsId, title);
          _movingGroupType = 'tv';
        });
      case 'move_top':
        await playlist.moveUserGroup(title, -playlist.userGroups.length);
        if (!mounted) return;
        setState(() => _focusGroupKeyOnBuild = _groupKey(_myGroupsId, title));
      case 'rename':
        final name = await askGroupRename(context, title);
        if (name == null || name.trim().isEmpty || !mounted) return;
        if (name.trim() == title) return;
        final to = await playlist.renameUserGroup(title, name);
        if (!mounted) return;
        if (to == null) {
          _groupNameTaken(name.trim());
          return;
        }
        setState(() {
          if (_selectedGroup == title) _selectedGroup = to;
          _focusGroupKeyOnBuild = _groupKey(_myGroupsId, to);
        });
      case 'color':
        await _pickGroupColor(null, title);
      case 'new_group':
        await _createMyGroup();
      case 'settings':
        await _openSettings();
      case 'delete_group':
        await playlist.deleteUserGroup(title);
        if (!mounted) return;
        if (_selectedGroup == title) setState(() => _selectedGroup = null);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(
              '{group} deleted. Its channels are back in their groups.',
              {'group': title})),
          duration: const Duration(seconds: 3),
        ));
    }
  }

  /// Titles of [playlistId]'s groups exactly as the groups column shows
  /// them right now, in order — what "position N of M" and a move step are
  /// measured against (see [PlaylistSession.moveGroup]'s `shown`).
  List<String> _shownGroupTitles(
      PlaylistManager playlist, String playlistId, String type) {
    final groups = type == 'tv'
        ? _withoutHiddenPlaylists(
            playlist.tvGroups
                .where((g) => _columnLists(playlist, g)),
            'tv')
        : _browseRailGroups(playlist);
    return groups
        .where((g) => g.playlistId == playlistId)
        .map((g) => g.title)
        .toList();
  }

  /// Group currently in "Move Up / Down" mode (a [_groupKey]), or null.
  /// While set, that row's own key handler turns Up/Down into moves and
  /// Select/Back into "done" — focus never leaves the row, so the user just
  /// follows the highlighted group to where it should go. No dialog.
  String? _movingGroupKey;
  String _movingGroupType = 'tv';

  Future<void> _moveGroupStep(
      String playlistId, String title, int delta) async {
    final playlist = context.read<PlaylistManager>();
    if (playlistId == _myGroupsId) {
      await playlist.moveUserGroup(title, delta);
    } else if (_movingGroupType == 'tv' && playlist.mixGroupPlaylists) {
      await playlist.moveMixedGroup(playlistId, title, delta,
          shown: _liveColumnGroups(playlist));
    } else {
      await playlist.moveGroup(playlistId, _movingGroupType, title, delta,
          shown: _shownGroupTitles(playlist, playlistId, _movingGroupType));
    }
    if (!mounted) return;
    // The row is keyed, so it keeps its Element and focus as the list
    // reorders — just keep it on screen. Zero duration = jump, never
    // animate (CLAUDE.md §10).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null && focused.mounted) {
        Scrollable.ensureVisible(focused,
            alignmentPolicy: delta < 0
                ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
                : ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  /// Touch screens: big Up / Down / Done buttons while a channel or a
  /// group is being moved. The rows' own little arrows were too small to hit
  /// (Samsung report, 2026-11-02) and channel rows had none at all.
  Widget _buildTouchMoveBar() {
    Future<void> step(int delta) async {
      if (_movingChannel != null) {
        await _moveChannelStep(delta);
        return;
      }
      final key = _movingGroupKey;
      if (key == null) return;
      final i = key.indexOf('::');
      await _moveGroupStep(key.substring(0, i), key.substring(i + 2), delta);
    }

    void done() => _movingChannel != null ? _endChannelMove() : _endGroupMove();
    Widget button(IconData icon, String label, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
            onPressed: onTap,
            icon: Icon(icon, size: 28),
            label: Text(label),
          ),
        );
    return Positioned(
      left: 0,
      right: 0,
      bottom: 16,
      child: SafeArea(
        child: Center(
          child: Material(
            color: Colors.black.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                alignment: WrapAlignment.center,
                runSpacing: 8,
                children: [
                  button(Icons.keyboard_arrow_up, tr('Up'), () => step(-1)),
                  button(Icons.keyboard_arrow_down, tr('Down'), () => step(1)),
                  button(Icons.check, tr('Done'), done),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _endGroupMove() {
    if (_movingGroupKey == null) return;
    setState(() => _movingGroupKey = null);
  }

  /// Group to grab focus on its next build — used by [_moveGroupToTop],
  /// whose row usually isn't built at all at its old scroll position.
  String? _focusGroupKeyOnBuild;

  /// "Move to Top" from [_showGroupOptions]: first among its playlist's
  /// visible groups. Scrolls the column to the top and keeps focus on it.
  Future<void> _moveGroupToTop(
      String playlistId, String title, String type) async {
    final playlist = context.read<PlaylistManager>();
    if (type == 'tv' && playlist.mixGroupPlaylists) {
      final column = _liveColumnGroups(playlist);
      await playlist.moveMixedGroup(playlistId, title, -column.length,
          shown: column);
    } else {
      final shown = _shownGroupTitles(playlist, playlistId, type);
      await playlist.moveGroup(playlistId, type, title, -shown.length,
          shown: shown);
    }
    if (!mounted) return;
    setState(() => _focusGroupKeyOnBuild = _groupKey(playlistId, title));
    final topRow = _firstGroupRowFocusNode.context;
    if (topRow != null && topRow.mounted) Scrollable.ensureVisible(topRow);
  }

  /// Timeline Guide equivalent of [_showGroupOptions] — reported directly:
  /// holding Select on a programme block doesn't do anything, because
  /// (unlike the plain live list, where the focused row *is* the channel)
  /// the focused thing here is a specific time slot, not the channel
  /// itself, so there was nothing for a bare hold-to-favorite gesture to
  /// act on. A menu instead of a single hold action for a second reason
  /// the user raised directly: a single hold gesture on a channel could
  /// mean either "favourite" or "hide" here, unlike the plain list where
  /// hold has only ever meant one thing.
  Future<void> _showChannelOptions(Channel channel) async {
    if (_selection.value != null) return _showSelectionOptions();
    // A Tuliprox channel: whether its server records for this account
    // (Player API DVR), read once and kept 5 minutes.
    if (Tuliprox.instance.refOf(channel) != null &&
        !Tuliprox.instance.canRecordNow(channel)) {
      try {
        await Tuliprox.instance
            .dvrFor(channel)
            .timeout(const Duration(milliseconds: 900));
      } catch (_) {
        // Slow server: the menu opens without the server rows.
      }
      if (!mounted) return;
    }
    // A channel of the viewer's Dispatcharr: whether its DVR records for
    // this account (and has a guide for it), read once and kept.
    if (DispatcharrDvr.instance.needsWarm(channel)) {
      try {
        await DispatcharrDvr.instance
            .warm(channel)
            .timeout(const Duration(milliseconds: 900));
      } catch (_) {
        // Slow server: the menu opens without the server rows.
      }
      if (!mounted) return;
    }
    final playlist = context.read<PlaylistManager>();
    final menuViewer = context.read<StorageService>().getActiveViewerId();
    final isFavorited = channel.isFavorite;
    final isHidden = playlist.isChannelHidden(channel);
    // Favourites has its own order across groups/playlists. Filtered rows
    // cannot move because their neighbours differ from the full list.
    final group = _effectiveLiveGroup(playlist);
    // A copy the editor put in the group being browsed (the channel itself
    // lives in another group): it moves there too, and hold OK can take it
    // out again.
    final copyGroup =
        group != null && playlist.isCopyIn(channel, group) ? group : null;
    final canMove = !isHidden &&
        _timelineFilterQuery.trim().isEmpty &&
        (group == _favoritesGroupSentinel ||
            group == playlist.liveGroupOf(channel) ||
            copyGroup != null);
    final inMyGroup = playlist.isUserGroup(playlist.liveGroupOf(channel));
    final recording = RecordingService.supported
        ? RecordingService.instance.recordingOf(channel)
        : null;
    // Catch-up: the programme on now from its start, and the way back to
    // live when this channel's catch-up is playing.
    final playbackNow = context.read<PlaybackService>();
    // The programme held in the Timeline guide (past ones replay from their
    // start), else the one on now; never a future one.
    final held =
        _guideFocusedChannel?.id == channel.id ? _guideFocusedProgram : null;
    final nowTime = DateTime.now();
    final candidate = held ??
        (channel.hasCatchup
            ? context.read<EpgService>().getCurrentProgram(channel.epgId)
            : null);
    final onAir = channel.hasCatchup &&
            candidate != null &&
            candidate.start.isBefore(nowTime) &&
            !candidate.start
                .isBefore(nowTime.subtract(Duration(days: channel.catchupDays)))
        ? candidate
        : null;
    final inCatchup = playbackNow.catchup?.live.id == channel.id;
    // What "until the show ends" means right now, shown under that row.
    final onNow = RecordingService.supported
        ? context.read<EpgService>().getCurrentProgram(channel.epgId)
        : null;
    // A future programme held in the Timeline guide: record it (or cancel
    // it). Series: every airing of the held programme (any time), else of
    // the one on now (the plain list has no programme to hold).
    final recordings = RecordingService.instance;
    final recordable = RecordingService.supported &&
        channel.isLive &&
        !channel.transientPlayback;
    final upcoming =
        recordable && held != null && held.start.isAfter(nowTime) ? held : null;
    final upcomingEntry = upcoming == null
        ? null
        : recordings.entryForProgramme(channel, upcoming);
    final seriesSource = recordable ? held ?? onNow : null;
    final seriesRule = seriesSource == null
        ? null
        : recordings.seriesFor(channel, seriesSource.title);
    // The Tuliprox server records too (its DVR, even with this box off):
    // the show held (or on now), and weekly at that time.
    final serverRecords =
        channel.isLive && Tuliprox.instance.canRecordNow(channel);
    // Or the channel's Dispatcharr (its DVR): the show, and every episode
    // of it when the server has a guide for the channel.
    final dispatcharrRecords = DispatcharrDvr.instance.canRecordNow(channel);
    final serverShow = !serverRecords && !dispatcharrRecords
        ? null
        : held != null && held.stop.isAfter(nowTime)
            ? held
            : context.read<EpgService>().getCurrentProgram(channel.epgId);
    final dispatcharrSeries = dispatcharrRecords &&
        serverShow != null &&
        DispatcharrDvr.instance.canRecordSeriesNow(channel);
    // Weekly: only when the server's clock gives the show's time.
    final dispatcharrWeekly = dispatcharrRecords &&
        serverShow != null &&
        DispatcharrDvr.instance.weeklyPlanNow(channel,
                start: serverShow.start, end: serverShow.stop) !=
            null;
    // An account that may only watch the server's recordings.
    final dispatcharrNeedsAccess =
        DispatcharrDvr.instance.recordNeedsAccess(channel);
    final showEnds = onNow == null
        ? tr('No guide for this channel: stops after 2 hours')
        : tr('{title} · stops at {time}', {
            'title': onNow.title,
            'time': TimeFormat.hm
                .format(onNow.stop.toLocal().add(const Duration(minutes: 5))),
          });
    Widget twoLines(String title, String detail) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 2),
            Text(detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.normal,
                    color: Colors.white60)),
          ],
        );

    Widget? seriesOption(BuildContext context) => seriesSource == null
        ? null
        : TvDialogOption(
            onPressed: () => Navigator.of(context)
                .pop(seriesRule == null ? 'series' : 'stopSeries'),
            child: seriesRule == null
                ? twoLines(
                    tr('Record series…'),
                    tr('Every showing of {title} on this channel',
                        {'title': seriesSource.title}))
                : twoLines(tr('Stop series recording'), seriesRule.title),
          );

    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 360,
        title: Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        children: [
          // Held on a show to come: what that hold was for, first.
          if (upcoming != null) ...[
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(
                  upcomingEntry == null ? 'recordUpcoming' : 'cancelUpcoming'),
              child: twoLines(
                  upcomingEntry == null
                      ? tr('Record this show')
                      : upcomingEntry.state == RecState.recording
                          ? tr('Stop recording')
                          : tr('Cancel recording'),
                  '${upcoming.title} · ${TimeFormat.dayTime(upcoming.start)}'),
            ),
            if (seriesOption(context) case final option?) option,
          ],
          if (inCatchup)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('live'),
              child: Text(tr('Back to live')),
            ),
          if (onAir != null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('startOver'),
              child: twoLines(tr('Watch from the start'), onAir.title),
            ),
          // Phones: this channel on a TV (Play on TV).
          if (playOnTvOption(
                  context, PlayOnTvItems.channel(playlist, channel), 'tv')
              case final option?)
            option,
          // Android: this channel in the viewer's other player app.
          ...externalPlayerOptions(context, channel, 'external'),
          TvDialogOption(
            autofocus: upcoming == null,
            onPressed: () => Navigator.of(context).pop('favorite'),
            child: Text(isFavorited
                ? tr('Remove from Favourites')
                : tr('Add to Favourites')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('select'),
            child: Text(tr('Select…')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('hide'),
            child: Text(
                isHidden ? tr('Unhide this channel') : tr('Hide this channel')),
          ),
          if (canMove)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('move'),
              child: Text(tr('Move Up / Down')),
            ),
          if (group == _favoritesGroupSentinel && _mixFavorites)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('sortFavorites'),
              child: Text(tr('Sort favourites')),
            ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('group'),
            child: Text(tr('Move to group…')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('rename'),
            child: Text(tr('Rename…')),
          ),
          if (channel.nameOverride != null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('resetName'),
              child: Text(tr("Use the provider's name")),
            ),
          if (inMyGroup)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('ungroup'),
              child: Text(tr('Remove from {group}',
                  {'group': playlist.liveGroupOf(channel)})),
            ),
          if (copyGroup != null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('uncopy'),
              child: Text(tr('Remove from {group}', {'group': copyGroup})),
            ),
          if (group == _historyColorKey)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('unhistory'),
              child:
                  Text(tr('Remove from {group}', {'group': tr('History')})),
            ),
          if (RecordingService.supported && recording != null)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('record'),
              child: Text(tr('Stop recording')),
            ),
          if (RecordingService.supported && recording == null) ...[
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('record'),
              child: twoLines(tr('Record until the show ends'), showEnds),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('recordChannel'),
              child: twoLines(tr('Record until I stop it'),
                  tr('Keeps going across shows (4 hours at most)')),
            ),
          ],
          if (upcoming == null)
            if (seriesOption(context) case final option?) option,
          if (serverShow != null && dispatcharrRecords) ...[
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('dispatcharrRecord'),
              child: twoLines(tr('Record on the server'),
                  '${serverShow.title} · ${TimeFormat.dayTime(serverShow.start)}'),
            ),
            if (dispatcharrSeries)
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('dispatcharrSeries'),
                child: twoLines(
                    tr('Record every episode on the server'),
                    tr('Every showing of {title} on this channel',
                        {'title': serverShow.title})),
              ),
            if (dispatcharrWeekly)
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('dispatcharrWeekly'),
                child: twoLines(
                    tr('Record weekly on the server'),
                    tr('{title} · every {day} at {time}', {
                      'title': serverShow.title,
                      'day':
                          DateFormat('EEEE').format(serverShow.start.toLocal()),
                      'time': TimeFormat.hm.format(serverShow.start.toLocal()),
                    })),
              ),
          ],
          if (dispatcharrNeedsAccess) const DispatcharrNeedsManage(),
          if (serverShow != null && serverRecords) ...[
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('serverRecord'),
              child: twoLines(tr('Record on the server'),
                  '${serverShow.title} · ${TimeFormat.dayTime(serverShow.start)}'),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('serverWeekly'),
              child: twoLines(
                  tr('Record weekly on the server'),
                  tr('{title} · every {day} at {time}', {
                    'title': serverShow.title,
                    'day':
                        DateFormat('EEEE').format(serverShow.start.toLocal()),
                    'time': TimeFormat.hm.format(serverShow.start.toLocal()),
                  })),
            ),
          ],
          if (offersChannelLink)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('link'),
              child: Text(tr('Channel link')),
            ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('settings'),
            child: Text(tr('Settings')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );

    if (!mounted) return;
    switch (choice) {
      case 'link':
        await showChannelLinkDialog(context, channel);
      case 'external':
        await openInExternalPlayer(context, channel);
      case 'tv':
        if (PlayOnTvItems.channel(playlist, channel) case final item?) {
          await showPlayOnTvSheet(context, item);
        }
      case 'sortFavorites':
        await _sortFavoriteChannels(menuViewer);
      case 'settings':
        await _openSettings();
      case 'live':
        await playbackNow.backToLive();
        if (mounted) _timelineGuideKey.currentState?.backToNow();
      case 'startOver':
        if (onAir != null) await _previewOrOpenCatchup(channel, onAir.start);
      case 'record':
        await _recordChannel(channel, recording);
      case 'recordChannel':
        await _recordChannel(channel, null, untilStopped: true);
      case 'recordUpcoming':
        if (upcoming != null) await _recordUpcoming(channel, upcoming);
      case 'cancelUpcoming':
        if (upcomingEntry != null) await _cancelUpcoming(upcomingEntry);
      case 'series':
        if (seriesSource != null) await _recordSeries(channel, seriesSource);
      case 'serverRecord':
      case 'serverWeekly':
        if (serverShow != null) {
          await _recordOnServer(channel, serverShow,
              weekly: choice == 'serverWeekly');
        }
      case 'dispatcharrRecord':
      case 'dispatcharrSeries':
      case 'dispatcharrWeekly':
        if (serverShow != null) {
          await _recordOnDispatcharr(channel, serverShow, choice!);
        }
      case 'stopSeries':
        if (seriesRule != null) {
          await recordings.stopSeries(seriesRule);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text(tr('Series recording stopped. Recordings made stay.'))));
        }
      case 'group':
        await _moveChannelToGroup(channel);
      case 'rename':
        final name = await askChannelName(context, channel.name);
        if (name != null && mounted) await _renameChannel(channel, name);
      case 'resetName':
        await _renameChannel(channel, '');
      case 'uncopy':
        final from = _effectiveLiveGroup(playlist);
        if (from != null) await playlist.removeCopyFrom(channel, from);
      case 'unhistory':
        await playbackNow.removeFromHistory(channel);
        if (!mounted) return;
        setState(() =>
            _historySnapshot?.removeWhere((c) => c.id == channel.id));
      case 'ungroup':
        await playlist.moveChannelToGroup(channel, null);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('{name} is now in {group}',
              {'name': channel.name, 'group': channel.group})),
          duration: const Duration(seconds: 3),
        ));
      case 'move':
        setState(() => _movingChannel = channel);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(
              'Up / Down moves {name}. OK when done.', {'name': channel.name})),
          duration: const Duration(seconds: 3),
        ));
      case 'select':
        _selection.value = {channel.id: channel};
      case 'favorite':
        _toggleFavoriteWithFeedback(context, channel);
      case 'hide':
        // Un-hiding (not hiding) is exactly the direct, non-Settings
        // bypass this gate exists for — a restricted viewer could
        // otherwise un-hide a channel from this long-press menu without
        // ever touching Settings or the PIN pad at all. Hiding a channel
        // only makes things stricter, so it stays ungated either way.
        if (isHidden) {
          final unlocked =
              await context.read<ViewerProfileService>().requireUnlock(context);
          if (!unlocked || !mounted) return;
        }
        _toggleHiddenWithFeedback(context, channel);
    }
  }

  /// Asks the channel's Tuliprox server to record [show] (once, or every
  /// week at that time): it records even with this box off, and the
  /// recording shows in Recordings and in the server's Recordings movies.
  Future<void> _recordOnServer(Channel channel, EpgProgram show,
      {required bool weekly}) async {
    String text;
    try {
      if (weekly) {
        await Tuliprox.instance.recordWeeklyOnServer(channel,
            start: show.start, duration: show.stop.difference(show.start));
        text =
            tr('The server records {title} every week.', {'title': show.title});
      } else {
        await Tuliprox.instance.recordOnServer(channel,
            title: show.title, start: show.start, end: show.stop);
        text = tr('The server records {title}.', {'title': show.title});
      }
    } catch (e) {
      text = tuliproxRecordingErrorText(e);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 4)));
  }

  /// Asks the channel's Dispatcharr to record [show] ([how]: once, every
  /// episode (asked every / new only first) or weekly (asked until when
  /// first)): it records even with this box off, and the recording shows
  /// in Recordings.
  Future<void> _recordOnDispatcharr(
      Channel channel, EpgProgram show, String how) async {
    final Future<String?> asked;
    if (how == 'dispatcharrSeries') {
      asked = recordSeriesOnDispatcharr(context, channel, show);
    } else if (how == 'dispatcharrWeekly') {
      asked = recordWeeklyOnDispatcharr(context, channel, show);
    } else {
      asked = recordOnDispatcharr(channel, show);
    }
    final text = await asked;
    if (text == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 4)));
  }

  Future<void> _sortFavoriteChannels(String viewer) async {
    final storage = context.read<StorageService>();
    final playlist = context.read<PlaylistManager>();
    bool stillHere() =>
        mounted &&
        storage.getActiveViewerId() == viewer &&
        _mixFavorites &&
        _effectiveLiveGroup(playlist) == _favoritesGroupSentinel;
    if (!stillHere()) return;
    final choice = await showGlassMenu<FavoriteLiveSort>(
      context: context,
      builder: (context) => GlassMenuDialog(
        title: Text(tr('Sort favourites')),
        children: [
          for (final (sort, label) in const [
            (FavoriteLiveSort.aToZ, 'Name A–Z'),
            (FavoriteLiveSort.zToA, 'Name Z–A'),
            (FavoriteLiveSort.original, 'Revert to original order'),
          ])
            TvDialogOption(
              autofocus: playlist.favoriteLiveSort == sort,
              onPressed: () => Navigator.of(context).pop(sort),
              child: Text(tr(label)),
            ),
        ],
      ),
    );
    if (choice == null || !stillHere()) return;
    _endChannelMove();
    await playlist.setFavoriteLiveSort(choice);
    if (!stillHere()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!stillHere()) return;
      if (context.read<AppPreferences>().guideViewMode == 'timeline') {
        final channels = _filteredLiveChannelsForGuide(playlist);
        if (channels.isNotEmpty) {
          _timelineGuideKey.currentState
              ?.restoreFocusToChannel(channels.first.id);
        }
      } else {
        _resetLiveListFocus();
      }
    });
  }

  /// Hold OK on a channel → Record: from now to the end of the guide's
  /// current programme (2 h without a guide), or stops [running].
  /// [announce] false: no "Recording …" message (the caller shows one).
  /// Returns whether a recording started.
  Future<bool> _recordChannel(Channel channel, RecordingEntry? running,
      {bool untilStopped = false, bool announce = true}) async {
    final service = RecordingService.instance;
    final messenger = ScaffoldMessenger.of(context);
    if (running != null) {
      await service.stop(running);
      messenger.showSnackBar(SnackBar(content: Text(tr('Recording stopped'))));
      return false;
    }
    await service.askNotifications();
    if (!await service.hasRoom()) {
      messenger.showSnackBar(
          SnackBar(content: Text(tr('Not enough free space to record'))));
      return false;
    }
    if (!mounted) return false;
    final now = context.read<EpgService>().getCurrentProgram(channel.epgId);
    await service.handOver(
        channel,
        context.read<PlaybackService>(),
        () => service.recordChannel(channel,
            program: now?.title ?? '',
            until: now?.stop.toLocal(),
            untilStopped: untilStopped));
    if (announce) {
      messenger.showSnackBar(SnackBar(
          content: Text(
              tr('Recording {title}', {'title': now?.title ?? channel.name}))));
    }
    return true;
  }

  int _maxConnectionsFor(Channel channel) =>
      context
          .read<PlaylistManager>()
          .profiles
          .where((p) => p.id == channel.playlistId)
          .firstOrNull
          ?.maxConnections ??
      1;

  /// Hold OK on a show to come in the Timeline guide > Record this show.
  Future<void> _recordUpcoming(Channel channel, EpgProgram programme) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await recordUpcomingProgramme(
        RecordingService.instance, channel, programme,
        maxConnections: _maxConnectionsFor(channel));
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _cancelUpcoming(RecordingEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await RecordingService.instance.cancelProgramme(entry);
      messenger.showSnackBar(SnackBar(
          content: Text(entry.state == RecState.stopped
              ? tr('Recording stopped')
              : tr('Recording cancelled'))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(
          content: Text(tr(
              'Could not schedule recording. Check recording storage and try again.'))));
    }
  }

  /// Hold OK on a programme > Record series…: every airing on this channel;
  /// the one on now records at once too.
  Future<void> _recordSeries(Channel channel, EpgProgram programme) async {
    final messenger = ScaffoldMessenger.of(context);
    final service = RecordingService.instance;
    final epg = context.read<EpgService>();
    var message = await recordSeriesFlow(context,
        recordings: service,
        upcoming: () => epg.upcomingPrograms(channel.epgId),
        channel: channel,
        programme: programme,
        maxConnections: _maxConnectionsFor(channel));
    if (message == null || !mounted) return;
    final running = service.recordingOf(channel);
    if (programme.isNowPlaying(DateTime.now()) &&
        (running == null || service.inExtraMinutes(running)) &&
        await _recordChannel(channel, null, announce: false)) {
      message =
          '${tr('Recording {title}', {'title': programme.title})} · $message';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Hold OK on a channel → "Move to group…": into one of the viewer's
  /// own groups (or a new one), or back to its provider group.
  Future<void> _moveChannelToGroup(Channel channel) async {
    final playlist = context.read<PlaylistManager>();
    final picked = await showMoveToGroupDialog(
      context,
      channelName: channel.name,
      userGroups: playlist.userGroups,
      currentGroup: playlist.liveGroupOf(channel),
      providerGroup: channel.group,
    );
    if (picked == null || !mounted) return;
    await playlist.moveChannelToGroup(channel, picked.title);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr('{name} is now in {group}',
          {'name': channel.name, 'group': picked.title ?? channel.group})),
      duration: const Duration(seconds: 3),
    ));
  }

  /// Live channel in "Move Up / Down" mode (hold OK on a channel → menu),
  /// or null — the channel-list twin of [_movingGroupKey]: Up/Down move it
  /// inside its group or Favourites (plain list and Timeline guide alike, see
  /// [_movingChannelBindings]), OK or Back finishes.
  Channel? _movingChannel;

  /// "Select" (hold OK on a channel > Select; owner, 2026-11-18: many
  /// channels into Favourites at once): the ticked channels by id, null =
  /// not selecting. OK ticks / unticks a row (plain list and Timeline guide
  /// alike), hold OK = what to do with them, Back ends it. A notifier: a
  /// tick never rebuilds the TV screen (CLAUDE.md §10, frame cost (3)).
  final _selection = ValueNotifier<Map<String, Channel>?>(null);

  void _toggleSelected(Channel channel) {
    final ticked = Map.of(_selection.value ?? const <String, Channel>{});
    if (ticked.remove(channel.id) == null) ticked[channel.id] = channel;
    _selection.value = ticked;
  }

  void _endSelection() => _selection.value = null;

  /// Hold OK while selecting: Favourites for the ticked channels, or stop.
  Future<void> _showSelectionOptions() async {
    final ticked = _selection.value;
    if (ticked == null) return;
    final n = ticked.length;
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 360,
        title: Text(tr('{count} selected', {'count': n})),
        children: [
          if (n > 0) ...[
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop('add'),
              child: Text(tr('Add to Favourites')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('remove'),
              child: Text(tr('Remove from Favourites')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('group'),
              child: Text(tr('Add to group…')),
            ),
            // Bulk moves (owner, 2026-12-19): inside the group shown, the
            // ticked ones keeping their order among themselves.
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('up'),
              child: Text(tr('Move up')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('down'),
              child: Text(tr('Move down')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('top'),
              child: Text(tr('Move to Top')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('move_group'),
              child: Text(tr('Move to group…')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('hide'),
              child: Text(tr('Hide these channels')),
            ),
          ],
          TvDialogOption(
            autofocus: n == 0,
            onPressed: () => Navigator.of(context).pop('done'),
            child: Text(tr('Stop selecting')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'done') {
      _endSelection();
      return;
    }
    if (choice == 'group') {
      await _addSelectionToGroup(ticked.values.toList());
      return;
    }
    if (choice == 'hide') {
      await _hideSelection(ticked.values.toList());
      return;
    }
    if (choice == 'move_group') {
      await _moveSelectionToGroup(ticked.values.toList());
      return;
    }
    if (choice == 'up' || choice == 'down' || choice == 'top') {
      await _moveSelection(
          ticked.keys.toSet(),
          switch (choice) {
            'up' => BulkMove.up,
            'down' => BulkMove.down,
            _ => BulkMove.top,
          });
      return;
    }
    final add = choice == 'add';
    final count = await context
        .read<PlaylistManager>()
        .setLiveFavorites(ticked.values, add);
    if (!mounted) return;
    _endSelection();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(add
          ? tr('{count} added to Favourites', {'count': count})
          : tr('{count} removed from Favourites', {'count': count})),
      duration: const Duration(seconds: 3),
    ));
  }

  /// Selection > Hide these channels (owner, 2026-11-29). The rows leave
  /// the list and the remote stays on one of the channels left
  /// (test/select_hide_history_test.dart checks it never lands on nothing).
  Future<void> _hideSelection(List<Channel> channels) async {
    final count =
        await context.read<PlaylistManager>().setChannelsHidden(channels, true);
    if (!mounted) return;
    _endSelection();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(
          '{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels',
          {'count': count})),
      duration: const Duration(seconds: 3),
    ));
  }

  void _say(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
  }

  /// Selection > Move up / Move down / Move to top: the ticked channels of
  /// the group shown move together, keeping their order among themselves,
  /// saved where a single Move Up / Down saves (Favourites' own order, an
  /// own group's, the playlist's per group). The selection stays: press
  /// again to go on.
  Future<void> _moveSelection(Set<String> ids, BulkMove how) async {
    final playlist = context.read<PlaylistManager>();
    final group = _effectiveLiveGroup(playlist);
    if (group == null ||
        group == _historyColorKey ||
        group == _catchupGroupSentinel ||
        group == _recentGroupSentinel) {
      _say(tr("These channels can't be moved here."));
      return;
    }
    final favourites = group == _favoritesGroupSentinel;
    if (favourites &&
        _mixFavorites &&
        playlist.favoriteLiveSort != FavoriteLiveSort.original) {
      _say(tr('Favourites are sorted A–Z: pick Revert to original order to move.'));
      return;
    }
    final shown = _currentLiveChannels(playlist);
    final order = [for (final c in shown) c.id];
    final picked = ids.where(order.contains).toSet();
    if (picked.isEmpty) {
      _say(tr("The ticked channels aren't in this group."));
      return;
    }
    final now = bulkMove(order, picked, how);
    if (favourites) {
      await playlist.orderFavoriteLiveChannels(now,
          mixPlaylists: _mixFavorites);
    } else if (playlist.userGroups.contains(group)) {
      await playlist.setChannelOrder(shown.first.playlistId, group, now);
    } else {
      // A group of several playlists (Mix playlists in groups): each
      // playlist keeps its own order of it.
      final byPlaylist = <String, List<String>>{};
      for (final id in now) {
        final c = shown.firstWhere((c) => c.id == id);
        (byPlaylist[c.playlistId] ??= []).add(id);
      }
      for (final e in byPlaylist.entries) {
        await playlist.setChannelOrder(e.key, group, e.value);
      }
    }
    if (!mounted) return;
    setState(() {});
  }

  /// Selection > Move to group…: the ticked channels leave their groups for
  /// one of the viewer's own groups (or a new one). A move, not a copy.
  Future<void> _moveSelectionToGroup(List<Channel> channels) async {
    final playlist = context.read<PlaylistManager>();
    final picked = await showMoveToGroupDialog(
      context,
      channelName: '',
      userGroups: playlist.userGroups,
      currentGroup: '',
      providerGroup: '',
      title: tr('Move {count} channels to', {'count': channels.length}),
    );
    final name = picked?.title;
    if (name == null || !mounted) return;
    final title = playlist.userGroups.contains(name)
        ? name
        : await playlist.createUserGroup(name);
    final r = await playlist.placeChannels(channels, GroupRef.own(title),
        copy: false);
    if (!mounted) return;
    _endSelection();
    _say(tr('{count} moved to {group}', {'count': r.changed, 'group': title}));
  }

  // --- Select… on the groups column -------------------------------------------

  /// Hold OK on a live group > Select… (owner, 2026-12-19): ticked groups by
  /// [_groupKey], null = not selecting. OK ticks, hold OK = Move up / down /
  /// to top or Hide, Back ends it. A notifier: a tick never rebuilds the TV
  /// screen.
  final _groupSelection = ValueNotifier<Map<String, M3uGroup>?>(null);

  void _toggleGroupSelected(M3uGroup g) {
    final ticked = Map.of(_groupSelection.value ?? const <String, M3uGroup>{});
    final key = _groupKey(g.playlistId, g.title);
    if (ticked.remove(key) == null) ticked[key] = g;
    _groupSelection.value = ticked;
  }

  void _endGroupSelection() => _groupSelection.value = null;

  Future<void> _showGroupSelectionOptions() async {
    final ticked = _groupSelection.value;
    if (ticked == null) return;
    final n = ticked.length;
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 360,
        title: Text(tr('{count} selected', {'count': n})),
        children: [
          if (n > 0) ...[
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop('up'),
              child: Text(tr('Move up')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('down'),
              child: Text(tr('Move down')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('top'),
              child: Text(tr('Move to Top')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('hide'),
              child: Text(tr('Hide these groups')),
            ),
          ],
          TvDialogOption(
            autofocus: n == 0,
            onPressed: () => Navigator.of(context).pop('done'),
            child: Text(tr('Stop selecting')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'done':
        _endGroupSelection();
      case 'hide':
        for (final g in ticked.values) {
          _startPendingHide(g.playlistId, g.title);
        }
        _endGroupSelection();
        _say(tr('{count} groups hidden', {'count': n}));
      case 'up' || 'down' || 'top':
        await _moveGroupSelection(
            ticked.keys.toSet(),
            switch (choice) {
              'up' => BulkMove.up,
              'down' => BulkMove.down,
              _ => BulkMove.top,
            });
    }
  }

  /// The ticked groups move together among the groups the column lists
  /// (hidden ones keep their slots). A playlist's groups move among its own,
  /// as Move Up / Down does; with Mix playlists in groups, in the one list.
  Future<void> _moveGroupSelection(Set<String> keys, BulkMove how) async {
    final playlist = context.read<PlaylistManager>();
    if (context.read<AppPreferences>().liveGroupSort != LiveGroupSort.provider) {
      _say(tr('Groups are sorted A–Z: switch to Provider order to move.'));
      return;
    }
    final shown = _liveColumnGroups(playlist);
    if (playlist.mixGroupPlaylists) {
      final order = [
        for (final g in shown) PlaylistManager.mixedGroupKey(g.playlistId, g.title)
      ];
      final picked = {
        for (final g in shown)
          if (keys.contains(_groupKey(g.playlistId, g.title)))
            PlaylistManager.mixedGroupKey(g.playlistId, g.title)
      };
      await playlist.setMixedGroupOrder(bulkMove(order, picked, how));
    } else {
      final byPlaylist = <String, List<M3uGroup>>{};
      for (final g in shown) {
        (byPlaylist[g.playlistId] ??= []).add(g);
      }
      for (final e in byPlaylist.entries) {
        final titles = [for (final g in e.value) g.title];
        final picked = {
          for (final g in e.value)
            if (keys.contains(_groupKey(g.playlistId, g.title))) g.title
        };
        if (picked.isEmpty) continue;
        await playlist.reorderShownGroups(
            e.key, 'tv', bulkMove(titles, picked, how));
      }
    }
    if (!mounted) return;
    setState(() {});
  }

  /// Selection > Add to group… (owner, 2026-11-18: custom groups too, not
  /// only Favourites): one of the viewer's own groups or a new one. A copy:
  /// the channels stay in their own groups as well (playlist editor's Copy
  /// to group, [PlaylistManager.placeChannels]).
  Future<void> _addSelectionToGroup(List<Channel> channels) async {
    final playlist = context.read<PlaylistManager>();
    final picked = await showMoveToGroupDialog(
      context,
      channelName: '',
      userGroups: playlist.userGroups,
      currentGroup: '',
      providerGroup: '',
      title: tr('Add {count} channels to', {'count': channels.length}),
    );
    final name = picked?.title;
    if (name == null || !mounted) return;
    final title = playlist.userGroups.contains(name)
        ? name
        : await playlist.createUserGroup(name);
    final r =
        await playlist.placeChannels(channels, GroupRef.own(title), copy: true);
    if (!mounted) return;
    _endSelection();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          tr('{count} added to {group}', {'count': r.changed, 'group': title})),
      duration: const Duration(seconds: 3),
    ));
  }

  /// While selecting groups: the same bar.
  Widget _buildGroupSelectionBar() =>
      ValueListenableBuilder<Map<String, M3uGroup>?>(
        valueListenable: _groupSelection,
        builder: (context, ticked, _) => ticked == null
            ? const SizedBox.shrink()
            : Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Theme.of(context).colorScheme.primary),
                      ),
                      child: Text(
                          tr('{count} selected · OK: tick · Hold OK: see options · Back: done',
                              {'count': ticked.length}),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
      );

  /// While selecting: how many are ticked and the keys, over the guide.
  Widget _buildSelectionBar() => ValueListenableBuilder<Map<String, Channel>?>(
        valueListenable: _selection,
        builder: (context, ticked, _) => ticked == null
            ? const SizedBox.shrink()
            : Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Theme.of(context).colorScheme.primary),
                      ),
                      child: Text(
                          tr('{count} selected · OK: tick · Hold OK: see options · Back: done',
                              {'count': ticked.length}),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
      );

  /// Given to whichever plain-list row shows [_movingChannel], so focus
  /// follows the channel to its new index after each step.
  final FocusNode _movingChannelFocusNode =
      FocusNode(debugLabel: 'moving-channel-row');

  Map<ShortcutActivator, VoidCallback> get _movingChannelBindings => {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _moveChannelStep(-1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _moveChannelStep(1),
        // Stay on the row while moving.
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {},
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {},
      };

  /// Remote fast-forward / rewind in the groups column and the channel list:
  /// 10 rows at a time (owner, 2026-11-09). Each row is one plain Down / Up
  /// move a frame apart, so the list scrolls and builds exactly as for 10
  /// presses; presses during a jump add to it. The Timeline guide jumps its
  /// own way ([_TimelineGuideState.jumpVertical]).
  static const _rowJump = 10;
  int _pendingRowJump = 0;

  Future<void> _jumpRows(int rows, {bool timeline = false}) async {
    if (_focusDepth == 0 || _movingChannel != null || _movingGroupKey != null) {
      return;
    }
    if (timeline) {
      _timelineGuideKey.currentState?.jumpVertical(rows);
      return;
    }
    final running = _pendingRowJump != 0;
    _pendingRowJump += rows;
    if (running) return;
    while (_pendingRowJump != 0 && mounted) {
      final step = _pendingRowJump.sign;
      _pendingRowJump -= step;
      final node = FocusManager.instance.primaryFocus;
      if (node == null ||
          !node.focusInDirection(
              step > 0 ? TraversalDirection.down : TraversalDirection.up)) {
        _pendingRowJump = 0;
        break;
      }
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  Map<ShortcutActivator, VoidCallback> _rowJumpBindings(
          {bool timeline = false}) =>
      {
        const SingleActivator(LogicalKeyboardKey.mediaFastForward): () =>
            _jumpRows(_rowJump, timeline: timeline),
        const SingleActivator(LogicalKeyboardKey.mediaRewind): () =>
            _jumpRows(-_rowJump, timeline: timeline),
      };

  Future<void> _moveChannelStep(int delta) async {
    final channel = _movingChannel;
    if (channel == null) return;
    final playlist = context.read<PlaylistManager>();
    if (_effectiveLiveGroup(playlist) == _favoritesGroupSentinel) {
      await playlist.moveFavoriteLiveChannel(channel, delta,
          mixPlaylists: _mixFavorites);
    } else {
      await playlist.moveChannel(channel, delta,
          inGroup: _effectiveLiveGroup(playlist));
    }
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _movingChannel?.id != channel.id) return;
      if (context.read<AppPreferences>().guideViewMode == 'timeline') {
        _timelineGuideKey.currentState?.restoreFocusToChannel(channel.id);
        return;
      }
      _movingChannelFocusNode.requestFocus();
      final row = _movingChannelFocusNode.context;
      if (row != null && row.mounted) {
        // Zero duration = jump, never animate (CLAUDE.md §10).
        Scrollable.ensureVisible(row,
            alignmentPolicy: delta < 0
                ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
                : ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  void _endChannelMove() {
    if (_movingChannel == null) return;
    setState(() => _movingChannel = null);
  }

  GlobalKey _keyForGroup(String playlistId, String title) => _groupRowKeys
      .putIfAbsent(_groupKey(playlistId, title), () => GlobalKey());

  /// A plain [FocusNode] for the *first* poster of each category row —
  /// separate from the scroll position entirely. Scrolling a row into
  /// view (see [_scrollToBrowseGroup]) doesn't by itself move the D-pad
  /// cursor, so pressing Right afterward was restoring whatever card was
  /// previously focused in the browse column (from an earlier visit,
  /// possibly a totally different row), which then dragged the scroll
  /// right back to wherever *that* was.
  ///
  /// A first attempt fixed that by wrapping each row in its own
  /// `FocusScope` and requesting focus on that — which "worked" for the
  /// jump, but broke Up/Down between rows *everywhere*, not just after a
  /// jump: nesting a `FocusScope` per row turns each into its own
  /// traversal boundary, and default directional focus doesn't cross
  /// those to reach a sibling row. A plain `FocusNode.requestFocus()`
  /// moves the cursor without introducing any new boundary, so normal
  /// navigation elsewhere is unaffected.
  final Map<String, FocusNode> _groupFirstPosterFocusNodes = {};

  FocusNode _firstPosterFocusNodeForGroup(String playlistId, String title) =>
      _groupFirstPosterFocusNodes.putIfAbsent(_groupKey(playlistId, title),
          () => FocusNode(debugLabel: 'row-$title-first'));

  /// First card of the Continue Watching row, when present — that row has
  /// no group title to key off of, so it needs its own dedicated node
  /// (see [_enterBrowseColumn]).
  final FocusNode _continueWatchingFirstFocusNode =
      FocusNode(debugLabel: 'continue-watching-first');

  /// Live TV channel list — lets [_restoreLiveFocus] jump back to a known
  /// row offset directly instead of guessing from the current scroll
  /// position.
  final ScrollController _liveListController = ScrollController();

  /// The Live list's highlighted channel (null = focus is elsewhere): its
  /// description card follows it. A notifier, not setState — this whole
  /// screen rebuilding on every D-pad step was too slow on weak boxes.
  final _liveListFocused = ValueNotifier<Channel?>(null);

  /// Whichever row currently matches [PlaybackService.currentChannel] —
  /// only one row can match at a time, so a single shared node is enough
  /// (see [_restoreLiveFocus]).
  final FocusNode _currentChannelFocusNode =
      FocusNode(debugLabel: 'current-channel-row');

  /// The plain live list's first row, when it isn't also the currently-
  /// playing channel (which already owns [_currentChannelFocusNode]) —
  /// see [_onGroupSelected]'s own doc comment for why this exists:
  /// without an explicit target, switching groups left the list's scroll
  /// offset and D-pad focus memory wherever they'd physically been in the
  /// *previous* group's list instead of resetting to the new one's first
  /// channel.
  final FocusNode _firstLiveChannelFocusNode =
      FocusNode(debugLabel: 'first-live-channel-row');

  /// Imperative access to the Timeline Guide's own State — lets
  /// [didPopNext] and the Up/Down key bindings below call
  /// [_TimelineGuideState.restoreFocusToChannel]/`.moveVertical` directly.
  /// A GlobalKey (not a plain field reference) because [_buildLiveRegion]
  /// creates a fresh [_TimelineGuide] widget on every rebuild — the key
  /// is what keeps Flutter reusing the same underlying State instead of
  /// a new one each time. Not `final`: swapped out for a brand new
  /// `GlobalKey` (in a `setState`) when that State's own
  /// `onWindowStale` fires — the one deliberate exception to "keeps
  /// reusing the same State", forcing exactly the fresh remount that
  /// call is asking for. See `_TimelineGuideState._windowStart`'s doc
  /// comment for why that's ever needed at all.
  GlobalKey<_TimelineGuideState> _timelineGuideKey = GlobalKey();

  /// The Timeline guide's window when it looks at the past through
  /// catch-up (null = the usual now-centred window), and where its D-pad
  /// cursor lands after the remount that moves it.
  DateTime? _guideAnchor;
  int? _guideInitialRow;
  DateTime? _guideInitialCursor;
  double? _guideInitialScrollTop;

  /// The Catch-up group's day button (beside the guide's search button,
  /// [_openCatchupDays]): the time picked there and when. While the guide
  /// looks at the past, the group shows only the channels whose catch-up
  /// reaches that time; back to now forgets it.
  ({DateTime at, DateTime now})? _catchupJump;
  final FocusNode _catchupDayFocusNode = FocusNode(debugLabel: 'catchup-day');

  /// The Timeline guide's own filter toggle button
  /// (`_TimelineFilterButton`, rendered above its channel column).
  /// Deliberately a *separate* node from `_timelineFilterFieldFocusNode`
  /// below — sharing one node across the button/`TextField` swap was tried
  /// first and confirmed broken on real hardware (the Formuler's on-screen
  /// keyboard never opened, through two different workarounds) because a
  /// `TextField` only reliably opens a real platform text-input connection
  /// off a genuine focus-*gain* event, and a node that's already focused
  /// before the `TextField` even mounts never produces one. Two separate
  /// nodes plus a fresh `autofocus: true` on the field itself (same
  /// pattern `SearchScreen`'s own `TextField` already uses successfully on
  /// this exact device) sidesteps the whole problem instead of fighting it.
  /// Holds the remote's focus while the Timeline guide swaps blocks or
  /// remounts (catch-up window shifts): without it focus fell back to the
  /// search button above the channels (a visible flick on fast Left/Right)
  /// or, with nothing left, the focus recovery sent it to the tab rail and
  /// the side columns opened (owner, +459). Out of traversal.
  final FocusNode _guideHoldFocus =
      FocusNode(debugLabel: 'timeline-hold', skipTraversal: true);

  final FocusNode _timelineFilterButtonFocusNode =
      FocusNode(debugLabel: 'timeline-filter-button');
  final FocusNode _timelineFilterFieldFocusNode =
      FocusNode(debugLabel: 'timeline-filter-field');
  final TextEditingController _timelineFilterController =
      TextEditingController();

  /// Whether the Timeline guide's per-group channel filter bar is showing
  /// in place of the live preview box — see `_buildTimelineFilterBar`.
  bool _timelineFilterActive = false;

  /// Current filter text — applied only to the Timeline guide's own
  /// channel list (`_filteredLiveChannelsForGuide`), never the plain
  /// "Live" list view.
  String _timelineFilterQuery = '';

  /// Backs [_TimelineVirtualKeyboard] on real TV/remote-control devices —
  /// see `_buildTimelineFilterBar`'s own doc comment for why this exists
  /// instead of just the `TextField` above. `hasFocus` is true if *any*
  /// key in the grid currently has it, which is what the `arrowDown`/
  /// `onReachedTop` focus-coordination below actually needs (unlike a
  /// single `FocusNode`, which only reports true for one specific key).
  final FocusScopeNode _timelineKeyboardScope =
      FocusScopeNode(debugLabel: 'timeline-keyboard');

  /// One [FocusNode] per key, index-matched to `_TimelineVirtualKeyboard
  /// ._keyRows` so row/column arithmetic in its own `_moveFocus` and the
  /// "focus the first key" calls below line up by index — same shape as
  /// `pin_pad.dart`'s `_nodes`/`_keyValues`. Built once here (not inside
  /// the keyboard widget itself) so requesting focus on the first key
  /// from outside (opening the filter, or Up from the guide's top row)
  /// doesn't need a `GlobalKey`/`State` reference into the keyboard.
  late final List<List<FocusNode>> _timelineKeyboardNodes = List.generate(
      _TimelineVirtualKeyboard.keyRows.length,
      (r) => List.generate(_TimelineVirtualKeyboard.keyRows[r].length,
          (_) => FocusNode(debugLabel: 'timeline-keyboard-key')));

  /// The live list's row height while none is built yet ([_liveRowOffset]).
  static double get _liveRowHeightEstimate =>
      _compactUi ? 52 : (_largeUi ? 96 : 72);

  /// The live list's channel logo (smaller in Compact UI, bigger in Large).
  static double get _liveLogoSize => _compactUi ? 32 : (_largeUi ? 52 : 40);

  /// Keeps a whole row's header visible when D-pad focus lands on one of
  /// its cards, not just the card itself — Flutter's own default
  /// "scroll the focused widget into view" only guarantees the *card* is
  /// visible, which for a tall row can leave its header (e.g. "Continue
  /// Watching") scrolled just above the fold. Runs after the frame so it
  /// applies on top of / overrides that default scroll instead of racing it.
  void _ensureRowVisible(GlobalKey rowKey) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = rowKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: 0);
      }
    });
  }

  /// Group-list rows were reading noticeably larger than they needed to
  /// at 10-foot viewing distance — this is a logical/DP size, so it comes
  /// out the same physical size on a 1080p or a 4K panel of the same
  /// screen dimensions; the fix is just a smaller number, not a
  /// per-resolution one.
  static const double _groupFontSize = 13;

  // Favourites live in each tab (TV's Favourites entry, the Movies/TV Shows
  // Favourites rows, pinned favourited groups). Settings > Appearance > Tabs
  // > Favourites adds one more, off by default: favourite movies and shows
  // in one place ([_favouritesTab], owner 2026-12-05).
  static const _tabs = ['TV', 'Movies', 'TV Shows', _favouritesTab];
  static const _tabIcons = {
    'TV': Icons.live_tv,
    'Movies': Icons.movie,
    'TV Shows': Icons.video_library,
    _favouritesTab: Icons.star,
  };

  /// The Favourites tab: a browse tab like Movies / TV Shows (groups rail +
  /// hero + poster rows, the same remote paths), its rail = Movies and TV
  /// Shows, its rows = the favourite movies, then the favourite shows
  /// ([_buildFavouritesBrowse]). Its id isn't its label ([_tabLabel]).
  static const _favouritesTab = AppPreferences.favouritesTab;

  static bool _isBrowseTab(String tab) =>
      tab == 'Movies' || tab == 'TV Shows' || tab == _favouritesTab;

  /// Movies / TV Shows: they open on What's New (the Favourites tab has
  /// none).
  static bool _hasWhatsNew(String tab) => tab == 'Movies' || tab == 'TV Shows';

  /// A tab's name on screen: the tab ids are English names, except the
  /// Favourites tab's (never tr() an id, CLAUDE.md §10).
  static String _tabLabel(String tab) =>
      tab == _favouritesTab ? tr('Favourites') : tr(tab);

  // ---- On Demand (owner, 2026-12-08) --------------------------------------
  // The main tabs are Home · Search · Multiview · Sports Trak · TV · On
  // Demand · Media Hub · V-Musik · More, in both Main tabs styles ("users
  // prefer having TV separated to keep it easier and more natural. So TV its
  // own button and On Demand for movies and series"). On Demand holds Movies,
  // Series (the TV Shows tab) and the opt-in Favourites tab: the top pill
  // hangs them in a sub-pill under On Demand, the left column lists them
  // indented under it. Their ids never change.

  /// One of On Demand's choices (Movies, TV Shows, the Favourites tab).
  static bool _isOnDemandTab(String tab) =>
      tab == 'Movies' || tab == 'TV Shows' || tab == _favouritesTab;

  /// On Demand's choices still shown (Settings > Appearance > Tabs).
  List<String> get _onDemandTabs => context.read<AppPreferences>().onDemandTabs;

  /// On Demand's own node; with one choice left On Demand IS that tab (no
  /// sub-pill), so it takes the tab's node and every "focus the tab" path
  /// lands on it.
  FocusNode _onDemandNode(List<String> tabs) => tabs.length == 1
      ? _tabFocusNode(tabs.single)
      : _tabFocusNode(_onDemandNodeKey);

  /// [_tabFocusNodes]' key for On Demand's own node (never a tab id).
  static const _onDemandNodeKey = '#ondemand';

  /// An On Demand choice's name: "Series" for the TV Shows tab (owner: shorter);
  /// everywhere else the app keeps "TV Shows". Its own key (an empty
  /// `{tab}`, so English reads "Series"): `tr('Series')` is one title's kind
  /// ("Movie" / "Series" on Media Hub cards), singular in most languages.
  static String _onDemandLabel(String tab) => tab == 'TV Shows'
      ? tr('Series{tab}', const {'tab': ''})
      : _tabLabel(tab);

  /// OK on On Demand: its default choice when no On Demand section is on
  /// screen (one that is stays), then the remote goes INTO its choices
  /// (owner, 1243: the sub-pill / the column's choices show only while the
  /// remote is in them): the top pill's sub-pill opens on the current one,
  /// the column's choice rows unfold with the remote on the current one.
  /// One choice left: On Demand is that tab, the remote stays on it.
  void _openOnDemand() {
    final prefs = context.read<AppPreferences>();
    final tab = _onDemandTarget(prefs);
    if (tab == null) return;
    if (_tab != tab) _onTabChanged(tab);
    if (prefs.onDemandTabs.length < 2) {
      final node = _onDemandNode(prefs.onDemandTabs);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focusNodeBuilt(node) && !node.hasFocus) {
          node.requestFocus();
        }
      });
      return;
    }
    if (_topPill) {
      // After the rebuild that gives the pill its sub-pill.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pillController.openSub();
      });
      WidgetsBinding.instance.scheduleFrame();
    } else {
      // The tabs column lists Movies / TV Shows as their own rows.
      _focusWhenBuilt(_tabFocusNode(tab), 3);
    }
  }

  /// The tab OK on On Demand lands on: the one on screen when it is an On
  /// Demand choice, else the default; null = no choice left.
  String? _onDemandTarget(AppPreferences prefs) =>
      _isOnDemandTab(_tab) && prefs.onDemandTabs.contains(_tab)
          ? _tab
          : prefs.onDemandOpens;

  /// Opens the top pill's sub-pill (from [TvTopPill]'s own Down too).
  final _pillController = TvTopPillController();

  /// The node [_focusWhenBuilt] just asked for (the focus recovery honours
  /// it instead of its own fallback).
  FocusNode? _focusAsked;

  /// [node] once it's built (a request on a node not attached yet lands
  /// whenever it attaches: §10).
  void _focusWhenBuilt(FocusNode node, int frames) {
    _focusAsked = node;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_focusNodeBuilt(node)) {
        node.requestFocus();
        // Kept for this frame's focus recovery, then dropped.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (identical(_focusAsked, node)) _focusAsked = null;
        });
      } else if (frames > 0) {
        _focusWhenBuilt(node, frames - 1);
      } else if (identical(_focusAsked, node)) {
        _focusAsked = null;
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Hold OK on On Demand: which choice OK on it opens (per profile).
  Future<void> _pickOnDemandDefault() async {
    final prefs = context.read<AppPreferences>();
    final tabs = prefs.onDemandTabs;
    if (tabs.length < 2) return;
    final current = prefs.onDemandOpens;
    final picked = await showGlassMenu<String>(
      context: context,
      builder: (dialogContext) => SwallowHeldActivate(
        child: GlassMenuDialog(
          maxWidth: 320,
          title: Text(tr('Open by default')),
          children: [
            for (final tab in tabs)
              TvDialogOption(
                autofocus: tab == current,
                onPressed: () => Navigator.of(dialogContext).pop(tab),
                child: Row(children: [
                  Icon(_tabIcons[tab], size: 18),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_onDemandLabel(tab))),
                  if (tab == current)
                    const Icon(Icons.check, size: 18, color: Colors.white),
                ]),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null) return;
    prefs.setOnDemandDefault(picked);
  }

  /// The top pill's On Demand choices (the sub-pill): only while a choice is
  /// the tab on screen and there are two or more.
  List<TvPillItem> _onDemandSubItems() {
    final tabs = _onDemandTabs;
    if (!_topPill || tabs.length < 2 || !_isOnDemandTab(_tab)) return const [];
    return [
      for (final tab in tabs)
        TvPillItem(
          id: 'ondemand:$tab',
          icon: _tabIcons[tab]!,
          label: _onDemandLabel(tab),
          selected: _tab == tab,
          focusNode: _tabFocusNode(tab),
          onTap: (_) {
            if (_tab != tab) _onTabChanged(tab);
            final node = _tabFocusNode(tab);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _focusNodeBuilt(node) && !node.hasFocus) {
                node.requestFocus();
              }
            });
          },
        ),
    ];
  }

  /// Where "focus the tab on screen" lands ([tab], else the tab on
  /// screen): its slot / row, On Demand's own when its choices aren't open
  /// (they show only while the remote is in them), More's when the tab
  /// lives in More (owner, 2026-12-08: Move to More).
  FocusNode _landingNode([String? tab]) {
    tab ??= _tab;
    // The tabs column (Main tabs = column) is 1.0.75's: every tab its own
    // row, no On Demand, no More (owner, 2026-12-10).
    if (!_topPill) return _tabFocusNode(tab);
    final prefs = context.read<AppPreferences>();
    final dest = _isOnDemandTab(tab) ? 'ondemand' : tab;
    if (prefs.moreTabs.contains(dest)) return _tabFocusNode(_moreNodeKey);
    if (dest == 'ondemand') return _onDemandNode(prefs.onDemandTabs);
    return _tabFocusNode(tab);
  }

  /// The remote is on one of the sub-pill's choices.
  bool get _onSubPill {
    if (_onDemandSubItems().isEmpty) return false;
    final primary = FocusManager.instance.primaryFocus;
    return _onDemandTabs.any((t) => identical(_tabFocusNodes[t], primary));
  }

  /// Settings > Appearance > Tabs > What's New off.
  bool get _hideWhatsNew => context.read<AppPreferences>().hideWhatsNew;

  /// Android phones/tablets: a browse poster's first tap previews it in
  /// the hero, a second tap opens it (PosterCard.tapToPreview).
  bool get _touchPreview =>
      Platform.isAndroid && !context.read<AppPreferences>().isTelevision;

  void _onTabChanged(String tab, {bool restoreLiveFocus = true}) {
    final prefs = context.read<AppPreferences>();
    _endTabSearch();
    _phoneSubOpen = false;
    if (prefs.isTabHidden(tab)) tab = prefs.fallbackTab;
    _endTabMove(refocus: false);
    ++_browseFocusRequest;
    // Rows of another tab can have the same playlist + title.
    _browseRowPlace.clear();
    _disarmLeftEdge();
    // _col1Scope/_col2Scope are shared across every tab (see the widget
    // tree below — Live TV and Movies/TV Shows both build their groups/
    // main-area columns inside the *same* FocusScopeNode instances, not
    // one each). Flutter's own FocusScopeNode automatically remembers
    // whichever descendant last had focus and restores it the next time
    // that scope regains focus — reported directly: scroll down to the
    // 15th group in Movies, drill into its catalog, back out to the tab
    // bar, switch to TV Shows, and the selector lands on TV Shows' 15th
    // group instead of the top, purely because that's positionally where
    // Movies' focus was left, with nothing about it aware the actual
    // content is now a completely different list.
    //
    // `.unfocus()` alone (tried first) turned out not to fix this: it's
    // a no-op unless the node being called already has focus (an early
    // `if (!hasFocus) return;` guard in Flutter's own implementation) —
    // and at the exact moment a tab is switched, focus is on _col0Scope
    // (the tabs column being tapped/selected), not _col1Scope/_col2Scope
    // at all, so that guard always bailed out before clearing anything.
    // Replacing both with genuinely fresh FocusScopeNode instances instead
    // guarantees no memory survives, by construction — a new node simply
    // has none to begin with. The old instances are disposed immediately
    // after; nothing else holds a reference to them past this point.
    _col1Scope.dispose();
    _col2Scope.dispose();
    _col1Scope = FocusScopeNode(debugLabel: 'tv-col1');
    _col2Scope = FocusScopeNode(debugLabel: 'tv-col2');
    _descriptionDwellTimer?.cancel();
    setState(() {
      _tab = tab;
      _selectedGroup = null;
      _focusedTitle = null;
      _focusedImageUrl = null;
      _focusedBackdropUrl = null;
      _focusedId = null;
      _focusedDescription = null;
      _focusDepth = 0;
      _phonePage = _compact ? 1 : 0;
      // Movies/TV Shows open on What's New (owner's request, 2026-10-16;
      // it was opt-in before) unless Settings hides it. "All" or a
      // category switches to the posters.
      _showWhatsNew = _hasWhatsNew(tab) && !_hideWhatsNew;
      _showFavorites = false;
      _showHistory = false;
      _browseHistory = null;
    });
    // The previous tab's slide must not flash behind the new carousel.
    _whatsNewArt.value = null;
    // Switching back to the TV tab clears the explicit group selection —
    // _effectiveLiveGroup falls back to the playing channel's own group
    // (or the first group) rather than an unfiltered "All" — but never
    // scrolled the channel list to whatever's actually playing — it just
    // showed the list from the top, which read as "the guide shows the
    // wrong channel" (a completely unrelated live channel happened to sort
    // first). _restoreLiveFocus already does exactly this scroll/focus,
    // today only wired to firing when *popping back from fullscreen*
    // (didPopNext) — this is the same restoration, just for the other way
    // of returning to this tab. Needs a frame so the channel list has
    // actually rebuilt for the new group/tab before scrolling within it.
    if (tab == 'TV' && restoreLiveFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restoreLiveFocus();
      });
    }
    if (tab == 'TV') {
      _resumeParkedDesktop();
      _resumeParkedLive();
    }
    if (_isBrowseTab(tab) || (tab == 'Home' && !_homeKeepsLive())) {
      unawaited(_parkLiveChannel(
          keepNativeSurface: _isBrowseTab(tab), resumeOnReturn: true));
    }
  }

  /// Browsing Movies/TV Shows stops a live channel playing in the background
  /// (no hidden audio, frees the decoder + provider connection) but keeps it
  /// resumable: it becomes the pending-resume channel, so the "Hold > to
  /// resume" pill and hold-Right still bring it back (a fresh start, same as
  /// the cold-launch resume). Movies/TV Shows keep an already-running native
  /// beta player instead, so returning does not reconnect. Android only —
  /// Windows has its own stack. [resumeOnReturn]: a page the viewer comes
  /// back from to the guide (Media Hub, Home, Movies / TV Shows), which then
  /// plays the channel again ([_resumeParkedLive]).
  Future<void> _parkLiveChannel(
      {bool keepNativeSurface = false, bool resumeOnReturn = false}) async {
    // Windows / iPhone: the preview's player kept playing under Movies
    // (Windows user, 2026-11-14: "Live TV keeps playing in the background").
    // PlaybackService has nothing playing there, so the rest is a no-op.
    if (usesMediaKit) {
      final mini = DesktopMiniPlayer.instance;
      final channel = mini.channel.value;
      if (channel != null) {
        _parkedDesktopChannel = channel;
        mini.clear();
      }
    }
    final playback = context.read<PlaybackService>();
    // In the PiP window it keeps floating while the viewer browses
    // (owner, 2026-12-13): nothing to park.
    if (TvPip.instance.floats(playback.controller)) return;
    final channel = playback.currentChannel;
    // Catch-up parks like live; the pill then offers its live channel.
    final resumeTo = playback.catchup?.live ?? channel;
    if (channel == null ||
        playback.isFullscreenActive ||
        (!channel.isLive && playback.catchup == null)) {
      return;
    }
    // Movies/TV Shows replace the preview within this route, unlike
    // Settings. Keep the beta's existing player/connection alive: with no
    // hole the native surface moves offscreen without being detached, and
    // returning to TV or holding Right reuses the same controller. Legacy
    // platform views still park to avoid showing video over the catalog.
    if (keepNativeSurface && playback.usesNativeSurface) return;
    if (resumeOnReturn) _parkedLiveChannel = resumeTo;
    await playback.stop();
    // stop() clears the pending channel, so set it after.
    playback.setPendingResumeChannel(resumeTo);
  }

  /// Android: the channel [_parkLiveChannel] stopped for Media Hub, Home or
  /// Movies / TV Shows (or Multiview left with), played again in the guide's
  /// preview when the TV tab comes back. It only waited behind the "Hold >
  /// to resume" pill before (AMD, 2026-11-17: "when you return from
  /// Multiview or from the Media Hub the last channel doesn't play").
  /// Nothing happens when something else plays by then.
  Channel? _parkedLiveChannel;

  /// The Startup resume's channel at a launch that opened on Home or Sports
  /// Trak with Keep the channel playing on Home and Sports Trak off
  /// (main.dart `_autoResumeLastChannel`): it plays when the guide comes
  /// back, like a channel [_parkLiveChannel] stopped. Static: the launch
  /// sets it without a TV home at hand.
  static ({Channel channel, String viewer, DateTime at})? _launchParked;

  /// [_launchParked] for the viewer in use ([TvHomeScreen.takeLaunchParked]).
  Channel? _takeLaunchParked() => TvHomeScreen.takeLaunchParked(
      context.read<StorageService>().getActiveViewerId());

  /// The mounted TV home ([TvHomeScreen.parkLiveForPage]); a profile switch
  /// mounts a new one before the old one is disposed.
  static _TvHomeScreenState? _current;

  void _resumeParkedLive() {
    var parked = _parkedLiveChannel;
    _parkedLiveChannel = null;
    if (!usesMediaKit) parked ??= _takeLaunchParked();
    // Windows / iPhone never get here: their preview is DesktopMiniPlayer.
    if (parked == null) return;
    // Back from V-Musik with music on: the channel waits behind "Hold > to
    // resume" (playing it would pause the music).
    if (!kAppStoreBinary &&
        MusicPlayer.supported &&
        MusicPlayer.instance.playWhenReady) {
      return;
    }
    final playback = context.read<PlaybackService>();
    if (playback.isPlayingSomething) return;
    unawaited(playback.play(parked));
  }

  /// Windows: the preview channel [_parkLiveChannel] stopped, played again
  /// when the TV tab comes back ([_resumeParkedDesktop]).
  Channel? _parkedDesktopChannel;

  void _resumeParkedDesktop() {
    var parked = _parkedDesktopChannel;
    if (usesMediaKit) parked ??= _takeLaunchParked();
    if (parked == null) return;
    _parkedDesktopChannel = null;
    if ((MusicPlayer.supported || MusicPlayer.serverOnly) &&
        MusicPlayer.instance.playWhenReady) {
      return;
    }
    if (DesktopMiniPlayer.instance.channel.value == null &&
        DesktopMiniPlayer.instance.returningChannel == null) {
      DesktopMiniPlayer.instance.play(parked);
    }
  }

  /// Left inside the poster grid should still move card-to-card normally.
  /// Only once that fails (nothing further left in the current row) does
  /// this arm a one-shot "confirm" window — a second Left press with
  /// nowhere to go, within [_leftEdgeArmWindow], is what actually exits
  /// back to the tabs rail. Any successful move, or letting the window
  /// lapse, disarms it.
  static const _leftEdgeArmWindow = Duration(seconds: 2);

  void _handleBrowseLeft() {
    final moved = FocusManager.instance.primaryFocus
            ?.focusInDirection(TraversalDirection.left) ??
        false;
    if (moved) {
      _disarmLeftEdge();
      return;
    }
    // What's New's slideshow: Left from Play goes straight back to the
    // groups, as Right from the groups goes straight to Play. The press-twice
    // edge below is for poster rows (a long row scrolls by); on the
    // slideshow the first Left looked dead and the remote stayed on Play.
    if (_showWhatsNew) {
      _disarmLeftEdge();
      debugPrint("BrowseFocus: Left on What's New -> the groups");
      _moveColumnFocus(-1, 2);
      return;
    }
    if (_leftEdgeArmed) {
      _disarmLeftEdge();
      _moveColumnFocus(-1, 2);
    } else {
      _leftEdgeArmed = true;
      _showLeftEdgeHint();
      _leftEdgeArmTimer?.cancel();
      _leftEdgeArmTimer = Timer(_leftEdgeArmWindow, _disarmLeftEdge);
    }
  }

  void _disarmLeftEdge() {
    _leftEdgeArmTimer?.cancel();
    _leftEdgeArmTimer = null;
    _leftEdgeArmed = false;
    _leftEdgeHintOverlay?.remove();
    _leftEdgeHintOverlay = null;
  }

  // Requested directly: a visible cue for exactly this window, since
  // nothing on screen previously indicated that a second Left press
  // (within _leftEdgeArmWindow) was even a thing — the first press just
  // silently did nothing, with no way to tell "that didn't work" apart
  // from "press it again and it will." An OverlayEntry (not a Positioned
  // inside this screen's own widget tree) specifically so it can be
  // placed using the focused poster's *global* screen position — no
  // ancestor-Stack coordinate-space conversion needed, the same reason
  // Tooltip/dropdown menus use this mechanism.
  void _showLeftEdgeHint() {
    final renderObject =
        FocusManager.instance.primaryFocus?.context?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.attached) return;
    final focused = FocusManager.instance.primaryFocus!.context!;
    final topLeft = overlayRectOf(focused, renderObject).topLeft;
    final size = renderObject.size;
    final overlay = Overlay.of(context, rootOverlay: true);
    _leftEdgeHintOverlay = OverlayEntry(builder: (context) {
      // Centred under the poster, wider than a narrow one ("Double << for
      // groups" overflowed a poster's width), kept on the screen, and
      // shrunk to fit if it still doesn't.
      final screen = MediaQuery.sizeOf(context).width;
      final width = math.min(math.max(size.width, 240.0), screen - 16);
      final left = (topLeft.dx + size.width / 2 - width / 2)
          .clamp(8.0, math.max(8.0, screen - width - 8))
          .toDouble();
      return Positioned(
        left: left,
        top: topLeft.dy + size.height + 6,
        width: width,
        child: IgnorePointer(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(tr('Double'),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12)),
                    const Icon(Icons.keyboard_arrow_left,
                        color: Colors.white, size: 16),
                    const Icon(Icons.keyboard_arrow_left,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(tr('for groups'),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
    overlay.insert(_leftEdgeHintOverlay!);
  }

  /// Not a real category — a pinned entry at the top of the TV tab's
  /// groups column so favorited channels are reachable without leaving
  /// the tab (the separate "Favorites" tab still exists too).
  static const _favoritesGroupSentinel = '__favorites__';

  /// Pinned under History: every visible live channel with catch-up,
  /// across enabled playlists (Settings > Interface > Tabs can hide it).
  /// Android only — Windows has no catch-up playback yet.
  static const _catchupGroupSentinel = '__catchup__';
  static const _recentGroupSentinel = '__recent__';

  final _catchupRowFocusNode = FocusNode(debugLabel: 'catchup-row');

  /// The Catch-up group's playlists hidden by the viewer (hold OK on the
  /// row): providers that flag channels with an archive they don't really
  /// keep. Stored like the Playlists row's per-tab choice.
  static const _catchupHiddenCategory = 'catchup';

  List<Channel> _catchupChannels(PlaylistManager playlist) {
    final hidden = context
        .read<StorageService>()
        .getHiddenPlaylistGroups(_catchupHiddenCategory);
    final all = playlist.catchupLiveChannels();
    return hidden.isEmpty
        ? all
        : all.where((c) => !hidden.contains(c.playlistId)).toList();
  }

  /// Hold OK on the Catch-up row: each playlist with catch-up channels,
  /// OK / Right hides or shows it in this group only (the guide keeps its
  /// catch-up).
  Future<void> _showCatchupPlaylists() async {
    final playlist = context.read<PlaylistManager>();
    final storage = context.read<StorageService>();
    final hidden = storage.getHiddenPlaylistGroups(_catchupHiddenCategory);
    final counts = <String, int>{};
    for (final c in playlist.catchupLiveChannels()) {
      counts[c.playlistId] = (counts[c.playlistId] ?? 0) + 1;
    }
    if (counts.isEmpty) return;
    String nameOf(String id) {
      final name = playlist.playlistNameFor(id);
      return name.isEmpty ? tr('Playlist') : name;
    }

    final picked = await showRollDownMenu<String>(
      context,
      anchor: rollDownAnchorOf(_catchupRowFocusNode.context),
      centered: false,
      width: 340,
      title: tr('Catch-up playlists'),
      items: [
        for (final id in counts.keys)
          RollDownMenuItem(
            value: id,
            icon: hidden.contains(id)
                ? Icons.visibility_off_outlined
                : Icons.playlist_play,
            label: nameOf(id),
            subtitle: hidden.contains(id)
                ? tr('Hidden here · {n} channels', {'n': counts[id]})
                : tr('{n} channels', {'n': counts[id]}),
            dimmed: hidden.contains(id),
            action: RollDownMenuAction(
                value: id,
                icon: hidden.contains(id)
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                label: hidden.contains(id) ? tr('Show') : tr('Hide')),
          ),
      ],
    );
    if (!mounted) return;
    if (picked != null) {
      final hiding = !hidden.contains(picked);
      await storage.setHiddenPlaylistGroups(_catchupHiddenCategory,
          hiding ? {...hidden, picked} : ({...hidden}..remove(picked)));
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(
              hiding ? '{name} hidden in {tab}' : '{name} shown in {tab}',
              {'name': nameOf(picked), 'tab': tr('Catch-up')})),
          duration: const Duration(seconds: 2)));
    }
    _catchupRowFocusNode.requestFocus();
  }

  /// The day the guide shows, on the Catch-up group's day button.
  String _catchupDayLabel() {
    final now = DateTime.now();
    return CatchupDays.dayLabel(
        CatchupDays.offsetOf(_guideAnchor ?? now, now), now);
  }

  /// The Catch-up group's day button (owner, 2026-12-02: "filter the
  /// catch-up group by time/days ... user friendly"): a day, back as far as
  /// the group's catch-up goes (each with how many channels reach into it),
  /// then a time on that day; the guide goes there and shows only the
  /// channels whose catch-up reaches that time ([_catchupJump]). Back in the
  /// time menu = the days again; Now = back to live.
  Future<void> _openCatchupDays() async {
    final channels = _catchupChannels(context.read<PlaylistManager>());
    if (channels.isEmpty) return;
    const backToLive = 1; // the day offsets are 0 and below
    while (mounted) {
      final now = DateTime.now();
      final shown = _guideAnchor;
      final shownOffset = CatchupDays.offsetOf(shown ?? now, now);
      final offset = await showRollDownMenu<int>(
        context,
        anchor: rollDownAnchorOf(_catchupDayFocusNode.context),
        centered: false,
        width: 280,
        title: tr('Go to a day'),
        items: [
          if (shown != null)
            RollDownMenuItem(
                value: backToLive,
                icon: Icons.fast_forward,
                label: tr('Now'),
                subtitle: tr('Back to live')),
          for (final d in CatchupDays.days(channels, now))
            RollDownMenuItem(
              value: d.offset,
              icon: d.offset == 0 ? Icons.today : Icons.event,
              label: CatchupDays.dayLabel(d.offset, now),
              subtitle: tr('{n} channels', {'n': d.channels}),
              selected: d.offset == shownOffset,
            ),
        ],
      );
      if (!mounted) return;
      if (offset == null) break;
      if (offset == backToLive) {
        _timelineGuideKey.currentState?.backToNow();
        return;
      }
      final times = CatchupDays.times(offset, channels, now);
      if (times.isEmpty) continue;
      // The time on screen, when it's on that day: the last one offered
      // before it.
      final onScreen = shown != null &&
              CatchupDays.offsetOf(shown, now) == offset
          ? times.lastWhere((t) => !t.isAfter(shown), orElse: () => times.first)
          : null;
      final at = await showRollDownMenu<DateTime>(
        context,
        anchor: rollDownAnchorOf(_catchupDayFocusNode.context),
        centered: false,
        width: 240,
        title: tr(
            '{day}: pick a time', {'day': CatchupDays.dayLabel(offset, now)}),
        focusValue: CatchupDays.suggested(times, offset, now, shown),
        items: [
          for (final t in times)
            RollDownMenuItem(
              value: t,
              icon: _timeOfDayIcon(t),
              label: TimeFormat.hm.format(t),
              selected: t == onScreen,
            ),
        ],
      );
      if (!mounted) return;
      if (at == null) continue;
      _goToCatchupTime(at, channels, now);
      return;
    }
    if (_catchupDayFocusNode.context?.mounted ?? false) {
      _catchupDayFocusNode.requestFocus();
    }
  }

  static IconData _timeOfDayIcon(DateTime t) => switch (t.hour) {
        >= 5 && < 12 => Icons.wb_twilight,
        >= 12 && < 18 => Icons.wb_sunny_outlined,
        >= 18 && < 22 => Icons.nights_stay_outlined,
        _ => Icons.bedtime_outlined,
      };

  void _goToCatchupTime(DateTime at, List<Channel> channels, DateTime now) {
    final guide = _timelineGuideKey.currentState;
    if (guide == null) return;
    debugPrint('CatchupDays: go to ${at.toIso8601String()} '
        '(${CatchupDays.reaching(channels, at, now).length} of '
        '${channels.length} channels reach it)');
    setState(() => _catchupJump = (at: at, now: now));
    guide.jumpTo(at);
  }

  bool get _showRecentGroup =>
      context.read<AppPreferences>().recentChannelsGroup;

  /// Settings > Interface > Live TV > History group (per viewer, owner
  /// 2026-11-29).
  bool get _showHistoryGroup =>
      !context.read<AppPreferences>().hideHistoryGroup;

  // iPhone and Apple TV: their player has catch-up (DesktopCatchup);
  // Windows keeps the group off until it's tested there.
  bool get _showCatchupGroup =>
      (!usesMediaKitTarget || isIosTarget || isAppleTv) &&
      !context.read<AppPreferences>().hideCatchupGroup;

  /// Settings > Interface > Live TV > Show channels while moving through
  /// groups (a Windows keyboard viewer, 2026-11-14): the group the remote or
  /// keyboard stops on fills the channels column after a short pause, while
  /// focus stays in the groups. OK still enters it ([_onGroupSelected]).
  ///
  /// The pause is longer than a normal step between presses: a group change
  /// costs ~0.65 s on the Homatics (SlowFrame build=645ms), and at 0.3 s
  /// nearly every group passed on the way loaded, holding up the next
  /// press (owner, +787: "very slow").
  Timer? _groupFollowTimer;
  static const _groupFollowDelay = Duration(milliseconds: 700);

  void _onGroupHighlighted(String group) {
    if (_tab != 'TV' || _movingGroupKey != null) return;
    if (!context.read<AppPreferences>().groupsFollowFocus) return;
    _groupFollowTimer?.cancel();
    _groupFollowTimer = Timer(_groupFollowDelay, () {
      if (!mounted || !_col1Scope.hasFocus || _selectedGroup == group) return;
      setState(() {
        _selectedGroup = group;
        _guideFocus.value = (null, null);
      });
      if (group == _catchupGroupSentinel ||
          group == _recentGroupSentinel ||
          group == _historyColorKey) {
        // Xtream live lists load lazily per playlist (after launch).
        unawaited(context.read<PlaylistManager>().ensureLiveChannelsLoaded());
      }
      if (_liveListController.hasClients) _liveListController.jumpTo(0);
    });
  }

  /// [playlistId] is required for a real group selection (from a
  /// `_GroupRow`, which always has its own `M3uGroup.playlistId` on
  /// hand), null for the sentinels ("All", "Favourites") — Favorites-tab
  /// selections re-resolve their own playlistId via
  /// [_favoriteGroupCategory] instead of trusting the caller, since that
  /// column mixes bare titles pulled from every playlist's favorited
  /// groups together with no single caller-known playlist.
  void _onGroupSelected(String? group, {String? playlistId}) {
    setState(() {
      _selectedGroup = group;
      if (_compact) _phonePage = 2;
      // Otherwise the Timeline Guide's header keeps describing a program
      // from whichever group was focused before this switch, until the
      // D-pad happens to land on something in the new one.
      _guideFocus.value = (null, null);
    });
    if (group == null) return;
    if (group == _catchupGroupSentinel ||
        group == _recentGroupSentinel ||
        group == _historyColorKey) {
      // Xtream live lists load lazily per playlist (after launch).
      unawaited(context.read<PlaylistManager>().ensureLiveChannelsLoaded());
      _resetLiveListFocus();
      _enterPickedGroupGuide();
      _collapseAfterTouchPick();
      return;
    }
    if (group == _favoritesGroupSentinel) {
      // Only reachable from the Live TV tab's own pinned "Favourites" row
      // (see _buildGroupsColumn) — same explicit reset every real live
      // group already gets below, see _resetLiveListFocus's own doc
      // comment. This case used to return immediately above without it,
      // which — combined with the content list having no key to force a
      // genuine remount across groups (see _buildLiveList's own ListView
      // .builder) — meant Flutter could silently reuse the previous
      // group's still-focused row Element for this list's row 0 instead
      // of creating a fresh one. If a Select press's key-*up* for
      // whatever row picked "Favourites" arrived after that reuse already
      // happened, it could land on the reused row's own now-stale
      // `HoldToActivate` state instead, auto-"pressing" it — reported
      // directly as the first favourite channel launching into fullscreen
      // on its own, with nothing actually tapped.
      _resetLiveListFocus();
      _enterPickedGroupGuide();
      _collapseAfterTouchPick();
      return;
    }
    if (_tab == 'TV') {
      _resetLiveListFocus();
      _enterPickedGroupGuide();
      _collapseAfterTouchPick();
      return;
    }
    context
        .read<PlaylistManager>()
        .ensureCategoryLoaded(playlistId!, group, _categoryForTab(_tab));
  }

  /// Explicit reset instead of leaving the plain live list's scroll
  /// offset/D-pad focus wherever they physically were in the *previous*
  /// group — reported directly: picking a new group left the list
  /// scrolled to roughly how far down the old one had been browsed,
  /// landing on an unrelated channel instead of the new group's first
  /// one. Same "explicit beats whatever's left over" fix as
  /// [_scrollToBrowseGroup] uses for Movies/TV Shows, and
  /// `_TimelineGuideState.didUpdateWidget`'s matching fix for the other
  /// live guide layout.
  /// Touch/mouse (not a remote): picking a group moves into the content
  /// column, so the tabs and groups collapse and the guide/video get the
  /// room. A remote keeps focus on the group (Right enters the guide).
  void _collapseAfterTouchPick() {
    if (_compact || context.read<AppPreferences>().isTelevision) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!(_timelineGuideKey.currentState?.focusEntry() ?? false) &&
          !_col2Scope.hasFocus) {
        _col2Scope.requestFocus();
      }
      if (_focusDepth != 2) setState(() => _focusDepth = 2);
    });
  }

  /// The row is focused after the next frame, once the picked group's list
  /// is built. Asked at once, the node was still on the OLD list's row 0
  /// (the list is keyed by group and only rebuilt in that frame): that row
  /// took focus first (its description card, Preview on highlight) and on
  /// the Homatics the new row never got it, so the group opened with
  /// nothing focused and the old group's channel in the card (uzumaki +
  /// owner photo, 2026-11-21).
  void _resetLiveListFocus() {
    if (_liveListController.hasClients) _liveListController.jumpTo(0);
    _focusFirstLiveRow(3);
  }

  void _focusFirstLiveRow(int tries) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tab != 'TV') return;
      final channels = _currentLiveChannels(context.read<PlaylistManager>());
      if (channels.isEmpty) return;
      final playing = context.read<PlaybackService>().liveChannel;
      final node = playing?.id == channels.first.id
          ? _currentChannelFocusNode
          : _firstLiveChannelFocusNode;
      if (!_focusNodeBuilt(node)) {
        // Row 0 not built yet (the list was scrolled): after the jump.
        if (_liveListController.hasClients && _liveListController.offset != 0) {
          _liveListController.jumpTo(0);
        }
        if (tries > 0) _focusFirstLiveRow(tries - 1);
        return;
      }
      node.requestFocus();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Remote OK on a TV group: into its channels, in the Timeline guide too
  /// (it kept focus on the group; uzumaki, 2026-11-21: "When I select a
  /// group, no channel is selected, I expect that a channel is selected").
  /// The list guide does it in [_resetLiveListFocus].
  void _enterPickedGroupGuide() {
    if (_compact ||
        !context.read<AppPreferences>().isTelevision ||
        context.read<AppPreferences>().guideViewMode != 'timeline') {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tab != 'TV' || !_col1Scope.hasFocus) return;
      _timelineGuideKey.currentState?.focusEntry();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  bool _hasContinueWatchingRow(String idPrefix) {
    final playback = context.read<PlaybackService>();
    final storage = context.read<StorageService>();
    return playback.recentlyPlayed.any((c) =>
        c.rawId.startsWith(idPrefix) && storage.getLastPosition(c.id) > 0);
  }

  /// Movies/TV Shows groups column: a fast way to find a category, not a
  /// filter — scrolls that category's row into view in the existing
  /// catalog instead of hiding everything else, since the browse view
  /// already organizes everything by category via its row headers.
  Future<void> _scrollToBrowseGroup(String playlistId, String title) async {
    // A group picked from the groups: the section's search ends.
    if (!title.startsWith('__tab_search_')) _endTabSearch();
    final playlist = context.read<PlaylistManager>();
    // The Favourites tab's rows and the own groups aren't categories.
    if (_tab != _favouritesTab && playlistId != _myVodGroupsId) {
      playlist.ensureCategoryLoaded(playlistId, title, _categoryForTab(_tab));
    }
    if (!_browseScrollController.hasClients) return;

    // Looked up in the actually-rendered row list (_browseRowKeys), not
    // re-derived here from a separately filtered/mapped title list plus a
    // manual Continue Watching offset — the two could drift apart
    // (reported directly: picking a group landed the scroll at the very
    // bottom of the whole catalog, not on the group actually tapped).
    // Matching on (playlistId, title) together, not title alone, also
    // can't be fooled by two different playlists sharing a category name.
    final index = _browseRowKeys.indexWhere(
        (k) => k != null && k.playlistId == playlistId && k.title == title);
    if (index < 0) return;

    // jumpTo, not animateTo — same fix as _restoreLiveFocus's live channel
    // list, and the same real bug: jumping to a group near the bottom of a
    // long list (a big provider can have hundreds of categories) forced
    // Flutter to build+lay out every row in between fast enough to finish
    // within a fixed animation duration, which is exactly what an ANR
    // confirmed on real hardware (a live Dart VM pause during the freeze)
    // turned out to be caused by elsewhere. jumpTo sets the offset
    // instantly instead.
    _browseScrollController.jumpTo(index * _categoryRowHeight);
    // Scrolling the row into view doesn't move the D-pad cursor by
    // itself — without this, pressing Right afterward restored whichever
    // card was focused from an earlier visit (possibly a different row
    // entirely), which then dragged the scroll right back to wherever
    // that was.
    if (mounted) {
      // Its first card, on screen: the row may have been walked along.
      final rowKey = _keyForGroup(playlistId, title);
      _rowBackToStart(rowKey);
      _focusBrowseWhenBuilt(_firstPosterFocusNodeForGroup(playlistId, title),
          beforeTry: () => _rowBackToStart(rowKey));
    }
    // _categoryRowHeight is an exact value now, not a guess (every row is
    // pinned to it — see that getter's own doc comment for the drift bug
    // this replaced), so the jumpTo above should already land precisely.
    // This is just a cheap belt-and-suspenders correction against the
    // row's own real on-screen position, same as `_restoreLiveFocus` does
    // for the live channel list — effectively a no-op once it's already
    // exactly right, but costs nothing to keep.
    _ensureRowVisible(_keyForGroup(playlistId, title));
  }

  /// Right-arrow from the groups rail (browse tabs) when the user hasn't
  /// picked a specific group — [_col2Scope.requestFocus] alone restores
  /// whatever poster was focused on an earlier visit (possibly a
  /// different row's 3rd or 4th card), which read as the selector
  /// randomly landing "a few clicks to the right" of the first title.
  /// Picking a specific group already sets focus itself via
  /// [_scrollToBrowseGroup], so this only needs to cover the plain "just
  /// move right" case.
  void _enterBrowseColumn() {
    // The section's search replaces the slideshow and rows: its field.
    if (_tabSearchOpen && _focusNodeBuilt(_tabSearchFieldNode)) {
      _tabSearchFieldNode.requestFocus();
      return;
    }
    // The carousel replaces the poster rows entirely while it's up, so
    // none of the per-group first-poster nodes below exist to focus — its
    // Play button is the deliberate landing spot instead (see
    // [_moviesWhatsNewPlayFocusNode]/[_showsWhatsNewPlayFocusNode]).
    // Falls back to the groups' first row if the carousel is still
    // loading/empty and has no Play button mounted. Mounted, not just a
    // context: the node keeps the context of the carousel built on an
    // earlier visit, and Flutter holds a focus request on a detached node
    // until it is attached again, so the carousel loading again took the
    // remote out of the groups (Kal-el23, Shield, LOG-RRYWKD: Up / Down in
    // the categories "sometimes" did nothing, then Play had the focus).
    if (_showWhatsNew) {
      final playNode = _tab == 'Movies'
          ? _moviesWhatsNewPlayFocusNode
          : _showsWhatsNewPlayFocusNode;
      if (_focusNodeBuilt(playNode)) {
        playNode.requestFocus();
      } else if (_col1Scope.hasFocus) {
        // Still loading: Right from a category stays on it (it jumped to
        // the groups' first row).
        debugPrint("BrowseFocus: Right while What's New loads: stays");
      } else {
        _focusFirstGroupRow();
      }
      return;
    }
    // The Favourites tab: its first row (no favourites = stay in the rail).
    if (_tab == _favouritesTab) {
      final firstRow = _browseRowKeys.firstOrNull;
      if (firstRow == null) {
        _focusFirstGroupRow();
        return;
      }
      _scrollBrowseToTop();
      _focusBrowseWhenBuilt(
          _firstPosterFocusNodeForGroup(firstRow.playlistId, firstRow.title));
      return;
    }
    final playlist = context.read<PlaylistManager>();
    final isMovies = _tab == 'Movies';
    final groups = isMovies
        ? playlist.vodGroups.where((g) => !g.isHidden && g.channels.isNotEmpty)
        : playlist.seriesGroups.where((g) =>
            !g.isHidden &&
            playlist
                .visibleSeries(playlistId: g.playlistId, categoryName: g.title)
                .isNotEmpty);
    final firstRow = _browseRowKeys.firstOrNull;
    final targetNode = !_showFavorites &&
            !_showHistory &&
            _hasContinueWatchingRow(isMovies ? 'xt_vod_' : 'xt_ep_')
        ? _continueWatchingFirstFocusNode
        // Favourites / History view: whatever row it starts with.
        : _showFavorites || _showHistory
            ? (firstRow == null
                ? null
                : _firstPosterFocusNodeForGroup(
                    firstRow.playlistId, firstRow.title))
            : groups.isNotEmpty
                ? _firstPosterFocusNodeForGroup(
                    groups.first.playlistId, groups.first.title)
                : null;
    if (targetNode == null) {
      _focusFirstGroupRow();
      return;
    }
    // The target row's PosterCard (and its focusNode) only exists once
    // `ListView.builder` has actually built it — if a previous group jump
    // left the scroll position far from the top, the first row isn't
    // built yet and requestFocus on it would silently do nothing. Scroll
    // to top first in that case, same as _scrollToBrowseGroup.
    // jumpTo, not animateTo — same fix/reasoning as _scrollToBrowseGroup
    // just above; the distance back to 0 can be just as large.
    if (_browseScrollController.hasClients &&
        _browseScrollController.offset > 0) {
      _browseScrollController.jumpTo(0);
    }
    _focusBrowseWhenBuilt(targetNode);
  }

  /// A jump only schedules layout; an off-screen poster has no focus context
  /// until the next frame. Invalidate retries on later navigation.
  /// [fallbackToGroups] false = a node that never builds leaves the remote
  /// where it is (an Up / Down between rows), instead of the groups' first
  /// row.
  /// [beforeTry] runs before each later try (a row built meanwhile can be
  /// brought back to its start).
  void _focusBrowseWhenBuilt(FocusNode node,
      {int? request,
      int framesLeft = 4,
      bool fallbackToGroups = true,
      bool Function()? beforeTry}) {
    final id = request ?? ++_browseFocusRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          id != _browseFocusRequest ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      if (_focusNodeBuilt(node) && node.canRequestFocus) {
        node.requestFocus();
      } else if (framesLeft > 0) {
        beforeTry?.call();
        _focusBrowseWhenBuilt(node,
            request: id,
            framesLeft: framesLeft - 1,
            fallbackToGroups: fallbackToGroups,
            beforeTry: beforeTry);
      } else if (fallbackToGroups) {
        _focusFirstGroupRow();
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _scrollBrowseToTop() {
    if (_browseScrollController.hasClients) {
      _browseScrollController.jumpTo(0);
    }
  }

  /// Leaves the "What's New" carousel (if it's showing) and then runs the
  /// normal catalog jump. Deferred a frame in that case: the poster list
  /// isn't mounted while the carousel is up, so
  /// [_browseScrollController] has no clients yet and both
  /// [_scrollBrowseToTop] and [_scrollToBrowseGroup] would silently
  /// no-op — and the list, once it does remount, restores its previous
  /// offset from `PageStorage` rather than starting at the top.
  void _leaveWhatsNewThen(VoidCallback jump) {
    // Portrait phone: show the catalog page first, then jump within it.
    if (_compact && _phonePage != 2) {
      setState(() => _phonePage = 2);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _leaveWhatsNewThen(jump);
      });
      return;
    }
    if (!_showWhatsNew && !_showFavorites && !_showHistory) {
      jump();
      return;
    }
    setState(() {
      _showWhatsNew = false;
      _showFavorites = false;
      _showHistory = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) jump();
    });
  }

  String _categoryForTab(String tab) => switch (tab) {
        'Movies' => 'vod',
        'TV Shows' => 'series',
        _ => 'tv',
      };

  /// Title/backdrop image commit immediately on every focus change, same
  /// as before — [fetchDescription] is the only part that waits, and
  /// only when [id] isn't already cached from an earlier fetch this
  /// session (either from here or from opening the detail screen
  /// directly — see `PlaylistManager`'s description cache). Debounced
  /// (not fetched on every single focus change) so scrolling quickly
  /// through a row of posters doesn't fire a network request per poster
  /// passed over — same cancel-and-restart `Timer` idiom already used in
  /// `search_screen.dart` for exactly this "wait for things to settle"
  /// reason.
  void _updateBrowseFocus({
    required PlaylistManager playlist,
    required String id,
    required String title,
    String? imageUrl,
    String? backdropUrl,
    String? Function()? backdropOf,
    required Future<String?> Function() fetchDescription,
  }) {
    if (_focusedId == id) return;
    _descriptionDwellTimer?.cancel();
    final cached = playlist.hasCachedDescription(id);
    setState(() {
      _focusedId = id;
      _focusedTitle = title;
      _focusedImageUrl = imageUrl;
      _focusedBackdropUrl = backdropUrl;
      _focusedArtPending =
          backdropOf != null && (backdropUrl == null || backdropUrl.isEmpty);
      _focusedDescription = cached ? playlist.peekCachedDescription(id) : null;
    });
    // The plot request (get_vod_info / get_series_info) also brings the
    // provider's fanart — [backdropOf] re-reads it once that's in, so the
    // hero upgrades from the poster to the landscape backdrop (TMDB's
    // first, else the provider's). HdSwapImage keeps the poster painted
    // until the backdrop has loaded, so the swap has no blank frame.
    void refreshBackdrop() {
      final b = backdropOf?.call();
      if (!mounted || _focusedId != id) return;
      setState(() {
        if (b != null && b.isNotEmpty) _focusedBackdropUrl = b;
        _focusedArtPending = false;
      });
    }

    if (cached) {
      // Cache hit = no request; this only stamps an earlier fetch's art
      // onto this (possibly different) object for the same title.
      if (backdropOf != null) {
        unawaited(
            fetchDescription().then((_) => refreshBackdrop(), onError: (_) {
          if (mounted && _focusedId == id) {
            setState(() => _focusedArtPending = false);
          }
        }));
      }
      return;
    }
    _descriptionDwellTimer = Timer(_kDescriptionDwell, () async {
      String? description;
      try {
        description = await fetchDescription();
      } catch (_) {
        // Leave it blank rather than cache a transient failure — a retry
        // is still possible next time this title is focused.
        if (mounted && _focusedId == id) {
          setState(() => _focusedArtPending = false);
        }
        return;
      }
      if (!mounted || _focusedId != id) return;
      playlist.cacheDescription(id, description);
      setState(() => _focusedDescription = description);
      refreshBackdrop();
    });
  }

  /// Wide cards: a movie card's backdrop comes with its get_vod_info (the
  /// hero's own request, saved for next time). M3U movies have none.
  Future<String?> Function()? _movieBackdropLoader(Channel c) {
    if (!_wideBrowseCards || !c.rawId.startsWith('xt_vod_')) return null;
    final playlist = context.read<PlaylistManager>();
    return () async {
      await playlist.getHeroVodDescription(c);
      return c.anyBackdropUrl;
    };
  }

  /// Most panels send a show's backdrop with the list already; the rest
  /// come with get_series_info, like the hero's.
  Future<String?> Function()? _seriesBackdropLoader(XtreamSeries s) {
    if (!_wideBrowseCards) return null;
    final playlist = context.read<PlaylistManager>();
    return () async {
      await playlist.getHeroSeriesDescription(s);
      return s.anyBackdropUrl;
    };
  }

  /// [make] timed into [PerfDiagnostics.part] (the eager part of a
  /// column's build: lists, sorting, counts).
  T _timed<T>(String label, T Function() make) {
    final sw = Stopwatch()..start();
    final out = make();
    PerfDiagnostics.part(label, sw.elapsedMicroseconds);
    return out;
  }

  void _onColumnFocus(int depth) {
    if (_holdGuideLayout) {
      if (depth < 2) {
        debugPrint('GuideFocus: column $depth focused, layout held');
        return;
      }
      _holdGuideLayout = false;
    }
    if (_focusDepth != depth) setState(() => _focusDepth = depth);
  }

  /// Records which browse row currently has focus — see
  /// [_browseRowKeys]'s doc comment. Deliberately not wrapped in
  /// `setState`: nothing on screen depends on this value directly, it's
  /// only read later by [_moveBrowseRowFocus]. Called from a card's
  /// onFocusGained, so the focused node is that card: kept as the row's
  /// place ([_browseRowPlace]).
  void _setFocusedBrowseRow(int index) {
    _focusedBrowseRowIndex = index;
    final card = FocusManager.instance.primaryFocus;
    if (card != null && index < _browseRowKeys.length) {
      _browseRowPlace[_browseRowKeys[index] ?? _continueRowPlace] = card;
    }
  }

  /// The card each browse row was last on, by row (its [_browseRowKeys]
  /// entry): Up / Down go back there (owner, 1276: "I scroll 20 movies to
  /// the right. Hit down by accident. I click up again to go back where I
  /// was. Now I'm back to the first card").
  final Map<Object, FocusNode> _browseRowPlace = {};
  static const _continueRowPlace = '__continue_watching__';

  /// Explicit Up/Down between browse rows — see [_browseRowKeys]'s doc
  /// comment for why this exists instead of leaving it to default
  /// traversal. Lands on the card the target row was last on
  /// ([_browseRowPlace]) while it's still built; else on the row's first
  /// poster, same convention already established by the groups-column
  /// quick-jump
  /// ([_scrollToBrowseGroup]/[_enterBrowseColumn]) rather than trying to
  /// preserve column position — scrolling the target into view is handled
  /// by the existing `onFocusGained` → `_ensureRowVisible` path once that
  /// node actually takes focus, same as it already does for every other
  /// way of landing on a row.
  void _moveBrowseRowFocus(int delta) {
    // What's New's slideshow replaces the rows. [_focusedBrowseRowIndex]
    // and [_browseRowKeys] still describe the rows shown last, so Up / Down
    // on the slideshow used to aim at a row that isn't built: the press did
    // nothing, and Flutter kept the request to land it later (Kal-el23,
    // Shield, test build 1213, LOG-DP9SR9: "just can't move have to close
    // the app"). Up = the pill. Down = the categories, on the row under
    // What's New: 1215 made it do nothing, and his next log was ~40 Downs in
    // a row between the slideshow and the pill (LOG-CSEETN, "Still
    // happening"); only Left led on, and nothing said so.
    if (_showWhatsNew) {
      if (delta < 0) {
        final toPill = _topPill;
        debugPrint("BrowseFocus: Up on What's New"
            "${toPill ? ' -> the pill' : ': nothing there'}");
        if (toPill) _focusPill();
        return;
      }
      debugPrint("BrowseFocus: Down on What's New -> the groups");
      _disarmLeftEdge();
      _moveColumnFocus(-1, 2);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final onWhatsNew = FocusManager.instance.primaryFocus;
        if (!mounted || !identical(onWhatsNew, _firstGroupRowFocusNode)) {
          return;
        }
        onWhatsNew!.focusInDirection(TraversalDirection.down);
      });
      WidgetsBinding.instance.scheduleFrame();
      return;
    }
    final current = _focusedBrowseRowIndex ?? 0;
    final target = current + delta;
    if (target < 0 && _tabSearchOpen && _focusNodeBuilt(_tabSearchFieldNode)) {
      _tabSearchFieldNode.requestFocus();
      return;
    }
    if (target < 0 && _topPill) {
      _focusPill();
      return;
    }
    if (target < 0 || target >= _browseRowKeys.length) return;
    final key = _browseRowKeys[target];
    final place = _browseRowPlace[key ?? _continueRowPlace];
    if (place != null && _focusNodeBuilt(place) && place.canRequestFocus) {
      debugPrint('BrowseFocus: row $target, back to its card');
      place.requestFocus();
      return;
    }
    final node = key == null
        ? _continueWatchingFirstFocusNode
        : _firstPosterFocusNodeForGroup(key.playlistId, key.title);
    if (_focusNodeBuilt(node)) {
      node.requestFocus();
      return;
    }
    final rowKey = key == null
        ? _continueWatchingRowKey
        : _keyForGroup(key.playlistId, key.title);
    // The row is there but scrolled along: its first card left the lazy
    // list (more than ~5 cards past the left edge, about 13 Rights on a
    // box), so Up / Down after walking along a row did nothing (found
    // 2026-12-12 in a widget test: Right x20, Down, Up). Back to its start.
    if (_rowBackToStart(rowKey)) {
      debugPrint('BrowseFocus: row $target scrolled along, back to its start');
    } else {
      // The lazy list dropped that row (or never built it): bring it into
      // view, then focus it once it's there. A plain requestFocus on an
      // unbuilt node does nothing now and moves the remote later, whenever
      // the row happens to build.
      debugPrint('BrowseFocus: row $target not built, scrolling to it');
      if (_browseScrollController.hasClients) {
        _browseScrollController.jumpTo(target * _categoryRowHeight);
      }
    }
    _focusBrowseWhenBuilt(node,
        fallbackToGroups: false, beforeTry: () => _rowBackToStart(rowKey));
  }

  /// Jumps the row under [rowKey] back to its first card (its sideways
  /// list). False when that row isn't built, or is already at its start.
  bool _rowBackToStart(GlobalKey rowKey) {
    final position = _rowStrip(rowKey);
    if (position == null) return false;
    if (position.pixels <= position.minScrollExtent) return false;
    position.jumpTo(position.minScrollExtent);
    return true;
  }

  /// The sideways list of the row under [rowKey]; null = not built.
  ScrollPosition? _rowStrip(GlobalKey rowKey) {
    final row = rowKey.currentContext;
    if (row == null || !row.mounted) return null;
    ScrollableState? strip;
    void find(Element e) {
      if (strip != null) return;
      if (e is StatefulElement &&
          e.state is ScrollableState &&
          (e.state as ScrollableState).position.axis == Axis.horizontal) {
        strip = e.state as ScrollableState;
        return;
      }
      e.visitChildren(find);
    }

    (row as Element).visitChildren(find);
    final position = strip?.position;
    return position != null && position.hasPixels ? position : null;
  }

  /// A Sports Mode destination returns to its home at the navigation edge.
  void _backToSportsOrExit() {
    if (context.read<AppPreferences>().sportsMode &&
        Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _confirmExit();
    }
  }

  /// Shared by system Back and the wide-layout touch arrow.
  void _handleBack() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    ++_browseFocusRequest;
    // Back mid "Move Up / Down" just finishes the move.
    if (_movingGroupKey != null) {
      _endGroupMove();
      return;
    }
    if (_movingChannel != null) {
      _endChannelMove();
      return;
    }
    if (_selection.value != null) {
      _endSelection();
      return;
    }
    if (_groupSelection.value != null) {
      _endGroupSelection();
      return;
    }
    // The magnifier: Back = the first group, beside it (phones keep theirs).
    if (!_compact && _tabSearchFocusNode.hasFocus) {
      _focusFirstGroupRow();
      return;
    }
    // The section's search: the first Back ends it, the remote back on the
    // magnifier.
    if (_tabSearchOpen) {
      _endTabSearch(refocus: true);
      return;
    }
    if (_compact) {
      // The bottom bar replaced the tabs page as the way between
      // tabs: content -> groups -> exit; "More" (page 0) -> groups.
      if (_phonePage == 2) {
        if (_timelineFilterActive) _closeTimelineFilter();
        setState(() => _phonePage = 1);
      } else if (_phonePage == 0) {
        setState(() => _phonePage = 1);
      } else {
        _backToSportsOrExit();
      }
      return;
    }
    if (_movingTab != null) {
      _endTabMove();
      return;
    }
    if (_focusDepth == 0) {
      // The sub-pill: back to On Demand first.
      if (_onSubPill) {
        _onDemandNode(_onDemandTabs).requestFocus();
        return;
      }
      _backToSportsOrExit();
      return;
    }
    // Back while focus is literally inside the Timeline keyboard
    // closes it and drops into the guide instead of the normal
    // column-by-column walk below — requested directly. Clears the
    // query too (not just the keyboard UI) — Back here means
    // "quit filtering," not "keep it applied but hide the keyboard."
    if (_timelineKeyboardScope.hasFocus) {
      _closeTimelineFilter(toGuide: true);
      return;
    }
    // Back in the Timeline guide while it looks at another time (the past
    // through catch-up, or later slots): first back to now; the next Back
    // walks to the groups as before.
    if (_focusDepth == 2 &&
        (_timelineGuideKey.currentState?.backToNow() ?? false)) {
      return;
    }
    final previousDepth = (_focusDepth - 1).clamp(0, 2);
    _moveColumnFocus(-1, 2);
    // Touch navigation changes the visible page even when the target column
    // cannot take focus or already owns it after a fold/resize. A focus request
    // alone need not fire onFocusChange, which used to leave the arrow inert.
    // Keep the TV's existing remote focus traversal unchanged.
    if (!context.read<AppPreferences>().isTelevision &&
        _focusDepth != previousDepth) {
      setState(() => _focusDepth = previousDepth);
    }
  }

  /// Explicitly jumps D-pad focus one column left/right, clamped to
  /// [maxDepth]. Bound to the arrow keys via [CallbackShortcuts] in
  /// [build] instead of relying on default directional traversal — see the
  /// field doc on the `_colNScope` nodes for why.
  void _moveColumnFocus(int delta, int maxDepth) {
    ++_browseFocusRequest;
    final target = (_focusDepth + delta).clamp(0, maxDepth);
    if (target == _focusDepth) return;
    final scope = switch (target) {
      0 => _col0Scope,
      1 => _col1Scope,
      _ => _col2Scope,
    };
    if (target == 2 &&
        (_timelineGuideKey.currentState?.focusEntry() ?? false)) {
      return;
    }
    // Back / Left to the tabs: the row / slot left there, else (a folded
    // choice, a closed sub-pill, nothing yet) the tab on screen's own.
    if (target == 0) {
      final remembered = _col0Scope.focusedChild;
      final landing = _landingNode();
      if ((remembered == null || !_focusNodeBuilt(remembered)) &&
          _focusNodeBuilt(landing)) {
        landing.requestFocus();
        return;
      }
    }
    if (target == 2 && _enterLiveList()) return;
    // Movies / TV Shows with nothing left to restore in the content (a tab
    // change gives it a fresh scope, or the remembered button is gone):
    // the scope itself took focus and the recovery sent it back to the
    // tabs. With the top pill, Down after Up from the content and a new
    // tab did exactly that, every time (Evilmaggot, Fire Stick,
    // 2026-11-30: "can't go down into the section"). Land where Right from
    // the groups does instead (What's New's Play, else the first row).
    if (target == 2 && _isBrowseTab(_tab)) {
      final remembered = _col2Scope.focusedChild;
      if (remembered == null ||
          !_focusNodeBuilt(remembered) ||
          !remembered.canRequestFocus) {
        _enterBrowseColumn();
        return;
      }
    }
    // See _firstGroupRowFocusNode's own doc comment — only when nothing's
    // already focused in the groups column (so returning to a previously-
    // browsed group still restores where you left off, same as before).
    if (target == 1 && _col1Scope.focusedChild == null) {
      _focusFirstGroupRow();
      return;
    }
    scope.requestFocus();
    // Safety net: a scope whose remembered child can't take focus any more
    // silently ignores this, and Back from the guide looked stuck (owner,
    // Fire Stick, after toggling the full-video guide; a user after the
    // Playlists jump, LOG-34J43F: the remembered row had scrolled out of
    // the lazy list). Land on the selected group's row, else the first.
    if (target == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _col1Scope.hasFocus || !_col2Scope.hasFocus) return;
        _refocusGroupsColumn();
      });
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  /// Right into the channel list (the list guide; the Timeline has its own
  /// [focusEntry]): the row left there when it's still on screen, else the
  /// playing channel's row when it's in this group, else the first row on
  /// screen. `_col2Scope.requestFocus()` alone restored a row that was gone
  /// (another group picked since) or scrolled away: the column itself took
  /// focus and the recovery sent it to the tabs, or focus went to an
  /// invisible row (owner photo, 2026-11-18: "right arrow to the channels
  /// brings me left to the main tab. Sometimes right arrow doesn't do
  /// anything"). False = not the list guide, nothing to focus.
  bool _enterLiveList() {
    if (_tab != 'TV') return false;
    if (_currentLiveChannels(context.read<PlaylistManager>()).isEmpty) {
      // Nothing to go to (an empty Favourites): stay on the group. The
      // column alone took focus and the recovery sent it to the tabs.
      debugPrint('Guide: Right, but this group has no channels');
      return true;
    }
    final viewport = _liveListViewport();
    if (viewport == null) return false;
    bool onScreen(FocusNode n) {
      if (!_focusNodeBuilt(n)) return false;
      final r = n.rect;
      return r.top >= viewport.top - 1 &&
          r.bottom <= viewport.bottom + 1 &&
          r.left >= viewport.left - 1 &&
          r.right <= viewport.right + 1;
    }

    final remembered = _col2Scope.focusedChild;
    if (remembered != null &&
        remembered is! FocusScopeNode &&
        onScreen(remembered)) {
      remembered.requestFocus();
      return true;
    }
    final why = remembered == null
        ? 'no row left there'
        : !_focusNodeBuilt(remembered)
            ? 'its row is gone'
            : 'its row is off screen';
    final playing = context.read<PlaybackService>().liveChannel;
    if (playing != null &&
        _currentLiveChannels(context.read<PlaylistManager>())
            .any((c) => c.id == playing.id)) {
      debugPrint('Guide: Right -> playing channel ($why)');
      unawaited(_restoreLiveFocus());
      return true;
    }
    FocusNode? first;
    for (final n in _col2Scope.traversalDescendants) {
      if (n is FocusScopeNode || !n.canRequestFocus || !onScreen(n)) continue;
      if (first == null || n.rect.top < first.rect.top) first = n;
    }
    if (first == null) return false;
    debugPrint('Guide: Right -> first channel on screen ($why)');
    first.requestFocus();
    return true;
  }

  /// The channel list's visible area on screen, null when it isn't built.
  Rect? _liveListViewport() {
    if (!_liveListController.hasClients) return null;
    final box = _liveListController.position.context.notificationContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void initState() {
    super.initState();
    _current = this;
    GuideKey.register(this);
    // The PiP tab comes and goes with the window (rare: start / end).
    TvPip.instance.floating.addListener(_onPipChanged);
    // The remote's number keys on the Live TV tab (when the setting is on).
    ChannelNumberKeys.instance.register(this);
    FocusManager.instance.addListener(_scheduleFocusRecovery);
    HardwareKeyboard.instance.addHandler(_noteKey);
    WatchList.instance.changes.addListener(_watchListChanged);
    // A Home opened without its pill (Startup > Open on = Home) asks here.
    HomeScreen.rootPill.value = _homePill;
    // Apple TV (no recording, no downloads): the Tuliprox server's
    // Recordings show in More once a server says its DVR is on (asked here
    // once a run; the Dispatcharr DVR just below).
    // Apple TV: a move onto / off On Demand's sub-pill rebuilds nothing, and
    // Menu's "leave the app" must follow it ([_appleTvFocusMoved]).
    if (isAppleTv) FocusManager.instance.addListener(_appleTvFocusMoved);
    FocusManager.instance.addListener(_watchTabMove);
    if (RecordingService.serverRecordingsOnly) {
      Tuliprox.instance.serverDvr.addListener(_serverDvrChanged);
      DispatcharrDvr.instance.serverDvr.addListener(_serverDvrChanged);
      RecordingService.instance.networkFolderSet.addListener(_serverDvrChanged);
      final manager = context.read<PlaylistManager>();
      unawaited(() async {
        await manager.ensureLiveChannelsLoaded();
        if (!mounted) return;
        await Tuliprox.instance
            .checkServerDvrOnce(manager.visibleChannels(category: 'tv'));
      }());
    }
    // The viewer's Dispatcharr: what its DVR lets this account do, once a
    // run (every device: the guide's "Record on the server" rows).
    if (Dispatcharr.instance.login.value != null) {
      final manager = context.read<PlaylistManager>();
      unawaited(() async {
        await manager.ensureLiveChannelsLoaded();
        if (!mounted) return;
        await DispatcharrDvr.instance
            .checkOnce(manager.visibleChannels(category: 'tv'));
      }());
    }
    final handOver = _remountHandOver;
    _remountHandOver = null;
    _returnToTv = widget.startupBrowseCovered ||
        widget.startupSportsCovered ||
        (handOver?.returnToTv ?? false);
    _returnHomeToFavorites = handOver?.favorites ?? false;
    final prefs = context.read<AppPreferences>();
    final firstTab = (handOver?.home ?? false) &&
            widget.initialTab == 'TV' &&
            !prefs.homeHidden
        ? 'Home'
        : widget.initialTab;
    _initialTab = prefs.isTabHidden(firstTab) ? prefs.fallbackTab : firstTab;
    _tab = _initialTab;
    if (_tab == 'TV') {
      _selectedGroup = _favoritesGroupSentinel;
    }
    _showWhatsNew = _hasWhatsNew(_tab) && !_hideWhatsNew;
    if (_showWhatsNew || _tab == 'Home') {
      _phonePage = 1;
    }
    _startupSportsCovered = widget.startupSportsCovered &&
        !usesMediaKitTarget &&
        context.read<AppPreferences>().hideVideoOnSports;
    _videoHiddenForSports = _startupSportsCovered;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Preserve the browse pages' live-video parking without deferring
      // the selected screen's first paint or changing resume behavior.
      // Home with its mini player keeps the channel (see _openHome).
      final homeKeepsLive = HomeScreen.showsMiniPlayer(context) &&
          prefs.keepLiveOnPages &&
          prefs.effectiveStartSection == 'home';
      if (_isBrowseTab(_initialTab) ||
          ((_initialTab == 'Home' || widget.startupBrowseCovered) &&
              !homeKeepsLive)) {
        unawaited(
            _parkLiveChannel(keepNativeSurface: _isBrowseTab(_initialTab)));
      }
      // Only when this screen is on top (the startup auto-resume or the
      // welcome prompt may already have pushed a route over it) and nothing
      // real holds focus yet — never steal focus from another screen.
      if (ModalRoute.of(context)?.isCurrent == false) return;
      final primary = FocusManager.instance.primaryFocus;
      if (primary == null || primary is FocusScopeNode) {
        _landingNode(_initialTab).requestFocus();
      }
    });
    unawaited(_checkForUpdateOnLaunch());
  }

  /// Found at launch, waiting for this screen to be on top (the startup
  /// auto-resume may have the player over it) — see [didPopNext].
  UpdateInfo? _pendingUpdate;

  /// The launch check has answered (or given up).
  bool _updateCheckDone = false;

  /// Running while Back from a page or a player is still putting the remote
  /// back: the popup waits for it.
  Timer? _returnSettle;

  void _settleReturn() {
    _returnSettle?.cancel();
    _returnSettle = Timer(const Duration(milliseconds: 800), () {
      _returnSettle = null;
      if (!mounted) return;
      // The launch's guide restore still waits for the live lists.
      if (_holdGuideLayout) return _settleReturn();
      _maybeShowUpdatePrompt();
    });
  }

  /// Launch update check (LaunchUpdate, shared with Music only's root).
  Future<void> _checkForUpdateOnLaunch() async {
    final update = await LaunchUpdate.find(context.read<StorageService>());
    _updateCheckDone = true;
    if (update == null || !mounted) return;
    _pendingUpdate = update;
    _maybeShowUpdatePrompt();
  }

  Future<void> _maybeShowUpdatePrompt() async {
    final update = _pendingUpdate;
    if (update == null || !mounted) return;
    if (_returnSettle != null) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _pendingUpdate = null;
    await LaunchUpdate.offer(context, context.read<StorageService>(), update);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    // A dialog over the home closed (the launch update prompt; dialogs never
    // reach didPopNext, appRouteObserver only reports pages): the focus
    // restore it held back runs now, so Later lands on the playing row.
    if (route?.isCurrent == true) _rerunSkippedFocusRestore();
    // The covered root can be built lazily, after the initial Sports page
    // has already closed. Never leave its video hidden in that case.
    if (_startupSportsCovered && route?.isCurrent == true) {
      _startupSportsCovered = false;
      _videoHiddenForSports = false;
    }
    if (route is PageRoute<void>) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    _frostBake.dispose();
    if (identical(_current, this)) _current = null;
    TvPip.instance.floating.removeListener(_onPipChanged);
    AppleTvMenu.setAtRoot(false);
    _playlistListened?.removeListener(_onPlaylistChanged);
    GuideKey.unregister(this);
    ChannelNumberKeys.instance.unregister(this);
    HardwareKeyboard.instance.removeHandler(_noteKey);
    for (final t in _keyTraceTimers) {
      t.cancel();
    }
    _keyTraceTimers.clear();
    _focusPreviewTimer?.cancel();
    _groupFollowTimer?.cancel();
    _focusPreviewHistory?.cancel();
    WatchList.instance.changes.removeListener(_watchListChanged);
    if (HomeScreen.rootPill.value == _homePill) {
      HomeScreen.rootPill.value = null;
    }
    FocusManager.instance.removeListener(_appleTvFocusMoved);
    FocusManager.instance.removeListener(_watchTabMove);
    Tuliprox.instance.serverDvr.removeListener(_serverDvrChanged);
    DispatcharrDvr.instance.serverDvr.removeListener(_serverDvrChanged);
    RecordingService.instance.networkFolderSet
        .removeListener(_serverDvrChanged);
    _returnBackGuard?.cancel();
    _returnSettle?.cancel();
    _remountHandOver = null;
    appRouteObserver.unsubscribe(this);
    _releasePreviewHint?.call();
    FocusManager.instance.removeListener(_scheduleFocusRecovery);
    for (final node in _tabFocusNodes.values) {
      node.dispose();
    }
    _leftEdgeArmTimer?.cancel();
    _leftHoldTimer?.cancel();
    final leftRelease = _leftReleaseHandler;
    if (leftRelease != null) {
      HardwareKeyboard.instance.removeHandler(leftRelease);
    }
    _descriptionDwellTimer?.cancel();
    _leftEdgeHintOverlay?.remove();
    _browseScrollController.dispose();
    _liveListController.dispose();
    _liveListFocused.dispose();
    _catchupRowFocusNode.dispose();
    _currentChannelFocusNode.dispose();
    _movingChannelFocusNode.dispose();
    _selection.dispose();
    _groupSelection.dispose();
    _firstLiveChannelFocusNode.dispose();
    _col0Scope.dispose();
    _col1Scope.dispose();
    _col2Scope.dispose();
    for (final node in _groupFirstPosterFocusNodes.values) {
      node.dispose();
    }
    _firstGroupRowFocusNode.dispose();
    _favouriteShowsRailNode.dispose();
    _allRowFocusNode.dispose();
    _groupSortFocusNode.dispose();
    _tabSearchFocusNode.dispose();
    _tabSearchFieldNode.dispose();
    _tabSearchText.dispose();
    _tabSearchWait.cancel();
    for (final node in _tabResultNodes.values) {
      node.dispose();
    }
    _tabGridScroll.dispose();
    _playlistsRowFocusNode.dispose();
    _groupsScroll.dispose();
    _guideFocus.dispose();
    _guideDetailsGrow.dispose();
    _timelineFilterButtonFocusNode.dispose();
    _catchupDayFocusNode.dispose();
    _guideHoldFocus.dispose();
    _timelineFilterFieldFocusNode.dispose();
    _timelineFilterController.dispose();
    _timelineKeyboardScope.dispose();
    for (final row in _timelineKeyboardNodes) {
      for (final node in row) {
        node.dispose();
      }
    }
    _continueWatchingFirstFocusNode.dispose();
    _whatsNewArt.dispose();
    _moviesWhatsNewPlayFocusNode.dispose();
    _showsWhatsNewPlayFocusNode.dispose();
    for (final timer in _pendingHideTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  /// Fires when a route pushed on top of this screen (the fullscreen
  /// player) is popped and this screen is visible again — the point where
  /// a user reported the Live TV guide "brings us back to the top of the
  /// list instead of the current channel" after backing out of fullscreen.
  @override
  void didPopNext() {
    if (isAppleTv) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reportAppleTvRoot());
    }
    // Back from full screen: Android's PlaybackService flag, or the
    // media_kit player handing its channel to the guide's preview.
    final fromFullScreen = context.read<PlaybackService>().isFullscreenActive ||
        (usesMediaKitTarget && DesktopMiniPlayer.instance.takeJustMinimized());
    debugPrint('GuideFocus: back on the TV home (tab $_tab, depth '
        '$_focusDepth, full screen $fromFullScreen, '
        'returnToTv $_returnToTv)');
    if (_instantColumns) {
      // The first frame on screen still jumps (it may be the one that
      // applies the folded layout); slides animate again after it.
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _instantColumns = false);
    }
    if (_holdGuideLayout) {
      // The guide restore releases it ([_onColumnFocus]). Back soon after
      // the launch comes before the live lists (~7 s on the Homatics): the
      // guide can't list the channel yet, so it waits for them (retries in
      // [_focusPlayingInGuide]); after 6 s the layout follows focus again.
      // A 0.7 s limit put the tabs back and Back's glide shrank into that
      // layout's preview (owner, +885).
      _holdGuideUntil = DateTime.now().add(const Duration(seconds: 6));
      Future<void>.delayed(const Duration(seconds: 6), () {
        if (!mounted || !_holdGuideLayout) return;
        _holdGuideLayout = false;
        if (!_gridFocusHasPrimary() && !_skipFocusUnderDialog()) {
          debugPrint('GuideFocus: guide never took focus, tabs column');
          _landingNode().requestFocus();
          setState(() => _focusDepth = 0);
        }
      });
    }
    if (_startupSportsCovered) {
      _startupSportsCovered = false;
      setState(() => _videoHiddenForSports = false);
    }
    _previewCovered = false;
    _syncPreviewHint(_previewHintWanted);
    // A popup opened now lost the remote to the retries below (cillfog,
    // LOG-HT8W49): it comes once the return has settled.
    if (_pendingUpdate != null || !_updateCheckDone) _settleReturn();
    if (_returnToTv) {
      _returnToTv = false;
      // Some TV remotes deliver both a Back key and a platform pop, or a
      // trailing repeat. Home has already consumed that press by closing;
      // its tail must not immediately open the root's Exit confirmation.
      // A Back still held (a long press) is swallowed until its release:
      // Android turned its repeats + release into a second Back after the
      // 700 ms below (BackPressSwallow).
      BackPressSwallow.restOfPress();
      _returnBackGuard?.cancel();
      _returnBackGuard = Timer(const Duration(milliseconds: 700), () {
        _returnBackGuard = null;
      });
      final startOnFavorites = _returnHomeToFavorites;
      _returnHomeToFavorites = false;
      _restoreTvTab(startOnFavorites: startOnFavorites);
      return;
    }
    // A page that parked the channel without coming through the tabs
    // (Sports Trak from a launcher row: TvHomeScreen.parkLiveForPage): back
    // on the guide, it plays again.
    if (_tab == 'TV') {
      _resumeParkedDesktop();
      _resumeParkedLive();
    }
    _scheduleFocusRecovery();
    final isBrowseTab = _isBrowseTab(_tab);
    // Back from Settings with the active tab just hidden: use a visible
    // section. Here rather than in build so the
    // tab switch's focus restore doesn't run under the Settings screen.
    final prefs = context.read<AppPreferences>();
    if (prefs.isTabHidden(_tab)) {
      _onTabChanged(prefs.fallbackTab);
      return;
    }
    if (!isBrowseTab) {
      // Reported directly: scroll to browse a different group (without
      // actually picking a channel from it), hold Right to resume the
      // channel that's actually live, then leave fullscreen again — the
      // *browsed* group was still showing instead of the live channel's
      // own, since nothing here ever cleared `_selectedGroup` on the way
      // back. `isFullscreenActive` is still true at this exact point
      // (PlayerScreen's own dispose-time clear is deferred a frame — see
      // that class's doc comment — so it hasn't run yet), which is
      // exactly what distinguishes "we just left the fullscreen player"
      // from `didPopNext` firing for any *other* pushed route (Search,
      // Settings) — those never touch this flag, and must NOT have this
      // reset applied: closing Search after deliberately browsing a
      // group should land back on that same group, not jump away to
      // whatever's live.
      if (fromFullScreen) {
        // Reported directly: picking a channel from the pinned
        // "Favourites" entry (_favoritesGroupSentinel — a real channel's
        // *own* group is never this value, it's synthetic), going
        // fullscreen, then leaving fullscreen again landed back on that
        // channel's real category instead of staying on Favourites. The
        // blanket reset above is otherwise harmless for a real group (see
        // _effectiveLiveGroup's own fallback to the playing channel's
        // group — resetting to null and leaving a real group selected
        // that already matches the playing channel resolve to the exact
        // same displayed group either way), but Favourites is never one
        // of the real groups that fallback searches, so resetting it
        // always loses the selection outright. Keep it selected here
        // specifically when it's still true to what's actually playing.
        // liveChannel: a catch-up programme counts as its live channel.
        // media_kit: the guide preview's channel.
        final playing = _playingLive(context.read<PlaybackService>());
        //
        // Asked of the list on screen, not of the starred channels: a
        // favourited group's channels are in Favourites too (Thefibertek,
        // ~100 channels there: "9 times out of 10" the channel's own group,
        // 2026-12-14). The same for the Catch-up row and any other group
        // (an own group, History...): a favourite opened from the viewer's
        // own "my sports" group came back on Favourites, the fallback's
        // first choice (owner, 2026-11-13). Nothing playing any more: no
        // reason to leave the group either.
        // In no list at all (a refresh behind the player gave it another id,
        // Channel.withUniqueIds): no group is its own, so this one stays.
        final manager = context.read<PlaylistManager>();
        final stays = _selectedGroup != null &&
            (playing == null ||
                _currentLiveChannels(manager).any((c) => c.id == playing.id) ||
                !manager
                    .visibleChannels(category: 'tv')
                    .any((c) => c.id == playing.id) ||
                (_selectedGroup == _catchupGroupSentinel &&
                    _showCatchupGroup &&
                    playing.hasCatchup));
        _logGuideGroup('back from full screen: ${stays ? 'stays' : 'leaves'}');
        if (!stays) {
          setState(() => _selectedGroup = null);
        }
      }
      // The Timeline Guide has no equivalent of the plain list's
      // dedicated _currentChannelFocusNode — _restoreLiveFocus only ever
      // does anything for that plain list's own rows, so it silently
      // no-ops in Timeline mode and leaves Flutter's own implicit
      // pop-focus-restoration to fend for itself, landing back wherever
      // the D-pad happened to be *before* Select was pressed instead of
      // the channel actually playing. Reported directly: "hitting left
      // to go back to guide... doesn't bring us back to the current
      // channel but where we last were before."
      if (context.read<AppPreferences>().guideViewMode == 'timeline') {
        _focusPlayingInGuide();
      } else {
        _restoreLiveFocus();
      }
      return;
    }
    // Popping fullscreen *or* a movie/series detail screen while sitting
    // on a Movies/TV Shows tab used to leave focus restoration entirely
    // to Flutter's own implicit handling after the pop — fine on a small
    // catalog, but confirmed on real hardware to cause the exact same
    // class of ANR as the fullscreen right-arrow bug (an expensive
    // default focus search, this time triggered by the pop itself rather
    // than a keypress) once the Movies/TV Shows catalog is large. Always
    // landing on the tabs rail instead (a cheap, deliberate target
    // regardless of catalog size) fixed the ANR, but reported directly as
    // its own regression: backing out of a title always jumped all the
    // way back to the tabs rail instead of back to the catalog row it was
    // opened from. [_lastOpenedBrowseGroup] gives this an equally cheap,
    // deliberate target for that specific row instead — the same
    // explicit `_scrollToBrowseGroup` jump the groups rail itself already
    // uses, never Flutter's own default search — so this keeps the ANR
    // fix while actually landing back where the user was.
    final openedFrom = _lastOpenedBrowseGroup;
    _lastOpenedBrowseGroup = null;
    final card = _openedCard;
    _openedCard = null;
    void toRow() {
      if (_tabGridShown) {
        _focusTabResult(_tabGridAt);
      } else if (openedFrom != null) {
        _scrollToBrowseGroup(openedFrom.playlistId, openedFrom.title);
      } else {
        _col0Scope.requestFocus();
      }
    }

    if (card == null || _cardTitle(card.node) != card.title) return toRow();
    debugPrint('BrowseFocus: back from a title page, to its card');
    card.node.requestFocus();
    // A row that changed behind the page is built again only now.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final now = FocusManager.instance.primaryFocus;
      final left = now != null &&
          now is! FocusScopeNode &&
          !identical(now, card.node) &&
          _focusNodeBuilt(now);
      if (!left && _cardTitle(card.node) != card.title) toRow();
    });
  }

  /// Same channel-list filtering [_buildLiveList] renders, factored out so
  /// [_restoreLiveFocus] can find the playing channel's index in the exact
  /// same list instead of risking the two falling out of sync.
  List<Channel> _currentLiveChannels(PlaylistManager playlist) {
    if (_effectiveLiveGroup(playlist) == _historyColorKey) {
      return List.of(_historySnapshot ??= context
          .read<PlaybackService>()
          .recentLiveChannels(limit: _historyGroupMax));
    }
    _historySnapshot = null;
    if (_effectiveLiveGroup(playlist) == _catchupGroupSentinel) {
      return _catchupChannels(playlist);
    }
    if (_effectiveLiveGroup(playlist) == _recentGroupSentinel) {
      return playlist.recentLiveChannels();
    }
    if (_effectiveLiveGroup(playlist) != _favoritesGroupSentinel) {
      return playlist.visibleChannels(
          groupTitle: _effectiveLiveGroup(playlist), category: 'tv');
    }
    return playlist.orderedFavoriteLiveChannels(mixPlaylists: _mixFavorites);
  }

  /// Send log: which group the guide keeps or leaves, and why (no names).
  /// Owner and Thefibertek, 2026-12-14: Back from full screen left
  /// Favourites for a channel opened there.
  void _logGuideGroup(String what) {
    final playlist = context.read<PlaylistManager>();
    final playing = _playingLive(context.read<PlaybackService>());
    final selected = switch (_selectedGroup) {
      null => 'none',
      _favoritesGroupSentinel => 'favourites',
      _catchupGroupSentinel => 'catch-up',
      _recentGroupSentinel => 'recent',
      _historyColorKey => 'history',
      _ => 'group',
    };
    bool has(List<Channel> list) => list.any((c) => c.id == playing?.id);
    debugPrint('GuideGroup: $what (selected=$selected, '
        '${playing == null ? 'nothing playing' : 'starred='
            '${playlist.isChannelFavorited(playing.id)}, '
            'on screen=${has(_currentLiveChannels(playlist))}, '
            'id in lists=${has(playlist.visibleChannels(category: 'tv'))}'})');
  }

  /// The list a channel is picked from: CH+ / CH- in the player follow it,
  /// and its group is kept as picked. After a launch, a tab change or Back
  /// from a channel of another group nothing is picked ([_selectedGroup]
  /// null) and the group on screen is worked out from what plays: the next
  /// channel, opened from that very list, then moved the guide to its own
  /// group.
  List<Channel> _pickedFrom(PlaylistManager playlist) {
    _selectedGroup ??= _effectiveLiveGroup(playlist);
    return _currentLiveChannels(playlist);
  }

  bool get _mixFavorites => context.read<AppPreferences>().mixFavoritePlaylists;

  /// [_currentLiveChannels], narrowed by [_timelineFilterQuery] — applied
  /// only at the Timeline guide's own `channels:` argument, never inside
  /// [_currentLiveChannels] itself, so the plain "Live" list view (which
  /// also calls that method) is unaffected. Same case-insensitive
  /// substring match `SearchScreen` uses for its own channel results.
  List<Channel> _filteredLiveChannelsForGuide(PlaylistManager playlist) {
    var channels = _currentLiveChannels(playlist);
    final jump = _catchupJump;
    if (jump != null &&
        _guideAnchor != null &&
        _effectiveLiveGroup(playlist) == _catchupGroupSentinel) {
      channels = CatchupDays.reaching(channels, jump.at, jump.now);
    }
    final q = _timelineFilterQuery.trim().toLowerCase();
    if (q.isEmpty) return channels;
    return channels.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  void _openTimelineFilter() {
    // Non-TV (phone/Windows): no manual focus/keyboard plumbing needed —
    // _buildTimelineFilterBar's TextField carries its own autofocus: true
    // on _timelineFilterFieldFocusNode, a fresh node never focused before
    // this exact moment. That's the same pattern SearchScreen's own
    // TextField already relies on to open the keyboard reliably there —
    // see _timelineFilterButtonFocusNode's doc comment for why an earlier
    // shared-node approach (manual requestFocus/unfocus/refocus/
    // TextInput.show, none of it worked) was abandoned in favor of this.
    //
    // Real TV/remote devices get _TimelineVirtualKeyboard instead (see
    // _buildTimelineFilterBar) — no system keyboard involved at all, so
    // this explicitly focuses its first key once the grid has mounted.
    setState(() => _timelineFilterActive = true);
    if (context.read<AppPreferences>().isTelevision) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _timelineKeyboardNodes.first.first.requestFocus();
      });
    }
  }

  /// [toGuide]: Back pressed while focus is actually in the keyboard
  /// closes the filter *UI* and drops focus straight into the guide
  /// below, rather than back onto the toggle button — requested directly,
  /// since landing back on the button after deliberately backing out of
  /// typing reads as a dead end rather than "take me to what I was just
  /// looking at." [clearQuery] (default true) also resets the query in
  /// that case — Back here means "quit filtering," not "keep the filter
  /// applied but hide the keyboard."
  void _closeTimelineFilter({bool toGuide = false, bool clearQuery = true}) {
    if (clearQuery) _timelineFilterController.clear();
    setState(() {
      _timelineFilterActive = false;
      if (clearQuery) _timelineFilterQuery = '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (toGuide) {
        _timelineGuideKey.currentState?.focusEntry();
      } else {
        _timelineFilterButtonFocusNode.requestFocus();
      }
    });
  }

  /// The Live TV groups column has no standalone "All" entry anymore — it
  /// read as a confusing dumping-ground, and made returning from a stream
  /// feel like the app "forgot" which real group you were in (see
  /// [_onTabChanged], which resets [_selectedGroup] to null on every tab
  /// switch). Every visit now resolves to an actual group: whichever one
  /// is explicitly selected, otherwise the currently playing channel's own
  /// group (so switching tabs and back, or returning from fullscreen,
  /// lands exactly where playback left off), otherwise just the first
  /// visible group. [_buildGroupsColumn] and [_currentLiveChannels] both
  /// read through this instead of the raw field so the highlighted row
  /// always matches the list actually being shown.
  String? _effectiveLiveGroup(PlaylistManager playlist) {
    // A Catch-up row hidden (Settings) while selected: as if none was.
    if (_selectedGroup != null &&
        (_selectedGroup != _catchupGroupSentinel || _showCatchupGroup) &&
        (_selectedGroup != _recentGroupSentinel || _showRecentGroup) &&
        (_selectedGroup != _historyColorKey || _showHistoryGroup)) {
      return _selectedGroup;
    }
    final groups = _withoutHiddenPlaylists(
        playlist.tvGroups.where((g) => !g.isHidden), 'tv');
    if (groups.isEmpty) return null;
    final playback = context.read<PlaybackService>();
    // pendingResumeChannel too, not just currentChannel — on a true cold
    // launch nothing has actually started playing yet (the "Nothing
    // playing" / "Hold > to resume" pill state, see LiveResumeHint's own
    // _resumableChannel getter, same fallback), so currentChannel alone
    // was still null at exactly the moment this screen's first build asks
    // the question, and fell straight through to `groups.first.title`
    // regardless of the fix below — confirmed directly: still opened the
    // first real group, not Favourites, even after that fix landed.
    // liveChannel: a catch-up programme counts as its live channel (it
    // has its own id, in no group: Favourites jumped to the real group).
    // iPhone / iPad / computers: the mini player's channel (PlaybackService
    // plays nothing there).
    final playing = playback.liveChannel ??
        playback.pendingResumeChannel ??
        (usesMediaKitTarget
            ? DesktopMiniPlayer.instance.channel.value ??
                DesktopMiniPlayer.instance.returningChannel
            : null);
    if (playing != null) {
      // A favorited channel lands on the pinned "Favourites" entry, not
      // its own real provider group — same priority already established
      // for returning from fullscreen (see didPopNext's stayOnFavorites),
      // just missing from this fallback. Reported directly: a cold launch
      // that auto-resumes a favorited channel opened its real group
      // instead of Favourites. Checked before the real-group match below,
      // which would otherwise always win — every channel, favorited or
      // not, has a real group to match against.
      if (playlist.favoriteLiveChannels.any((c) => c.id == playing.id)) {
        return _favoritesGroupSentinel;
      }
      final playingGroup = playlist.liveGroupOf(playing);
      if (playlist.isUserGroup(playingGroup) ||
          groups.any((g) => g.title == playingGroup)) {
        return playingGroup;
      }
    }
    // Mix playlists in groups: the first group of the mixed list.
    if (playlist.mixGroupPlaylists) {
      return playlist.mixedGroupOrder(groups).first.title;
    }
    return groups.first.title;
  }

  /// Scrolls/focuses the Live TV list back to whatever's actually playing.
  /// Popping the fullscreen player leaves the underlying list's scroll
  /// position and remembered focus technically intact, but a handful of
  /// things can invalidate them while covered (the list re-filtering, an
  /// EPG-driven rebuild, etc.) — rather than chase each of those down,
  /// this just re-asserts the one thing that's supposed to be true
  /// whenever this screen becomes visible again: the playing channel's
  /// row is what's in view and focused.
  /// Timeline guide: focus on the playing channel's row (catch-up: its live
  /// channel, at the playhead). When the guide doesn't list it yet (a group
  /// change on this same rebuild: the launch's full-screen resume left the
  /// home on another group), the next frames try again; the tabs column
  /// only when it never shows up. Back from that resume opened the tabs,
  /// the groups and the guide (owner, 2026-11-19).
  bool _gridFocusHasPrimary() =>
      _timelineGuideKey.currentState?.hasRowFocus ?? false;

  /// The live channel playing. Apple TV / iPhone / iPad / computers: the
  /// mini player's, where the full-screen player hands it on Back
  /// (PlaybackService plays nothing there). Apple TV build 1050 (owner):
  /// Back from full screen always landed on the tabs column with every
  /// column open, because only PlaybackService was asked.
  /// Back from an AetherEngine full screen, the preview opens its channel
  /// again a moment later: that one meanwhile
  /// ([DesktopMiniPlayer.returningChannel]; owner, 1278).
  Channel? _playingLive(PlaybackService playback) =>
      playback.liveChannel ??
      (usesMediaKitTarget
          ? DesktopMiniPlayer.instance.channel.value ??
              DesktopMiniPlayer.instance.returningChannel
          : null);

  /// No page over the TV home: a focus restore may run. A page opened
  /// right after a pop (Vesper Remote's Settings tile, Remote buttons, Vesper
  /// AI's "open": [GuideKey.openSection] pops to the home, then pushes) owns
  /// the focus: a restore retried a frame later took it back under that
  /// page, and the remote moved nothing there (emulator, 2026-12-15).
  bool get _homeOnTop => ModalRoute.of(context)?.isCurrent ?? true;

  /// A focus restore skipped because a dialog was over the home: rerun on
  /// its close ([didChangeDependencies]), so Later lands on the playing
  /// channel's row.
  bool _focusRestoreSkipped = false;

  void _rerunSkippedFocusRestore() {
    final skipped = _focusRestoreSkipped ||
        (_timelineGuideKey.currentState?.takeRestoreSkipped() ?? false);
    _focusRestoreSkipped = false;
    if (!skipped || _tab != 'TV') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      debugPrint('GuideFocus: the dialog closed, restore again');
      if (context.read<AppPreferences>().guideViewMode == 'timeline') {
        _focusPlayingInGuide();
      } else {
        unawaited(_restoreLiveFocus());
      }
    });
  }

  bool _skipFocusUnderDialog() {
    if (ModalRoute.of(context)?.isCurrent != false) return false;
    _focusRestoreSkipped = true;
    debugPrint('GuideFocus: a dialog is open, restore after it closes');
    return true;
  }

  void _focusPlayingInGuide([int tries = 3]) {
    if (!mounted) return;
    // A dialog over the home (the launch's update prompt, shown on the same
    // Back from the resumed full screen) keeps the remote: this restore ran
    // a few frames after it opened and took focus to the guide under it, so
    // the prompt could never be closed (user report, after the sidebar's
    // Exit: a fresh start checks for updates again; a warm exit doesn't).
    // The restore runs again when the dialog closes (didChangeDependencies).
    if (_skipFocusUnderDialog()) return;
    final playback = context.read<PlaybackService>();
    final channel = _playingLive(playback);
    if (channel == null) {
      debugPrint('GuideFocus: restore: nothing playing, tabs column');
      _col0Scope.requestFocus();
      return;
    }
    // The guide's search still on, and the channel changed in full screen to
    // one it leaves out: the search ends, or the remote went to the tabs.
    final manager = context.read<PlaylistManager>();
    if (_timelineFilterQuery.isNotEmpty &&
        !_filteredLiveChannelsForGuide(manager)
            .any((c) => c.id == channel.id) &&
        _currentLiveChannels(manager).any((c) => c.id == channel.id)) {
      _timelineFilterController.clear();
      setState(() {
        _timelineFilterActive = false;
        _timelineFilterQuery = '';
      });
    }
    final session = playback.catchup;
    final controller = playback.controller;
    final guide = _timelineGuideKey.currentState;
    final done = guide?.restoreFocusToChannel(channel.id,
            at: session == null || controller == null
                ? null
                : session.playhead(controller.value.position)) ??
        false;
    debugPrint('GuideFocus: restore ${done ? 'row found' : 'no row'}'
        '${guide == null ? ' (no guide)' : ''}, tries left $tries');
    if (done) {
      // Once more after Back's page animation, unless the guide has focus
      // by then: after the launch's full-screen resume something else took
      // it (the groups column's Favourites, owner photo +878).
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
        final inGuide = _gridFocusHasPrimary();
        debugPrint('GuideFocus: after the animation, '
            '${inGuide ? 'in the guide' : 'elsewhere: again'} '
            '(primary ${FocusManager.instance.primaryFocus?.debugLabel})');
        if (!inGuide) {
          _timelineGuideKey.currentState
              ?.restoreFocusToChannel(channel.id, at: null);
        }
      });
      return;
    }
    // Held after the launch's resume: the live lists may still be loading;
    // try again until the guide lists the channel (didPopNext's deadline).
    final until = _holdGuideUntil;
    if (_holdGuideLayout && until != null && DateTime.now().isBefore(until)) {
      Future<void>.delayed(const Duration(milliseconds: 250), () {
        if (mounted && _holdGuideLayout && _homeOnTop) {
          _focusPlayingInGuide(tries);
        }
      });
      return;
    }
    if (tries <= 0) {
      _col0Scope.requestFocus();
      return;
    }
    // _focusPlayingInGuide checks _homeOnTop again on the next frame.
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusPlayingInGuide(tries - 1));
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _restoreLiveFocus() async {
    // Never under a dialog (see _focusPlayingInGuide).
    if (_skipFocusUnderDialog()) return;
    final playback = context.read<PlaybackService>();
    final channel = _playingLive(playback);
    // Every early return below used to just do nothing — fine in theory
    // (there's nothing *specific* to scroll/focus), but it left Flutter's
    // own implicit pop-focus-restoration to fend for itself with no
    // deliberate target, which is exactly the expensive-default-search ANR
    // already fixed for the Movies/TV Shows case in didPopNext. Confirmed
    // on real hardware: a channel that exists (plays fine) but isn't found
    // in this tab's own filtered list — e.g. one some IPTV providers send
    // with no valid category, so it never appears in any real group's
    // list — hits exactly this path. Same cheap fallback as that fix.
    if (channel == null) {
      _col0Scope.requestFocus();
      return;
    }
    final playlist = context.read<PlaylistManager>();
    final channels = _currentLiveChannels(playlist);
    final index = channels.indexWhere((c) => c.id == channel.id);
    if (index < 0) {
      _col0Scope.requestFocus();
      return;
    }

    _focusPlayingRow(++_liveRestore, 8);
  }

  /// The newest [_restoreLiveFocus]; older ones stop.
  int _liveRestore = 0;

  /// The playing channel's row, once it is built: after the frame (a group
  /// just changed builds its list then), jumping closer each time. One jump
  /// to a guessed place missed the row in a long list (two-line names,
  /// playlist names between the rows), and focus asked of a row not built
  /// did nothing or landed much later: Back left the remote on another
  /// channel (Thefibertek, ~100 favourites, 2026-12-14).
  ///
  /// Jumps, never animations: an animated scroll builds every row it passes
  /// and froze a real box on a long list.
  void _focusPlayingRow(int run, int tries) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || run != _liveRestore || _tab != 'TV') return;
      // Never takes the remote from a popup or a page over the home.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      final playing = _playingLive(context.read<PlaybackService>());
      final index = _currentLiveChannels(context.read<PlaylistManager>())
          .indexWhere((c) => c.id == playing?.id);
      // A parent too: the row that had the node before (another channel
      // played then) lives on without it, and the node keeps its context.
      if (index >= 0 &&
          _currentChannelFocusNode.parent != null &&
          _focusNodeBuilt(_currentChannelFocusNode)) {
        final row = _currentChannelFocusNode.context!;
        for (final policy in const [
          ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ]) {
          Scrollable.ensureVisible(row, alignmentPolicy: policy);
        }
        _currentChannelFocusNode.requestFocus();
        return;
      }
      if (index < 0 || tries <= 0) {
        debugPrint('GuideFocus: list row ${index < 0 ? 'gone' : 'not built'}, '
            'tabs column');
        _col0Scope.requestFocus();
        return;
      }
      if (_liveListController.hasClients) {
        final position = _liveListController.position;
        _liveListController.jumpTo(
            (_liveRowOffset(index) - position.viewportDimension / 3)
                .clamp(0.0, position.maxScrollExtent));
      }
      _focusPlayingRow(run, tries - 1);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// About where row [index] starts: counted from the nearest row that is
  /// built, at the height the built ones have.
  double _liveRowOffset(int index) {
    RenderSliverMultiBoxAdaptor? list;
    void find(RenderObject o) {
      if (list != null) return;
      if (o is RenderSliverMultiBoxAdaptor) {
        list = o;
      } else {
        o.visitChildren(find);
      }
    }

    final box = _liveListController.position.context.notificationContext
        ?.findRenderObject();
    if (box != null) find(box);
    final first = list?.firstChild, last = list?.lastChild;
    if (list == null || first == null || last == null) {
      return index * _liveRowHeightEstimate;
    }
    final from = list!.childScrollOffset(first) ?? 0;
    final to = (list!.childScrollOffset(last) ?? 0) + last.size.height;
    final firstRow = list!.indexOf(first), lastRow = list!.indexOf(last);
    final height = (to - from) / (lastRow - firstRow + 1);
    return index >= lastRow
        ? to + (index - lastRow - 1) * height
        : from + (index - firstRow) * height;
  }

  // ChannelNumberTarget (Settings > Your provider's channel numbers): a
  // number typed on the Live TV tab opens that channel full screen.
  @override
  bool get takesNumbers =>
      mounted &&
      _tab == 'TV' &&
      _movingChannel == null &&
      _movingGroupKey == null &&
      context.read<AppPreferences>().providerChannelNumbers &&
      ModalRoute.of(context)?.isCurrent == true;

  /// The group on screen: its numbers come first.
  @override
  List<Channel> get numberedList =>
      _currentLiveChannels(context.read<PlaylistManager>());

  @override
  List<Channel> allNumbered() =>
      context.read<PlaylistManager>().visibleChannels(category: 'tv');

  @override
  String? get numberPlaylistId =>
      context.read<PlaybackService>().currentChannel?.playlistId ??
      DesktopMiniPlayer.instance.channel.value?.playlistId;

  @override
  void playNumbered(Channel channel) {
    // CH+ / CH- then step through the group on screen when the channel is
    // in it, else its own group (the players' fallback).
    final shown = numberedList;
    context.read<PlaybackService>().zapList =
        shown.any((c) => c.id == channel.id) ? shown : null;
    unawaited(_selectChannel(channel));
  }

  Future<void> _selectChannel(Channel channel) async {
    // Windows has no PlaybackService-compatible player at all (see
    // DesktopPlayerScreen's own doc comment) — a completely separate,
    // standalone screen/player instance, bypassing PlaybackService (and
    // therefore Continue Watching/resume/backup-server retry) entirely
    // rather than routing through the shared mobile player architecture.
    if (usesMediaKit) {
      // Abandon whatever's minimized first — reported directly as two
      // channels' audio playing at once otherwise: picking a channel
      // here is an unrelated, fresh selection, not a resume, so any
      // previously-minimized session has to be torn down rather than
      // left running forever with nothing pointed at it anymore. See
      // DesktopMiniPlayer.clear's own doc comment.
      DesktopMiniPlayer.instance.clear();
      // Up / Down in the player follow this exact list (as on Android).
      context.read<PlaybackService>().zapList =
          _pickedFrom(context.read<PlaylistManager>());
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => DesktopPlayerScreen(channel: channel)));
      return;
    }
    final playback = context.read<PlaybackService>();
    // Settings > Playback > Player: automatic external player.
    if (await ExternalPlayer.instance.handOff(channel)) return;
    if (!mounted) return;
    // Awaited deliberately — PlayerScreen's own initState also calls
    // play() (guarded to no-op if this channel's already current), but
    // that guard only works if THIS call has actually finished setting
    // currentChannel/controller first. Firing this and pushing
    // immediately let both calls race to create/dispose the video
    // controller concurrently — reported as the fullscreen player
    // showing solid black while the exact same stream played fine in an
    // inline preview built later, once the race had settled.
    await playback.play(channel);
    if (!mounted) return;
    Navigator.of(context)
        .push(PlayerPageRoute(builder: (_) => PlayerScreen(channel: channel)));
  }

  /// The last channel [_previewOrOpenChannel] started, and its still-running
  /// `PlaybackService.play` — set synchronously so a quick second press
  /// (before `play` has torn down the old stream and set currentChannel)
  /// still counts as "again" and goes fullscreen instead of starting the
  /// same channel twice. Android only; Windows' DesktopMiniPlayer.play sets
  /// its channel synchronously.
  String? _previewChannelId;
  Future<void>? _previewFuture;

  /// Live list / Timeline guide Select (remote, touch and mouse alike):
  /// the first press plays the channel in the preview box and stays in the
  /// guide; pressing it again while it's the one playing goes fullscreen.
  /// Owner's request — changing channel used to mean going fullscreen and
  /// backing out. Deliberately not a timed double-press: telling a single
  /// from a double would delay every press ~300 ms, and D-pad remotes
  /// (Fire Stick, Bluetooth lag, key repeat) misread the timing; "again"
  /// needs none, and a double click/press still reads as two presses.
  /// Other entry points (History dialog, Continue Watching) keep
  /// [_selectChannel]'s straight-to-fullscreen behaviour.
  /// The catch-up programme last opened from the guide (live channel id +
  /// requested time): a second OK on it goes full screen, like live.
  ({String id, DateTime at})? _catchupPreview;

  /// OK on a past programme (or Watch from the start): plays [channel]'s
  /// catch-up from [at] in the preview; OK again on the same one = full
  /// screen. Windows opens it full screen at once (DesktopCatchup).
  /// [resume] (a programme picked in the guide): carries on where it was
  /// left ([CatchupResume]); Watch from the start doesn't.
  Future<void> _previewOrOpenCatchup(Channel channel, DateTime at,
      {bool resume = false}) async {
    if (!channel.hasCatchup) return _previewOrOpenChannel(channel);
    // The target platform (not dart:io), so Android tests on a Windows PC
    // take the Android path.
    if (usesMediaKitTarget) {
      // Like Android: the preview plays it first, OK again on the same one
      // goes full screen with the same session (owner, 2026-11-20: Apple TV
      // opened it full screen at once).
      final mini = DesktopMiniPlayer.instance;
      context.read<PlaybackService>().zapList =
          _pickedFrom(context.read<PlaylistManager>());
      final last = _catchupPreview;
      if (last != null &&
          last.id == channel.id &&
          last.at == at &&
          mini.inCatchup &&
          mini.channel.value?.id == channel.id) {
        final session = mini.take();
        if (session == null) return;
        _catchupPreview = null;
        await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DesktopPlayerScreen(
                  channel: channel,
                  existingPlayer: session.$1,
                  existingController: session.$2,
                )));
        return;
      }
      _catchupPreview = (id: channel.id, at: at);
      mini.playCatchup(channel, _catchupFrom(channel, at, resume),
          playlists: context.read<PlaylistManager>(),
          epg: context.read<EpgService>(),
          storage: context.read<StorageService>());
      return;
    }
    final playback = context.read<PlaybackService>();
    playback.zapList = _pickedFrom(context.read<PlaylistManager>());
    final last = _catchupPreview;
    if (last != null &&
        last.id == channel.id &&
        last.at == at &&
        playback.catchup?.live.id == channel.id) {
      final playing = playback.currentChannel;
      if (playing == null) return;
      // Settings > Playback > external player (catch-up = Live TV).
      if (await ExternalPlayer.instance.handOff(playing)) return;
      if (!mounted) return;
      Navigator.of(context).push(PlayerGlideRoute.open(
          playback, (_) => PlayerScreen(channel: playing)));
      return;
    }
    _catchupPreview = (id: channel.id, at: at);
    await playback.playCatchup(channel, _catchupFrom(channel, at, resume));
  }

  /// A programme picked again carries on where it was left, and says so
  /// ("Resumed at 21:43"); else it starts at [at].
  DateTime _catchupFrom(Channel channel, DateTime at, bool resume) {
    if (!resume) return at;
    final reopened = CatchupResume.reopen(channel, at);
    if (reopened.notice case final notice?) TopNotice.show(notice);
    return reopened.at;
  }

  Future<void> _previewOrOpenChannel(Channel channel) async {
    _catchupPreview = null;
    // The target platform (not dart:io), so Android tests on a Windows PC
    // take the Android path, like _previewOrOpenCatchup.
    if (usesMediaKitTarget) {
      // Up / Down in the player follow this exact list (as on Android).
      context.read<PlaybackService>().zapList =
          _pickedFrom(context.read<PlaylistManager>());
      final mini = DesktopMiniPlayer.instance;
      // Its catch-up in the preview: OK on the channel = live again there.
      if (mini.channel.value?.id == channel.id && !mini.inCatchup) {
        final session = mini.take();
        if (session == null) return;
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DesktopPlayerScreen(
                  channel: channel,
                  existingPlayer: session.$1,
                  existingController: session.$2,
                )));
        return;
      }
      mini.play(channel);
      // DesktopPlayerScreen records these itself; a preview that never goes
      // fullscreen must too, or Windows' startup auto-resume and the History
      // group never see it.
      context.read<StorageService>().setLastChannelId(channel.id);
      context.read<PlaybackService>().recordWatched(channel);
      return;
    }
    final playback = context.read<PlaybackService>();
    // CH+/CH- in the player follow this exact list (e.g. Favourites order).
    playback.zapList = _pickedFrom(context.read<PlaylistManager>());
    final pending = _previewChannelId == channel.id ? _previewFuture : null;
    if (pending != null || playback.currentChannel?.id == channel.id) {
      // Wait for the preview's play() to finish first — same
      // create/dispose race _selectChannel's own comment describes.
      if (pending != null) await pending;
      if (!mounted || playback.currentChannel?.id != channel.id) return;
      // Settings > Playback > external player: the preview stops and
      // the other app opens instead of the full-screen player.
      if (await ExternalPlayer.instance.handOff(channel)) return;
      if (!mounted) return;
      Navigator.of(context).push(PlayerGlideRoute.open(
          playback, (_) => PlayerScreen(channel: channel)));
      return;
    }
    await _startPreview(channel);
  }

  /// Android: plays [channel] in the preview box (the first half of
  /// [_previewOrOpenChannel], also used by Preview on highlight).
  Future<void> _startPreview(Channel channel,
      {bool recordHistory = true}) async {
    final playback = context.read<PlaybackService>();
    // The plain Live list hands the playing row `_currentChannelFocusNode`
    // instead of its own internal node, so the row just pressed swaps nodes
    // the moment currentChannel changes and the D-pad cursor would drop
    // (it used to be gone into fullscreen by then). Re-focus it once that
    // rebuild lands — only if the pressed node actually lost focus, so the
    // Timeline guide (no swap) and a cursor already moved elsewhere are
    // left alone.
    final pressed = FocusManager.instance.primaryFocus;
    void refocus() {
      if (playback.currentChannel?.id != channel.id) return;
      playback.removeListener(refocus);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || pressed == null || pressed.hasPrimaryFocus) return;
        final now = FocusManager.instance.primaryFocus;
        if (now != null && now is! FocusScopeNode) return;
        if (_focusNodeBuilt(_currentChannelFocusNode)) {
          _currentChannelFocusNode.requestFocus();
        }
      });
    }

    playback.addListener(refocus);
    final future = playback.play(channel, recordHistory: recordHistory);
    _previewChannelId = channel.id;
    _previewFuture = future;
    try {
      await future;
    } finally {
      playback.removeListener(refocus);
      if (_previewFuture == future) {
        _previewChannelId = null;
        _previewFuture = null;
      }
    }
  }

  // --- Preview on highlight (Settings > Interface > Guide, opt-in) ---------
  // The live channel the remote stops on plays in the preview without OK;
  // OK on it then goes full screen as usual. Only after a remote/keyboard
  // move, and once the remote has been still on the channel for
  // [_focusPreviewDelay]: holding Down past 40 channels opens one stream,
  // not 40 (weak boxes, one-connection accounts), and focus that lands on a
  // row by itself (Back from full screen, a group opening, a tab change)
  // never changes what's playing.
  static const _focusPreviewDelay = Duration(milliseconds: 800);

  /// A highlight preview joins History only once it has been watched this
  /// long: scrolling past 30 channels shouldn't fill it.
  static const _focusPreviewHistoryAfter = Duration(seconds: 10);

  static final _navKeys = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey.channelUp,
    LogicalKeyboardKey.channelDown,
    // 10-row jumps in the groups / channel list ([_jumpRows]).
    LogicalKeyboardKey.mediaFastForward,
    LogicalKeyboardKey.mediaRewind,
  };
  DateTime _lastKeyAt = DateTime(0);
  DateTime _lastNavKeyAt = DateTime(0);
  Timer? _focusPreviewTimer;
  Timer? _focusPreviewHistory;

  /// HardwareKeyboard handler: notes when keys go down, never handles one.
  /// Runs before the focus system moves the cursor, so a highlight that a
  /// key caused sees that key here already.
  bool _noteKey(KeyEvent event) {
    _traceKey(event);
    if (event is KeyUpEvent) return false;
    final now = DateTime.now();
    _lastKeyAt = now;
    if (_navKeys.contains(event.logicalKey)) _lastNavKeyAt = now;
    return false;
  }

  /// Movies / TV Shows / Favourites: each remote press and where it left
  /// the focus 300 ms later (Send log `KeyTrace:`). Kal-el23's Shield got
  /// stuck there on test build 1213 (LOG-DP9SR9) and again on 1215, with
  /// nothing in the log to say where the remote was. At most
  /// [_keyTraceCap] lines a run.
  int _keyTraces = 0;
  static const _keyTraceCap = 400;

  /// The traces still waiting their 300 ms (cancelled with the screen).
  final _keyTraceTimers = <Timer>{};

  static final _traceKeyNames = {
    LogicalKeyboardKey.arrowUp: 'Up',
    LogicalKeyboardKey.arrowDown: 'Down',
    LogicalKeyboardKey.arrowLeft: 'Left',
    LogicalKeyboardKey.arrowRight: 'Right',
    LogicalKeyboardKey.select: 'OK',
    LogicalKeyboardKey.enter: 'OK',
    LogicalKeyboardKey.numpadEnter: 'OK',
    LogicalKeyboardKey.gameButtonA: 'OK',
    LogicalKeyboardKey.goBack: 'Back',
    LogicalKeyboardKey.escape: 'Back',
    LogicalKeyboardKey.browserBack: 'Back',
  };

  void _traceKey(KeyEvent event) {
    if (event is! KeyDownEvent || _keyTraces >= _keyTraceCap) return;
    if (!mounted || _compact || !_isBrowseTab(_tab)) return;
    final name = _traceKeyNames[event.logicalKey];
    if (name == null) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _keyTraces++;
    final before = _focusTag(FocusManager.instance.primaryFocus);
    final state = '$_tab d$_focusDepth${_showWhatsNew ? ' wn' : ''}'
        '${_topPill ? ' pill' : ''}';
    late final Timer timer;
    timer = Timer(const Duration(milliseconds: 300), () {
      _keyTraceTimers.remove(timer);
      if (!mounted) return;
      final after = _focusTag(FocusManager.instance.primaryFocus);
      debugPrint('KeyTrace: $name [$state] $before -> '
          '${after == before ? 'same' : after}');
    });
    _keyTraceTimers.add(timer);
  }

  /// [n] for the key trace: a named node, else its column; its place on
  /// the screen; "unbuilt" when its widget is gone (a request on such a
  /// node lands later, CLAUDE.md §10).
  String _focusTag(FocusNode? n) {
    if (n == null) return 'none';
    String name;
    if (identical(n, _moviesWhatsNewPlayFocusNode) ||
        identical(n, _showsWhatsNewPlayFocusNode)) {
      name = 'wnPlay';
    } else if (identical(n, _firstGroupRowFocusNode)) {
      name = 'group0';
    } else if (identical(n, _groupSortFocusNode)) {
      name = 'sort';
    } else if (identical(n, _playlistsRowFocusNode)) {
      name = 'playlists';
    } else if (identical(n, _continueWatchingFirstFocusNode)) {
      name = 'cw0';
    } else if (identical(n, _col0Scope)) {
      name = 'tabsScope';
    } else if (identical(n, _col1Scope)) {
      name = 'groupsScope';
    } else if (identical(n, _col2Scope)) {
      name = 'contentScope';
    } else {
      final tab = _tabFocusNodes.entries
          .where((e) => identical(e.value, n))
          .map((e) => e.key)
          .firstOrNull;
      if (tab != null) {
        name = 'tab:$tab';
      } else {
        final up = n.ancestors;
        name = up.contains(_col0Scope)
            ? 'tabs'
            : up.contains(_col1Scope)
                ? 'groups'
                : up.contains(_col2Scope)
                    ? 'content'
                    : n is FocusScopeNode
                        ? 'scope'
                        : 'other';
      }
    }
    if (!_focusNodeBuilt(n)) return '$name(unbuilt)';
    try {
      final r = n.rect;
      return '$name@${r.left.round()},${r.top.round()}';
    } catch (_) {
      return name;
    }
  }

  /// The live list / Timeline guide highlighted [channel] ([highlighted]
  /// says whether it still is). Restarts the wait on every move.
  void _scheduleFocusPreview(Channel channel, bool Function() highlighted) {
    _focusPreviewTimer?.cancel();
    _focusPreviewTimer = null;
    if (!mounted || !context.read<AppPreferences>().guideFocusPreview) return;
    // The PiP window plays: only what the viewer really plays ends it.
    if (TvPip.instance.isActive) return;
    final armedAt = DateTime.now();
    if (armedAt.difference(_lastNavKeyAt) > const Duration(milliseconds: 500)) {
      return;
    }
    _focusPreviewTimer = Timer(_focusPreviewDelay, () {
      _focusPreviewTimer = null;
      // Any key since (OK, Back, a move off the channels) = the remote
      // didn't stay here; OK does its own preview / full screen.
      if (_lastKeyAt.isAfter(armedAt)) return;
      if (!mounted || !highlighted()) return;
      unawaited(_focusPreview(channel));
    });
  }

  Future<void> _focusPreview(Channel channel) async {
    if (_movingChannel != null) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    if (!context.read<AppPreferences>().guideFocusPreview) return;
    final playlist = context.read<PlaylistManager>();
    // Browsing History itself: recording the channel again would only move
    // it to the top of the list under the cursor.
    final inHistory = _effectiveLiveGroup(playlist) == _recentGroupSentinel;
    if (usesMediaKitTarget) {
      final mini = DesktopMiniPlayer.instance;
      if (mini.channel.value?.id == channel.id) return;
      _catchupPreview = null;
      mini.play(channel);
      context.read<StorageService>().setLastChannelId(channel.id);
      if (!inHistory) {
        _recordAfterWatching(channel,
            () => DesktopMiniPlayer.instance.channel.value?.id == channel.id);
      }
      return;
    }
    final playback = context.read<PlaybackService>();
    if (playback.liveChannel?.id == channel.id ||
        _previewChannelId == channel.id) {
      return;
    }
    // A recording holds this account's only connection: OK asks Stop
    // recording / Cancel first, a highlight never pops that up.
    if (RecordingService.instance.conflictFor(channel, playlist.profiles) !=
        null) {
      return;
    }
    _catchupPreview = null;
    playback.zapList = _pickedFrom(playlist);
    if (!inHistory) {
      _recordAfterWatching(
          channel, () => playback.currentChannel?.id == channel.id);
    }
    await _startPreview(channel, recordHistory: false);
  }

  /// History for a highlight preview, once it has played
  /// [_focusPreviewHistoryAfter] (still playing then, preview or full
  /// screen).
  void _recordAfterWatching(Channel channel, bool Function() stillPlaying) {
    _focusPreviewHistory?.cancel();
    _focusPreviewHistory = Timer(_focusPreviewHistoryAfter, () {
      _focusPreviewHistory = null;
      if (mounted && stillPlaying()) {
        context.read<PlaybackService>().recordWatched(channel);
      }
    });
  }

  /// Right, once there's no further column to move into, jumps straight to
  /// fullscreen on whatever's actually playing (PlaybackService's
  /// currentChannel) — not whichever row the D-pad cursor happens to be
  /// sitting on. No-ops if nothing's playing yet.
  /// Timeline guide's Left: the previous programme, and only once the
  /// guide's time window has nothing earlier left fall back
  /// to the usual "press again to leave for the groups" edge behaviour.
  void _handleTimelineLeft() {
    // The Catch-up group's day button sits right of the search button.
    if (_catchupDayFocusNode.hasFocus) {
      _timelineFilterButtonFocusNode.requestFocus();
      return;
    }
    // The key repeating while a press on "now" is being read: a hold.
    if (_leftHoldTimer != null) {
      _endLeftPress(hold: true, why: 'repeat');
      return;
    }
    final guide = _timelineGuideKey.currentState;
    // On the programme airing now (owner, 2026-12-04; Zeek on Discord:
    // "Hate pressing the left button on the guide and it takes me to a
    // previous program"): a tap opens the groups, a hold walks back into
    // earlier programmes (catch-up), as in TiviMate / Nuvio One.
    if (guide != null &&
        !_timelineFilterButtonFocusNode.hasFocus &&
        guide.focusOnNow) {
      _startLeftPress();
      return;
    }
    final moved = guide?.moveHorizontal(-1) ?? false;
    if (!moved) _handleBrowseLeft();
  }

  /// A Left press on "now" waits this long for its release: released =
  /// a tap (the groups), still down = a hold (earlier programmes).
  static const _leftHoldAfter = Duration(milliseconds: 350);
  Timer? _leftHoldTimer;
  bool Function(KeyEvent)? _leftReleaseHandler;
  DateTime? _leftPressAt;

  void _startLeftPress() {
    _leftPressAt = DateTime.now();
    _leftHoldTimer =
        Timer(_leftHoldAfter, () => _endLeftPress(hold: true, why: 'timer'));
    bool onKey(KeyEvent event) {
      if (event is KeyUpEvent &&
          event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        _endLeftPress(hold: false, why: 'key up');
      }
      return false;
    }

    _leftReleaseHandler = onKey;
    HardwareKeyboard.instance.addHandler(onKey);
  }

  void _endLeftPress({required bool hold, required String why}) {
    final timer = _leftHoldTimer;
    if (timer == null) return;
    timer.cancel();
    _leftHoldTimer = null;
    final at = _leftPressAt;
    // Send log: how the remote's press read (Apple TV's touch surface may
    // send its key up only at the finger's lift).
    debugPrint('TimelineLeft: ${hold ? 'hold' : 'tap'} ($why after '
        '${at == null ? '?' : DateTime.now().difference(at).inMilliseconds} ms)');
    final handler = _leftReleaseHandler;
    _leftReleaseHandler = null;
    // Not while HardwareKeyboard is going through its handlers.
    if (handler != null) {
      scheduleMicrotask(() => HardwareKeyboard.instance.removeHandler(handler));
    }
    if (!mounted) return;
    if (hold) {
      // One hold = one step into the past: the rest of this press (the
      // remote's repeats, its release) is swallowed. The repeats used to walk
      // back a programme each, ~20 a second, past what the viewer wanted,
      // and at the window's start two of them were the "press again" that
      // leaves for the groups; back in the guide, on now, a tap opened the
      // groups again: a loop (owner, 2026-12-10). Further Lefts are taps,
      // one programme each.
      HeldKeySwallow.restOfPress(LogicalKeyboardKey.arrowLeft);
      final moved = _timelineGuideKey.currentState?.moveHorizontal(-1) ?? false;
      if (!moved) _handleBrowseLeft();
    } else {
      _disarmLeftEdge();
      _moveColumnFocus(-1, 2);
    }
  }

  /// Timeline guide's Right: the next programme; from the search button,
  /// the Catch-up group's day button when it shows.
  void _handleTimelineRight() {
    if (_catchupDayFocusNode.hasFocus) return;
    if (_timelineFilterButtonFocusNode.hasFocus &&
        (_catchupDayFocusNode.context?.mounted ?? false)) {
      _catchupDayFocusNode.requestFocus();
      return;
    }
    _timelineGuideKey.currentState?.moveHorizontal(1);
  }

  Future<void> _goFullscreenIfPlaying() async {
    final channel = context.read<PlaybackService>().currentChannel;
    if (channel == null) return;
    await _openPreviewFullScreen(channel);
  }

  /// The preview box's tap and full-screen button: the player on the
  /// playing [channel], or the viewer's other player app (Settings >
  /// Playback > external player).
  Future<void> _openPreviewFullScreen(Channel channel) async {
    if (await ExternalPlayer.instance.handOff(channel)) return;
    if (!mounted) return;
    unawaited(Navigator.of(context).push(PlayerGlideRoute.open(
        context.read<PlaybackService>(),
        (_) => PlayerScreen(channel: channel))));
  }

  /// The catalog row a movie/series was just opened from — see
  /// [didPopNext]'s own doc comment for why. Set right before the push,
  /// consumed (and cleared) by the very next [didPopNext]; a `null` here
  /// (Continue Watching, or anywhere else with no real category row to go
  /// back to) just keeps the old "land on the tabs rail" fallback.
  ({String playlistId, String title})? _lastOpenedBrowseGroup;

  /// The card a title page was opened from: Back lands on it (owner's box,
  /// 2026-12-13: the third movie's page, Back = the row's first card, off
  /// screen). Its title tells when the row changed meanwhile (a favourite
  /// taken off, a history row in a new order): the row's first card then.
  ({FocusNode node, String title})? _openedCard;

  /// The content's current card; a hold menu over it doesn't change that.
  /// Null = not a poster (What's New's buttons).
  ({FocusNode node, String title})? _cardInUse() {
    final node = _col2Scope.focusedChild;
    final title = node == null ? null : _cardTitle(node);
    return title == null ? null : (node: node!, title: title);
  }

  String? _cardTitle(FocusNode node) => !_focusNodeBuilt(node)
      ? null
      : node.context!.findAncestorWidgetOfExactType<PosterCard>()?.title;

  void _openMovie(Channel channel,
      {String? groupPlaylistId, String? groupTitle}) {
    _openedCard = _cardInUse();
    _lastOpenedBrowseGroup = (groupPlaylistId != null && groupTitle != null)
        ? (playlistId: groupPlaylistId, title: groupTitle)
        : null;
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MovieDetailScreen(channel: channel)));
  }

  void _openSeries(XtreamSeries series,
      {String? groupPlaylistId, String? groupTitle}) {
    _openedCard = _cardInUse();
    _lastOpenedBrowseGroup = (groupPlaylistId != null && groupTitle != null)
        ? (playlistId: groupPlaylistId, title: groupTitle)
        : null;
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: series)));
  }

  void _onPipChanged() {
    if (mounted) setState(() {});
  }

  /// The PiP tab: Full screen, another corner, sound, Close PiP.
  /// From Home's pill ([home]) it stays on Home; without Home's mini player
  /// a closed window's channel stops there (nothing would show it, only its
  /// sound) and stays resumable.
  Future<void> _openPipMenu({BuildContext? home}) =>
      showTvPipMenu(home ?? context,
          keepsLive: home == null || HomeScreen.showsMiniPlayer(home),
          fullScreen: (channel) async {
        final playback = context.read<PlaybackService>();
        await Navigator.of(context).push(PlayerGlideRoute.open(
            playback, (_) => PlayerScreen(channel: channel)));
      });

  /// The single choke point every path into Settings on this layout goes
  /// through — see `ViewerProfileService.requireUnlock`'s doc comment for
  /// why Settings is gated as one whole, not screen-by-screen inside it.
  Future<void> _openSettings() async {
    final unlocked =
        await context.read<ViewerProfileService>().requireUnlock(context);
    if (!unlocked || !mounted) return;
    await _pushOverLiveVideo(
        MaterialPageRoute(builder: (_) => const SettingsMenuScreen()));
  }

  Future<void> _openSports() {
    if (context.read<AppPreferences>().sportsTabHidden) return Future.value();
    if (context.read<AppPreferences>().sportsMode) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return Future.value();
    }
    _returnToTv = true;
    // Settings > Playback > Live TV > Keep the channel playing on Home and
    // Sports Trak off: stopped like Media Hub does, back in the guide's
    // preview on return ([_resumeParkedLive]).
    if (!context.read<AppPreferences>().keepLiveOnPages) {
      _parkLiveChannel(resumeOnReturn: true);
    }
    return _pushOverLiveVideo(
        MaterialPageRoute(builder: (_) => const SportsScreen()));
  }

  /// Home keeps a live channel playing when it opens (in its mini player)
  /// instead of parking it: the mini player is on and so is Settings >
  /// Playback > Live TV > Keep the channel playing on Home and Sports Trak.
  bool _homeKeepsLive() =>
      HomeScreen.showsMiniPlayer(context) &&
      context.read<AppPreferences>().keepLiveOnPages;

  /// Sports Trak, Settings and Search open over a background live channel
  /// and keep it playing (owner, 2026-10-20: the parking added in 1.0.24
  /// was reverted on all three). It was added because the video stayed on
  /// screen over those pages on some Fire TV sticks (newer sticks on an
  /// older Fire OS build; the full-video guide covered the whole page).
  /// Opt-in workaround, Settings > General > Background video: the
  /// picture's platform view is taken out of this (covered) screen while
  /// the page is open — the stream and its sound keep going on the shared
  /// controller, and the picture comes back on return.
  Future<void> _pushOverLiveVideo(Route<void> route) async {
    final hideVideo =
        !usesMediaKit && context.read<AppPreferences>().hideVideoOnSports;
    if (hideVideo) setState(() => _videoHiddenForSports = true);
    // Apple TV: the guide's channel is drawn tiny while a page covers it
    // (AppleTvRenderSize.coverObserver, every full page).
    await Navigator.of(context).push(route);
    if (mounted && hideVideo) setState(() => _videoHiddenForSports = false);
  }

  /// See [_pushOverLiveVideo].
  bool _videoHiddenForSports = false;

  // ------------------------------------------------------------ top pill --

  /// Settings > Appearance > Look > Main tabs = Top pill (owner, 2026-11-29:
  /// "our left tab becomes a top pill style (similar to our bottom one on
  /// phone)"): the tabs column's entries in a pill along the top
  /// ([TvTopPill]) on [_col0Scope], depth 0 as the column was, so Back, the
  /// exit and every "focus the tabs" path work the same. Not on a portrait
  /// phone: its bottom pill holds the tabs.
  bool get _topPill => !_compact && context.read<AppPreferences>().topPill;

  /// The depth Up came from: Down from the pill goes back there.
  int _pillReturnDepth = 1;

  void _focusPill() {
    if (_focusDepth > 0) _pillReturnDepth = _focusDepth;
    // The tab on screen's slot: On Demand's own, its sub-pill closed (owner,
    // 1243: OK / Down opens it again).
    final node = _landingNode();
    if (_focusNodeBuilt(node)) {
      node.requestFocus();
      return;
    }
    _col0Scope.requestFocus();
  }

  void _leavePillDown() => _moveColumnFocus(_pillReturnDepth.clamp(1, 2), 2);

  /// A Tuliprox server's DVR turned on / off, or a network folder set up /
  /// removed: the pill's Recordings slot / the tabs column's Recordings row
  /// (Apple TV) comes or goes.
  void _serverDvrChanged() {
    debugPrint('TuliproxRec: pill Recordings '
        '${_serverRecordingsShown ? 'shown' : 'hidden'}');
    if (mounted) setState(() {});
  }

  /// Apple TV / iPhone: a Tuliprox or Dispatcharr DVR or a network folder
  /// to show.
  static bool get _serverRecordingsShown =>
      Tuliprox.instance.serverDvr.value ||
      DispatcharrDvr.instance.serverDvr.value ||
      RecordingService.instance.networkFolderSet.value;

  /// Up in a column or the channel list: the row above when there is one,
  /// else the pill.
  void _upOrPill() {
    final node = FocusManager.instance.primaryFocus;
    if (node != null && node.focusInDirection(TraversalDirection.up)) return;
    _focusPill();
  }

  /// Home's own pill: leave Home the way Back does (its video hand-off and
  /// the return here), then [action] from here.
  void _leaveHomeThen(BuildContext home, VoidCallback action) {
    final route = ModalRoute.of(home);
    if (route == null) {
      action();
      return;
    }
    unawaited(route.popped.then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) action();
      });
    }));
    unawaited(Navigator.of(home).maybePop());
  }

  /// The pill's slots in the viewer's tab order ([_shownTabs]), then More;
  /// [home] = Home's own pill (its slots leave Home first, like Back then
  /// the tab; no hold menu there).
  List<TvPillItem> _pillItems({BuildContext? home}) {
    final onHome = home != null;
    return [
      // While the PiP window floats: first, its menu (owner, 2026-12-13).
      if (TvPip.instance.floating.value != null)
        TvPillItem(
          id: 'pip',
          icon: Icons.picture_in_picture_alt,
          label: 'PiP',
          focusNode: onHome ? null : _tabFocusNode('pip'),
          onTap: (_) => unawaited(_openPipMenu(home: home)),
        ),
      for (final (id, spec) in _shownTabs())
        TvPillItem(
          id: id,
          icon: spec.icon,
          label: spec.label,
          selected: !onHome && _destOnScreen(id),
          focusNode: onHome ? null : _destNode(id),
          onTap: (_) => _movingTab != null
              ? _endTabMove()
              : _openDest(id, home: home),
          onHold: onHome ? null : (_) => unawaited(_mainTabMenu(id)),
          onMoveStep: !onHome && _movingTab == id ? _moveTab : null,
        ),
      TvPillItem(
          id: 'more',
          icon: Icons.more_horiz,
          label: tr('More'),
          focusNode: onHome ? null : _tabFocusNode(_moreNodeKey),
          onTap: (slot) => _movingTab != null
              ? _endTabMove()
              : _openPillMore(slot, home: home)),
    ];
  }

  // ---- The main tabs' order, Move and More (owner, 2026-12-08) ------------

  /// A main tab ([AppPreferences.mainTabIds]) as shown here, or null when
  /// it's hidden (Settings > Appearance > Tabs) or has nothing to open.
  ({IconData icon, String label})? _destSpec(String id) {
    final prefs = context.read<AppPreferences>();
    return switch (id) {
      'Home' => prefs.homeHidden
          ? null
          : (icon: Icons.home_outlined, label: tr('Home')),
      'search' => (icon: Icons.search, label: tr('Search')),
      'multiview' => prefs.hideMultiview
          ? null
          : (icon: Icons.grid_view, label: tr('Multiview')),
      'sports' => prefs.sportsTabHidden
          ? null
          : (icon: Icons.sports_hockey, label: AppConstants.sportsTabName),
      'TV' => prefs.isTabHidden('TV')
          ? null
          : (icon: _tabIcons['TV']!, label: _tabLabel('TV')),
      'ondemand' => prefs.onDemandTabs.isEmpty
          ? null
          : (icon: Icons.video_library_outlined, label: tr('On Demand')),
      'hub' => prefs.hideArchive
          ? null
          : (icon: Icons.local_movies_outlined, label: tr('Media Hub')),
      'music' => prefs.musicTabHidden
          ? null
          : (icon: Icons.graphic_eq, label: 'V-Musik'),
      // News (opt-in, Settings > Appearance > Tabs; never on App Store
      // builds or a Kids profile: AppPreferences.newsTabHidden).
      'news' => prefs.newsTabHidden || NewsService.instance == null
          ? null
          : (icon: Icons.newspaper, label: tr('News')),
      'recordings' => prefs.hideRecordings
          ? null
          : RecordingService.downloadsSupported
              ? (
                  icon: RecordingService.supported
                      ? Icons.fiber_smart_record_outlined
                      : Icons.download_outlined,
                  label: RecordingService.supported
                      ? tr('Recordings')
                      : tr('Downloads')
                )
              // Apple TV (no recording, no downloads): the Tuliprox
              // server's recordings / the network folder's videos, once
              // there are some.
              : RecordingService.serverRecordingsOnly &&
                      _serverRecordingsShown
                  ? (
                      icon: Icons.fiber_smart_record_outlined,
                      label: tr('Recordings')
                    )
                  : null,
      _ => null,
    };
  }

  /// The tabs in the pill / column, in order ([_movingOrder] while one
  /// moves), the hidden ones left out.
  List<(String, ({IconData icon, String label}))> _shownTabs() => [
        for (final id in (_topPill ? _movingOrder : null) ??
            context.read<AppPreferences>().tabOrder)
          if (_destSpec(id) case final spec?) (id, spec)
      ];

  /// The tab moved into More, shown there (in their order).
  List<(String, ({IconData icon, String label}))> _shownMoreTabs() => [
        for (final id in context.read<AppPreferences>().moreTabs)
          if (_destSpec(id) case final spec?) (id, spec)
      ];

  /// A main tab's slot / row node (also where Move keeps the remote).
  FocusNode _destNode(String id) => switch (id) {
        'Home' || 'TV' => _tabFocusNode(id),
        'ondemand' => _onDemandNode(_onDemandTabs),
        _ => _tabFocusNode('#$id'),
      };

  /// [id] is what's on screen (TV, On Demand's section).
  bool _destOnScreen(String id) => switch (id) {
        'TV' => _tab == 'TV',
        'ondemand' => _isOnDemandTab(_tab),
        _ => false,
      };

  /// The last main tab opened over this home (Vesper Remote's section).
  String? _remoteDest;

  @override
  bool openMainTab(String id) {
    if (!mounted || _destSpec(id) == null) return false;
    _openDest(id);
    return true;
  }

  @override
  String remoteSection({required bool isTop}) {
    if (!mounted) return '';
    if (isTop) {
      if (_tab == 'Home') return 'Home';
      return _isOnDemandTab(_tab) ? 'ondemand' : 'TV';
    }
    return _remoteDest ?? '';
  }

  /// Opens main tab [id] (from Home's pill: Home closes first).
  void _openDest(String id, {BuildContext? home}) {
    if (id != 'TV' && id != 'ondemand') _remoteDest = id;
    void go(VoidCallback action) => _pillGo(home, action);
    void openTab(String tab) {
      _onTabChanged(tab);
      _focusWhenBuilt(_landingNode(tab), 2);
    }

    switch (id) {
      case 'Home':
        if (home == null) _openHome();
      case 'search':
        go(_openSearch);
      case 'multiview':
        go(_openMultiview);
      case 'sports':
        go(_openSports);
      case 'TV':
        go(() => openTab('TV'));
      case 'ondemand':
        // From Home's pill too: OK on On Demand opens its default and puts
        // the remote in its choices.
        go(_openOnDemand);
      case 'hub':
        go(_openMediaHub);
      case 'music':
        go(_openMusic);
      case 'news':
        go(_openNews);
      case 'recordings':
        go(() => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RecordingsScreen())));
    }
  }

  /// The tab being moved ([_moveTab]) and the order while it moves (saved
  /// when the move ends).
  String? _movingTab;
  List<String>? _movingOrder;

  /// Hold OK on a main tab (owner, 2026-12-08): Move, Move to More, On
  /// Demand's Open by default…, Reset tab order.
  Future<void> _mainTabMenu(String id) async {
    final prefs = context.read<AppPreferences>();
    final shown = _shownTabs().length;
    final options = <(String, IconData, String)>[
      if (shown >= 2) ('move', Icons.swap_horiz, tr('Move')),
      // At least two tabs stay besides More.
      if (shown > 2) ('more', Icons.more_horiz, tr('Move to More')),
      if (id == 'ondemand' && prefs.onDemandTabs.length > 1)
        ('default', Icons.star_outline, tr('Open by default…')),
      if (!prefs.tabLayoutIsDefault)
        ('reset', Icons.restart_alt, tr('Reset tab order')),
    ];
    if (options.isEmpty) return;
    final picked = await _tabMenu(_destSpec(id)?.label ?? '', options);
    if (!mounted || picked == null) return;
    switch (picked) {
      case 'move':
        _startTabMove(id);
      case 'more':
        _moveToMore(id);
      case 'default':
        await _pickOnDemandDefault();
      case 'reset':
        _resetTabs();
    }
  }

  /// Hold OK on a tab in More's menu: Move to tabs (+ On Demand's Open by
  /// default…, Reset tab order).
  Future<void> _moreTabMenu(String id, BuildContext? home) async {
    final prefs = context.read<AppPreferences>();
    final options = <(String, IconData, String)>[
      ('tabs', Icons.view_week_outlined, tr('Move to tabs')),
      if (id == 'ondemand' && prefs.onDemandTabs.length > 1)
        ('default', Icons.star_outline, tr('Open by default…')),
      if (!prefs.tabLayoutIsDefault)
        ('reset', Icons.restart_alt, tr('Reset tab order')),
    ];
    final picked = await _tabMenu(_destSpec(id)?.label ?? '', options);
    if (!mounted || picked == null) return;
    switch (picked) {
      case 'tabs':
        // Back in the pill / column, just before More; the remote on it.
        prefs.setTabLayout([...prefs.tabOrder, id],
            [for (final m in prefs.moreTabs) if (m != id) m]);
        if (home == null) _focusWhenBuilt(_destNode(id), 3);
      case 'default':
        await _pickOnDemandDefault();
      case 'reset':
        _resetTabs();
    }
  }

  Future<String?> _tabMenu(
          String title, List<(String, IconData, String)> options) =>
      showGlassMenu<String>(
        context: context,
        builder: (dialogContext) => SwallowHeldActivate(
          child: GlassMenuDialog(
            maxWidth: 320,
            title: Text(title),
            children: [
              for (final (i, (value, icon, label)) in options.indexed)
                TvDialogOption(
                  autofocus: i == 0,
                  onPressed: () => Navigator.of(dialogContext).pop(value),
                  child: Row(children: [
                    Icon(icon, size: 18),
                    const SizedBox(width: 12),
                    Expanded(child: Text(label)),
                  ]),
                ),
            ],
          ),
        ),
      );

  void _startTabMove(String id) {
    final prefs = context.read<AppPreferences>();
    setState(() {
      _movingTab = id;
      // The tabs column moves its own order (Movies / TV Shows as rows).
      _movingOrder = [...(_topPill ? prefs.tabOrder : prefs.columnTabOrder)];
    });
    _focusWhenBuilt(_moveNode(id), 2);
  }

  /// The moving tab's slot (top pill) or row (tabs column).
  FocusNode _moveNode(String id) => _topPill ? _destNode(id) : _columnNode(id);

  /// Move mode: swaps the moving tab with its shown neighbour (hidden tabs
  /// keep their place); stops at both ends.
  void _moveTab(int delta) {
    final id = _movingTab;
    final order = _movingOrder;
    if (id == null || order == null) return;
    final shown = [
      for (final (t, _) in _topPill ? _shownTabs() : _columnTabs()) t
    ];
    final at = shown.indexOf(id) + delta;
    if (at < 0 || at >= shown.length) return;
    final next = [...order];
    final a = next.indexOf(id), b = next.indexOf(shown[at]);
    next[a] = shown[at];
    next[b] = id;
    setState(() => _movingOrder = next);
    // A row / slot built again with its node: keep the remote on it.
    _focusWhenBuilt(_moveNode(id), 2);
  }

  /// The remote was taken out of the tabs while one was moving (the Guide
  /// button on the TV tab, a remote button, an AI app): the move ends there.
  void _watchTabMove() {
    if (_movingTab == null || !mounted) return;
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null ||
        primary is FocusScopeNode ||
        primary.ancestors.contains(_col0Scope) ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _endTabMove(refocus: false);
  }

  /// OK / Back in Move mode (or the remote taken elsewhere, [refocus]
  /// false): the order is saved (per profile).
  void _endTabMove({bool refocus = true}) {
    final id = _movingTab;
    final order = _movingOrder;
    if (id == null || order == null) return;
    final prefs = context.read<AppPreferences>();
    setState(() {
      _movingTab = null;
      _movingOrder = null;
    });
    if (_topPill) {
      prefs.setTabLayout(order, prefs.moreTabs);
    } else {
      prefs.setColumnTabOrder(order);
    }
    if (refocus) _focusWhenBuilt(_moveNode(id), 2);
  }

  /// Move to More: the tab leaves the pill / column for More's menu (after
  /// Settings); the remote lands on the tab beside it.
  void _moveToMore(String id) {
    final prefs = context.read<AppPreferences>();
    final shown = [for (final (t, _) in _shownTabs()) t];
    final at = shown.indexOf(id);
    final neighbour = at + 1 < shown.length
        ? shown[at + 1]
        : (at > 0 ? shown[at - 1] : null);
    prefs.setTabLayout([for (final t in prefs.tabOrder) if (t != id) t],
        [...prefs.moreTabs, id]);
    if (neighbour != null) _focusWhenBuilt(_destNode(neighbour), 3);
  }

  void _resetTabs() {
    final prefs = context.read<AppPreferences>();
    if (_topPill) {
      prefs.resetTabLayout();
    } else {
      prefs.resetColumnTabOrder();
    }
    _focusWhenBuilt(_landingNode(), 3);
  }

  /// A pill slot's action: from Home's own pill, leave Home first.
  void _pillGo(BuildContext? home, VoidCallback action) {
    if (home == null) {
      action();
    } else {
      _leaveHomeThen(home, action);
    }
  }

  /// The pill's More: Settings, Update Content, Vesper AI and Exit (owner:
  /// "Exit and vesper AI inside more", then Settings and Update Content),
  /// plus Sort groups (its button over the groups column has no room with
  /// the pill) and a computer's window rows.
  List<RollDownMenuItem<String>> _pillMoreItems({required bool onHome}) {
    final prefs = context.read<AppPreferences>();
    return [
      RollDownMenuItem(
          value: 'settings', icon: Icons.settings, label: tr('Settings')),
      // Vesper Remote on the web: the QR code for a phone (TV boxes).
      if (WebRemoteQrScreen.available)
        const RollDownMenuItem(
            value: 'web_remote',
            icon: Icons.settings_remote_outlined,
            label: 'Vesper Remote'),
      // The tabs moved here (Recordings by default), after Settings (owner,
      // 2026-12-08); hold OK on one = Move to tabs.
      for (final (id, spec) in _shownMoreTabs())
        RollDownMenuItem(
            value: 'tab:$id',
            icon: spec.icon,
            label: spec.label,
            holdValue: onHome ? null : 'hold:$id'),
      RollDownMenuItem(
          value: 'update',
          icon: Icons.playlist_add_check,
          label: tr('Update Content')),
      if (prefs.vesperShortcut)
        const RollDownMenuItem(
            value: 'vesper', icon: Icons.auto_awesome, label: 'Vesper AI'),
      if (!onHome && _tab == 'TV')
        RollDownMenuItem(
            value: 'sort', icon: Icons.filter_list, label: tr('Sort groups')),
      if (isDesktop) ...[
        RollDownMenuItem(
            value: 'minimize', icon: Icons.remove, label: tr('Minimize')),
        RollDownMenuItem(
            value: 'windowed',
            icon: DesktopWindow.windowed.value
                ? Icons.fullscreen
                : Icons.fullscreen_exit,
            label: DesktopWindow.windowed.value
                ? tr('Full screen')
                : tr('Windowed')),
      ],
      if (!Platform.isIOS)
        RollDownMenuItem(
            value: 'exit',
            icon: Icons.power_settings_new,
            label: tr('Exit {appName}', {'appName': AppConstants.appName})),
    ];
  }

  Future<void> _openPillMore(BuildContext slot, {BuildContext? home}) async {
    // A held OK only opens the menu: the rest of the press (its repeats, or
    // the new presses some remotes send for them) would pick in it (owner,
    // 2026-12-16). A tap holds no key.
    HardwareKeyboard.instance.logicalKeysPressed
        .where(isActivateKey)
        .toList()
        .forEach(HeldKeySwallow.restOfPress);
    // In the menu's own space: Apple TV draws the app at 2x (TvCanvas), and
    // the screen position put the menu at twice the slot's place, off to the
    // right under the pill.
    final anchor = rollDownAnchorOf(slot);
    final pick = await showRollDownMenu<String>(slot,
        anchor: anchor,
        title: tr('More'),
        items: _pillMoreItems(onHome: home != null));
    if (!mounted || pick == null) return;
    // From Home's pill: Home still open.
    if (home != null && !home.mounted) return;
    if (pick.startsWith('tab:')) {
      _openDest(pick.substring(4), home: home);
      return;
    }
    if (pick.startsWith('hold:')) {
      unawaited(_moreTabMenu(pick.substring(5), home));
      return;
    }
    switch (pick) {
      case 'settings':
        _pillGo(home, _openSettings);
      case 'web_remote':
        _pillGo(
            home,
            () => unawaited(_pushOverLiveVideo(MaterialPageRoute(
                builder: (_) => const WebRemoteQrScreen()))));
      case 'update':
        _pillGo(home, () => _refreshPlaylist(context));
      case 'vesper':
        VesperAi.instance.openPanel();
      case 'sort':
        unawaited(_showLiveGroupSort());
      case 'minimize':
        unawaited(_minimizeWindow());
      case 'windowed':
        unawaited(DesktopWindow.setWindowed(!DesktopWindow.windowed.value));
      case 'exit':
        _fullExit();
    }
  }

  /// The top bar with the pill, centred; the clock (and the Updating…
  /// spinner) inside it at its right end (owner, 1077: the clock beside it
  /// made the pill look off centre). Top pill, slides away: folded while the
  /// remote is below it (still built: [_col0Scope] keeps its place, so Up /
  /// Back bring it back).
  Widget _pillBar(AppPreferences prefs) {
    final folded = prefs.topPillSlides && _focusDepth > 0;
    return ClipRect(
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        heightFactor: folded ? 0 : 1,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              _fullVideo ? 16 : 0, 0, _fullVideo ? 16 : 0, 8),
          child: Center(
            child: TimedSubtree('tabs',
                child: TvTopPill(
                  items: _pillItems(),
                  scope: _col0Scope,
                  subItems: _onDemandSubItems(),
                  subAnchorId: 'ondemand',
                  controller: _pillController,
                  slotWidth: _compactUi ? 64 : (_largeUi ? 84 : 72),
                  trailing: PillBarStatus(showClock: prefs.showClock),
                  onDown: _leavePillDown,
                  onFocusChange: (has) {
                    if (has) _onColumnFocus(0);
                  },
                )),
          ),
        ),
      ),
    );
  }

  /// Home parks a background live channel like Media Hub: it's a browse
  /// page, and its own cards start what plays next. With Home's mini player
  /// on (Settings > Interface > Tabs) the channel keeps playing there
  /// instead, opened like Sports Trak over a live channel.
  void _openHome() {
    if (_tab == 'Home') {
      setState(() => _phonePage = 1);
      _col1Scope.requestFocus();
      return;
    }
    // Portrait phone: Home is the bottom pill's first tab, shown in place
    // so the pill stays under it (owner, 2026-11-13).
    if (_compact) {
      _onTabChanged('Home');
      return;
    }
    _returnToTv = true;
    _returnHomeToFavorites = true;
    // Top pill: Home shows the same pill (Home is a page over this one),
    // asked from the TV home that's mounted when Home builds
    // ([HomeScreen.rootPill]): a profile switch on Home remounts this screen
    // (main.dart keys it by viewer), and a pill kept from here called the
    // disposed one (Home turned into an error box).
    final route = MaterialPageRoute<void>(builder: (_) => const HomeScreen());
    if (HomeScreen.showsMiniPlayer(context)) {
      // Settings > Playback > Live TV > Keep the channel playing on Home and
      // Sports Trak off: Home's mini player starts empty.
      if (!_homeKeepsLive()) _parkLiveChannel(resumeOnReturn: true);
      unawaited(_pushOverLiveVideo(route));
      return;
    }
    _parkLiveChannel(resumeOnReturn: true);
    Navigator.of(context).push(route);
  }

  /// Top pill: the pill Home shows along its top, Home being a page over
  /// this one; null with the left column. Also Home's when Startup > Open
  /// on = Home built it without one ([HomeScreen.rootPill]).
  TopPillSpec? _homePill() => mounted && _topPill
      ? TopPillSpec(
          items: (home) => mounted ? _pillItems(home: home) : const [],
          slides: context.read<AppPreferences>().topPillSlides,
          trailing: PillBarStatus(
              showClock: context.read<AppPreferences>().showClock))
      : null;

  Future<void> _openSearch() => _pushOverLiveVideo(
      MaterialPageRoute(builder: (_) => SearchScreen(initialScope: _tab)));

  // --- Movies / TV Shows: their own search, in the section ----------------
  //
  // Owner, 2026-12-12: "a little magnifier sitting at the top right of the
  // groups for a quick search into movies or series", then on 1284: "Can
  // it be floating" and "can the search happen directly inside the movie
  // section. Not just a shortcut to the global search".

  /// The magnifier floating over the groups column's top-right corner.
  final _tabSearchFocusNode = FocusNode(debugLabel: 'tv-tab-search');

  /// The search field, a pill over the top of the content area.
  final _tabSearchFieldNode = FocusNode(debugLabel: 'tv-tab-search-field');
  final _tabSearchText = TextEditingController();
  final _tabSearchWait = TypingWait();
  int _tabSearchRun = 0;

  /// The section's search is open (the field shows); [_tabQuery] what it
  /// searched; [_tabResults] what it found (null = searching).
  bool _tabSearchOpen = false;
  String _tabQuery = '';
  List<Object>? _tabResults;

  /// The view under the results (What's New, Favourites, History): off
  /// while results show (the rows' moves follow the results, not the
  /// slideshow's), back when the field is emptied or the search ends.
  ({bool whatsNew, bool favourites, bool history})? _tabSearchUnder;

  void _tabSearchHideUnder() {
    _tabSearchUnder ??= (
      whatsNew: _showWhatsNew,
      favourites: _showFavorites,
      history: _showHistory
    );
    _showWhatsNew = false;
    _showFavorites = false;
    _showHistory = false;
  }

  void _tabSearchRestoreUnder() {
    final under = _tabSearchUnder;
    if (under == null) return;
    _tabSearchUnder = null;
    _showWhatsNew = under.whatsNew;
    _showFavorites = under.favourites;
    _showHistory = under.history;
  }

  /// Movies and TV Shows have it.
  bool get _tabSearchHere => _tab == 'Movies' || _tab == 'TV Shows';

  /// Results per row (the content's rows, one under the other: a grid the
  /// row moves already walk).
  static const _tabResultsPerRow = 12;
  static String _tabResultsRowTitle(int i) => '__tab_search_${i}__';

  /// OK on the magnifier: the field in the section, focused (a TV opens its
  /// keyboard on OK, as Search; a phone or a computer types at once).
  void _openTabSearch() {
    setState(() {
      _tabSearchOpen = true;
      if (_compact) _phonePage = 2;
    });
    final tv = context.read<AppPreferences>().isTelevision || isAppleTv;
    _tabSearchLanding = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tabSearchOpen) return;
      _tabSearchFieldNode.requestFocus();
      if (!tv) TvTextFieldGate.startEditing(_tabSearchFieldNode);
    });
  }

  /// The search ends: the slideshow / rows come back. [refocus]: the remote
  /// goes back to the magnifier (Back); a group picked keeps its own.
  void _endTabSearch({bool refocus = false}) {
    if (!_tabSearchOpen) return;
    _tabSearchWait.cancel();
    _tabSearchRun++;
    _tabSearchLanding = false;
    _tabSearchText.clear();
    setState(() {
      _tabSearchOpen = false;
      _tabQuery = '';
      _tabResults = null;
      _tabSearchRestoreUnder();
      if (refocus && _compact) _phonePage = 1;
    });
    if (!refocus) return;
    // The magnifier hangs on the first row: a list scrolled far down has
    // dropped that row, and the remote would sit on an unseen button.
    if (!_compact) _scrollGroupsTo(0);
    // From the results the groups column is folded (no magnifier): its
    // first row first, which opens it, then the magnifier.
    void land(int tries) {
      if (!mounted) return;
      if (_focusNodeBuilt(_tabSearchFocusNode)) {
        _tabSearchFocusNode.requestFocus();
        return;
      }
      if (tries == 0) return;
      if (_focusNodeBuilt(_firstGroupRowFocusNode)) {
        _firstGroupRowFocusNode.requestFocus();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => land(tries - 1));
      WidgetsBinding.instance.scheduleFrame();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => land(3));
  }

  void _tabSearchTyped(String text) {
    _tabSearchLanding = false;
    _tabSearchWait.schedule(() => unawaited(_runTabSearch(text)));
  }

  /// A remote or a computer's keyboard, not a touch screen.
  bool get _tabSearchRemote =>
      !_compact &&
      (context.read<AppPreferences>().isTelevision ||
          isAppleTv ||
          isDesktopTarget);

  /// The keyboard closed with the remote on the field: it goes to the first
  /// result, as soon as there is one ([_landOnTabResults]).
  bool _tabSearchLanding = false;

  /// The keyboard's action key. Its own field keeps focus (no
  /// `onEditingComplete` = Flutter drops it, and the focus recovery raced
  /// the gate for it: the top pill could win).
  void _tabSearchEntered() {
    _tabSearchText.clearComposing();
    if (!_tabSearchRemote) {
      _tabSearchFieldNode.unfocus();
      return;
    }
    if (context.read<AppPreferences>().isTelevision || isAppleTv) {
      // The gate then says typing ended: [_tabSearchClosed].
      TvTextFieldGate.stopEditing(_tabSearchFieldNode);
    } else {
      _tabSearchClosed();
    }
  }

  void _tabSearchSubmitted(String text) {
    // The same words, already answered or being asked.
    if (text.trim() == _tabQuery) {
      _tabSearchWait.cancel();
      return;
    }
    unawaited(_runTabSearch(text));
  }

  /// The keyboard closed: on to the results. Words still waiting for a
  /// pause are searched now.
  void _tabSearchClosed() {
    if (!mounted || !_tabSearchOpen || !_tabSearchRemote) return;
    _tabSearchLanding = true;
    if (_tabSearchText.text.trim() != _tabQuery) {
      unawaited(_runTabSearch(_tabSearchText.text));
    } else {
      _landOnTabResults();
    }
  }

  /// The first result takes the remote, unless the viewer moved on or types
  /// again. Nothing found (or nothing asked) = it stays on the field;
  /// still searching = [_runTabSearch] calls this when it's done.
  void _landOnTabResults({int tries = 6, bool typing = false}) {
    if (!_tabSearchLanding) return;
    if (!mounted ||
        !_tabSearchOpen ||
        _tabQuery.isEmpty ||
        (_tabResults?.isEmpty ?? false) ||
        (!typing && TvTextFieldGate.isEditing(_tabSearchFieldNode))) {
      _tabSearchLanding = false;
      return;
    }
    if (_tabResults == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tabSearchLanding) return;
      final now = FocusManager.instance.primaryFocus;
      if (_tabResults == null) return;
      // VesperTV's keyboard leaves its route up a moment after Back.
      final route = ModalRoute.of(context);
      if (!(route == null ||
              route.isCurrent ||
              VesperKeyboard.guards(route)) ||
          (now != null &&
              now is! FocusScopeNode &&
              !identical(now, _tabSearchFieldNode))) {
        _tabSearchLanding = false;
        return;
      }
      if (_focusFirstTabResult()) {
        _tabSearchLanding = false;
        debugPrint('TabSearch: keyboard closed = the first result');
      } else if (tries > 0) {
        _landOnTabResults(tries: tries - 1, typing: typing);
      } else {
        _tabSearchLanding = false;
        debugPrint('TabSearch: first result not built, stays on the field');
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// The first result, its row brought back to its start when the viewer
  /// had walked along it. False = not built (yet).
  bool _focusFirstTabResult() {
    if (_tabGridShown) {
      _showTabGridLine(0);
      final first = _tabResultNode(0);
      if (!_focusNodeBuilt(first)) return false;
      first.requestFocus();
      return true;
    }
    final title = _tabResultsRowTitle(0);
    final first = _firstPosterFocusNodeForGroup('', title);
    // Also when the card is built: past the edge it would have the remote
    // unseen.
    final moved = _rowBackToStart(_keyForGroup('', title));
    if (_focusNodeBuilt(first)) {
      first.requestFocus();
      return true;
    }
    if (!moved) _scrollBrowseToTop();
    return false;
  }

  /// The tab's titles for [text], as Search finds them: the catalog's
  /// search through the viewer's filters (`searchVisibleVod` /
  /// `searchVisibleSeries`: hidden groups, playlists off, a kids profile,
  /// locks), else the shown M3U entries ranked like Search ([TitleSearch]).
  Future<void> _runTabSearch(String text) async {
    _tabSearchWait.cancel();
    final q = text.trim();
    final run = ++_tabSearchRun;
    final tab = _tab;
    if (q.isEmpty) {
      setState(() {
        _tabQuery = '';
        _tabResults = null;
        _tabSearchRestoreUnder();
      });
      return;
    }
    setState(() {
      _tabQuery = q;
      _tabResults = null;
      _tabSearchHideUnder();
    });
    final playlist = context.read<PlaylistManager>();
    final ids = [for (final p in playlist.shownProfiles) p.id];
    List<Object> found;
    if (playlist.hasCatalogDb) {
      found = tab == 'Movies'
          ? await playlist.searchVisibleVod(q, ids)
          : await playlist.searchVisibleSeries(q, ids);
    } else {
      final search = TitleSearch(q);
      final all = playlist.visibleChannels(
          category: tab == 'Movies' ? 'vod' : 'series');
      final ranked = <(int, int, Channel)>[
        for (final (i, c) in all.indexed)
          if (search.rankFolded(TitleSearch.prepare(c.name)) case final r?)
            (r, i, c),
      ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
      found = [for (final r in ranked) r.$3];
    }
    if (!mounted || run != _tabSearchRun || tab != _tab || !_tabSearchOpen) {
      return;
    }
    debugPrint('TabSearch: $tab "${q.length} letters" ${found.length} found');
    // A grid scrolled along the last words' titles starts at the top again.
    if (_tabGridScroll.hasClients) _tabGridScroll.jumpTo(0);
    _tabGridAt = 0;
    setState(() => _tabResults = found);
    _landOnTabResults();
  }

  /// The magnifier floating over the groups column's top-right corner: the
  /// column's layout unchanged. Dim until it has the remote; hidden while
  /// the column is folded to icons or scrolled (it would sit on a row's
  /// count). Down = the first group, Up = the top pill (else it stays),
  /// Right = the content (the column's own key), OK / a tap = the search.
  Widget _withTabSearchButton(Widget column, {required bool collapsed}) {
    // TV / computers: the tab on the column's edge ([_tabSearchTab]).
    if (!_tabSearchHere || collapsed || !_compact) return column;
    final label =
        _tab == 'Movies' ? tr('Search Movies') : tr('Search TV Shows');
    final size = _largeUi ? 40.0 : (_compactUi ? 30.0 : 34.0);
    return Stack(children: [
      column,
      Positioned(
        top: 4,
        right: 4,
        child: ListenableBuilder(
          listenable: Listenable.merge([_groupsScroll, _tabSearchFocusNode]),
          builder: (context, _) {
            final focused = _tabSearchFocusNode.hasFocus;
            final scrolled = _groupsScroll.hasClients &&
                _groupsScroll.positions.length == 1 &&
                _groupsScroll.offset > 8;
            final accent = Theme.of(context).colorScheme.primary;
            return Visibility(
              visible: focused || !scrolled,
              maintainState: true,
              maintainSize: true,
              maintainAnimation: true,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (node, event) {
                  if (event is KeyUpEvent || !_tabSearchFocusNode.hasFocus) {
                    return KeyEventResult.ignored;
                  }
                  final key = event.logicalKey;
                  if (key == LogicalKeyboardKey.arrowDown) {
                    _firstGroupRowFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (key == LogicalKeyboardKey.arrowUp) {
                    if (_topPill) _focusPill();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: Tooltip(
                  message: label,
                  child: Semantics(
                    button: true,
                    label: label,
                    child: InkWell(
                      key: const ValueKey('tv-tab-search'),
                      focusNode: _tabSearchFocusNode,
                      customBorder: const CircleBorder(),
                      onTap: _openTabSearch,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: focused
                              ? accent.withValues(alpha: 0.28)
                              : Colors.black.withValues(alpha: 0.45),
                          border: Border.all(
                              color: focused ? accent : Colors.white24,
                              width: focused ? 2 : 1),
                        ),
                        child: Icon(Icons.search,
                            size: size * 0.55,
                            color: focused ? Colors.white : Colors.white54),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }

  /// Right in the Movies / TV Shows groups: from the first row, the
  /// magnifier beside it (owner, 2026-12-13); from any other, the content.
  void _groupsRight() {
    final scrolled = _groupsScroll.hasClients &&
        _groupsScroll.positions.length == 1 &&
        _groupsScroll.offset > 8;
    if (!_compact &&
        _tabSearchHere &&
        !scrolled &&
        identical(
            FocusManager.instance.primaryFocus, _firstGroupRowFocusNode) &&
        _focusNodeBuilt(_tabSearchFocusNode)) {
      debugPrint('TabSearch: Right on the first group = the magnifier');
      _tabSearchFocusNode.requestFocus();
      return;
    }
    _enterBrowseColumn();
  }

  /// Up in the Movies / TV Shows groups: the row above, or the top pill.
  /// Phones: from the first row, the magnifier floating over it.
  void _groupsUp() {
    final node = FocusManager.instance.primaryFocus;
    if (_compact &&
        _tabSearchHere &&
        node != null &&
        _isTopGroupRow(node)) {
      if (_focusNodeBuilt(_tabSearchFocusNode)) {
        debugPrint('TabSearch: Up from the top group = the magnifier');
        _tabSearchFocusNode.requestFocus();
        return;
      }
      debugPrint('TabSearch: Up from the top group, magnifier not built '
          '(depth $_focusDepth)');
    }
    if (node != null && node.focusInDirection(TraversalDirection.up)) return;
    if (_topPill) _focusPill();
  }

  /// [node] is the groups column's top row: the first row's node, or no
  /// row of the column above it while the list isn't scrolled.
  bool _isTopGroupRow(FocusNode node) {
    if (identical(node, _firstGroupRowFocusNode)) return true;
    if (_groupsScroll.hasClients &&
        _groupsScroll.positions.length == 1 &&
        _groupsScroll.offset > 8) {
      return false;
    }
    final top = node.rect.top;
    for (final n in _col1Scope.traversalDescendants) {
      if (identical(n, node) || identical(n, _tabSearchFocusNode)) continue;
      if (!(n.context?.mounted ?? false)) continue;
      if (n.rect.top < top - 2) return false;
    }
    return true;
  }

  /// TV / computers: the magnifier as a small tab on the groups column's
  /// right edge, sticking out over the top of the section (owner on 1285:
  /// "outside of the groups column but attached to it sticking out a little
  /// bit"; floating inside the column it sat on What's New and the remote
  /// couldn't reach it). Drawn by the content area, so no row is covered;
  /// its focus belongs to the groups column (`parentNode`), so having it
  /// keeps the column open. Centred on the first group row, which Right
  /// reaches it from ([_groupsRight]). Down / Right = the content, as Right
  /// from a group; Left (and Back, [_handleBack]) = the first group; Up =
  /// the pill; OK / a tap = the search.
  Widget _tabSearchTab() {
    final label =
        _tab == 'Movies' ? tr('Search Movies') : tr('Search TV Shows');
    final h = _largeUi ? 44.0 : (_compactUi ? 32.0 : 38.0);
    return ListenableBuilder(
      listenable: Listenable.merge([_groupsScroll, _tabSearchFocusNode]),
      builder: (context, _) {
        final focused = _tabSearchFocusNode.hasFocus;
        final scrolled = _groupsScroll.hasClients &&
            _groupsScroll.positions.length == 1 &&
            _groupsScroll.offset > 8;
        final accent = Theme.of(context).colorScheme.primary;
        final radius = BorderRadius.horizontal(right: Radius.circular(h / 2));
        return Visibility(
          visible: focused || !scrolled,
          maintainState: true,
          maintainSize: true,
          maintainAnimation: true,
          child: Focus(
            focusNode: _tabSearchFocusNode,
            parentNode: _col1Scope,
            onKeyEvent: (node, event) {
              if (event is KeyUpEvent) return KeyEventResult.ignored;
              final key = event.logicalKey;
              // A held key stops here: only its first press moves.
              if (key == LogicalKeyboardKey.arrowDown ||
                  key == LogicalKeyboardKey.arrowRight) {
                if (event is KeyDownEvent) _enterBrowseColumn();
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.arrowLeft) {
                if (event is KeyDownEvent) _focusFirstGroupRow();
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.arrowUp) {
                if (event is KeyDownEvent && _topPill) _focusPill();
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.select ||
                  key == LogicalKeyboardKey.enter ||
                  key == LogicalKeyboardKey.numpadEnter ||
                  key == LogicalKeyboardKey.gameButtonA) {
                if (event is KeyDownEvent) _openTabSearch();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: Semantics(
              button: true,
              label: label,
              child: Tooltip(
                message: label,
                child: GestureDetector(
                  key: const ValueKey('tv-tab-search'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _openTabSearch,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: h + 10,
                    height: h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      color: focused
                          ? accent.withValues(alpha: 0.30)
                          : Colors.black.withValues(alpha: 0.62),
                      border: Border(
                        top: BorderSide(
                            color: focused ? accent : Colors.white24,
                            width: focused ? 2 : 1),
                        right: BorderSide(
                            color: focused ? accent : Colors.white24,
                            width: focused ? 2 : 1),
                        bottom: BorderSide(
                            color: focused ? accent : Colors.white24,
                            width: focused ? 2 : 1),
                      ),
                    ),
                    child: Icon(Icons.search,
                        size: h * 0.55,
                        color: focused ? Colors.white : Colors.white70),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The search field: a pill over the top of the content area. Down = the
  /// results; Left = the groups; Back (the page's) ends the search.
  Widget _tabSearchField() {
    final label =
        _tab == 'Movies' ? tr('Search Movies') : tr('Search TV Shows');
    return Padding(
      key: const ValueKey('tv-tab-search-field'),
      padding: EdgeInsets.fromLTRB(_compact ? 12 : 24, 10, 24, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) {
              if (event is KeyUpEvent || !_tabSearchFieldNode.hasFocus) {
                return KeyEventResult.ignored;
              }
              final key = event.logicalKey;
              if (TvTextFieldGate.isEditing(_tabSearchFieldNode)) {
                // An arrow here while typing: the TV keyboard closed on
                // Back without telling the app (the gate asks Android).
                // Never the rows' own moves: Down took the second row.
                if (key == LogicalKeyboardKey.arrowDown) {
                  if (event is KeyDownEvent) {
                    _tabSearchLanding = true;
                    _landOnTabResults(typing: true);
                  }
                  return KeyEventResult.handled;
                }
                return key == LogicalKeyboardKey.arrowUp
                    ? KeyEventResult.handled
                    : KeyEventResult.ignored;
              }
              // The viewer moves on by themselves.
              _tabSearchLanding = false;
              if (key == LogicalKeyboardKey.arrowDown) {
                if (event is KeyDownEvent) {
                  _tabSearchLanding = true;
                  _landOnTabResults();
                }
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.arrowUp) {
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.arrowLeft) {
                _moveColumnFocus(-1, 2);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: TvTextFieldGate(
              focusNode: _tabSearchFieldNode,
              onTypingEnded: _tabSearchClosed,
              builder: (context, readOnly) => TextField(
                controller: _tabSearchText,
                focusNode: _tabSearchFieldNode,
                readOnly: readOnly,
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 17, color: Colors.white),
                decoration: InputDecoration(
                  hintText: label,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.55),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Colors.white24)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2)),
                ),
                onChanged: _tabSearchTyped,
                onEditingComplete: _tabSearchEntered,
                onSubmitted: _tabSearchSubmitted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Results in a grid (hold OK > Show results in a grid) ---------------
  //
  // Owner, 2026-12-13: "when I use the movie or series floating search.
  // Holding OK on the result show also show : show results in grid layout".

  /// Remembered per viewer, one choice for Movies, one for TV Shows.
  bool get _tabGrid =>
      context.read<StorageService>().getTabSearchGrid(movies: _tab == 'Movies');

  /// The grid is what the section shows now.
  bool get _tabGridShown =>
      _tabSearchOpen &&
      _tabSearchHere &&
      _tabQuery.isNotEmpty &&
      (_tabResults?.isNotEmpty ?? false) &&
      _tabGrid;

  final _tabGridScroll = ScrollController();

  /// The results' cards by place in [_tabResults]; each row's first has its
  /// row's own. The same node in both layouts: the remote never leaves the
  /// title when they switch (a lost focus goes to the search field).
  final Map<int, FocusNode> _tabResultNodes = {};
  FocusNode _tabResultNode(int i) => i % _tabResultsPerRow == 0
      ? _firstPosterFocusNodeForGroup(
          '', _tabResultsRowTitle(i ~/ _tabResultsPerRow))
      : _tabResultNodes[i] ??= FocusNode(debugLabel: 'tv-tab-result-$i');

  /// The grid's columns (set each build) and the card last used in it.
  int _tabGridColumns = 1;

  /// Its cards' size against the rows' (a phone: a little smaller when that
  /// fits one more column; set each build).
  double _tabGridScale = 1;
  int _tabGridAt = 0;

  double get _tabGridLineHeight =>
      _browseCardHeight * _tabGridScale +
      2 * _posterFocusPad +
      PosterCard.extraGap.clamp(0, 30);

  /// Scrolls line [line] wholly into view, no further (a jump: an unbuilt
  /// line is there the next frame).
  void _showTabGridLine(int line) {
    if (!_tabGridScroll.hasClients) return;
    final position = _tabGridScroll.position;
    if (!position.hasViewportDimension) return;
    final top = line * _tabGridLineHeight;
    final bottom = top + _tabGridLineHeight;
    final to = top < position.pixels || _tabGridLineHeight > position.viewportDimension
        ? top
        : bottom > position.pixels + position.viewportDimension
            ? bottom - position.viewportDimension
            : position.pixels;
    if (to != position.pixels) {
      _tabGridScroll.jumpTo(to);
    }
  }

  /// The remote on result [i], in the layout shown now.
  void _focusTabResult(int i) {
    final count = _tabResults?.length ?? 0;
    if (count == 0) return;
    final at = i.clamp(0, count - 1);
    if (_tabGridShown) {
      _showTabGridLine(at ~/ _tabGridColumns);
      final node = _tabResultNode(at);
      if (_focusNodeBuilt(node)) {
        ++_browseFocusRequest;
        node.requestFocus();
        return;
      }
      _focusBrowseWhenBuilt(node, fallbackToGroups: false, beforeTry: () {
        _showTabGridLine(at ~/ _tabGridColumns);
        return true;
      });
      return;
    }
    final row = at ~/ _tabResultsPerRow, column = at % _tabResultsPerRow;
    final rowTitle = _tabResultsRowTitle(row);
    bool show() {
      if (_browseScrollController.hasClients) {
        _browseScrollController.jumpTo((row * _categoryRowHeight)
            .clamp(0, _browseScrollController.position.maxScrollExtent));
      }
      final strip = _rowStrip(_keyForGroup('', rowTitle));
      if (strip == null) return false;
      strip.jumpTo((column * (_browsePosterWidth + PosterCard.gap))
          .clamp(strip.minScrollExtent, strip.maxScrollExtent));
      return true;
    }

    show();
    _focusBrowseWhenBuilt(_tabResultNode(at),
        fallbackToGroups: false, beforeTry: show);
  }

  /// Hold OK on result [i] > Show results in a grid / in rows: the remote
  /// stays on that title.
  void _switchTabResults(int i) {
    final movies = _tab == 'Movies';
    final grid = !_tabGrid;
    debugPrint('TabSearch: results in ${grid ? 'a grid' : 'rows'}');
    unawaited(context
        .read<StorageService>()
        .setTabSearchGrid(grid, movies: movies));
    setState(() => _tabGridAt = i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusTabResult(i);
    });
  }

  /// The grid's remote, explicit (CLAUDE.md §10). Up from the top line =
  /// the search field, Left from the first column = the groups (a held Left
  /// stops there), Right from a line's end = the next line, as in Expand
  /// catalog. CH+ / CH- (page keys, rewind / fast forward) = a screenful.
  KeyEventResult _onTabGridKey(KeyEvent event, int i, int count) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final columns = _tabGridColumns;
    final key = event.logicalKey;
    void go(int to) => _focusTabResult(to);
    if (key == LogicalKeyboardKey.arrowUp) {
      if (i >= columns) {
        go(i - columns);
      } else if (event is KeyDownEvent &&
          _focusNodeBuilt(_tabSearchFieldNode)) {
        _tabSearchFieldNode.requestFocus();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      // A shorter last line: its last title.
      if (i ~/ columns < (count - 1) ~/ columns) {
        go(math.min(i + columns, count - 1));
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (i + 1 < count) go(i + 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (i % columns != 0) {
        go(i - 1);
      } else if (event is KeyDownEvent) {
        _moveColumnFocus(-1, 2);
      }
      return KeyEventResult.handled;
    }
    final down = key == LogicalKeyboardKey.channelDown ||
        key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.mediaFastForward;
    final up = key == LogicalKeyboardKey.channelUp ||
        key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.mediaRewind;
    if (!down && !up) return KeyEventResult.ignored;
    final lines = _tabGridScroll.hasClients
        ? math.max(
            1,
            (_tabGridScroll.position.viewportDimension / _tabGridLineHeight)
                .floor())
        : 1;
    final last = (count - 1) ~/ columns;
    final line = (i ~/ columns + (down ? lines : -lines)).clamp(0, last);
    go(math.min(line * columns + i % columns, count - 1));
    return KeyEventResult.handled;
  }

  /// As many posters a line as fit, no banner over them: one line of
  /// titles was all that fitted under it on a 960 x 540 box.
  Widget _buildTabResultsGrid(PlaylistManager playlist, List<Object> found) {
    final count = found.length;
    return LayoutBuilder(builder: (context, box) {
      const side = 6.0;
      final width = box.maxWidth - 2 * side;
      final fit = width / (_browsePosterWidth + PosterCard.gap);
      // A 390 px wide phone missed its third column by a few pixels; it
      // holds two wide cards a line, a little smaller.
      final columns = (fit + (_compact ? 0.2 : 0))
          .floor()
          .clamp(_compact && _wideBrowseCards ? 2 : 1, 1000);
      _tabGridScale = math.min(
          1, (width / columns - PosterCard.gap) / _browsePosterWidth);
      // Turned phone, other poster size: the title last used stays in view.
      if (columns != _tabGridColumns) {
        _tabGridColumns = columns;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _tabGridShown) _showTabGridLine(_tabGridAt ~/ columns);
        });
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _categoryRowHeaderHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SectionLabel(_tabResultsCount(count),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              key: const ValueKey('tv-tab-search-grid'),
              controller: _tabGridScroll,
              padding: const EdgeInsets.symmetric(horizontal: side),
              itemExtent: _tabGridLineHeight,
              itemCount: (count + columns - 1) ~/ columns,
              itemBuilder: (context, line) => Padding(
                padding: const EdgeInsets.symmetric(vertical: _posterFocusPad),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = line * columns;
                        i < math.min((line + 1) * columns, count);
                        i++)
                      SizedBox(
                        width: width / columns,
                        child: Center(
                          heightFactor: 1,
                          child: Focus(
                            canRequestFocus: false,
                            skipTraversal: true,
                            onKeyEvent: (_, event) =>
                                _onTabGridKey(event, i, count),
                            child: _tabResultCard(playlist, found[i], i,
                                node: _tabResultNode(i), onFocused: () {
                              _tabGridAt = i;
                              if (!_compact) _showTabGridLine(i ~/ columns);
                            }, grid: true),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  String _tabResultsCount(int n) => _tab == 'Movies'
      ? tr('{n} movies', {'n': '$n'})
      : tr('{n} shows', {'n': '$n'});

  /// Result [i]'s card, in a row or in the [grid] (no banner there: a tap
  /// on a touch screen opens the title at once, as in Expand catalog).
  Widget _tabResultCard(PlaylistManager playlist, Object item, int i,
      {required FocusNode node,
      required VoidCallback onFocused,
      required bool grid}) {
    final movies = _tab == 'Movies';
    final scale = grid ? _tabGridScale : 1.0;
    final rowTitle = _tabResultsRowTitle(i ~/ _tabResultsPerRow);
    if (item is XtreamSeries) {
      final s = item;
      return PosterCard(
        title: s.name,
        imageUrl: s.coverUrl,
        rating: s.rating,
        cardWidth: _browsePosterWidth * scale,
        cardPosterHeight: _browsePosterHeight * scale,
        wideStyle: _wideBrowseCards,
        backdropUrl: s.anyBackdropUrl,
        artKey: s.id,
        loadBackdrop: _seriesBackdropLoader(s),
        tapToPreview: !grid && _touchPreview,
        focusNode: node,
        isFavorite: playlist.isSeriesFavorited(s.id),
        onToggleFavorite: () => _holdSeries(s, searchResult: i),
        onTap: () => _openSeries(s, groupPlaylistId: '', groupTitle: rowTitle),
        onFocusGained: () {
          if (!grid) {
            _updateBrowseFocus(
              playlist: playlist,
              id: s.id,
              title: s.name,
              imageUrl: s.coverUrl,
              backdropUrl: s.anyBackdropUrl,
              backdropOf: () => s.anyBackdropUrl,
              fetchDescription: () => playlist.getHeroSeriesDescription(s),
            );
          }
          onFocused();
        },
      );
    }
    final c = item as Channel;
    final storage = context.read<StorageService>();
    return PosterCard(
      title: c.name,
      imageUrl: c.logoUrl,
      rating: c.rating,
      watched: storage.isFullyWatched(c.id),
      progressFraction: storage.getWatchedFraction(c.id),
      cardWidth: _browsePosterWidth * scale,
      cardPosterHeight: _browsePosterHeight * scale,
      wideStyle: _wideBrowseCards,
      backdropUrl: c.anyBackdropUrl,
      artKey: c.id,
      loadBackdrop: movies ? _movieBackdropLoader(c) : null,
      tapToPreview: !grid && _touchPreview,
      focusNode: node,
      isFavorite: c.isFavorite,
      onToggleFavorite: () => _holdMovie(c, searchResult: i),
      onTap: () => _openMovie(c, groupPlaylistId: '', groupTitle: rowTitle),
      onFocusGained: () {
        if (!grid) {
          _updateBrowseFocus(
            playlist: playlist,
            id: c.id,
            title: c.name,
            imageUrl: c.logoUrl,
            backdropUrl: c.anyBackdropUrl,
            backdropOf: movies ? () => c.anyBackdropUrl : null,
            fetchDescription: movies
                ? () => playlist.getHeroVodDescription(c)
                : () => Future.value(null),
          );
        }
        onFocused();
      },
    );
  }

  /// The results in place of the slideshow / rows: the same cards, hold
  /// menus and title pages as the tab's rows, [_tabResultsPerRow] a row,
  /// the count over the first.
  Widget _buildTabSearchResults(PlaylistManager playlist) {
    final found = _tabResults;
    final movies = _tab == 'Movies';
    _browseRowKeys = [];
    if (found == null) {
      return _buildBrowseScaffold(rows: const [], emptyText: tr('Searching…'));
    }
    if (found.isEmpty) {
      return _buildBrowseScaffold(
          rows: const [],
          emptyText: movies
              ? tr('No movies match this search.')
              : tr('No shows match this search.'));
    }
    if (_tabGrid) return _buildTabResultsGrid(playlist, found);
    final rows = <Widget>[];
    for (var i = 0; i * _tabResultsPerRow < found.length; i++) {
      final chunk = found
          .skip(i * _tabResultsPerRow)
          .take(_tabResultsPerRow)
          .toList();
      final rowTitle = _tabResultsRowTitle(i);
      final rowKey = _keyForGroup('', rowTitle);
      final rowIndex = i;
      _browseRowKeys.add((playlistId: '', title: rowTitle));
      void focused() {
        _ensureRowVisible(rowKey);
        _setFocusedBrowseRow(rowIndex);
      }

      rows.add(KeyedSubtree(
        key: rowKey,
        child: _CategoryRow<Object>(
          title: i > 0 ? '' : _tabResultsCount(found.length),
          items: chunk,
          itemBuilder: (item, index) => _tabResultCard(
              playlist, item, rowIndex * _tabResultsPerRow + index,
              node: _tabResultNode(rowIndex * _tabResultsPerRow + index),
              onFocused: focused,
              grid: false),
        ),
      ));
    }
    return _buildBrowseScaffold(rows: rows);
  }

  /// Re-syncs every enabled playlist — Xtream ones via a full catalog
  /// sync (one confirm covers all of them), M3U ones via a plain re-fetch
  /// of their flat list.
  Future<void> _refreshPlaylist(BuildContext context) async {
    final playlist = context.read<PlaylistManager>();
    if (playlist.profiles.isEmpty) return;

    if (playlist.profiles.any((p) => p.enabled && p.isXtream)) {
      // Shared with Settings > Clear Cache — see its doc comment for why
      // this needed to become a reusable helper rather than living here.
      final didSync = await confirmAndRunFullCatalogSync(context, playlist,
          beforeRun: _parkLiveChannel);
      if (didSync && mounted) _showUpdateToast();
    }

    final m3uProfiles =
        playlist.profiles.where((p) => p.enabled && !p.isXtream).toList();
    if (m3uProfiles.isEmpty || !context.mounted) return;

    // M3U mode: no per-category concept to re-sync, just a plain re-fetch
    // of the flat list — still confirms first since a stray remote press
    // on this menu entry shouldn't kick off a re-fetch unintentionally.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Update content now?')),
        content:
            Text(tr('Re-checks your M3U playlist URL(s) for new content.')),
        actions: [
          ModeButton(
              label: tr('Cancel'),
              selected: false,
              onTap: () => Navigator.of(context).pop(false)),
          ModeButton(
              label: tr('Update'),
              selected: false,
              onTap: () => Navigator.of(context).pop(true)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final epg = guideServiceOf(context);
    // Nothing to watch behind the progress screen: the channel's decoder,
    // network and CPU go to the update (a 1.28M-entry list is processed
    // on the box itself). The resume pill brings it back afterwards.
    await _parkLiveChannel();
    if (!context.mounted) return;
    // The same progress screen as an Xtream update (it only showed a small
    // "Updating..." before, for a download and store that can take minutes).
    await runBehindProgressPage(
      Navigator.of(context),
      () async {
        for (final profile in m3uProfiles) {
          await playlist.loadPlaylist(profile.id);
        }
      }(),
      (_) => PopScope(
        canPop: false,
        child: Scaffold(
            backgroundColor: Colors.black,
            body: CatalogSyncBody(playlist: playlist)),
      ),
    );
    refreshGuideAfterContentUpdate(epg);
  }

  /// The sidebar's bottom row: a normal, full exit (the activity finishes,
  /// the next launch starts cold). It used to be "Disable and exit": it
  /// disabled every playlist first to free the provider login for another
  /// device; owner (2026-11-05): a plain exit instead, and Back > Exit is
  /// the warm one ([AppExit]).
  void _fullExit() => unawaited(AppExit.full());

  bool _exitPromptOpen = false;

  /// Back from the tabs column leaves the app ([AppExit.back]): on Android
  /// at once with a warm exit, like the remote's Home key, so opening
  /// VesperTV again is instant (owner, 2026-11-05 / 2026-11-08). A computer
  /// still asks "Are you sure?" first (Esc would close the window); Stay is
  /// focused there so a stray extra press can't close it by accident.
  Future<void> _confirmExit() async {
    if (_exitPromptOpen || (_returnBackGuard?.isActive ?? false)) return;
    if (ProfileGate.backToSelector()) return;
    _exitPromptOpen = true;
    try {
      await AppExit.back(() async {
        final exit = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title:
                Text(tr('Exit {appName}?', {'appName': AppConstants.appName})),
            content: Text(tr('Are you sure you want to exit {appName}?',
                {'appName': AppConstants.appName})),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(tr('Exit')),
              ),
              TextButton(
                autofocus: true,
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(tr('Stay')),
              ),
            ],
          ),
        );
        return exit == true && mounted;
      });
    } finally {
      _exitPromptOpen = false;
    }
  }

  /// Hold Select on the History row: clears the live channel History only
  /// (Settings > General also clears recent searches). Cancel is focused
  /// first so a stray Select can't wipe anything.
  Future<void> _confirmClearChannelHistory() async {
    final ok = await showGlassMenu<bool>(
      context: context,
      // SwallowHeldActivate: the still-held Select's repeats otherwise hit
      // the autofocused Cancel and close this before it's ever seen.
      builder: (dialogContext) => SwallowHeldActivate(
          child: GlassMenuDialog(
        title: Text(tr('Delete watched history?')),
        content: Text(tr('Removes the History list of live channels.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr('Delete')),
          ),
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('Cancel')),
          ),
        ],
      )),
    );
    if (ok != true || !mounted) return;
    await context.read<PlaybackService>().clearRecentlyPlayed(live: true);
    if (!mounted) return;
    setState(() => _historySnapshot = null);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(tr('Watched history deleted.'))));
  }

  /// Hold Select on this tab's Favourites row: empty this tab's Favourites
  /// (starred items + favourited groups) after a confirm.
  Future<void> _confirmClearFavorites() async {
    final tab = _tab;
    final ok = await showGlassMenu<bool>(
      context: context,
      // Opened by a hold: see _confirmClearChannelHistory.
      builder: (dialogContext) => SwallowHeldActivate(
          child: GlassMenuDialog(
        title: Text(tr('Clear favourites?')),
        content: Text(tr(
            'Removes every starred item and favourite group from this tab\'s Favourites.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr('Clear')),
          ),
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('Cancel')),
          ),
        ],
      )),
    );
    if (ok != true || !mounted) return;
    final playlist = context.read<PlaylistManager>();
    final groups = switch (tab) {
      'Movies' => playlist.vodGroups,
      'TV Shows' => playlist.seriesGroups,
      _ => playlist.tvGroups,
    }
        .where((g) => playlist.isGroupFavorited(g.playlistId, g.title))
        .map((g) => (playlistId: g.playlistId, title: g.title))
        .toList();
    await playlist.clearFavorites(tab, groups);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(tr('Favourites cleared.'))));
  }

  // --- Movies / TV Shows: History and All (owner, 2026-12-11) -------------

  BrowseHistoryKind get _historyKind =>
      _tab == 'Movies' ? BrowseHistoryKind.movies : BrowseHistoryKind.shows;

  /// The History row: the tab's watched titles in place of the rows.
  void _openBrowseHistory() {
    _endTabSearch();
    setState(() {
      _showHistory = true;
      _showFavorites = false;
      _showWhatsNew = false;
      _browseHistory = null;
      if (_compact) _phonePage = 2;
    });
    unawaited(_loadBrowseHistory());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollBrowseToTop();
    });
  }

  Future<void> _loadBrowseHistory() async {
    final run = ++_browseHistoryRun;
    final tab = _tab;
    final entries = await loadBrowseHistory(context.read<PlaylistManager>(),
        context.read<PlaybackService>().recentlyPlayed, _historyKind);
    if (!mounted || run != _browseHistoryRun || tab != _tab || !_showHistory) {
      return;
    }
    debugPrint('BrowseHistory: $tab ${entries.length} title(s)');
    setState(() => _browseHistory = entries);
  }

  /// Hold OK on the History row: Delete watched history… for this tab's
  /// titles (Movies or TV Shows), after a confirm. They leave History and
  /// Continue Watching; where each was left stays, as with Remove from
  /// watch history on one card.
  Future<void> _browseHistoryMenu() async {
    final kind = _historyKind;
    final ok = await showGlassMenu<bool>(
      context: context,
      // Opened by a hold: see _confirmClearChannelHistory.
      builder: (dialogContext) => SwallowHeldActivate(
          child: GlassMenuDialog(
        title: Text(tr('Delete watched history?')),
        content: Text(tr(
            "Removes this tab's titles from History and Continue Watching. Where you stopped in each is kept.")),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr('Delete')),
          ),
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('Cancel')),
          ),
        ],
      )),
    );
    if (ok != true || !mounted) return;
    await context
        .read<PlaybackService>()
        .removeTitlesFromHistory((c) => browseHistoryKindOf(c) == kind);
    if (!mounted) return;
    if (_showHistory) setState(() => _browseHistory = const []);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(tr('Watched history deleted.'))));
  }

  /// Pseudo-group title of the History row in [_browseRowKeys].
  static const _historyRowTitle = '__browse_history__';

  /// The History view of Movies / TV Shows: one row of the watched titles,
  /// newest first (partly watched with their progress, finished ones
  /// marked). A show is one card that opens its page, as in Continue
  /// Watching. Hold OK: Remove from watch history first.
  Widget _buildHistoryBrowse(PlaylistManager playlist) {
    final entries = _browseHistory;
    final storage = context.read<StorageService>();
    final rowKey = _keyForGroup('', _historyRowTitle);
    _browseRowKeys = [
      if (entries != null && entries.isNotEmpty)
        (playlistId: '', title: _historyRowTitle),
    ];
    if (entries == null) {
      return _buildBrowseScaffold(rows: const [], emptyText: tr('Loading...'));
    }
    final row = KeyedSubtree(
      key: rowKey,
      child: _CategoryRow<BrowseHistoryEntry>(
        title: tr('History'),
        items: entries,
        itemBuilder: (e, index) {
          final c = e.channel;
          final show = e.show;
          final title = show?.name ?? c.name;
          final imageUrl = show == null
              ? c.logoUrl
              : (show.posterUrl ?? show.coverUrl ?? c.seriesCoverUrl);
          return PosterCard(
            title: title,
            imageUrl: imageUrl,
            rating: show?.rating ?? c.rating,
            watched: storage.isFullyWatched(c.id),
            progressFraction: storage.getWatchedFraction(c.id),
            cardWidth: _browsePosterWidth,
            cardPosterHeight: _browsePosterHeight,
            wideStyle: _wideBrowseCards,
            backdropUrl: show == null ? c.anyBackdropUrl : show.anyBackdropUrl,
            artKey: show?.id ?? c.id,
            loadBackdrop: show == null && c.rawId.startsWith('xt_vod_')
                ? _movieBackdropLoader(c)
                : null,
            tapToPreview: _touchPreview,
            focusNode: index == 0
                ? _firstPosterFocusNodeForGroup('', _historyRowTitle)
                : null,
            onToggleFavorite: () => show != null
                ? _holdSeries(show, resume: c, details: true, inHistory: true)
                : _holdMovie(c,
                    details: _historyKind == BrowseHistoryKind.movies,
                    inHistory: true),
            onTap: () => show != null
                ? _openSeries(show)
                : _historyKind == BrowseHistoryKind.movies
                    ? _openMovie(c)
                    : _selectChannel(c),
            onFocusGained: () {
              _updateBrowseFocus(
                playlist: playlist,
                id: show?.id ?? c.id,
                title: title,
                imageUrl: imageUrl,
                backdropUrl:
                    show == null ? c.anyBackdropUrl : show.anyBackdropUrl,
                backdropOf: () =>
                    show == null ? c.anyBackdropUrl : show.anyBackdropUrl,
                fetchDescription: () => show != null
                    ? playlist.getHeroSeriesDescription(show)
                    : playlist.getHeroVodDescription(c),
              );
              _ensureRowVisible(rowKey);
              _setFocusedBrowseRow(0);
            },
          );
        },
      ),
    );
    return _buildBrowseScaffold(
      rows: [if (entries.isNotEmpty) row],
      emptyText: entries.isEmpty ? tr('Nothing watched yet.') : null,
    );
  }

  /// All in the groups column: the tab's rows from the top, or with Settings
  /// > Appearance > Movies & TV Shows > Open groups as expanded catalog, the
  /// whole tab as one catalog ([_expandAll]).
  void _openAll() {
    _endTabSearch();
    if (context.read<AppPreferences>().expandedBrowse &&
        context.read<PlaylistManager>().hasCatalogDb) {
      _expandAll();
      return;
    }
    _leaveWhatsNewThen(_scrollBrowseToTop);
  }

  /// Hold OK on All: Expand catalog (the hold menu a group has).
  Future<void> _allMenu() async {
    // Expand catalog reads the catalog database; New group… doesn't.
    final expand = context.read<PlaylistManager>().hasCatalogDb;
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          maxWidth: 280,
          title: Text(tr('All'), maxLines: 1, overflow: TextOverflow.ellipsis),
          children: [
            if (expand)
              TvDialogOption(
                autofocus: true,
                onPressed: () => Navigator.of(context).pop('expand'),
                child: Text(tr('Expand catalog')),
              ),
            TvDialogOption(
              autofocus: !expand,
              onPressed: () => Navigator.of(context).pop('new_vod_group'),
              child: Text(tr('New group…')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Cancel')),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'new_vod_group') return _createMyVodGroup();
    if (choice != 'expand') return;
    _expandAll();
  }

  /// Movies / TV Shows: hold OK on All or a category > New group…: an empty
  /// own group of this tab's kind, made by hand (no `auto`).
  Future<void> _createMyVodGroup() async {
    final name = await askGroupName(context);
    if (name == null || !mounted) return;
    final title =
        await context.read<PlaylistManager>().createVodGroup(_vodKind, name);
    if (!mounted) return;
    setState(() => _focusGroupKeyOnBuild = _groupKey(_myVodGroupsId, title));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(
          '{group} created. Hold OK on a movie or show > Add to group… to add titles.',
          {'group': title})),
      duration: const Duration(seconds: 4),
    ));
  }

  /// Every title of the tab, across the playlists and groups it shows (a
  /// group hidden or locked, a playlist off for this profile or hidden on
  /// this tab: left out), as the Expand catalog grid, read from the catalog
  /// database a page at a time (`GroupCatalogScreen.all`).
  void _expandAll() {
    final playlist = context.read<PlaylistManager>();
    final movies = _tab == 'Movies';
    final category = movies ? 'vod' : 'series';
    final groups = <String, List<String>>{};
    for (final g in _withoutHiddenPlaylists(
        (movies ? playlist.vodGroups : playlist.seriesGroups)
            .where((g) => !g.isHidden),
        category)) {
      (groups[g.playlistId] ??= []).add(g.title);
    }
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => GroupCatalogScreen.all(
                category: category,
                title:
                    '${tr('All')}  ·  ${movies ? tr('Movies') : tr('TV Shows')}',
                groups: groups)))
        .then((_) {
      if (!mounted) return;
      setState(() => _focusDepth = 1);
      _col1Scope.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focusNodeBuilt(_allRowFocusNode)) {
          _allRowFocusNode.requestFocus();
        }
      });
    });
  }

  /// A window can't be minimized while it's *in* `fullScreen` mode at all
  /// — confirmed directly: a bare `windowManager.minimize()` call did
  /// nothing. Exiting fullscreen first is what actually makes the
  /// minimize take effect; `main.dart`'s own `onWindowRestore` listener
  /// is what re-enters fullscreen once the window comes back (clicking
  /// the taskbar icon), not anything tied to this specific screen.
  Future<void> _minimizeWindow() async {
    await windowManager.setFullScreen(false);
    await windowManager.minimize();
  }

  void _showUpdateToast() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(tr('Content updated')),
          duration: const Duration(seconds: 2)),
    );
  }

  Widget? _lastBuilt;

  /// Fully hidden under an opaque page (Home, a player, Sports...: the
  /// overlay turns tickers off for it), the screen keeps its last build
  /// instead of rebuilding for every catalog/guide/playback change behind
  /// that page; it rebuilds once when shown again (the TickerMode
  /// dependency). 32 hidden rebuilds in 10 s while the owner was on Home
  /// (LOG-W8R8UJ, the Movies preload notifying). See-through menus over it
  /// leave tickers on, so it still updates under those.
  /// The TV tab rebuilds for a [PlaylistManager] change only when its live
  /// view changed ([PlaylistManager.liveViewSignature]); the browse tabs
  /// for any change, as before (a `context.watch` rebuilt the whole screen
  /// on every Movies / TV Shows warm-up step: 6-10 times in 10 s,
  /// 300-850 ms each on the Homatics, owner 2026-11-18).
  PlaylistManager? _playlistListened;
  int? _liveViewSeen;

  void _listenPlaylist() {
    final p = context.read<PlaylistManager>();
    if (identical(p, _playlistListened)) return;
    _playlistListened?.removeListener(_onPlaylistChanged);
    _playlistListened = p..addListener(_onPlaylistChanged);
    _liveViewSeen = null;
  }

  void _onPlaylistChanged() {
    if (!mounted) return;
    final p = _playlistListened;
    if (p != null && _tab == 'TV') {
      final seen = p.liveViewSignature();
      if (seen == _liveViewSeen) return;
      _liveViewSeen = seen;
    } else {
      _liveViewSeen = null;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    _listenPlaylist();
    final hidden = !TickerMode.valuesOf(context).enabled;
    final last = _lastBuilt;
    if (hidden && last != null) return last;
    final sw = Stopwatch()..start();
    // OLED black (utils/oled_black.dart): pure black page, rows without a
    // box until the remote is on them. Always mounted: the flag only
    // notifies the rows, nothing moves.
    final prefs = context.watch<AppPreferences>();
    // Frost theme (utils/frost_look.dart): never with OLED black (pure
    // black wins). A portrait phone too since 2026-12-17 (owner: "Yes same
    // thing frost over the selected home wallpaper"): its groups / guide /
    // list pages sit on the same glass panels (_phoneFrostPage), nothing
    // baked (_frostBake is off on _compact).
    _frost = prefs.frostTheme && !prefs.oledBlack;
    // Deep blue (utils/deep_blue.dart): the original look on a night sky,
    // never with Frost or OLED black.
    _deepBlue = prefs.deepBlueOn;
    // The glass images made now, the first frame, not on a remote press.
    if (_frost && !_frostWarmed) {
      _frostWarmed = true;
      FrostGlass.warm(context);
    }
    final built = TimedSubtree('home',
        child: OledBlack(
            on: prefs.oledBlack,
            child: DeepBlue(
              on: _deepBlue,
              child: FrostScope(
                on: _frost,
                child: FrostBakeScope(
                    bake: _frostBake,
                    child: PerfDiagnostics.timedSync(
                        'homeBuild', () => _build(context)))),
            )));
    PerfDiagnostics.part('homeMake', sw.elapsedMicroseconds);
    _lastBuilt = built;
    if (isAppleTv) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reportAppleTvRoot());
    }
    return built;
  }

  /// Apple TV: the remote's place on On Demand's sub-pill when last reported.
  bool _lastOnSubPill = false;

  /// Apple TV: focus moved. Onto On Demand's sub-pill (depth 0, no rebuild) Menu
  /// must come to the app as Back (back to On Demand), not leave it: the native
  /// side decides before Flutter sees the press, so it's told now.
  void _appleTvFocusMoved() {
    if (!mounted) return;
    final onSub = _onSubPill;
    if (onSub == _lastOnSubPill) return;
    _lastOnSubPill = onSub;
    _reportAppleTvRoot();
  }

  /// Apple TV: whether the Siri Remote's Menu should leave the app now, the
  /// way Back would from here ([_backToSportsOrExit]); AppleTvMenu.
  void _reportAppleTvRoot() {
    if (!mounted) return;
    AppleTvMenu.setAtRoot(ModalRoute.of(context)?.isCurrent == true &&
        TickerMode.valuesOf(context).enabled &&
        !_compact &&
        _focusDepth == 0 &&
        // On Demand's sub-pill is depth 0 too, but Back goes to it first.
        !_onSubPill &&
        _movingChannel == null &&
        _movingGroupKey == null &&
        // Moving a tab: Menu comes to the app as Back and ends the move.
        _movingTab == null &&
        !(context.read<AppPreferences>().sportsMode &&
            Navigator.of(context).canPop()) &&
        !ProfileGate.wouldReturnToSelector &&
        // Ask before exiting: Menu comes to the app as Back, which arms a
        // second Menu with a hint (AppExit.back).
        !AppExit.askFirst());
  }

  Widget _build(BuildContext context) {
    PerfDiagnostics.homeBuilds++;
    // Listened to in [_onPlaylistChanged], not watched (see there).
    final playlist = context.read<PlaylistManager>();
    final epg = context.watch<EpgService>();
    final prefs = context.watch<AppPreferences>();
    final screen = MediaQuery.sizeOf(context);
    _compact = screen.width < 600 && screen.height > screen.width;
    _frostedPill = _compact && FrostedTabBar.on(prefs);
    _shortScreen = _isShortPhoneScreen(context);
    // Read by the browse size getters (top-level, like their Windows
    // scale). A portrait phone draws its wide cards a little smaller
    // ([_phoneWideCardFit]); it kept posters until 2026-12-18.
    _wideBrowseCards = prefs.wideCards;
    _wideBrowseFit = _compact ? _phoneWideCardFit : 1.0;
    _compactUi = prefs.compactUi;
    _largeUi = prefs.largeUi;
    _logosOnly = prefs.guideLogosOnly;
    _columnLineColor =
        columnLineColorOf(prefs.columnLines, Theme.of(context).colorScheme);
    _guideTextColor =
        guideTextColorOf(prefs.guideTextColor, Theme.of(context).colorScheme);
    // Turning the phone to portrait lands on the content page (what was
    // on the right in landscape); Back then walks to groups and tabs.
    // Home has no content page: it is the second one (owner, 2026-11-13:
    // turning the phone to portrait on Home showed an empty page).
    if (!_compact) _phonePage = 2;
    if (_tab == 'Home' && _phonePage == 2) _phonePage = 1;

    // Streaming-app convention: always dark on the TV screen, regardless of
    // the phone's light/dark setting, but still keyed off the user's chosen
    // cyberpunk palette so Settings > Theme actually drives this screen and
    // not just the Settings menu itself. Goes through the same shared
    // buildPaletteColorScheme every other palette-aware screen uses (see
    // its own doc comment) rather than reimplementing the seeding/override
    // here a second time — this screen (top bar, sidebar, live list) is
    // exactly the surface a second copy would silently diverge from.
    final darkScheme = buildPaletteColorScheme(prefs.palette, Brightness.dark);

    final isBrowseTab = _isBrowseTab(_tab);
    // Only meaningful on the Live TV/Favorites side (the browse tabs have
    // their own poster grid and no concept of this setting) — see
    // _buildLiveRegion for where it actually swaps the content, and the
    // Left/Right binding override just below for why the depth-2 column's
    // own key handling needs to know about it too.
    final showTimelineGuide = _tab == 'TV' && prefs.guideViewMode == 'timeline';
    final groupsHeld = _groupsHeldOpen;
    final playbackState = context.watch<PlaybackService>();
    final playing = playbackState.currentChannel;
    // A catch-up programme shows where live does (it is that channel).
    final liveChannel =
        playing != null && (playing.isLive || playbackState.catchup != null)
            ? playing
            : null;
    // Only the phone layout has that preview (it sets its own state).
    if (!_compact) _syncPreviewHint(false);
    _fullVideo = _tab == 'TV' &&
        showTimelineGuide &&
        prefs.guideFullVideo &&
        !_compact &&
        // Also with nothing playing (owner's choice): the layout stays put
        // over a dark background instead of jumping when a channel starts.
        // Presentation follows Flutter's platform, so Android widget tests
        // can exercise the same hidden-column layout as a real foldable.
        !isDesktopTarget;
    if (_showWhatsNew && prefs.hideWhatsNew) _showWhatsNew = false;
    if (_showHistory && prefs.hideBrowseHistory) _showHistory = false;
    _fullArt = isBrowseTab && _showWhatsNew && !_compact;
    // Frost: the backdrop + the still panels baked into one picture, made
    // again whenever one of these moves them (or the look changes); over
    // video or the What's New art nothing is baked, things move behind.
    _frostBake.update(
      enabled: _frost && !_fullVideo && !_fullArt && !_compact,
      signature: (
        screen,
        MediaQuery.devicePixelRatioOf(context),
        _tab,
        _focusDepth,
        groupsHeld,
        _topPill,
        prefs.topPillSlides,
        showTimelineGuide,
        _timelineFilterActive,
        _compactUi,
        _largeUi,
        _shortScreen,
        prefs.palette,
        prefs.refinedFinish,
        prefs.storage.getActiveViewerId(),
      ),
    );

    return Theme(
      data: RefinedFinish.apply(
          ThemeData(colorScheme: darkScheme, useMaterial3: true),
          prefs.refinedFinish,
          quiet: prefs.quietFocus),
      // Back walks out one column at a time — content -> groups -> tabs —
      // and only exits the app from the tabs column (it used to exit
      // straight from anywhere, including deep inside the guide).
      child: PopScope(
        // Never pops on its own: Back from the tabs column goes through
        // _confirmExit (a warm exit on Android, a prompt on a computer).
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              // Same bright, saturated two-color diagonal used across every
              // Settings screen (see SettingsGradientBackground's doc
              // comment) — was a muted 3-stop alpha-blend-onto-black here,
              // which read as "still basically black/grey" next to the
              // Settings redesign. Reusing the shared widget instead of a
              // second copy of the same gradient math keeps both screens in
              // sync automatically if the recipe ever changes again.
              Positioned.fill(
                  child: RepaintBoundary(
                      // Frost over full-screen video: nothing, the video's
                      // black box covers the whole screen (the glow was a
                      // full-screen picture drawn every frame for nothing).
                      child: _frost
                          ? (_fullVideo
                              ? const SizedBox.expand()
                              : FrostBakedBackdrop(
                                  bake: _frostBake,
                                  primary: prefs.palette.primary,
                                  secondary: prefs.palette.secondary))
                          // Deep blue: the night sky; none under the
                          // full-video guide (the video is the background).
                          : _deepBlue
                              ? (_fullVideo
                                  ? const SizedBox.expand()
                                  : const DeepBlueBackdrop())
                              : const SettingsGradientBackground())),
              if (_fullVideo)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black,
                    // The whole screen: the player's own badges, not these.
                    child: _buildTimelinePreviewBox(liveChannel, badges: false),
                  ),
                ),
              if (_fullArt)
                Positioned.fill(
                  child: ValueListenableBuilder<_WhatsNewArt?>(
                    valueListenable: _whatsNewArt,
                    builder: (context, art, _) => _WhatsNewBackdrop(art: art),
                  ),
                ),
              SafeArea(
                // Frosted tab bar (phones): the pages run on down to the
                // screen's bottom edge behind the pill, which keeps its
                // place (_buildPhoneTabBar).
                bottom: !_frostedPill,
                minimum: _frostedPill
                    ? _safeMinimum.copyWith(bottom: 0)
                    : _safeMinimum,
                child: Column(
                  children: [
                    _withGroupSort(
                      showSort: !_compact &&
                          !_topPill &&
                          !isBrowseTab &&
                          _tab != 'Home' &&
                          _focusDepth <= 1 &&
                          !(playlist.error != null &&
                              playlist.channels.isEmpty),
                      // Always a Padding (only its size changes): the top
                      // bar keeps its place when full video drops the
                      // screen's side margins.
                      topBar: _topPill
                          ? _pillBar(prefs)
                          : Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: _fullVideo ? 16 : 0),
                              child: _TvTopBar(
                                  dense: _shortScreen || _compactUi,
                                  // Wide phones/tablets (including unfolded phones) use
                                  // columns too. Full-video mode hides passed columns
                                  // completely, so touch users need a visible way back.
                                  onBack: !_compact &&
                                          !prefs.isTelevision &&
                                          _focusDepth > 0
                                      ? _handleBack
                                      : null,
                                  showClock: prefs.showClock),
                            ),
                    ),
                    const CatalogWarmupBanner(),
                    Expanded(
                      child: (playlist.error != null &&
                              playlist.channels.isEmpty)
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (playlist.error != null)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 16),
                                        child: Text(playlist.error!,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .error)),
                                      ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        OutlinedButton(
                                          onPressed: _retrying
                                              ? null
                                              : () async {
                                                  setState(
                                                      () => _retrying = true);
                                                  await playlist
                                                      .retryFailedConnections();
                                                  if (mounted) {
                                                    setState(() =>
                                                        _retrying = false);
                                                  }
                                                },
                                          child: _retrying
                                              ? const SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2))
                                              : Text(tr('Retry')),
                                        ),
                                        const SizedBox(width: 12),
                                        FilledButton(
                                            onPressed: _openSettings,
                                            child: Text(tr('Open Settings'))),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : CallbackShortcuts(
                              // The 4-column Live TV/Favorites layout gets full
                              // explicit column-switching. The Movies/TV Shows
                              // browse view only has two columns (tabs, browse),
                              // and needs Left/Right free inside the browse
                              // column for poster-to-poster movement — but it
                              // still needs an explicit Right from the tabs rail
                              // to *enter* that column in the first place,
                              // since default traversal couldn't reliably jump
                              // there either (same class of bug as the groups
                              // column getting "stuck").
                              // Movies/TV Shows are 3 columns now (tabs, groups
                              // shortcut rail, browse) instead of the 4-column
                              // Live TV/Favorites layout (tabs, groups, list,
                              // preview) — but the same per-depth pattern:
                              // Left/Right always switch columns except inside
                              // the poster grid itself, where Left/Right move
                              // card-to-card (see _handleBrowseLeft for the
                              // "nowhere further left" escape).
                              bindings: !isBrowseTab &&
                                      _focusDepth == 2 &&
                                      _movingChannel != null
                                  ? _movingChannelBindings
                                  : isBrowseTab
                                      ? switch (_focusDepth) {
                                          0 =>
                                            <ShortcutActivator, VoidCallback>{
                                              const SingleActivator(
                                                  LogicalKeyboardKey
                                                      .arrowRight): () =>
                                                  _moveColumnFocus(1, 2),
                                            },
                                          1 =>
                                            <ShortcutActivator, VoidCallback>{
                                              // Top pill: no column on the
                                              // left; Up at the top = the pill.
                                              const SingleActivator(
                                                  LogicalKeyboardKey
                                                      .arrowLeft): () {
                                                if (!_topPill) {
                                                  _moveColumnFocus(-1, 2);
                                                }
                                              },
                                              const SingleActivator(
                                                      LogicalKeyboardKey
                                                          .arrowRight):
                                                  _groupsRight,
                                              // Up at the top = the pill
                                              // (phones: the magnifier).
                                              const SingleActivator(
                                                  LogicalKeyboardKey
                                                      .arrowUp): _groupsUp,
                                              ..._rowJumpBindings(),
                                            },
                                          _ =>
                                            <ShortcutActivator, VoidCallback>{
                                              const SingleActivator(
                                                      LogicalKeyboardKey
                                                          .arrowLeft):
                                                  _handleBrowseLeft,
                                              // See _browseRowKeys'/
                                              // _moveBrowseRowFocus's doc
                                              // comments — explicit row-to-row
                                              // jump instead of default
                                              // traversal's expensive search
                                              // across every cached row's
                                              // posters.
                                              const SingleActivator(
                                                  LogicalKeyboardKey
                                                      .arrowDown): () =>
                                                  _moveBrowseRowFocus(1),
                                              const SingleActivator(
                                                  LogicalKeyboardKey
                                                      .arrowUp): () =>
                                                  _moveBrowseRowFocus(-1),
                                            },
                                        }
                                      : <ShortcutActivator, VoidCallback>{
                                          // 3 columns now (tabs, groups, the merged
                                          // live-list-over-video region) — the list
                                          // panel is a plain vertical list like the
                                          // groups column, so Left/Right always
                                          // switching columns (never intra-row) is
                                          // safe here, same as before the merge.
                                          //
                                          // The timeline guide is the one exception: at depth 2 while
                                          // it's showing, Left and Right step the view one 30-minute
                                          // slot (see _TimelineGuideState.moveHorizontal) rather than
                                          // moving column. Left falls back to the "press again to leave
                                          // for the groups" escape (_handleBrowseLeft) only at the edge
                                          // of the guide's window; the Back button is the quick way out.
                                          const SingleActivator(
                                                  LogicalKeyboardKey.arrowLeft):
                                              (_focusDepth == 2 &&
                                                      showTimelineGuide)
                                                  ? _handleTimelineLeft
                                                  : () {
                                                      // Top pill: nothing left
                                                      // of the groups.
                                                      if (!_topPill ||
                                                          _focusDepth > 1) {
                                                        _moveColumnFocus(-1, 2);
                                                      }
                                                    },
                                          // Already in the last column: Right has
                                          // nowhere further to go, so it becomes a
                                          // shortcut straight to fullscreen on
                                          // whatever's currently playing instead of
                                          // a dead end — otherwise finding your way
                                          // back to fullscreen meant re-selecting
                                          // the same channel from the list again.
                                          // In the timeline guide, Right goes to
                                          // the next programme (see
                                          // moveHorizontal).
                                          const SingleActivator(
                                              LogicalKeyboardKey
                                                  .arrowRight): (_focusDepth ==
                                                      2 &&
                                                  showTimelineGuide)
                                              ? _handleTimelineRight
                                              : _focusDepth == 2
                                                  ? _goFullscreenIfPlaying
                                                  : () =>
                                                      _moveColumnFocus(1, 2),
                                          // Default directional traversal picks
                                          // Up/Down by on-screen rect overlap,
                                          // which reliably lands on the wrong
                                          // block once a row's programmes are
                                          // much wider/narrower than its
                                          // neighbours' — reported directly on
                                          // real hardware (moving off a long
                                          // block landed near the *end* of its
                                          // span in the next row, not "now").
                                          // See _TimelineGuideState.moveVertical.
                                          if (_focusDepth == 2 &&
                                              showTimelineGuide) ...{
                                            // Down from the filter button or
                                            // field (two separate nodes — see
                                            // _timelineFilterButtonFocusNode's
                                            // doc comment for why) enters the
                                            // guide via focusEntry() instead of
                                            // moveVertical(1), which operates on
                                            // a row index that's meaningless
                                            // until the guide's actually been
                                            // entered once.
                                            const SingleActivator(
                                                LogicalKeyboardKey
                                                    .arrowDown): () =>
                                                (_timelineFilterButtonFocusNode
                                                            .hasFocus ||
                                                        _catchupDayFocusNode
                                                            .hasFocus ||
                                                        _timelineFilterFieldFocusNode
                                                            .hasFocus ||
                                                        _timelineKeyboardScope
                                                            .hasFocus)
                                                    ? _timelineGuideKey
                                                        .currentState
                                                        ?.focusEntry()
                                                    : _timelineGuideKey
                                                        .currentState
                                                        ?.moveVertical(1),
                                            const SingleActivator(
                                                    LogicalKeyboardKey.arrowUp):
                                                () {
                                              // Top pill: Up from the guide's
                                              // search / day button.
                                              if (_topPill &&
                                                  (_timelineFilterButtonFocusNode
                                                          .hasFocus ||
                                                      _catchupDayFocusNode
                                                          .hasFocus)) {
                                                _focusPill();
                                                return;
                                              }
                                              _timelineGuideKey.currentState
                                                  ?.moveVertical(-1);
                                            },
                                          },
                                          // Top pill: Up at the top of the
                                          // groups or the channel list.
                                          if (_topPill &&
                                              (_focusDepth == 1 ||
                                                  (_focusDepth == 2 &&
                                                      !showTimelineGuide)))
                                            const SingleActivator(
                                                    LogicalKeyboardKey.arrowUp):
                                                _upOrPill,
                                          // Fast-forward / rewind: 10 groups
                                          // or channels at a time.
                                          if (_focusDepth > 0)
                                            ..._rowJumpBindings(
                                                timeline: _focusDepth == 2 &&
                                                    showTimelineGuide),
                                        },
                              child: _compact
                                  ? _buildPhoneColumns(
                                      playlist, epg, isBrowseTab, liveChannel)
                                  : Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (!_topPill) ...[
                                          _collapsible(
                                            depth: 0,
                                            expandedWidth: _tabsWidth,
                                            child: _fullVideoScrim(_tabsScope(
                                                collapsed: _focusDepth > 0)),
                                          ),
                                          // A hidden column takes its divider
                                          // along: the guide starts at the
                                          // screen's edge in full video.
                                          VerticalDivider(
                                              width: _frost || _hidesPassedColumns &&
                                                      _focusDepth > 0
                                                  ? 0
                                                  : 1,
                                              color: _frost || (_hidesPassedColumns ||
                                                          _fullArt) &&
                                                      _focusDepth > 0
                                                  ? Colors.transparent
                                                  : _columnLineColor),
                                        ],
                                        if (_tab == 'Home')
                                          Expanded(child: _homeScope())
                                        else ...[
                                          _collapsible(
                                            depth: 1,
                                            expandedWidth: _groupsWidth,
                                            held: groupsHeld,
                                            child: _fullVideoScrim(_groupsScope(
                                                playlist, isBrowseTab,
                                                collapsed: _focusDepth > 1 &&
                                                    !groupsHeld)),
                                          ),
                                          VerticalDivider(
                                              width: _frost || _hidesPassedColumns &&
                                                      _focusDepth > 1 &&
                                                      !groupsHeld
                                                  ? 0
                                                  : 1,
                                              color: _frost || (_hidesPassedColumns ||
                                                          _fullArt) &&
                                                      _focusDepth > 1 &&
                                                      !groupsHeld
                                                  ? Colors.transparent
                                                  : _columnLineColor),
                                          Expanded(
                                              child: _SlideSteadyWidth(
                                                  enabled: prefs.isTelevision,
                                                  // + the two dividers (0 when
                                                  // their column is hidden), so
                                                  // a slide lands exactly.
                                                  columnsWidth: (_topPill
                                                          ? 0
                                                          : _columnWidth(0,
                                                                  _tabsWidth) +
                                                              (_frost || _hidesPassedColumns &&
                                                                      _focusDepth >
                                                                          0
                                                                  ? 0
                                                                  : 1)) +
                                                      _columnWidth(
                                                          1, _groupsWidth,
                                                          held: groupsHeld) +
                                                      (_frost || _hidesPassedColumns &&
                                                              _focusDepth > 1 &&
                                                              !groupsHeld
                                                          ? 0
                                                          : 1),
                                                  child: _contentScope(playlist,
                                                      epg, isBrowseTab))),
                                        ],
                                      ],
                                    ),
                            ),
                    ),
                  ],
                ),
              ),
              // Expanded rows and the filter keyboard need the description card's area.
              if (_fullVideo && !prefs.guideExpanded && !_timelineFilterActive)
                Positioned(
                  top: 12,
                  right: 12,
                  child: SafeArea(
                    child: IgnorePointer(
                        // Nothing playing yet: the cold-launch resume
                        // channel, so the card isn't empty.
                        child: _uiText(_buildFullVideoNowCard(
                            liveChannel ?? playbackState.pendingResumeChannel,
                            epg))),
                  ),
                ),
              if (!prefs.isTelevision &&
                  (_movingChannel != null || _movingGroupKey != null))
                _buildTouchMoveBar(),
              _buildSelectionBar(),
              _buildGroupSelectionBar(),
            ],
          ),
        ),
      ),
    );
  }

  /// Full-video mode's description card, pinned in the screen's top-right
  /// corner (above the top bar's row — owner wanted it up in the corner).
  Widget _buildFullVideoNowCard(Channel? channel, EpgService epg) =>
      _frost
          ? FrostGlass(
              kind: FrostKind.smoked,
              radius: 16,
              child: _fullVideoNowCard(channel, epg, null))
          : _fullVideoNowCard(
              channel,
              epg,
              BoxDecoration(
                color: Colors.black.withValues(
                    alpha: context.read<AppPreferences>().guideOverlayOpacity),
                borderRadius: BorderRadius.circular(12),
              ));

  Widget _fullVideoNowCard(
          Channel? channel, EpgService epg, Decoration? decoration) =>
      Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: decoration,
        child: ValueListenableBuilder<(Channel?, EpgProgram?)>(
          valueListenable: _guideFocus,
          builder: (context, focus, _) => _GuideNowPanel(
            focusedChannel: focus.$1,
            focusedProgram: focus.$2,
            playingChannel: channel,
            epg: epg,
            compact: true,
          ),
        ),
      );

  /// Dark see-through fill behind a column while [_fullVideo] puts the
  /// video behind the whole screen; transparent otherwise. Always the same
  /// wrapper (only the color changes) so flipping the mode never remounts
  /// the column and loses its focus or scroll position.
  Widget _fullVideoScrim(Widget child, {bool frostPanel = true}) {
    if (_frost) {
      if (!frostPanel) return child;
      // Smoked over video only. Over the What's New art the columns wear
      // the top pill's glass (owner's photo, 2026-12-15: the dark column
      // beside the frosty pill); nothing is baked there, the cost is the same.
      return _frostPanel(child,
          smoked: _fullVideo, inner: const EdgeInsets.only(top: 6));
    }
    return _plainScrim(child);
  }

  /// Frost theme: [child] on a glass panel (smoked over moving pictures),
  /// 5 px clear of its neighbours.
  Widget _frostPanel(Widget child,
          {bool smoked = false, EdgeInsets inner = EdgeInsets.zero}) =>
      Padding(
        padding: const EdgeInsets.all(5),
        child: FrostGlass(
          kind: smoked ? FrostKind.smoked : FrostKind.panel,
          radius: 18,
          bake: true,
          child: Padding(padding: inner, child: child),
        ),
      );

  Widget _plainScrim(Widget child) => DecoratedBox(
        decoration: BoxDecoration(
            color: (_fullVideo || _fullArt)
                ? Colors.black.withValues(
                    alpha: _fullVideo
                        ? context.read<AppPreferences>().guideOverlayOpacity
                        : 0.55)
                : Colors.transparent),
        child: RefinedFinishBackdrop(
          translucent: _fullVideo,
          child: child,
        ),
      );

  Widget _tabsScope({required bool collapsed}) => FocusTraversalGroup(
        child: FocusScope(
          node: _col0Scope,
          onFocusChange: (has) {
            if (has) _onColumnFocus(0);
          },
          child: TimedSubtree('tabs',
              child: _uiText(_buildTabsColumn(collapsed: collapsed))),
        ),
      );

  Widget _groupsScope(PlaylistManager playlist, bool isBrowseTab,
          {required bool collapsed}) =>
      FocusTraversalGroup(
        child: FocusScope(
          node: _col1Scope,
          onFocusChange: (has) {
            if (has) _onColumnFocus(1);
          },
          // Own layer: a step in the groups repaints only this column, not
          // the guide and background beside it (choppy groups on the
          // Homatics' small GPU, 2026-11-12). Same for the content column.
          child: RepaintBoundary(
            // Fresh group counts repaint this column only.
            child: ValueListenableBuilder<int>(
              valueListenable: playlist.liveCountsShown,
              builder: (_, __, ___) => TimedSubtree('groups',
                  child: _timed(
                      'groupsMake',
                      () => _uiText(isBrowseTab
                          ? _withTabSearchButton(
                              _buildBrowseGroupsColumn(playlist,
                                  collapsed: collapsed),
                              collapsed: collapsed)
                          : _buildGroupsColumn(playlist,
                              collapsed: collapsed)))),
            ),
          ),
        ),
      );

  /// Keeps Home and the navigation rail usable with every content tab hidden.
  Widget _homeScope() => FocusScope(
        node: _col1Scope,
        onFocusChange: (has) {
          if (has) _onColumnFocus(1);
        },
        child: HomeScreen(
            embedded: true,
            phoneHeader: _compact ? _phoneHeaderActions() : null),
      );

  /// Portrait phone: the title row's buttons (Vesper, Search, ☰ More).
  Widget _phoneHeaderActions() => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search without going back to the tabs page first.
          if (context.watch<AppPreferences>().vesperShortcut)
            IconButton(
              icon: const Icon(Icons.mic_none, color: Colors.white),
              tooltip: 'Vesper AI',
              visualDensity: VisualDensity.compact,
              onPressed: () => VesperAi.instance.openPanel(),
            ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            tooltip: tr('Search'),
            visualDensity: VisualDensity.compact,
            onPressed: _openSearch,
          ),
          // Vesper Remote: drive VesperTV on the TV from this phone.
          if (VesperRemoteScreen.available)
            IconButton(
              icon: const Icon(Icons.settings_remote_outlined,
                  color: Colors.white),
              // A name, not translated.
              tooltip: 'Vesper Remote',
              visualDensity: VisualDensity.compact,
              onPressed: () => unawaited(VesperRemoteScreen.open(context)),
            ),
          const SizedBox(width: 4),
          _phoneGear(),
        ],
      );

  Widget _contentScope(
          PlaylistManager playlist, EpgService epg, bool isBrowseTab) =>
      FocusTraversalGroup(
        child: FocusScope(
          node: _col2Scope,
          onFocusChange: (has) {
            if (has) _onColumnFocus(2);
          },
          // Movies / TV Shows posters keep their size: fixed cards.
          child: Stack(children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: isBrowseTab
                    ? _buildMainArea(playlist, epg)
                    : TimedSubtree('live',
                        child: _timed('liveMake',
                            () => _uiText(_buildLiveRegion(playlist, epg)))),
              ),
            ),
            // The magnifier tab, attached to the groups column's edge while
            // that column shows (TV / computers; phones float it on the
            // groups page).
            if (isBrowseTab &&
                _tabSearchHere &&
                !_compact &&
                (_focusDepth <= 1 || _tabSearchFocusNode.hasFocus))
              Positioned(
                left: 0,
                top: 0,
                // Past the column's divider, at the first row's middle.
                child: CompositedTransformFollower(
                  link: _firstGroupLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.centerRight,
                  followerAnchor: Alignment.centerLeft,
                  offset: const Offset(1, 0),
                  child: _tabSearchTab(),
                ),
              ),
          ]),
        ),
      );

  /// Interface size Large: text in the tabs, groups, live list and guide
  /// 1.2x the viewer's own system size (on top of the bigger rows below).
  /// Always the same wrapper so changing the size never remounts a column.
  /// Under a frosted tab bar it keeps the pill's height as the bottom
  /// padding (PhonePillLayout): this MediaQuery is the screen's own, which
  /// would drop it, and the lists here pad by it.
  Widget _uiText(Widget child) {
    final mq = MediaQuery.of(context);
    final large = _largeUi;
    return Builder(builder: (context) {
      final pill = PhonePillInset.of(context);
      var data = large
          ? mq.copyWith(
              textScaler:
                  TextScaler.linear(mq.textScaler.scale(1) * _largeUiTextScale))
          : mq;
      if (pill > 0) {
        data = data.copyWith(padding: data.padding.copyWith(bottom: pill));
      }
      return MediaQuery(data: data, child: child);
    });
  }

  /// Portrait phone: the "Hold > to resume" pill hides while the live
  /// preview above the pages is showing (it named the channel already in
  /// the box, over the list). Called from build with whether the preview
  /// shows; returns it. The pill's count changes after the frame.
  bool _syncPreviewHint(bool shown) {
    _previewHintWanted = shown;
    if ((shown && !_previewCovered) != (_releasePreviewHint != null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final want = mounted && _previewHintWanted && !_previewCovered;
        if (want && _releasePreviewHint == null) {
          _releasePreviewHint = LiveResumeHint.hideWhileMounted();
        } else if (!want && _releasePreviewHint != null) {
          _releasePreviewHint!();
          _releasePreviewHint = null;
        }
      });
    }
    return shown;
  }

  bool _previewHintWanted = false;
  VoidCallback? _releasePreviewHint;

  /// A screen is pushed over this one: the preview isn't visible there, so
  /// the pill comes back (Sports etc. hide it themselves).
  bool _previewCovered = false;

  @override
  void didPushNext() {
    // A page over the home (Guide, a remote button, an AI app) ends a move.
    _endTabMove(refocus: false);
    AppleTvMenu.setAtRoot(false);
    ++_browseFocusRequest;
    _previewCovered = true;
    _releasePreviewHint?.call();
    _releasePreviewHint = null;
  }

  /// The screen's margins inside its SafeArea. Full-video mode: the guide
  /// sits right down at the TV's bottom edge (owner's request) instead of
  /// 16px above it, and the groups and guide reach its left and right edges
  /// (owner's +909 photo, 2026-11-20); the top bar keeps its 16 px.
  EdgeInsets get _safeMinimum => _shortScreen
      ? EdgeInsets.fromLTRB(_fullVideo ? 0 : 16, 4, _fullVideo ? 0 : 16, 4)
      : _fullVideo
          ? const EdgeInsets.fromLTRB(0, 16, 0, 4)
          : const EdgeInsets.all(16);

  /// Portrait phone: the same three columns, one page at a time (see
  /// [_compact]). An IndexedStack, not just the visible column, so the
  /// long groups list keeps its scroll position across Back.
  Widget _buildPhoneColumns(PlaylistManager playlist, EpgService epg,
      bool isBrowseTab, Channel? liveChannel) {
    final String? title = switch (_phonePage) {
      0 => null,
      1 => _tabLabel(_tab),
      _ => isBrowseTab
          ? _tabLabel(_tab)
          : switch (
              _tab == 'TV' ? _effectiveLiveGroup(playlist) : _selectedGroup) {
              null => tr(_tab == 'TV' ? 'TV' : 'All'),
              _favoritesGroupSentinel => tr('Favourites'),
              _historyColorKey => tr('History'),
              _catchupGroupSentinel => tr('Catch-up'),
              _recentGroupSentinel => tr('Recently added'),
              final group => group,
            },
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Home draws this row itself, with the profiles beside its title
        // (HomeScreen.phoneHeader).
        if (title != null && _tab != 'Home')
          InkWell(
            canRequestFocus: false,
            // Groups is the top level now (the bottom bar switches tabs).
            onTap:
                _phonePage == 2 ? () => setState(() => _phonePage = 1) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  if (_phonePage == 2)
                    const Icon(Icons.arrow_back, color: Colors.white)
                  else
                    const SizedBox(width: 4),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                  _phoneHeaderActions(),
                ],
              ),
            ),
          ),
        // TV tab: the live preview, one instance above both the groups and
        // the channels page (a second video_player_hdr view on the same
        // controller doesn't render — see LiveResumeHint). On the groups
        // page only while something live is playing.
        if (_syncPreviewHint(_tab == 'TV' &&
            !_timelineFilterActive &&
            (_phonePage == 2 || (_phonePage == 1 && liveChannel != null)))) ...[
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18), width: 1.5),
              ),
              child: _buildTimelinePreviewBox(liveChannel),
            ),
          ),
          const SizedBox(height: 8),
        ],
        // Frosted tab bar: the pages run on under the see-through pill and
        // their lists stop above it (PhonePillLayout); off, the pages stop
        // above the pill.
        Expanded(
          child: PhonePillLayout(
            frosted: _frostedPill,
            pill: _buildPhoneTabBar(),
            // The first scroll by the viewer's finger closes On Demand's
            // choices.
            body: NotificationListener<ScrollStartNotification>(
              onNotification: (n) {
                if (_phoneSubOpen && n.dragDetails != null) {
                  setState(() => _phoneSubOpen = false);
                }
                return false;
              },
              child: IndexedStack(
                index: _phonePage,
                sizing: StackFit.expand,
                children: [
                  _tabsScope(collapsed: false),
                  if (_tab == 'Home')
                    _homeScope()
                  else
                    _phoneFrostPage(
                        _groupsScope(playlist, isBrowseTab, collapsed: false)),
                  if (_tab == 'Home')
                    const SizedBox.shrink()
                  else
                    _contentScope(playlist, epg, isBrowseTab),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Frost theme on a portrait phone: a page's list on the TV's glass panel
  /// (the groups page; the guide / live list wrap their own). Off = [child]
  /// as it was, no wrapper.
  Widget _phoneFrostPage(Widget child) =>
      _frost ? _frostPanel(child, inner: const EdgeInsets.only(top: 6)) : child;

  /// Portrait phone: a floating round ☰ "More" button at the top right
  /// (owner, 2026-11-13: it replaced the pill's More slot so Home fits).
  /// Settings first, then what the old More page held that has no other
  /// home on a phone.
  Widget _phoneGear() => Builder(
        builder: (gearContext) => Tooltip(
          message: tr('More'),
          child: GestureDetector(
            onTap: () => _openPhoneGearMenu(gearContext),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
                border: Border.all(color: Colors.white24),
                boxShadow: GlassBlur.shadows(const [
                  BoxShadow(color: Colors.black45, blurRadius: 10),
                ]),
              ),
              child: const Icon(Icons.menu, color: Colors.white, size: 22),
            ),
          ),
        ),
      );

  Future<void> _openPhoneGearMenu(BuildContext gearContext) async {
    final prefs = context.read<AppPreferences>();
    final picked = await showRollDownMenu<String>(
      gearContext,
      anchor: rollDownAnchorOf(gearContext),
      title: tr('More'),
      centered: false,
      width: 240,
      items: [
        RollDownMenuItem(
            value: 'settings', icon: Icons.settings, label: tr('Settings')),
        // The tabs the viewer moved to More (Settings > Appearance > Tabs).
        for (final (id, spec) in _shownMoreTabs())
          if (_phonePillIds.contains(id))
            RollDownMenuItem(
                value: 'tab:$id', icon: spec.icon, label: spec.label),
        if (!prefs.hideMultiview)
          RollDownMenuItem(
              value: 'multiview',
              icon: Icons.grid_view,
              label: tr('Multiview')),
        // Recordings (Android: recordings and downloads; iPhone: the
        // Tuliprox server's recordings / the network folder's videos): a
        // portrait phone has no tabs column and no pill slot for it, so it
        // is here whether the viewer keeps it in More or among the tabs
        // (owner: "I also can't find the downloaded movies on my android
        // phone"). One entry; [_destSpec] says whether it shows.
        if (_destSpec('recordings') case final spec?)
          RollDownMenuItem(
              value: 'recordings', icon: spec.icon, label: spec.label),
        // News on a portrait phone: no pill slot, here.
        if (_destSpec('news') case final spec?)
          RollDownMenuItem(value: 'news', icon: spec.icon, label: spec.label),
        if (VesperRemoteScreen.available)
          const RollDownMenuItem(
              value: 'remote',
              icon: Icons.settings_remote_outlined,
              label: 'Vesper Remote'),
        RollDownMenuItem(
            value: 'update',
            icon: Icons.playlist_add_check,
            label: tr('Update Content')),
        // iOS apps never quit themselves (see the tabs column's Exit row).
        if (!Platform.isIOS)
          RollDownMenuItem(
              value: 'exit',
              icon: Icons.power_settings_new,
              label: tr('Exit {appName}', {'appName': AppConstants.appName})),
      ],
    );
    if (!mounted || picked == null) return;
    if (picked.startsWith('tab:')) {
      _openPhoneDest(picked.substring(4));
      return;
    }
    switch (picked) {
      case 'settings':
        unawaited(_openSettings());
      case 'multiview':
        _openMultiview();
      case 'recordings':
        unawaited(Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const RecordingsScreen())));
      case 'remote':
        unawaited(VesperRemoteScreen.open(context));
      case 'news':
        _openNews();
      case 'update':
        unawaited(_refreshPlaylist(context));
      case 'exit':
        _fullExit();
    }
  }

  /// Portrait phone: floating tab bar under the pages (streaming-app
  /// style), Home first. Sports opens its own screen like the tabs
  /// column's row. The old "More" slot (the tabs page) became the ☰ button
  /// at the top right ([_phoneGear]); page 0 is no longer reachable.
  Widget _buildPhoneTabBar() {
    final prefs = context.watch<AppPreferences>();
    final onTabs = _phonePage != 0;
    // The same slots as the TV's top pill, in the viewer's tab order and
    // with its More ([_shownTabs]); Search and Multiview have their own
    // places on a phone (the header's icon, the ☰ menu) and the tabs moved
    // to More wait in the ☰ menu ([_phoneMoreTabs]).
    bool selected(String id) => switch (id) {
          'Home' => _tab == 'Home',
          'TV' => onTabs && _tab == 'TV',
          'ondemand' => onTabs && _isOnDemandTab(_tab),
          _ => false,
        };
    final bar = PhonePillBar(
        frosted: _frostedPill,
        // The screen's SafeArea leaves the bottom to the pill then: the
        // same margin under it either way.
        bottomMinimum: _frostedPill ? _safeMinimum.bottom : 0,
        items: [
          for (final (id, spec) in _shownTabs())
            if (_phonePillIds.contains(id))
              PhonePillItem(
                  icon: spec.icon,
                  label: spec.label,
                  selected: selected(id),
                  onTap: () => _openPhoneDest(id)),
        ]);
    final sub = _phoneOnDemandItems(prefs);
    if (sub.isEmpty) return bar;
    // On Demand's choices float just above the pill; the pill part's height
    // is theirs too, so the page above (or under, frosted) keeps its last
    // row clear of both ([PhonePillLayout]).
    return Column(
        mainAxisSize: MainAxisSize.min,
        children: [PhonePillSubBar(frosted: _frostedPill, items: sub), bar]);
  }

  /// The main tabs that have a slot on a portrait phone.
  static const _phonePillIds = {
    'Home',
    'TV',
    'ondemand',
    'hub',
    'music',
    'sports'
  };

  /// A pill slot (or a ☰ entry): Home, TV, On Demand, Media Hub, V-Musik,
  /// Sports Trak. A tab already on screen goes on to its groups page.
  void _openPhoneDest(String id) {
    if (id == 'ondemand') {
      _openPhoneOnDemand();
      return;
    }
    // Any other slot closes On Demand's choices.
    if (_phoneSubOpen) setState(() => _phoneSubOpen = false);
    switch (id) {
      case 'Home':
        _openHome();
      case 'TV':
        _phoneShowTab('TV');
      case 'hub':
        _openMediaHub();
      case 'music':
        _openMusic();
      case 'sports':
        unawaited(_openSports());
    }
  }

  /// A tap on On Demand: on one of its tabs it opens / closes the choices
  /// and stays where it is; from another tab it opens the default choice
  /// with the choices in reach. One choice = that tab, no sub-pill.
  void _openPhoneOnDemand() {
    final prefs = context.read<AppPreferences>();
    final tab = _onDemandTarget(prefs);
    if (tab == null) return;
    final many = prefs.onDemandTabs.length > 1;
    if (_isOnDemandTab(_tab) && _phonePage != 0 && many) {
      setState(() => _phoneSubOpen = !_phoneSubOpen);
      return;
    }
    _phoneShowTab(tab);
    if (many) setState(() => _phoneSubOpen = true);
  }

  void _phoneShowTab(String tab) {
    if (_tab == tab) {
      setState(() => _phonePage = 1);
    } else {
      _onTabChanged(tab);
    }
  }

  /// On Demand's choices (Movies, Series, the Favourites tab) while one of
  /// them is on screen with two or more to pick from; with one left On
  /// Demand is that tab.
  List<PhonePillItem> _phoneOnDemandItems(AppPreferences prefs) {
    final tabs = prefs.onDemandTabs;
    if (!_phoneSubOpen ||
        tabs.length < 2 ||
        !_isOnDemandTab(_tab) ||
        _phonePage == 0) {
      return const [];
    }
    return [
      for (final tab in tabs)
        PhonePillItem(
            icon: _tabIcons[tab]!,
            label: _onDemandLabel(tab),
            selected: _tab == tab,
            onTap: () {
              _phoneShowTab(tab);
              // A pick closes the choices, the tab on screen included.
              setState(() => _phoneSubOpen = false);
            }),
    ];
  }

  /// A passed column hides completely instead of leaving the icon strip:
  /// always on a TV box (owner, 2026-11-11: like the full-video guide, so
  /// the next column gets the room), and in full-video mode everywhere.
  /// Back/Left still walk out to it, and it opens up again as soon as it's
  /// the focused column. A mouse/touch user keeps the strip outside
  /// full-video mode: it's how they tap back into the columns.
  bool get _hidesPassedColumns =>
      _fullVideo || context.read<AppPreferences>().isTelevision;

  /// Settings > Interface > Live TV > Keep groups open: the TV tab's
  /// groups stay open beside the channels instead of folding away once
  /// focus moves into them (a Windows keyboard viewer, 2026-11-14: big
  /// playlists, browsing group after group).
  bool get _groupsHeldOpen =>
      _tab == 'TV' &&
      !_compact &&
      _focusDepth == 2 &&
      context.read<AppPreferences>().keepGroupsOpen;

  double get _tabsWidth => _compactUi ? 136 : (_largeUi ? 200 : 160);
  double get _groupsWidth => _compactUi ? 220 : (_largeUi ? 320 : 260);

  /// Where [_collapsible]'s width animation ends for the column at [depth].
  double _columnWidth(int depth, double expandedWidth, {bool held = false}) =>
      _focusDepth > depth && !held
          ? (_hidesPassedColumns ? 0 : 56)
          : expandedWidth;

  /// A column that animates between [expandedWidth] and a narrow icon-only
  /// strip (or nothing, [_hidesPassedColumns]) once D-pad focus has moved
  /// past it (`_focusDepth > depth`).
  Widget _collapsible({
    required int depth,
    required double expandedWidth,
    required Widget child,
    double collapsedWidth = 56,
    bool held = false,
  }) {
    final collapsed = _focusDepth > depth && !held;
    if (_hidesPassedColumns) collapsedWidth = 0;
    // Touch/mouse: a tap on a collapsed strip opens it back up instead of
    // hitting one of its look-alike icons. Always the same wrappers (only
    // their flags change) so the column never remounts and keeps its
    // scroll position.
    final tapToExpand =
        collapsed && !context.read<AppPreferences>().isTelevision;
    return AnimatedContainer(
      duration: _columnSlide,
      width: collapsed ? collapsedWidth : expandedWidth,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: tapToExpand ? () => setState(() => _focusDepth = depth) : null,
        child: AbsorbPointer(
          absorbing: tapToExpand,
          // Keep the child's layout wide enough while a column reopens:
          // expanded rows are built before the width animation finishes.
          // Clip the content until it fits instead of overflowing its rows.
          child: ClipRect(
            child: LayoutBuilder(builder: (context, constraints) {
              final minimum = collapsed ? 56.0 : expandedWidth;
              final width = math.max(minimum, constraints.maxWidth);
              return OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: width,
                maxWidth: width,
                child: child,
              );
            }),
          ),
        ),
      ),
    );
  }

  /// Extras (the Archive tab): films and series from the user's own add-on
  /// sources — its own page like Sports Trak (nothing in it belongs to a
  /// playlist), listed under the tabs it sits beside (Movies / TV Shows,
  /// all three switchable in Settings > General > Tabs). Parks a background
  /// live channel first, like entering Movies/TV Shows.
  void _openMediaHub() {
    _returnToTv = true;
    _parkLiveChannel(resumeOnReturn: true);
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ArchiveScreen()));
  }

  /// V-Musik: parks the live channel like Media Hub; back on the guide it
  /// plays again unless music plays by then ([_resumeParkedLive]).
  /// The News tab (never in an App Store build: the compiler drops it).
  void _openNews() {
    if (kAppStoreBinary) return;
    _returnToTv = true;
    _parkLiveChannel(resumeOnReturn: true);
    unawaited(openNews(context));
  }

  void _openMusic({String? query}) {
    // No music here: Apple without a V-Musik server in Media Hub (the
    // YouTube Music part itself is never in an App Store binary:
    // MusicCatalog.current).
    if (!MusicCatalog.available) return;
    _returnToTv = true;
    _parkLiveChannel(resumeOnReturn: true);
    unawaited(openMusic(context, query: query));
  }

  /// Multiview from the tabs column or the phone's gear menu.
  void _openMultiview() {
    if (usesMediaKit) {
      // Back from Multiview the guide plays the screen that had the sound
      // (DesktopMultiviewScreen._leave pops it), else the channel from
      // before, like Android below (Apple TV / computers played nothing).
      final mini = DesktopMiniPlayer.instance;
      final before = mini.channel.value;
      mini.clear();
      unawaited(Navigator.of(context)
          .push<Object?>(
              MaterialPageRoute(builder: (_) => const DesktopMultiviewScreen()))
          .then((back) {
        if (!mounted) return;
        final channel = back is Channel && back.isLive
            ? back
            : (before != null && before.isLive ? before : null);
        debugPrint(
            'MultiviewBack: heard ${back is Channel ? back.name : 'none'}'
            ', before ${before?.name ?? 'none'} -> '
            '${channel?.name ?? 'nothing'} (tab $_tab)');
        if (channel == null) return;
        _parkedDesktopChannel = channel;
        // Elsewhere it waits for the TV tab ([_onTabChanged]).
        if (_tab == 'TV') _resumeParkedDesktop();
      }));
      return;
    }
    // PlaybackService's own background-kept-alive live channel
    // (the mobile "island"/resume hint — deliberately still
    // playing after backing out of fullscreen, and almost
    // always populated anyway since the app auto-resumes the
    // last channel on launch) is a separate player system from
    // this screen's own controllers, same as DesktopMiniPlayer
    // is on Windows. Reported directly as its audio bleeding
    // through on top of whichever multiview cell has audio
    // focus — stopping it here is the same fix as the Windows
    // branch above, just a different background player.
    final playback = context.read<PlaybackService>();
    final before = playback.liveChannel;
    unawaited(playback.stop());
    // Back from Multiview the guide plays the screen that had the sound,
    // else the channel from before (AMD, 2026-11-17: nothing played).
    // Multiview has already closed its other screens (1-connection
    // accounts).
    unawaited(Navigator.of(context)
        .push<MultiviewReturn>(
            MaterialPageRoute(builder: (_) => const MultiviewScreen()))
        .then((back) {
      if (!mounted) return;
      final heard = back?.channel;
      final channel = heard != null && heard.isLive
          ? heard
          : (before != null && before.isLive ? before : null);
      if (channel == null) return;
      if (_tab == 'TV') {
        _parkedLiveChannel = channel;
        _resumeParkedLive();
      } else {
        playback.setPendingResumeChannel(channel);
      }
    }));
  }

  /// [_tabFocusNodes]' key for More's slot / row.
  static const _moreNodeKey = '#more';

  /// Main tabs = column (the left tabs column): 1.0.75's layout, every
  /// option on its own row: no On Demand (Movies, TV Shows and the
  /// Favourites tab are rows of their own), no More (owner, 2026-12-10:
  /// "users are mixed up between our new On Demand ... the left tab layout
  /// in its original form"). Hold OK on a row = Move / Reset tab order
  /// ("Keep the reordering"), its own order apart from the pill's
  /// ([AppPreferences.columnTabOrder]). Vesper, Update Content, Settings,
  /// the window rows and Exit stay fixed at the bottom.
  Widget _buildTabsColumn({required bool collapsed}) {
    final prefs = context.watch<AppPreferences>();
    final rows = _columnTabs();
    // 1.0.75's line between Sports Trak and the tabs, only in its own
    // order (after a moved row it would mean nothing).
    final tvAt = AppPreferences.columnTabIds.indexOf('TV');
    var lined = !prefs.columnTabOrderIsDefault || _movingOrder != null;
    return Focus(
      // Listen-only (CLAUDE.md §10): Move mode's Up / Down.
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (_movingTab == null || event is KeyUpEvent) {
          return KeyEventResult.ignored;
        }
        final key = event.logicalKey;
        if (key == LogicalKeyboardKey.arrowUp ||
            key == LogicalKeyboardKey.arrowDown) {
          _moveTab(key == LogicalKeyboardKey.arrowUp ? -1 : 1);
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight) {
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: ListView(
        children: [
          // While the PiP window floats: its menu on top (owner, 2026-12-13).
          if (TvPip.instance.floating.value != null) ...[
            _SelectableRow(
              icon: Icons.picture_in_picture_alt,
              label: 'PiP',
              selected: false,
              collapsed: collapsed,
              onTap: () => unawaited(_openPipMenu()),
            ),
            Divider(height: 16, color: _columnLineColor ?? Colors.white24),
          ],
          for (final (i, (id, spec)) in rows.indexed) ...[
            if (!lined &&
                i > 0 &&
                AppPreferences.columnTabIds.indexOf(id) >= tvAt &&
                (lined = true))
              Divider(height: 16, color: _columnLineColor ?? Colors.white24),
            _columnRow(id, spec, collapsed),
          ],
          Divider(height: 16, color: _columnLineColor ?? Colors.white24),
          // Vesper AI, under the tabs (Settings > Vesper AI > Vesper
          // shortcut, on by default).
          if (prefs.vesperShortcut)
            _SelectableRow(
              icon: Icons.auto_awesome,
              label: 'Vesper 🎙️',
              selected: false,
              collapsed: collapsed,
              onTap: () => VesperAi.instance.openPanel(),
            ),
          _SelectableRow(
            icon: Icons.playlist_add_check,
            label: tr('Update Content'),
            selected: false,
            collapsed: collapsed,
            onTap: () => _refreshPlaylist(context),
          ),
          _SelectableRow(
            icon: Icons.settings,
            label: tr('Settings'),
            selected: false,
            collapsed: collapsed,
            onTap: _openSettings,
          ),
          Divider(height: 16, color: _columnLineColor ?? Colors.white24),
          // Computers: the window always launches full screen with no title
          // bar, so Minimize and Windowed live here (DesktopWindow).
          if (isDesktop) ...[
            _SelectableRow(
              icon: Icons.remove,
              label: tr('Minimize'),
              selected: false,
              collapsed: collapsed,
              onTap: _minimizeWindow,
            ),
            ValueListenableBuilder<bool>(
              valueListenable: DesktopWindow.windowed,
              builder: (context, windowed, _) => _SelectableRow(
                icon: windowed ? Icons.fullscreen : Icons.fullscreen_exit,
                label: windowed ? tr('Full screen') : tr('Windowed'),
                selected: false,
                collapsed: collapsed,
                onTap: () => DesktopWindow.setWindowed(!windowed),
              ),
            ),
          ],
          // At the very bottom on its own: it ends the app. Not on an
          // iPhone (iOS apps never quit themselves).
          if (!Platform.isIOS)
            _SelectableRow(
              icon: Icons.power_settings_new,
              label: tr('Exit {appName}', {'appName': AppConstants.appName}),
              selected: false,
              collapsed: collapsed,
              onTap: _fullExit,
            ),
        ],
      ),
    );
  }

  /// The tabs column's movable rows in order ([_movingOrder] while one
  /// moves), the hidden ones left out. A portrait phone (its bottom pill
  /// holds the rest) keeps Home, Search and Multiview only, as in 1.0.75.
  List<(String, ({IconData icon, String label}))> _columnTabs() {
    final prefs = context.read<AppPreferences>();
    return [
      for (final id in _movingOrder ?? prefs.columnTabOrder)
        if (!_compact || const ['Home', 'search', 'multiview'].contains(id))
          if (_columnSpec(id, prefs) case final spec?) (id, spec)
    ];
  }

  ({IconData icon, String label})? _columnSpec(
          String id, AppPreferences prefs) =>
      _tabs.contains(id)
          ? (prefs.isTabHidden(id)
              ? null
              : (icon: _tabIcons[id]!, label: _tabLabel(id)))
          : _destSpec(id);

  /// A tabs column row's node: a tab's own ([_landingNode] lands there),
  /// the other rows' like the pill's slots.
  FocusNode _columnNode(String id) =>
      _tabs.contains(id) || id == 'Home' ? _tabFocusNode(id) : _destNode(id);

  /// The column's row for [id]: OK opens it, hold OK = Move / Reset tab
  /// order, Move mode shows ▲ ▼ (taps move it too).
  Widget _columnRow(
      String id, ({IconData icon, String label}) spec, bool collapsed) {
    final moving = _movingTab == id;
    void tap() {
      if (_movingTab != null) {
        _endTabMove();
      } else if (_tabs.contains(id)) {
        _onTabChanged(id);
      } else {
        _openDest(id);
      }
    }

    void hold() => unawaited(_columnTabMenu(id));
    return KeyedSubtree(
      key: ValueKey('tab-row-$id'),
      child: HoldToActivate(
        onTap: tap,
        onHold: _movingTab != null ? null : hold,
        child: _SelectableRow(
          icon: spec.icon,
          label: spec.label,
          labelBuilder: id == 'sports'
              ? (style) => SportsTrakName(style: style)
              : null,
          selected: moving || _tab == id,
          collapsed: collapsed,
          focusNode: _columnNode(id),
          onTap: tap,
          onLongPress: _movingTab != null ? null : hold,
          trailing: moving
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final (icon, step) in const [
                    (Icons.keyboard_arrow_up, -1),
                    (Icons.keyboard_arrow_down, 1),
                  ])
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _moveTab(step),
                      child: Icon(icon, size: 20),
                    ),
                ])
              : null,
        ),
      ),
    );
  }

  /// Hold OK on a tabs column row: Move, Reset tab order (no More, no On
  /// Demand in the column).
  Future<void> _columnTabMenu(String id) async {
    final prefs = context.read<AppPreferences>();
    final options = <(String, IconData, String)>[
      if (_columnTabs().length >= 2) ('move', Icons.swap_horiz, tr('Move')),
      if (!prefs.columnTabOrderIsDefault)
        ('reset', Icons.restart_alt, tr('Reset tab order')),
    ];
    if (options.isEmpty) return;
    final picked =
        await _tabMenu(_columnSpec(id, prefs)?.label ?? '', options);
    if (!mounted || picked == null) return;
    switch (picked) {
      case 'move':
        _startTabMove(id);
      case 'reset':
        _resetTabs();
    }
  }

  /// Builds each visible group's row via [rowBuilder], inserting a
  /// [_PlaylistDividerRow] wherever two consecutive groups belong to
  /// different playlists — see that widget's doc comment. Only used by
  /// the Live TV and Movies/TV Shows groups columns (per the user's own
  /// scoping: "the same in movies and shows... in favourites it don't
  /// matter" — that column mixes all three group kinds by design already,
  /// so a playlist boundary isn't the distinction that matters there).
  /// No-ops back to a plain row list when every group belongs to the same
  /// playlist — the ordinary single-playlist case, nothing to mark.
  List<Widget> _groupRowsWithPlaylistDividers(
    List<M3uGroup> groups,
    PlaylistManager playlist, {
    required bool collapsed,
    required Widget Function(M3uGroup group) rowBuilder,
    bool mixed = false,
  }) {
    // Mix playlists in groups: no runs to divide (each row names its
    // playlist instead).
    if (mixed) return [for (final g in groups) rowBuilder(g)];
    final distinctPlaylistIds = groups.map((g) => g.playlistId).toSet();
    final widgets = <Widget>[];
    String? lastPlaylistId;
    for (final group in groups) {
      if (distinctPlaylistIds.length > 1 &&
          lastPlaylistId != null &&
          group.playlistId != lastPlaylistId) {
        widgets.add(_PlaylistDividerRow(
          name: playlist.playlistNameFor(group.playlistId),
          collapsed: collapsed,
        ));
      }
      lastPlaylistId = group.playlistId;
      widgets.add(rowBuilder(group));
    }
    return widgets;
  }

  /// The tab's category for per-category settings ('tv'/'vod'/'series').
  String get _tabCategory => switch (_tab) {
        'Movies' => 'vod',
        'TV Shows' => 'series',
        _ => 'tv',
      };

  /// The live groups column's playlist groups ([visible], already without
  /// hidden playlists) in the order it lists them: a run per playlist,
  /// each sorted by Sort groups; with Mix playlists in groups one list
  /// across playlists (the viewer's mixed order, or A-Z / Z-A across all).
  List<M3uGroup> _orderLiveGroups(PlaylistManager playlist,
      List<M3uGroup> visible, LiveGroupSort sort) {
    if (playlist.mixGroupPlaylists) {
      return sort == LiveGroupSort.provider
          ? playlist.mixedGroupOrder(visible)
          : sort.sorted(visible, (g) => g.title);
    }
    return [
      for (final id in visible.map((g) => g.playlistId).toSet())
        ...sort.sorted(
            visible.where((g) => g.playlistId == id), (g) => g.title),
    ];
  }

  /// The playlist groups the live groups column lists right now, in order
  /// (what a mixed Move Up / Down steps through).
  List<M3uGroup> _liveColumnGroups(PlaylistManager playlist) =>
      _orderLiveGroups(
          playlist,
          _withoutHiddenPlaylists(
              playlist.tvGroups
                  .where((g) => _columnLists(playlist, g)),
              'tv'),
          context.read<AppPreferences>().liveGroupSort);

  /// [groups] minus those of playlists hidden in [category] (Playlists
  /// menu > Right > Hide) — groups columns and browse rows only; Search,
  /// Favourites and playback still see them.
  List<M3uGroup> _withoutHiddenPlaylists(
      Iterable<M3uGroup> groups, String category) {
    final hidden =
        context.read<StorageService>().getHiddenPlaylistGroups(category);
    return hidden.isEmpty
        ? groups.toList()
        : groups.where((g) => !hidden.contains(g.playlistId)).toList();
  }

  /// "Playlists" under the column's fixed rows (Favourites / History, or
  /// What's New / Favourites / All), only with 2+ playlists in this tab:
  /// OK rolls down a menu of them and jumps the column to the picked one's
  /// first group — instead of scrolling through every group of the
  /// playlists above it (user request, 2026-10-20). Right on a playlist =
  /// Hide / Show its groups in this tab only. [allGroups] includes hidden
  /// playlists' groups (so they can be shown again), [groups] is what the
  /// column lists. [rowsAbove] counts the fixed rows including this one,
  /// for the scroll estimate in [_jumpToGroupRow]. [hidden]: no row (Live TV
  /// with Mix playlists in groups: one list, no playlist to jump to; owner,
  /// 2026-12-10), the column is still noted for the jumps.
  Widget? _playlistsRow(
      List<M3uGroup> allGroups, List<M3uGroup> groups, PlaylistManager playlist,
      {required bool collapsed,
      required int rowsAbove,
      String? currentPlaylistId,
      bool hidden = false}) {
    _jumpColumn = groups;
    _jumpRowsAbove = rowsAbove;
    if (hidden || allGroups.map((g) => g.playlistId).toSet().length < 2) {
      return null;
    }
    return _SelectableRow(
      icon: Icons.playlist_play,
      label: tr('Playlists'),
      selected: false,
      collapsed: collapsed,
      fontSize: _groupFontSize,
      focusNode: _playlistsRowFocusNode,
      trailing: const Icon(Icons.expand_more, color: Colors.white54, size: 18),
      onTap: () => _showPlaylistJump(allGroups, playlist,
          rowsAbove: rowsAbove, currentPlaylistId: currentPlaylistId),
    );
  }

  Future<void> _showPlaylistJump(
      List<M3uGroup> allGroups, PlaylistManager playlist,
      {required int rowsAbove, String? currentPlaylistId}) async {
    final category = _tabCategory;
    final storage = context.read<StorageService>();
    final hidden = storage.getHiddenPlaylistGroups(category);
    final ids = <String>[];
    final counts = <String, int>{};
    for (final g in allGroups) {
      if (!counts.containsKey(g.playlistId)) ids.add(g.playlistId);
      counts[g.playlistId] = (counts[g.playlistId] ?? 0) + 1;
    }
    String nameOf(String id) {
      final name = playlist.playlistNameFor(id);
      return name.isEmpty ? tr('Playlist') : name;
    }

    final picked = await showRollDownMenu<String>(
      context,
      anchor: rollDownAnchorOf(_playlistsRowFocusNode.context),
      centered: false,
      width: 340,
      title: tr('Jump to playlist'),
      items: [
        for (final id in ids)
          RollDownMenuItem(
            value: 'jump:$id',
            icon: hidden.contains(id)
                ? Icons.visibility_off_outlined
                : Icons.playlist_play,
            label: nameOf(id),
            subtitle: hidden.contains(id)
                ? tr('Hidden here · {n} groups', {'n': counts[id]})
                : tr('{n} groups', {'n': counts[id]}),
            selected: id == currentPlaylistId && !hidden.contains(id),
            dimmed: hidden.contains(id),
            // Connections in use (owner, 2026-12-02): green with room, red
            // when full; filled in once the provider answers.
            trailing: ConnectionBadge(playlistId: id),
            action: hidden.contains(id)
                ? RollDownMenuAction(
                    value: 'show:$id',
                    icon: Icons.visibility_outlined,
                    label: tr('Show'))
                : RollDownMenuAction(
                    value: 'hide:$id',
                    icon: Icons.visibility_off_outlined,
                    label: tr('Hide')),
          ),
      ],
    );
    if (!mounted) return;
    if (picked == null) {
      _playlistsRowFocusNode.requestFocus();
      return;
    }
    final colon = picked.indexOf(':');
    final verb = picked.substring(0, colon);
    final id = picked.substring(colon + 1);
    final messenger = ScaffoldMessenger.of(context);
    void toast(String text) => messenger.showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

    if (verb == 'hide') {
      if (ids.where((i) => !hidden.contains(i)).length <= 1) {
        toast(tr('At least one playlist stays shown.'));
        _playlistsRowFocusNode.requestFocus();
        return;
      }
      await storage.setHiddenPlaylistGroups(category, {...hidden, id});
      if (!mounted) return;
      setState(() {
        // The selected live group belonged to it: fall back to a shown one.
        if (category == 'tv' && id == currentPlaylistId) _selectedGroup = null;
      });
      toast(
          tr('{name} hidden in {tab}', {'name': nameOf(id), 'tab': tr(_tab)}));
      _playlistsRowFocusNode.requestFocus();
      return;
    }
    if (verb == 'show' || hidden.contains(id)) {
      await storage.setHiddenPlaylistGroups(category, {...hidden}..remove(id));
      if (!mounted) return;
      setState(() {});
      if (verb == 'show') {
        toast(
            tr('{name} shown in {tab}', {'name': nameOf(id), 'tab': tr(_tab)}));
        _playlistsRowFocusNode.requestFocus();
        return;
      }
    }
    // Jump (a hidden playlist was just shown again first) to its first
    // group as the column lists it (Sort groups applies), once the column
    // has rebuilt. It used the provider's order and skipped own groups: on
    // a sorted or custom column the row was never built, nothing took
    // focus, and the remote went dead (JcknDew, LOG-34J43F, 2026-11-15).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = _jumpColumn.where((g) => g.playlistId == id).firstOrNull;
      if (first == null) {
        _focusFirstGroupRow();
        return;
      }
      _jumpToGroupRow(first);
    });
  }

  /// The groups column as last built, in its own order, and the rows above
  /// its first group (fixed rows, own groups, the Playlists row). Set by
  /// [_playlistsRow] on every build of either groups column.
  List<M3uGroup> _jumpColumn = const [];
  int _jumpRowsAbove = 0;

  double get _groupDividerHeight =>
      _compactUi ? 40.0 : (_largeUi ? 62.0 : 50.0);

  /// Where [index] (in [_jumpColumn]) should scroll to sit one row below
  /// the top. Measured from a built group row when there is one (exact),
  /// else estimated from the top of the list.
  double _groupRowOffset(int index) {
    final column = _jumpColumn;
    final dividers = List<int>.filled(column.length, 0);
    for (var i = 1; i < column.length; i++) {
      dividers[i] = dividers[i - 1] +
          (column[i].playlistId != column[i - 1].playlistId ? 1 : 0);
    }
    final indexOf = <String, int>{
      for (var i = 0; i < column.length; i++)
        _groupKey(column[i].playlistId, column[i].title): i,
    };
    var rowHeight = 44.0;
    final playlistsBox = _playlistsRowFocusNode.context?.findRenderObject();
    if (playlistsBox is RenderBox && playlistsBox.hasSize) {
      rowHeight = playlistsBox.size.height;
    }
    for (final entry in _GroupRowState.built.entries) {
      final i = indexOf[entry.key];
      if (i == null || !entry.value.mounted) continue;
      final box = entry.value.context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final viewport = RenderAbstractViewport.maybeOf(box);
      if (viewport == null) continue;
      rowHeight = box.size.height;
      final at = viewport.getOffsetToReveal(box, 0).offset;
      return at +
          (index - i) * rowHeight +
          (dividers[index] - dividers[i]) * _groupDividerHeight -
          rowHeight;
    }
    return (_jumpRowsAbove + index) * rowHeight +
        dividers[index] * _groupDividerHeight -
        rowHeight;
  }

  /// Scrolls the groups list so [group]'s row gets built, then focuses it
  /// ([_focusGroupKeyOnBuild]) and brings it near the top. The list is lazy
  /// with rows of differing heights: the first scroll is an estimate, then
  /// each frame re-measures from a row that did build until the target
  /// builds. Gives up on the column's first row, never on no focus at all.
  void _jumpToGroupRow(M3uGroup group) {
    final key = _groupKey(group.playlistId, group.title);
    final index =
        _jumpColumn.indexWhere((g) => _groupKey(g.playlistId, g.title) == key);
    if (index < 0) {
      _focusFirstGroupRow();
      return;
    }
    _scrollGroupsTo(_groupRowOffset(index));
    setState(() => _focusGroupKeyOnBuild = key);
    _settleGroupJump(key, index, 6);
  }

  void _scrollGroupsTo(double offset) {
    if (!_groupsScroll.hasClients) return;
    final pos = _groupsScroll.position;
    _groupsScroll.jumpTo(offset.clamp(0.0, pos.maxScrollExtent));
  }

  void _settleGroupJump(String key, int index, int triesLeft) {
    void check() {
      if (!mounted) return;
      if (_focusGroupKeyOnBuild != key) {
        // Focused itself: position it. Zero duration = jump (§10).
        final row = FocusManager.instance.primaryFocus?.context;
        if (row != null && row.mounted) {
          Scrollable.ensureVisible(row, alignment: 0.15);
        }
        return;
      }
      if (triesLeft <= 0 || index >= _jumpColumn.length) {
        // Don't let it grab focus later out of nowhere.
        setState(() => _focusGroupKeyOnBuild = null);
        _focusFirstGroupRow();
        return;
      }
      _scrollGroupsTo(_groupRowOffset(index));
      _settleGroupJump(key, index, triesLeft - 1);
    }

    // Frame 1: the row builds and focuses itself (its own post-frame
    // callback); frame 2: check.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => check());
      WidgetsBinding.instance.scheduleFrame();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// The groups column's first row, scrolled to when it isn't built (a
  /// lazy list drops rows scrolled far away: requestFocus did nothing).
  void _focusFirstGroupRow() {
    if (_focusNodeBuilt(_firstGroupRowFocusNode)) {
      _firstGroupRowFocusNode.requestFocus();
      return;
    }
    _scrollGroupsTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _firstGroupRowFocusNode.requestFocus();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Back / Left into the groups column when its remembered row is gone
  /// (scrolled out of the lazy list and disposed): the selected group's
  /// row on Live TV, else the first row.
  void _refocusGroupsColumn() {
    final selected = _selectedGroup;
    if (_tab == 'TV' && selected != null) {
      final group = _jumpColumn.where((g) => g.title == selected).firstOrNull;
      if (group != null) {
        _jumpToGroupRow(group);
        return;
      }
    }
    _focusFirstGroupRow();
  }

  Future<void> _showLiveGroupSort() async {
    final prefs = context.read<AppPreferences>();
    final choice = await showGlassMenu<LiveGroupSort>(
      context: context,
      builder: (context) => GlassMenuDialog(
        title: Text(tr('Sort groups')),
        children: [
          for (final (sort, label) in const [
            (LiveGroupSort.provider, 'Provider order'),
            (LiveGroupSort.aToZ, 'Name A–Z'),
            (LiveGroupSort.zToA, 'Name Z–A'),
          ])
            TvDialogOption(
              autofocus: prefs.liveGroupSort == sort,
              onPressed: () => Navigator.of(context).pop(sort),
              child: Text(tr(label)),
            ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    _endGroupMove();
    prefs.setLiveGroupSort(choice);
    if (_groupsScroll.hasClients) _groupsScroll.jumpTo(0);
  }

  Widget _buildGroupsColumn(PlaylistManager playlist,
      {required bool collapsed}) {
    // Locked with the PIN: listed with a lock (OK asks the PIN).
    final allGroups = playlist.tvGroups
        .where((g) => _columnLists(playlist, g))
        .toList();
    final sort = context.watch<AppPreferences>().liveGroupSort;
    final showCounts = context.watch<AppPreferences>().showGroupCounts;
    final visible = _withoutHiddenPlaylists(allGroups, 'tv');
    final groups = _orderLiveGroups(playlist, visible, sort);
    final mixed = playlist.mixGroupPlaylists &&
        allGroups.map((g) => g.playlistId).toSet().length > 1;
    // No "All" row — see _effectiveLiveGroup's doc comment for why an
    // unfiltered dumping-ground was actively confusing to land back in.
    final effectiveGroup = _effectiveLiveGroup(playlist);

    // Keyed by tab — same fix, and same reason, as
    // _buildBrowseGroupsColumn's own ListView key.
    String? currentPlaylistId;
    for (final g in groups) {
      if (g.title == effectiveGroup) {
        currentPlaylistId = g.playlistId;
        break;
      }
    }
    final playlistsRow = _playlistsRow(allGroups, groups, playlist,
        collapsed: collapsed,
        hidden: mixed,
        // Favourites + the Playlists row (+ History); mixed: no Playlists row.
        rowsAbove: (mixed ? 1 : 2) +
            (_showHistoryGroup ? 1 : 0) +
            (_showCatchupGroup ? 1 : 0) +
            (_showRecentGroup ? 1 : 0) +
            playlist.userGroups.length,
        currentPlaylistId: currentPlaylistId);

    return Column(
      children: [
        Expanded(
            child: Focus(
                // Up from Favourites = the Sort groups button in the top bar
                // (left column only). Built = a mounted context: the node
                // keeps its old one after the button is gone (CLAUDE.md
                // §10), and after a switch to the top pill this handler took
                // Up and sent it nowhere (owner, 1244: "Up from the top
                // groups doesn't go back to the top pill").
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (node, event) {
                  if (event is KeyUpEvent ||
                      event.logicalKey != LogicalKeyboardKey.arrowUp ||
                      !_firstGroupRowFocusNode.hasFocus ||
                      !_focusNodeBuilt(_groupSortFocusNode)) {
                    return KeyEventResult.ignored;
                  }
                  _groupSortFocusNode.requestFocus();
                  return KeyEventResult.handled;
                },
                child: ListView(
                  key: const ValueKey('TV'),
                  controller: _groupsScroll,
                  children: [
                    // Hold Select = clear this tab's Favourites (after a confirm).
                    // Hold = Colour… + Clear favourites… (_specialRowMenu).
                    HoldToActivate(
                      onTap: () => _onGroupSelected(_favoritesGroupSentinel),
                      onHold: () => _specialRowMenu(_favoritesGroupSentinel),
                      child: _SelectableRow(
                        icon: Icons.star,
                        label: tr('Favourites'),
                        selected: effectiveGroup == _favoritesGroupSentinel,
                        collapsed: collapsed,
                        fontSize: _groupFontSize,
                        focusNode: _firstGroupRowFocusNode,
                        tint: GroupColor.of(playlist.groupColorOf(
                            null, _favoritesGroupSentinel)),
                        liveStyleId: _liveStyleIdOf(playlist.groupColorOf(
                            null, _favoritesGroupSentinel)),
                        onTap: () => _onGroupSelected(_favoritesGroupSentinel),
                        onLongPress: () =>
                            _specialRowMenu(_favoritesGroupSentinel),
                        onHighlight: () =>
                            _onGroupHighlighted(_favoritesGroupSentinel),
                      ),
                    ),
                    // A group like Favourites (owner, 2026-12-10): the
                    // channels watched last, newest first, in the list or
                    // guide. Hold Select = Colour… / Delete watched history.
                    if (_showHistoryGroup)
                      HoldToActivate(
                        onTap: () => _onGroupSelected(_historyColorKey),
                        onHold: () => _specialRowMenu(_historyColorKey),
                        child: _SelectableRow(
                          icon: Icons.history,
                          label: tr('History'),
                          selected: effectiveGroup == _historyColorKey,
                          collapsed: collapsed,
                          fontSize: _groupFontSize,
                          tint: GroupColor.of(
                              playlist.groupColorOf(null, _historyColorKey)),
                          liveStyleId: _liveStyleIdOf(
                              playlist.groupColorOf(null, _historyColorKey)),
                          onTap: () => _onGroupSelected(_historyColorKey),
                          onLongPress: () => _specialRowMenu(_historyColorKey),
                          onHighlight: () =>
                              _onGroupHighlighted(_historyColorKey),
                        ),
                      ),
                    // Hold Select = which playlists this group shows.
                    if (_showCatchupGroup)
                      HoldToActivate(
                        onTap: () => _onGroupSelected(_catchupGroupSentinel),
                        onHold: () => _specialRowMenu(_catchupGroupSentinel),
                        child: _SelectableRow(
                          icon: Icons.replay,
                          label: tr('Catch-up'),
                          selected: effectiveGroup == _catchupGroupSentinel,
                          collapsed: collapsed,
                          fontSize: _groupFontSize,
                          focusNode: _catchupRowFocusNode,
                          tint: GroupColor.of(playlist.groupColorOf(
                              null, _catchupGroupSentinel)),
                          liveStyleId: _liveStyleIdOf(playlist.groupColorOf(
                              null, _catchupGroupSentinel)),
                          onTap: () => _onGroupSelected(_catchupGroupSentinel),
                          onLongPress: () =>
                              _specialRowMenu(_catchupGroupSentinel),
                          onHighlight: () =>
                              _onGroupHighlighted(_catchupGroupSentinel),
                        ),
                      ),
                    // Channels the providers added lately (Settings > Tabs).
                    if (_showRecentGroup)
                      HoldToActivate(
                        onTap: () => _onGroupSelected(_recentGroupSentinel),
                        onHold: () => _specialRowMenu(_recentGroupSentinel),
                        child: _SelectableRow(
                          icon: Icons.fiber_new_outlined,
                          label: tr('Recently added'),
                          selected: effectiveGroup == _recentGroupSentinel,
                          collapsed: collapsed,
                          fontSize: _groupFontSize,
                          tint: GroupColor.of(playlist.groupColorOf(
                              null, _recentGroupSentinel)),
                          liveStyleId: _liveStyleIdOf(playlist.groupColorOf(
                              null, _recentGroupSentinel)),
                          onTap: () => _onGroupSelected(_recentGroupSentinel),
                          onLongPress: () =>
                              _specialRowMenu(_recentGroupSentinel),
                          onHighlight: () =>
                              _onGroupHighlighted(_recentGroupSentinel),
                        ),
                      ),
                    // The viewer's own groups (any playlist's channels): above every
                    // playlist's groups, never hidden with one.
                    for (final title
                        in sort.sorted(playlist.userGroups, (title) => title))
                      _GroupRow(
                        key: ValueKey(_groupKey(_myGroupsId, title)),
                        icon: Icons.folder_special_outlined,
                        label: title,
                        count: showCounts
                            ? playlist.liveGroupCountShown(null, title)
                            : null,
                        selected: effectiveGroup == title,
                        collapsed: collapsed,
                        fontSize: _groupFontSize,
                        isFavorited: false,
                        isPendingHide: false,
                        tint: GroupColor.of(playlist.groupColorOf(null, title)),
                        liveStyleId:
                            _liveStyleIdOf(playlist.groupColorOf(null, title)),
                        onTap: () => _onGroupSelected(title),
                        onHighlight: () => _onGroupHighlighted(title),
                        onLongPress: () => _showMyGroupOptions(title),
                        moving:
                            _movingGroupKey == _groupKey(_myGroupsId, title),
                        onMove: (delta) =>
                            _moveGroupStep(_myGroupsId, title, delta),
                        onMoveDone: _endGroupMove,
                        focusOnBuild: _focusGroupKeyOnBuild ==
                            _groupKey(_myGroupsId, title),
                        onFocusedOnBuild: () => _focusGroupKeyOnBuild = null,
                      ),
                    if (playlistsRow != null) playlistsRow,
                    ..._groupRowsWithPlaylistDividers(
                      groups,
                      playlist,
                      collapsed: collapsed,
                      mixed: mixed,
                      rowBuilder: (group) => _GroupRow(
                        // Keyed so a moved group keeps its row Element (and focus)
                        // when the list reorders — see _movingGroupKey.
                        key: ValueKey(_groupKey(group.playlistId, group.title)),
                        icon: _groupLockIcon(playlist, group) ??
                            Icons.grid_view_rounded,
                        label: group.title,
                        detail: mixed
                            ? playlist.playlistNameFor(group.playlistId)
                            : null,
                        count: showCounts &&
                                !playlist.isGroupLockedNow(
                                    group.playlistId, group.title) &&
                                // Hidden a moment ago: it would say 0.
                                !group.isHidden
                            ? playlist.liveGroupCountShown(
                                group.playlistId, group.title)
                            : null,
                        selected: effectiveGroup == group.title,
                        collapsed: collapsed,
                        fontSize: _groupFontSize,
                        isFavorited: playlist.isGroupFavorited(
                            group.playlistId, group.title),
                        isPendingHide: _isPendingHide(
                            playlist, group.playlistId, group.title),
                        tint: GroupColor.of(playlist.groupColorOf(
                            group.playlistId, group.title)),
                        liveStyleId: _liveStyleIdOf(playlist.groupColorOf(
                            group.playlistId, group.title)),
                        onTap: () => _groupSelection.value != null
                            ? _toggleGroupSelected(group)
                            : _ifGroupOpen(
                                playlist,
                                group,
                                () => _onGroupSelected(group.title,
                                    playlistId: group.playlistId)),
                        onHighlight: () => _onGroupHighlighted(group.title),
                        onLongPress: () => _groupSelection.value != null
                            ? _showGroupSelectionOptions()
                            : _showGroupOptions(group.playlistId, group.title),
                        iconWrap: (icon) => _GroupSelectionIcon(
                            _groupSelection,
                            _groupKey(group.playlistId, group.title),
                            icon),
                        moving: _movingGroupKey ==
                            _groupKey(group.playlistId, group.title),
                        onMove: (delta) => _moveGroupStep(
                            group.playlistId, group.title, delta),
                        onMoveDone: _endGroupMove,
                        focusOnBuild: _focusGroupKeyOnBuild ==
                            _groupKey(group.playlistId, group.title),
                        onFocusedOnBuild: () => _focusGroupKeyOnBuild = null,
                      ),
                    ),
                  ],
                ))),
      ],
    );
  }

  /// The top bar with the live groups' Sort button laid over it, at the
  /// groups column's right edge (it follows the tabs column's width as
  /// that opens and closes). Always the same Stack so the bar never
  /// remounts.
  Widget _withGroupSort({required bool showSort, required Widget topBar}) {
    final tabsWidth = _focusDepth > 0
        ? (_hidesPassedColumns ? 0.0 : 56.0)
        : (_compactUi ? 136.0 : (_largeUi ? 200.0 : 160.0));
    final groupsWidth = _compactUi ? 220.0 : (_largeUi ? 320.0 : 260.0);
    return Stack(
      children: [
        topBar,
        if (showSort)
          AnimatedPositioned(
            duration: _columnSlide,
            left: tabsWidth + 1,
            width: groupsWidth,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerRight,
              child: Focus(
                // In the groups column's focus scope: focusing it keeps
                // the groups column the active one.
                parentNode: _col1Scope,
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (node, event) {
                  if (event is KeyUpEvent) return KeyEventResult.ignored;
                  final key = event.logicalKey;
                  if (key == LogicalKeyboardKey.arrowDown) {
                    _firstGroupRowFocusNode.requestFocus();
                  } else if (key == LogicalKeyboardKey.arrowLeft) {
                    _moveColumnFocus(-1, 2);
                  } else if (key == LogicalKeyboardKey.arrowRight) {
                    _moveColumnFocus(1, 2);
                  } else if (key != LogicalKeyboardKey.arrowUp) {
                    return KeyEventResult.ignored;
                  }
                  return KeyEventResult.handled;
                },
                child: IconButton(
                  focusNode: _groupSortFocusNode,
                  iconSize: _largeUi ? 26 : 20,
                  visualDensity: VisualDensity.compact,
                  tooltip: tr('Sort groups'),
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showLiveGroupSort,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Groups rail for Movies/TV Shows — a fast way to jump to a category
  /// (see [_scrollToBrowseGroup]), brought back after removing it turned
  /// out to make finding a specific category slower, not simpler: without
  /// it, finding one meant scrolling through the whole poster catalog by
  /// hand instead of scanning a short list of names. Only lists categories
  /// that actually have a row to jump to right now — one that's still
  /// loading in the background isn't selectable here until it appears in
  /// the catalog below, at which point it shows up here too.
  List<M3uGroup> _browseRailGroups(PlaylistManager playlist,
      {bool includeHiddenPlaylists = false}) {
    // A category locked with the PIN is listed with a lock (its titles
    // load once the PIN opens it).
    final kind = _vodKind;
    final groups = (_tab == 'Movies'
            ? playlist.vodGroups.where((g) =>
                (!g.isHidden && g.channels.isNotEmpty) ||
                (g.isHidden && _columnLists(playlist, g)))
            : playlist.seriesGroups.where((g) =>
                (!g.isHidden &&
                    playlist
                        .visibleSeries(
                            playlistId: g.playlistId, categoryName: g.title)
                        .isNotEmpty) ||
                (g.isHidden && _columnLists(playlist, g))))
        // Hide the provider's categories (own groups): the groups instead.
        .where((g) =>
            !playlist.vodCategoryHiddenByGroups(kind, g.playlistId, g.title));
    return includeHiddenPlaylists
        ? groups.toList()
        : _withoutHiddenPlaylists(groups, _tabCategory);
  }

  Widget _buildBrowseGroupsColumn(PlaylistManager playlist,
      {required bool collapsed}) {
    if (_tab == _favouritesTab) {
      return _buildFavouritesRail(collapsed: collapsed);
    }
    final groups = _browseRailGroups(playlist);
    final allGroups = _browseRailGroups(playlist, includeHiddenPlaylists: true);
    final showCounts = context.watch<AppPreferences>().showGroupCounts;
    final whatsNew = !context.watch<AppPreferences>().hideWhatsNew;

    // Keyed by tab — reported directly, live: simply *scrolling* down the
    // groups column (never tapping/selecting a group at all) in Movies,
    // then switching to TV Shows, still landed the D-pad focus partway
    // down TV Shows' own list instead of at the top. Replacing the
    // ancestor FocusScopeNode on tab change (see _onTabChanged) wasn't
    // enough on its own: with no key distinguishing "row 15 in Movies"
    // from "row 15 in TV Shows", Flutter's own element reconciliation
    // treats them as the *same* conceptual widget at the same position
    // and reuses its Element (and the FocusNode that Element's Focus/
    // InkWell owns internally) rather than disposing and recreating it —
    // and FocusManager's primary-focus pointer follows that FocusNode
    // object itself, not any particular ancestor scope, so reparenting it
    // under a brand-new scope doesn't un-focus it either. A key tied to
    // the tab forces Flutter to genuinely discard and rebuild this whole
    // subtree — every row's Element and FocusNode included — instead of
    // patching it in place, whenever the tab actually changes.
    void showFavorites() {
      _endTabSearch();
      setState(() {
        _showFavorites = true;
        _showWhatsNew = false;
        _showHistory = false;
        if (_compact) _phonePage = 2;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollBrowseToTop();
      });
    }

    final history = !context.watch<AppPreferences>().hideBrowseHistory;
    final myGroups = _myVodGroupRailRows(playlist,
        collapsed: collapsed, showCounts: showCounts);
    final playlistsRow = _playlistsRow(allGroups, groups, playlist,
        collapsed: collapsed,
        rowsAbove: (whatsNew ? 4 : 3) +
            (history ? 1 : 0) +
            (_watchListFor(_tab).isNotEmpty ? 1 : 0) +
            myGroups.length);

    return ListView(
      key: ValueKey(_tab),
      controller: _groupsScroll,
      children: [
        // Pinned above the real categories, same shape as the Live TV
        // column's own "Favourites" entry — not a category, a view.
        // Settings > Appearance > Tabs can hide it.
        if (whatsNew)
          CompositedTransformTarget(
            link: _firstGroupLink,
            child: _SelectableRow(
              icon: Icons.new_releases,
              label: tr("What's New"),
              selected: _showWhatsNew,
              collapsed: collapsed,
              fontSize: _groupFontSize,
              focusNode: _firstGroupRowFocusNode,
              onTap: () => setState(() {
                _endTabSearch();
                if (!_showWhatsNew) _whatsNewArt.value = null;
                _showWhatsNew = true;
                _showFavorites = false;
                _showHistory = false;
                if (_compact) _phonePage = 2;
              }),
            ),
          ),
        // Hold Select = clear this tab's Favourites (after a confirm).
        CompositedTransformTarget(
          link: whatsNew ? _secondGroupLink : _firstGroupLink,
          child: HoldToActivate(
            onTap: showFavorites,
            onHold: _confirmClearFavorites,
            child: _SelectableRow(
              icon: Icons.star,
              label: tr('Favourites'),
              selected: _showFavorites,
              collapsed: collapsed,
              fontSize: _groupFontSize,
              // The top row when What's New is hidden.
              focusNode: whatsNew ? null : _firstGroupRowFocusNode,
              onTap: showFavorites,
              onLongPress: _confirmClearFavorites,
            ),
          ),
        ),
        // The titles watched, newest first (owner, 2026-12-11; Settings >
        // Appearance > Movies & TV Shows > History in Movies and TV Shows).
        // Hold Select = Delete watched history….
        if (history)
          HoldToActivate(
            onTap: _openBrowseHistory,
            onHold: _browseHistoryMenu,
            child: _SelectableRow(
              icon: Icons.history,
              label: tr('History'),
              selected: _showHistory,
              collapsed: collapsed,
              fontSize: _groupFontSize,
              onTap: _openBrowseHistory,
              onLongPress: _browseHistoryMenu,
            ),
          ),
        // Jumps to the Watch list row (only when this tab has one).
        if (_watchListFor(_tab).isNotEmpty)
          _SelectableRow(
            icon: Icons.bookmark_rounded,
            label: tr('Watch list'),
            selected: false,
            collapsed: collapsed,
            fontSize: _groupFontSize,
            onTap: () => _leaveWhatsNewThen(
                () => _scrollToBrowseGroup('', _watchListRowTitle)),
          ),
        // Hold Select = Expand catalog: every title of the tab (owner,
        // 2026-12-11); with Open groups as expanded catalog on, OK too.
        HoldToActivate(
          onTap: _openAll,
          onHold: _allMenu,
          child: _SelectableRow(
            icon: Icons.apps,
            label: tr('All'),
            selected: false,
            collapsed: collapsed,
            fontSize: _groupFontSize,
            focusNode: _allRowFocusNode,
            onTap: _openAll,
            onLongPress: _allMenu,
          ),
        ),
        // The viewer's own Movies / TV Shows groups (an AI made them).
        ...myGroups,
        if (playlistsRow != null) playlistsRow,
        ..._groupRowsWithPlaylistDividers(
          groups,
          playlist,
          collapsed: collapsed,
          rowBuilder: (group) => _GroupRow(
            key: ValueKey(_groupKey(group.playlistId, group.title)),
            icon: _groupLockIcon(playlist, group) ?? Icons.grid_view_rounded,
            label: group.shownTitle,
            count: showCounts &&
                    !playlist.isGroupLockedNow(
                        group.playlistId, group.title) &&
                    !group.isHidden
                ? playlist.browseGroupCount(_tab == 'Movies' ? 'vod' : 'series',
                    group.playlistId, group.title)
                : null,
            selected: false,
            collapsed: collapsed,
            fontSize: _groupFontSize,
            isFavorited:
                playlist.isGroupFavorited(group.playlistId, group.title),
            isPendingHide: _isPendingHide(
                playlist, group.playlistId, group.title, group.type),
            onTap: () => _ifGroupOpen(playlist, group, () {
              if (context.read<AppPreferences>().expandedBrowse) {
                _openExpandedCatalog(_tab == 'Movies' ? 'vod' : 'series',
                    group.playlistId, group.title);
              } else {
                _leaveWhatsNewThen(
                    () => _scrollToBrowseGroup(group.playlistId, group.title));
              }
            }, category: _tab == 'Movies' ? 'vod' : 'series'),
            onLongPress: () => _showGroupOptions(group.playlistId, group.title,
                category: _tab == 'Movies' ? 'vod' : 'series'),
            moving: _movingGroupKey == _groupKey(group.playlistId, group.title),
            onMove: (delta) =>
                _moveGroupStep(group.playlistId, group.title, delta),
            onMoveDone: _endGroupMove,
            focusOnBuild: _focusGroupKeyOnBuild ==
                _groupKey(group.playlistId, group.title),
            onFocusedOnBuild: () => _focusGroupKeyOnBuild = null,
          ),
        ),
      ],
    );
  }

  Widget _buildMainArea(PlaylistManager playlist, EpgService epg) {
    if (_tabSearchOpen && _tabSearchHere) {
      return Column(children: [
        _tabSearchField(),
        Expanded(
          child: _tabQuery.isEmpty
              ? (_tab == 'Movies'
                  ? _buildMoviesBrowse(playlist)
                  : _buildShowsBrowse(playlist))
              : _buildTabSearchResults(playlist),
        ),
      ]);
    }
    if (_tab == 'Movies') return _buildMoviesBrowse(playlist);
    if (_tab == _favouritesTab) return _buildFavouritesBrowse(playlist);
    return _buildShowsBrowse(playlist);
  }

  /// The Favourites tab's groups rail: Movies and TV Shows (each unless its
  /// tab is hidden), a jump to that kind's first row like the Movies tab's
  /// groups. None of that kind: says so.
  Widget _buildFavouritesRail({required bool collapsed}) {
    final prefs = context.watch<AppPreferences>();
    void jump(String rowTitle) {
      final row = _browseRowKeys.where((k) => k?.title == rowTitle).firstOrNull;
      if (row == null) {
        _noFavouritesYet();
        return;
      }
      _leaveWhatsNewThen(() => _scrollToBrowseGroup(row.playlistId, row.title));
    }

    // OK jumps to the kind's row; hold OK (long-press on touch) = the menu
    // with Expand catalog, as on a Movies / TV Shows group.
    Widget entry({
      required bool movies,
      required IconData icon,
      required String label,
      required FocusNode? focusNode,
    }) =>
        HoldToActivate(
          onTap: () => jump(
              movies ? _favouriteMoviesRowTitle : _favouriteShowsRowTitle),
          onHold: () => _favouritesKindMenu(movies: movies),
          child: _SelectableRow(
            icon: icon,
            label: label,
            selected: false,
            collapsed: collapsed,
            fontSize: _groupFontSize,
            focusNode: focusNode,
            onTap: () => jump(
                movies ? _favouriteMoviesRowTitle : _favouriteShowsRowTitle),
            onLongPress: () => _favouritesKindMenu(movies: movies),
          ),
        );

    return ListView(
      // Keyed by tab: see _buildBrowseGroupsColumn.
      key: ValueKey(_tab),
      controller: _groupsScroll,
      children: [
        if (!prefs.hideMovies)
          entry(
              movies: true,
              icon: Icons.movie,
              label: tr('Movies'),
              focusNode: _firstGroupRowFocusNode),
        if (!prefs.hideShows)
          entry(
              movies: false,
              icon: Icons.video_library,
              label: tr('TV Shows'),
              focusNode: prefs.hideMovies
                  ? _firstGroupRowFocusNode
                  : _favouriteShowsRailNode),
      ],
    );
  }

  void _noFavouritesYet() {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(tr('No favourites yet.')),
          duration: const Duration(seconds: 2)));
  }

  /// Hold OK on the Favourites tab's Movies / TV Shows entry (owner,
  /// 2026-12-09, a photo of the tab): the same hold menu a Movies / TV Shows
  /// group has, with Expand catalog.
  Future<void> _favouritesKindMenu({required bool movies}) async {
    final label = movies ? tr('Movies') : tr('TV Shows');
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        maxWidth: 280,
        title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        children: [
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop('expand'),
            child: Text(tr('Expand catalog')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted || choice != 'expand') return;
    _expandFavourites(movies: movies);
  }

  /// The viewer's starred movies or shows from every playlist as the Expand
  /// catalog grid, in the order the tab's row lists them (A-Z with Mix
  /// playlists, else playlist by playlist). Back returns to the rail entry
  /// it came from: an explicit refocus, as after a group's Expand catalog.
  void _expandFavourites({required bool movies}) {
    final playlist = context.read<PlaylistManager>();
    final mix = _mixFavorites;
    List<T> ordered<T>(List<T> items, String Function(T) nameOf) =>
        mix ? sortedByName(items, nameOf) : items;
    List<Channel>? channels;
    List<XtreamSeries>? series;
    if (movies) {
      channels = ordered(playlist.favoriteMovies, (c) => c.name);
    } else if (playlist.hasCatalogDb) {
      series = ordered(playlist.favoriteSeries, (s) => s.name);
    } else {
      // M3U show entries are channels: the grid lists them like movies.
      channels = ordered(playlist.favoriteShowChannels, (c) => c.name);
    }
    if ((channels ?? series!).isEmpty) {
      _noFavouritesYet();
      return;
    }
    final node = movies || context.read<AppPreferences>().hideMovies
        ? _firstGroupRowFocusNode
        : _favouriteShowsRailNode;
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => GroupCatalogScreen.favourites(
                title:
                    '${tr('Favourites')}  ·  ${movies ? tr('Movies') : tr('TV Shows')}',
                movies: channels,
                series: series)))
        .then((_) {
      if (!mounted) return;
      setState(() => _focusDepth = 1);
      _col1Scope.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Only a built node: a request on one that isn't attached is kept
        // and lands later (CLAUDE.md §10).
        if (_focusNodeBuilt(node)) node.requestFocus();
      });
    });
  }

  // --- Live TV / Favorites: translucent list over the live video ----------
  //
  // The channel list used to be an opaque column next to a separate video
  // preview column. Merged into one region instead: the video plays
  // full-bleed behind everything, and the channel list floats over its
  // left portion on a solid dark scrim — translucent enough that the live
  // stream is visibly playing behind it, opaque enough that channel names
  // stay clearly readable. A real blur (`BackdropFilter`) would look more
  // "glass", but blurring a live video texture every frame is real GPU
  // cost — not worth risking on the weaker Formuler/Firestick hardware
  // this app has spent this whole session getting stable.

  void _onGuideFocusChanged(Channel channel, EpgProgram? program) {
    _guideFocus.value = (channel, program);
    _scheduleFocusPreview(
        channel, () => _guideFocusedChannel?.id == channel.id);
  }

  /// The small live-preview box both guide views use — the Timeline
  /// guide's own top-left corner box, and (reused, not duplicated) the
  /// plain "Live" guide's inline preview pane. Shows whatever's actually
  /// playing, or an informational card for whatever's minimized, or
  /// "Nothing playing". [channel] is `PlaybackService.currentChannel`,
  /// always null on Windows — that service is never touched by
  /// `DesktopPlayerScreen`/`DesktopMiniPlayer` (see their own doc
  /// comments), so this box has to watch `DesktopMiniPlayer.instance
  /// .channel` directly there instead, or it permanently reads "Nothing
  /// playing"/"Select a channel to start watching" even with a live
  /// channel actually minimized (reported directly on both guide views,
  /// separately — this exact box, sitting right next to a working resume
  /// pill saying otherwise, reading as "the mini player doesn't work").
  /// The preview box with nothing playing: the highlighted channel's logo
  /// (clayts450, Discord 2026-11-20: with Preview on focus off it only
  /// ever said "Nothing playing"), else the "Nothing playing" card. The
  /// Live list's highlight (cleared when focus leaves it) wins over the
  /// Timeline guide's.
  Widget _idlePreview() {
    final nothing = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.tv_off, color: Colors.white54),
          const SizedBox(height: 6),
          Text(tr('Nothing playing'),
              style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
    return ListenableBuilder(
      listenable: Listenable.merge([_guideFocus, _liveListFocused]),
      builder: (context, _) {
        final listed = _liveListFocused.value;
        final channel = listed ?? _guideFocus.value.$1;
        final logo = channel?.logoUrl?.trim();
        final logoBox = logo == null || logo.isEmpty
            ? nothing
            : Padding(
                padding: const EdgeInsets.all(14),
                child: CachedNetworkImage(
                  key: ValueKey(logo),
                  imageUrl: logo,
                  fit: BoxFit.contain,
                  // A logo: decoded small (CLAUDE.md §10 (6)).
                  memCacheWidth: 320,
                  fadeInDuration: const Duration(milliseconds: 150),
                  placeholder: (_, __) => const SizedBox.shrink(),
                  errorWidget: (_, __, ___) => nothing,
                ),
              );
        if (channel == null) return logoBox;
        // Programme pictures from TMDB (.r.o.m.a.n., Discord 2026-12-07):
        // the highlighted programme (the Timeline's), else the one on now,
        // pictured over the box; the logo until it is in, and for good
        // without a TMDB key or with the switch off (ProgrammeArtBuilder).
        final program = (listed == null ? _guideFocus.value.$2 : null) ??
            context.read<EpgService>().getCurrentProgram(channel.epgId);
        final title = program?.title;
        if (title == null) return logoBox;
        // The guide's own picture first, then the game Sports Trak knows
        // the programme shows (a drawn poster), then TMDB's
        // (ProgrammePictureBuilder).
        return ProgrammePictureBuilder(
          channel: channel,
          start: program?.start,
          stop: program?.stop,
          title: title,
          logo: true,
          builder: (context, picture) => switch (picture) {
            ProgrammePicture(imageUrl: final url?) =>
              ProgrammeImageFill(url: url, fallback: logoBox),
            ProgrammePicture(game: final game?) => GamePoster(game: game),
            ProgrammePicture(tmdb: final art?) => ProgrammeArtPreview(
                art: art, title: title, fallback: logoBox),
            _ => logoBox,
          },
        );
      },
    );
  }

  Widget _buildTimelinePreviewBox(Channel? channel, {bool badges = true}) {
    // Settings > Interface > Live TV > Quality on the preview.
    final showBadges = badges && context.watch<AppPreferences>().previewBadges;
    if (usesMediaKit) {
      // A real video feed, unlike the first pass at this box — unlike
      // `video_player_hdr`'s platform views (see `LiveResumeHint`'s own
      // doc comment for the real multi-consumer rendering bug that caused
      // on mobile), `media_kit`'s texture-based rendering supports more
      // than one `Video` widget bound to the same controller at once, and
      // in practice only one is ever actually mounted at a time anyway —
      // this one unmounts (channel.value becomes null, via `take()`) in
      // the same frame `DesktopPlayerScreen`'s own mounts, never both at
      // once. `DesktopMiniPlayer.controller` is read-only here — this box
      // doesn't take ownership of the session, just renders it.
      return ValueListenableBuilder<Channel?>(
        valueListenable: DesktopMiniPlayer.instance.channel,
        builder: (context, minimized, _) {
          if (minimized == null) {
            return _idlePreview();
          }
          final controller = DesktopMiniPlayer.instance.controller;
          final remote = context.read<AppPreferences>().isTelevision;
          return ExcludeFocus(
            child: InkWell(
              onTap: () {
                final session = DesktopMiniPlayer.instance.take();
                if (session == null) return;
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DesktopPlayerScreen(
                          channel: minimized,
                          existingPlayer: session.$1,
                          existingController: session.$2,
                        )));
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (controller != null)
                    PlaneVideo(
                        player: controller.player,
                        why: 'the guide',
                        child: Video(
                            controller: controller,
                            controls: NoVideoControls,
                            pauseUponEnteringBackgroundMode:
                                mediaKitPausesInBackground))
                  else
                    const ColoredBox(color: Colors.black),
                  if (controller != null)
                    DesktopReconnectingBadge(
                        recovery: DesktopLiveRecovery.of(controller.player)),
                  // A remote (Apple TV): Android's preview, the picture and
                  // a spinner until it plays (owner, 2026-11-20).
                  if (controller != null && remote)
                    DesktopBufferingSpinner(player: controller.player),
                  // Stop: nothing plays, the app stays open (Windows user,
                  // 2026-11-14: only quitting stopped a channel).
                  if (!remote)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: IconButton(
                          iconSize: 18,
                          visualDensity: VisualDensity.compact,
                          tooltip: tr('Stop playback'),
                          icon: const Icon(Icons.stop, color: Colors.white),
                          onPressed: DesktopMiniPlayer.instance.clear,
                        ),
                      ),
                    ),
                  if (controller != null && showBadges)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IgnorePointer(
                        child: DesktopQualityBadges(
                            key: ObjectKey(controller.player),
                            player: controller.player),
                      ),
                    ),
                  if (!remote)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 20, 10, 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.8),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(minimized.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13)),
                            Text(tr('Click to resume'),
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }

    // Sports Trak / Settings / Search open with the opt-in workaround on
    // (see _pushOverLiveVideo).
    if (_videoHiddenForSports) return const ColoredBox(color: Colors.black);
    if (channel == null) return _idlePreview();
    return ExcludeFocus(
      // Excluded from focus, not just tap-only — this box sits directly
      // above the grid's top row, and default D-pad traversal reaching Up
      // from there would otherwise land here instead of stopping cleanly
      // at the guide's own edge.
      child: VideoTapLayer(
        // Off while the pane shows an error: its buttons need the taps.
        onTap: context.watch<PlaybackService>().error != null
            ? null
            : () => unawaited(_openPreviewFullScreen(channel)),
        // Same channel-id key as the full-size pane in the non-timeline
        // branch below — see the long comment there for why (stale-frame
        // vs. texture-teardown race). showControls: false — the full
        // title/seek/play-pause bar this draws by default doesn't fit a
        // box this small; reported directly as "stuck on" permanently
        // covering most of the preview. Tapping the bare video now jumps
        // to fullscreen instead of a separate button.
        child: VideoPlayerPane(
            key: ValueKey(channel.id),
            showEpgBar: false,
            showControls: false,
            showBadges: showBadges),
      ),
    );
  }

  /// Replaces [_buildTimelinePreviewBox] (and the description panel next
  /// to it) while [_timelineFilterActive] — reclaims that row's screen
  /// space for the filter input itself. The Android TV system on-screen
  /// keyboard docks at the bottom of the screen, and the guide below this
  /// row is already fairly short; shrinking this row down to just the
  /// field (see the `SizedBox(height: 56, ...)` wrapping it in
  /// [_buildLiveRegion]) is the only real lever available to keep the
  /// now-narrower filtered row list visible above wherever the keyboard
  /// ends up — whether that's actually enough headroom on a given real
  /// device can only be confirmed on hardware, not here.
  /// Real TV/remote-control devices (`isTelevision`) get
  /// [_TimelineVirtualKeyboard] instead of the `TextField` below — see its
  /// own doc comment for why: the system on-screen keyboard proved
  /// unreliable on real hardware (Formuler, Fire Stick) even after fixing
  /// a real focus-steal bug that was also contributing to it. Phone
  /// (touch) and Windows (physical keyboard) already work correctly with
  /// the plain `TextField` and must keep doing so unchanged — gated on
  /// `isTelevision` specifically (a device-category fact set once at
  /// launch from a native Leanback/TV-UI-mode check), not `layoutMode`
  /// (a user-togglable preference a phone could have set to "TV" for
  /// other reasons while still only having touch input) or
  /// `Platform.isWindows` (doesn't distinguish Android TV from phone at
  /// all).
  /// Computers: the guide's channel search as a small box above [below]
  /// (the programme description) instead of the whole preview row.
  Widget _withSmallFilter(bool small, Channel? channel, Widget below) =>
      small
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                    height: 44,
                    child: _buildTimelineFilterBar(channel, small: true)),
                const SizedBox(height: 8),
                Expanded(child: below),
              ],
            )
          : below;

  Widget _buildTimelineFilterBar(Channel? channel, {bool small = false}) {
    final isTv = context.watch<AppPreferences>().isTelevision;
    if (!isTv) {
      return Container(
        clipBehavior: Clip.antiAlias,
        // Centered, not top-pinned — this box keeps the normal preview
        // row's full height rather than collapsing (see the Column
        // children construction in _buildLiveRegion), so without this the
        // filter bar would otherwise sit awkwardly at the very top of a
        // tall, mostly-empty box.
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: Colors.white.withValues(alpha: 0.18), width: 1.5),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: small ? 0 : 8),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            Expanded(
              // tv-text-field-gate: exempt — opened on purpose by the filter
              // button, so the keyboard coming up at once is the point.
              child: TextField(
                controller: _timelineFilterController,
                // A fresh node, never previously focused, with autofocus —
                // the one thing confirmed to actually open the keyboard
                // reliably here. See _timelineFilterButtonFocusNode's doc
                // comment for why this isn't the shared button node.
                focusNode: _timelineFilterFieldFocusNode,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: tr('Filter channels in this group...'),
                  hintStyle: const TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                  isDense: small,
                ),
                onChanged: (value) =>
                    setState(() => _timelineFilterQuery = value),
              ),
            ),
            IconButton(
              tooltip: tr('Close filter'),
              icon: const Icon(Icons.close, color: Colors.white70, size: 18),
              onPressed: _closeTimelineFilter,
            ),
          ],
        ),
      );
    }
    // TV: half the width, translucent, with the live preview still
    // visible alongside (and faintly through) it — reported directly,
    // once the keyboard actually worked, that a full-width opaque panel
    // hid the still-playing video for no reason; nothing stops it from
    // staying visible underneath/beside a narrower, see-through one.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // Full-video mode: the video is already the full-screen layer
          // behind this — leave the slot empty instead of a second view.
          child: _fullVideo
              ? const SizedBox.shrink()
              : Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                        width: 1.5),
                  ),
                  child: _buildTimelinePreviewBox(channel),
                ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18), width: 1.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            // No mainAxisSize here — it must fill the full tight height
            // this Container passes straight through so the Expanded
            // keyboard grid below has real, bounded constraints to size
            // itself against (see the TV layout bug this already caused
            // once, now fixed, in git history for this file).
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.search, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _timelineFilterQuery.isEmpty
                            ? tr('Filter channels in this group...')
                            : _timelineFilterQuery,
                        style: TextStyle(
                            color: _timelineFilterQuery.isEmpty
                                ? Colors.white54
                                : Colors.white),
                      ),
                    ),
                    IconButton(
                      tooltip: tr('Close filter'),
                      icon: const Icon(Icons.close,
                          color: Colors.white70, size: 18),
                      onPressed: _closeTimelineFilter,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _TimelineVirtualKeyboard(
                    scope: _timelineKeyboardScope,
                    nodes: _timelineKeyboardNodes,
                    onChar: (c) => setState(() => _timelineFilterQuery += c),
                    onSpace: () => setState(() => _timelineFilterQuery += ' '),
                    onBackspace: () => setState(() {
                      if (_timelineFilterQuery.isNotEmpty) {
                        _timelineFilterQuery = _timelineFilterQuery.substring(
                            0, _timelineFilterQuery.length - 1);
                      }
                    }),
                    onClose: _closeTimelineFilter,
                    onExitDown: () =>
                        _timelineGuideKey.currentState?.focusEntry(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveRegion(PlaylistManager playlist, EpgService epg) {
    // Kick off the live channel list's first load the moment this tab is
    // actually shown — see ensureLiveChannelsLoaded's doc comment for why
    // it's no longer loaded eagerly on launch. Fire-and-forget/no-op once
    // loaded or already loading, same shape as the Movies/TV Shows
    // category kick-off in _buildMoviesBrowse.
    unawaited(playlist.ensureLiveChannelsLoaded());

    final playback = context.watch<PlaybackService>();
    // Only a genuinely live channel belongs in this preview — a movie/
    // episode isn't stopped just because its fullscreen view was left
    // (deliberately, so a phone's MiniPlayerBar / the live island can
    // resume it), so `currentChannel` can easily be a VOD item while
    // browsing this tab. Reported live: backing out of a movie made it
    // start playing inline here, in a pane that's supposed to be "what's
    // live right now" — confusing on a tab that has nothing to do with
    // movies at all.
    final rawChannel = playback.currentChannel;
    // Includes the explicit type of M3U movie/episode entries.
    final channel =
        rawChannel != null && (rawChannel.isLive || playback.catchup != null)
            ? rawChannel
            : null;

    // Opt-in alternate view (Settings > Theme > "Guide view") — see
    // _TimelineGuide's own doc comment. Checked after the two branches
    // above, not before: a favorited movies/shows group still needs its
    // own catalog UI regardless of this setting, same as it would with
    // the normal live-list view.
    if (context.watch<AppPreferences>().guideViewMode == 'timeline') {
      // A reduced, fixed-size preview plus a description panel stacked
      // *above* the guide (ynoTV's layout), rather than the guide taking
      // the whole region with no video at all — reported on real hardware
      // as "the live stream player never reduced". A Column, not a Stack:
      // the guide's own channel-label column has to start below the
      // header, not run underneath it. The groups column is a sibling of
      // this whole region in the outer Row, so it stays full height.
      // While filtering, the preview box/description panel are replaced
      // entirely by _buildTimelineFilterBar — reclaiming that row's
      // screen space for the guide below it is the only real lever
      // available against the system on-screen keyboard eating into an
      // already-small guide area once it pops up (see
      // _buildTimelineFilterBar's own doc comment).
      // Computers (owner, 2026-12-18): a small search box above the
      // programme description; the mini player stays. The whole-row bar
      // was for an on-screen keyboard, which a computer doesn't have.
      final smallFilter = _timelineFilterActive &&
          isDesktopTarget &&
          !_compact &&
          !context.read<AppPreferences>().isTelevision;
      final previewRow = _timelineFilterActive && !smallFilter
          ? _buildTimelineFilterBar(channel)
          : _compact
              // Portrait phone: no room beside the video for the
              // description panel — just the video, full width.
              ? Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                        width: 1.5),
                  ),
                  child: _buildTimelinePreviewBox(channel),
                )
              : LayoutBuilder(builder: (context, constraints) {
                  // 284px fits beside the description on a TV, but an
                  // unfolded phone (~720px) with tabs + groups open leaves
                  // the whole row narrower than that: give the video at
                  // most half the row there instead of overflowing.
                  final fixedPreviewWidth = constraints.maxWidth.isFinite
                      ? (constraints.maxWidth / 2)
                          .clamp(0.0, _shortScreen ? 100 * 16 / 9 : 284.0)
                      : 284.0;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Windows gets a proportionally wider video box (Expanded,
                      // instead of a fixed 284px) to match its own taller preview
                      // row below — a fixed width sized for the Android TV box's
                      // fixed 160px-tall row would look like a thin sliver once that
                      // row is several times taller on a resizable desktop window.
                      // Target platform, not dart:io: same on a device, but tests
                      // then get the layout they ask for on any host OS.
                      isDesktopTarget
                          ? Expanded(
                              // flex 2:1 against the description panel's flex 1 below
                              // (was 2:3, i.e. 40% of the row) — requested directly:
                              // extend the mini player right by at least 50%; 2:1
                              // gives it roughly two-thirds of the row (a ~67%
                              // increase from 40%), well past that minimum, since the
                              // live program description next to it doesn't need to
                              // be nearly that wide to stay readable.
                              flex: 2,
                              child: Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.18),
                                      width: 1.5),
                                ),
                                child: _buildTimelinePreviewBox(channel),
                              ),
                            )
                          // Full-video mode: the video is the screen-wide
                          // layer behind everything, this slot stays empty.
                          : _fullVideo
                              ? SizedBox(width: fixedPreviewWidth)
                              : Container(
                                  width: fixedPreviewWidth,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.18),
                                        width: 1.5),
                                  ),
                                  child: _buildTimelinePreviewBox(channel),
                                ),
                      Expanded(
                        flex: 1,
                        // Full-video mode: the description is a small card
                        // in the screen's top-right corner instead (drawn by
                        // build, _buildFullVideoNowCard) — this slot stays
                        // empty so the picture shows.
                        child: _withSmallFilter(
                          smallFilter,
                          channel,
                          _fullVideo
                              ? const SizedBox.shrink()
                              : ValueListenableBuilder<(Channel?, EpgProgram?)>(
                                  valueListenable: _guideFocus,
                                  builder: (context, focus, _) =>
                                      _GuideNowPanel(
                                    focusedChannel: focus.$1,
                                    focusedProgram: focus.$2,
                                    playingChannel: channel,
                                    epg: epg,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  );
                });

      final prefs = context.watch<AppPreferences>();
      // The full-video guide's 3-row layout below (not Expand, not the TV
      // filter keyboard's): the one that grows for a programme's details.
      final threeRowFullVideo = _fullVideo &&
          !(prefs.guideExpanded && !_timelineFilterActive) &&
          !(_timelineFilterActive && prefs.isTelevision);
      final inCatchup = _effectiveLiveGroup(playlist) == _catchupGroupSentinel;
      final guide = Focus(
        focusNode: _guideHoldFocus,
        child: _TimelineGuide(
          key: _timelineGuideKey,
          holdFocus: _guideHoldFocus,
          rowDetails: _fullVideo && prefs.guideRowDetails,
          detailsGrow: threeRowFullVideo ? _guideDetailsGrow : null,
          channels: _filteredLiveChannelsForGuide(playlist),
          empty: _lockedGroupNotice(playlist),
          epg: epg,
          anchor: _guideAnchor,
          initialRow: _guideInitialRow,
          initialCursor: _guideInitialCursor,
          initialScrollTop: _guideInitialScrollTop,
          // Moving into / out of the past remounts the guide on a new
          // window; the D-pad cursor carries over.
          onShiftWindow: (anchor, row, cursor, {scrollTop}) {
            setState(() {
              // Back to now: the Catch-up group shows all its channels again.
              if (anchor == null) _catchupJump = null;
              _guideAnchor = anchor;
              _guideInitialRow = row;
              _guideInitialCursor = cursor;
              _guideInitialScrollTop = scrollTop;
              _timelineGuideKey = GlobalKey();
            });
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _guideInitialRow = null;
              _guideInitialCursor = null;
              _guideInitialScrollTop = null;
            });
          },
          onOpenCatchup: (channel, at) {
            if (_movingChannel != null) {
              _endChannelMove();
              return;
            }
            if (_selection.value != null) {
              _toggleSelected(channel);
              return;
            }
            if (_timelineFilterActive) _closeTimelineFilter();
            _previewOrOpenCatchup(channel, at, resume: true);
          },
          // Closes the filter (if it's open) before actually opening the
          // channel — reported directly: picking a channel while filtering,
          // going fullscreen, then backing out left the filter keyboard
          // stuck open, since nothing on that whole round trip ever touched
          // _timelineFilterActive on its own.
          onOpen: (channel) {
            if (_movingChannel != null) {
              _endChannelMove();
              return;
            }
            if (_selection.value != null) {
              _toggleSelected(channel);
              return;
            }
            if (_timelineFilterActive) _closeTimelineFilter();
            _previewOrOpenChannel(channel);
          },
          movingChannelId: _movingChannel?.id,
          selection: _selection,
          playlistTags: !_mixFavorites,
          onFocusChanged: _onGuideFocusChanged,
          onShowOptions: _showChannelOptions,
          onWindowStale: () => setState(() => _timelineGuideKey = GlobalKey()),
          translucent: _fullVideo,
          filterFocusNode: _timelineFilterButtonFocusNode,
          onFilterToggle: _openTimelineFilter,
          // The Catch-up group: a day button beside the search button.
          dayFocusNode: inCatchup ? _catchupDayFocusNode : null,
          dayLabel: inCatchup ? _catchupDayLabel() : null,
          onPickDay: inCatchup ? _openCatchupDays : null,
          // While filtering, focus belongs to whichever input is actually
          // showing (the virtual keyboard's first key on TV, the TextField
          // elsewhere); otherwise to the button. Only the button is actually
          // mounted above the guide when not filtering, so requesting focus
          // on the field/keyboard here while inactive would land nowhere —
          // neither widget exists yet in that state.
          onReachedTop: () {
            if (!_timelineFilterActive) {
              _timelineFilterButtonFocusNode.requestFocus();
            } else if (context.read<AppPreferences>().isTelevision) {
              _timelineKeyboardNodes.first.first.requestFocus();
            } else {
              _timelineFilterFieldFocusNode.requestFocus();
            }
          },
        ),
      );

      // Expanded Timeline replaces the preview spacer with more guide rows.
      // The existing filter layout still owns its keyboard space when open.
      if (_fullVideo && prefs.guideExpanded && !_timelineFilterActive) {
        return _fullVideoScrim(guide);
      }

      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // The collapse to a taller keyboard-sized panel only applies on
        // real TV/remote devices — that's the one case using
        // _TimelineVirtualKeyboard (see _buildTimelineFilterBar), which
        // needs real room for its key grid. Gated on isTelevision
        // specifically, not Platform.isWindows: a phone with Layout
        // manually forced to "TV" still gets the plain TextField bar (see
        // _buildTimelineFilterBar) and must keep its normal layout too —
        // reported directly, of the Platform.isWindows-only version of
        // this check: "it takes the whole screen (eliminating the mini
        // player)... doesn't happen on Formuler," because Windows's normal
        // preview row is ~50% of the window (flex-based, see below) and
        // collapsing that to a small bar was a far more drastic, jarring
        // change than Android TV's fixed-160px starting point warranted.
        // Portrait phone: the video sits above the pages
        // (_buildPhoneColumns); only the filter bar stays here.
        children: _compact
            ? [
                if (_timelineFilterActive) ...[
                  SizedBox(height: 64, child: previewRow),
                  _frost
                      ? const SizedBox(height: 12)
                      : Divider(height: 12, color: _columnLineColor),
                ],
                Expanded(child: guide),
              ]
            : _timelineFilterActive &&
                    context.read<AppPreferences>().isTelevision
                ? [
                    SizedBox(height: 200, child: previewRow),
                    _frost
                      ? const SizedBox(height: 12)
                      : Divider(height: 12, color: _columnLineColor),
                    Expanded(child: _fullVideoScrim(guide, frostPanel: _fullVideo)),
                  ]
                // Target platform, like the preview row's width above.
                : isDesktopTarget
                    ? [
                        // Android TV's fixed 160px preview row read as the right
                        // ratio there (reported directly), but on a much taller,
                        // resizable PC window that same fixed height left the
                        // mini player tiny against a disproportionately dominant
                        // guide below it (roughly an 85/15 split in the guide's
                        // favor on a typical window). Flex-based instead of a
                        // fixed height, so it scales with the actual window
                        // instead of a constant tuned for a TV's screen — an even
                        // 50/50 split here cuts the guide's own share by well
                        // over 40% (85 -> 50) and gives the mini player a real,
                        // substantial size instead of the sliver it was, reported
                        // directly as still too small even after the preview
                        // itself got real video in it.
                        Expanded(flex: 1, child: previewRow),
                        _frost
                      ? const SizedBox(height: 12)
                      : Divider(height: 12, color: _columnLineColor),
                        Expanded(flex: 1, child: guide),
                      ]
                    : _fullVideo
                        // Full-video mode: a 3-row guide at the bottom,
                        // the video showing through everything above it.
                        ? [
                            Expanded(
                              child: LayoutBuilder(builder: (context, box) {
                                final height =
                                    _TimelineGuideState._rulerHeight +
                                        1 +
                                        // Same height in Compact guide: shorter
                                        // rows fit 4 channels instead of 3.
                                        // Compact UI: 5 whole rows (4.8 left
                                        // half a row showing).
                                        (_compactUi
                                            ? 5 *
                                                _TimelineGuideState
                                                    ._compactUiRowHeight
                                            : 3 *
                                                (_largeUi
                                                    ? _TimelineGuideState
                                                        ._largeUiRowHeight
                                                    : _TimelineGuideState
                                                        ._normalRowHeight));
                                // Room to grow into: the see-through space
                                // above, less a strip of picture.
                                _guideDetailsGrow.limit = math.max(
                                    0.0, box.maxHeight - 12 - height - 24);
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: previewRow),
                                    const SizedBox(height: 12),
                                    ValueListenableBuilder<double>(
                                      valueListenable: _guideDetailsGrow,
                                      builder: (context, grow, child) =>
                                          SizedBox(
                                              height: height + grow,
                                              child: child),
                                      child: _fullVideoScrim(guide, frostPanel: _fullVideo),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ]
                        : [
                            SizedBox(
                                height: _shortScreen ? 100 : 160,
                                child: previewRow),
                            _frost
                      ? const SizedBox(height: 12)
                      : Divider(height: 12, color: _columnLineColor),
                            Expanded(child: _fullVideoScrim(guide, frostPanel: _fullVideo)),
                          ],
      );
      // Frost theme: the preview and the guide on one glass panel (full
      // video: the guide's own smoked panel).
      // Portrait phone: the preview is above the pages, so the panel holds
      // the guide (and the filter bar) only.
      return _frost && !_fullVideo
          ? _frostPanel(column,
              inner: _compact
                  ? const EdgeInsets.only(top: 6)
                  : const EdgeInsets.all(10))
          : column;
    }

    // A thin rounded frame around the whole pane — same "frosted glass"
    // language as SettingsPanel/the new gradient background, so this reads
    // as a deliberate card floating on the gradient instead of a plain
    // rectangle with hard edges directly on the coloured background.
    // `Container.clipBehavior` (not a separate `ClipRRect`) so the border
    // and the rounding are one paint operation instead of two, and so the
    // channel-list scrim's own top-left/bottom-left corners (its
    // `Positioned` touches this Stack's edges directly) pick up the same
    // rounding for free. Reported as looking unpolished next to the
    // brighter Settings redesign — this pane is the one part of the main
    // screen that's still full-bleed video.
    // Portrait phone: the list can't float beside the video (it would
    // cover all of it) — video on top, list below.
    // The video itself is drawn once above the phone pages
    // (_buildPhoneColumns), so it stays on the groups page too.
    if (_compact) return _phoneFrostPage(_buildLiveList(playlist));

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.5),
      ),
      child: LayoutBuilder(builder: (context, box) {
        // The description card stays right of the list (it covered the
        // list when the groups column was open: owner photo, 2026-11-14).
        final cardWidth = math.min(440.0, box.maxWidth - 380 - 24);
        return TimedSubtree('region',
            child: Stack(
              children: [
                Positioned.fill(
                  // `channel` (`PlaybackService.currentChannel`) is always null
                  // on Windows — that service is never touched by
                  // `DesktopPlayerScreen`/`DesktopMiniPlayer` (see their own
                  // doc comments) — so this plain pane used to permanently read
                  // "Select a channel to start watching" there even with a
                  // live channel actually minimized, the exact same gap the
                  // Timeline guide's own preview box had before it was fixed to
                  // watch `DesktopMiniPlayer` directly. Reported directly as
                  // the same bug on this ("Live", non-timeline) guide view —
                  // reusing that already-fixed box here instead of duplicating
                  // its Windows-vs-not branching a second time. See its own doc
                  // comment for why rendering `DesktopMiniPlayer`'s video here
                  // is safe (no second simultaneous stream/audio consumer):
                  // `media_kit`'s texture-based rendering tolerates more than
                  // one `Video` widget on the same controller, and in practice
                  // only one is ever actually mounted at a time anyway.
                  child: _buildTimelinePreviewBox(channel),
                ),
                if (channel != null)
                  Positioned(
                    // A couple px further in than before — right up against the
                    // pane's own new rounded corner (above), an 8px inset let the
                    // button's circular edge clip visually into the curve.
                    top: 12,
                    right: 12,
                    child: IconButton.filledTonal(
                      tooltip: tr('Full screen'),
                      icon: const Icon(Icons.fullscreen),
                      onPressed: () =>
                          unawaited(_openPreviewFullScreen(channel)),
                    ),
                  ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  width: 380,
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.62),
                    // The video is behind the list: Refined finish rows stay
                    // see-through, as in the full-video Timeline guide.
                    child: RefinedFinishBackdrop(
                      translucent: true,
                      child: TimedSubtree('list',
                          child: _timed(
                              'listMake', () => _buildLiveList(playlist))),
                    ),
                  ),
                ),
                // "Updating TV guide…" over the video's top left, beside the
                // list, while a guide update runs (the Timeline guide shows
                // it on its hours line). Its own listener and layer.
                Positioned(
                  top: 12,
                  left: 380 + 12,
                  child: GuideUpdatingCue(progress: epg.updating),
                ),
                // The description sits right of the list, over the video, and
                // follows the highlighted channel (the playing one otherwise).
                if (cardWidth >= 220)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    width: cardWidth,
                    height: 190,
                    child: IgnorePointer(
                      child: ValueListenableBuilder<Channel?>(
                        valueListenable: _liveListFocused,
                        builder: (context, focused, _) {
                          final shown = focused ?? channel;
                          if (shown == null) return const SizedBox.shrink();
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.62),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _ProgramDetails(channel: shown, epg: epg),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ));
      }),
    );
  }

  void _toggleFavoriteWithFeedback(BuildContext context, Channel channel) {
    context.read<PlaylistManager>().toggleFavorite(channel);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(channel.isFavorite
          ? tr('Added to Favorites')
          : tr('Removed from Favorites')),
      duration: const Duration(seconds: 2),
    ));
  }

  /// Live TV only — for a duplicate feed within an otherwise-wanted group
  /// (e.g. the same channel offered in both HD and HEVC) that whole-group
  /// hiding can't target. `toggleChannelHidden` mutates the underlying
  /// Set synchronously before its own `await` (same shape as
  /// `toggleFavorite`/`Channel.isFavorite` above), so `isChannelHidden`
  /// already reflects the new state by the time the snackbar reads it.
  void _toggleHiddenWithFeedback(BuildContext context, Channel channel) {
    final playlist = context.read<PlaylistManager>();
    playlist.toggleChannelHidden(channel);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(playlist.isChannelHidden(channel)
          ? tr(
              'Hidden — find it again in Settings > Playlist Manager > Hidden Channels')
          : tr('Unhidden')),
      duration: const Duration(seconds: 2),
    ));
  }

  /// Hold OK on a movie poster: favourite, or mark watched / unwatched.
  /// [searchResult]: its place in the section's search ([_tabResults]).
  Future<void> _holdMovie(Channel movie,
      {bool details = false,
      bool inHistory = false,
      int? searchResult,
      String? ownGroup}) async {
    final watched = context.read<StorageService>().isFullyWatched(movie.id);
    final action = await showTitleHoldMenu(context,
        details: details,
        removeFromHistory: inHistory,
        removeFromGroup: ownGroup,
        // An M3U show entry on TV Shows is a channel: not a movie's group.
        addToGroup: _vodKind == 'vod',
        searchGrid: searchResult == null ? null : _tabGrid,
        title: movie.name,
        isFavorite: movie.isFavorite,
        watched: watched,
        external: ExternalPlayer.instance.canOpen(movie),
        playOnTv:
            PlayOnTvItems.channel(context.read<PlaylistManager>(), movie));
    if (!mounted || action == null) return;
    if (action == TitleHoldAction.removeFromGroup && ownGroup != null) {
      await context
          .read<PlaylistManager>()
          .removeFromVodGroup('vod', ownGroup, [movie.id]);
      return;
    }
    if (action == TitleHoldAction.addToGroup) {
      await addTitleToVodGroup(context,
          kind: 'vod', id: movie.id, name: movie.name);
      return;
    }
    if (action == TitleHoldAction.searchLayout) {
      _switchTabResults(searchResult!);
      return;
    }
    if (action == TitleHoldAction.removeFromHistory) {
      await _removeFromWatchHistory(movie);
      return;
    }
    if (action == TitleHoldAction.details) {
      _openMovie(movie);
      return;
    }
    if (action == TitleHoldAction.external) {
      await openInExternalPlayer(context, movie);
      if (mounted) setState(() {});
      return;
    }
    if (action == TitleHoldAction.favorite) {
      _toggleFavoriteWithFeedback(context, movie);
      return;
    }
    await setMovieWatched(context, movie,
        watched: action == TitleHoldAction.watched);
    if (mounted) setState(() {});
  }

  /// Hold OK on a show poster: favourite, or every episode watched /
  /// unwatched. [resume] (a Continue Watching card): the episode it plays,
  /// offered in the external player too.
  Future<void> _holdSeries(XtreamSeries series,
      {Channel? resume,
      bool details = false,
      bool inHistory = false,
      int? searchResult,
      String? ownGroup}) async {
    if (resume != null) {
      // Built from the history entry: its favourite state is the playlist's.
      series.isFavorite =
          context.read<PlaylistManager>().isSeriesFavorited(series.id);
    }
    final playlist = context.read<PlaylistManager>();
    final action = await showTitleHoldMenu(context,
        details: details,
        removeFromHistory: inHistory && resume != null,
        removeFromGroup: ownGroup,
        addToGroup: true,
        searchGrid: searchResult == null ? null : _tabGrid,
        title: series.name,
        isFavorite: series.isFavorite,
        external: resume != null && ExternalPlayer.instance.canOpen(resume),
        // A Continue Watching card: its episode, where it was left.
        playOnTv:
            (resume == null ? null : PlayOnTvItems.channel(playlist, resume)) ??
                PlayOnTvItems.show(playlist, series));
    if (!mounted || action == null) return;
    if (action == TitleHoldAction.removeFromGroup && ownGroup != null) {
      await playlist.removeFromVodGroup('series', ownGroup, [series.id]);
      return;
    }
    if (action == TitleHoldAction.addToGroup) {
      await addTitleToVodGroup(context,
          kind: 'series', id: series.id, name: series.name);
      return;
    }
    if (action == TitleHoldAction.searchLayout) {
      _switchTabResults(searchResult!);
      return;
    }
    if (action == TitleHoldAction.removeFromHistory && resume != null) {
      // Every episode of the show leaves the history.
      await _removeFromWatchHistory(resume);
      return;
    }
    if (action == TitleHoldAction.details) {
      _openSeries(series);
      return;
    }
    if (action == TitleHoldAction.external && resume != null) {
      await openInExternalPlayer(context, resume);
      if (mounted) setState(() {});
      return;
    }
    if (action == TitleHoldAction.favorite) {
      _toggleSeriesFavoriteWithFeedback(context, series);
      return;
    }
    await setSeriesWatched(context, series,
        watched: action == TitleHoldAction.watched);
    if (mounted) setState(() {});
  }

  /// Remove from watch history (a History card, a Continue Watching card):
  /// what Home's card does ([PlaybackService.removeFromHistory]: an episode
  /// takes its whole show; a movie paused on Trakt / Simkl stays hidden
  /// from Continue Watching). Resume points stay: playing it again carries
  /// on where it was.
  Future<void> _removeFromWatchHistory(Channel channel) async {
    await context.read<PlaybackService>().removeFromHistory(channel);
    if (!mounted) return;
    setState(() => _browseHistory?.removeWhere((e) =>
        e.channel.id == channel.id ||
        (channel.seriesId != null &&
            e.channel.seriesId == channel.seriesId &&
            e.channel.playlistId == channel.playlistId)));
  }

  void _toggleSeriesFavoriteWithFeedback(
      BuildContext context, XtreamSeries series) {
    context.read<PlaylistManager>().toggleSeriesFavorite(series);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(series.isFavorite
          ? tr('Added to Favorites')
          : tr('Removed from Favorites')),
      duration: const Duration(seconds: 2),
    ));
  }

  Widget _buildLiveList(PlaylistManager playlist) {
    final channels = _currentLiveChannels(playlist);
    // Favourites from two or more playlists: a playlist label above each
    // playlist run's first channel (manual order can mix playlists).
    // Inside the row's item, not an extra list item, so row indexes stay
    // what _restoreLiveFocus expects.
    final labelPlaylists = !_mixFavorites &&
        (_selectedGroup ?? _effectiveLiveGroup(playlist)) ==
            _favoritesGroupSentinel &&
        channels.map((c) => c.playlistId).toSet().length > 1;

    if (channels.isEmpty) {
      final locked = _lockedGroupNotice(playlist);
      if (locked != null) return locked;
      return Center(
        child: Text(
          _selectedGroup == _favoritesGroupSentinel
              ? tr(
                  'No favorite channels yet — press Down while watching one to add it.')
              : _selectedGroup == _historyColorKey
                  ? tr('No channels watched yet.')
                  : _selectedGroup == _catchupGroupSentinel
                  ? tr('No channels with catch-up.')
                  : _selectedGroup == _recentGroupSentinel
                      ? tr('No channels added in the last 14 days.')
                      : tr('No channels found.'),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Consumer<PlaybackService>(
      builder: (context, playback, _) => ListView.builder(
        // Keyed by which group is actually showing — without this,
        // switching groups (including the Live TV tab's own "Favourites"
        // entry) left Flutter free to reuse each row's Element/FocusNode
        // positionally across completely different channel lists, the
        // same class of cross-list focus leak already fixed elsewhere in
        // this file (the browse groups rail, the tabs-to-groups column
        // jump). Confirmed as the actual cause of a reused row's own
        // `HoldToActivate` state receiving a stray key-up event meant for
        // whatever was tapped in the groups column, auto-"pressing" it —
        // reported directly as the first favourite channel launching into
        // fullscreen on its own. A key here forces a genuinely fresh
        // Element (and fresh `HoldToActivate` state) every time.
        key: ValueKey(
            '$_tab::${_selectedGroup ?? _effectiveLiveGroup(playlist)}'),
        controller: _liveListController,
        itemCount: channels.length,
        itemBuilder: (context, i) {
          final channel = channels[i];
          final row = TimedSubtree('row',
              child:
                  _timed('rowMake', () => _buildLiveRow(playback, channel, i)));
          if (!labelPlaylists ||
              (i > 0 && channels[i - 1].playlistId == channel.playlistId)) {
            return row;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PlaylistDividerRow(
                name: playlist.playlistNameFor(channel.playlistId),
                collapsed: false,
              ),
              row,
            ],
          );
        },
      ),
    );
  }

  Widget _buildLiveRow(PlaybackService playback, Channel channel, int i) {
    final isSelected = playback.liveChannel?.id == channel.id;
    final isMoving = _movingChannel?.id == channel.id;
    // The trailing star used to be independently D-pad-focusable (a
    // plain IconButton) — reported directly: moving down the list
    // would land the cursor on the star instead of the next channel,
    // so "select" toggled favorite instead of playing. Long-press
    // does what tapping the star used to (matches the group-favorite
    // gesture elsewhere), and the star itself is excluded from focus
    // traversal so D-pad Up/Down only ever stops on the row itself.
    // `_SelectableRow`'s own `onLongPress` only fires from a touch/
    // mouse long-press though (InkWell.onLongPress is touch-only) —
    // HoldToActivate adds the equivalent for a *held* remote Select
    // key, which is the case that actually matters on real hardware.
    // Hold opens the channel menu (favourite, hide, Move Up / Down) — the
    // same one the Timeline guide's hold opens.
    // Logos only: a logo twice as wide in the name's place and the
    // programme on its line; no logo = the name as usual.
    final logoOnly = _logosOnly && (channel.logoUrl?.isNotEmpty ?? false);
    final logoWidth = logoOnly ? _liveLogoSize * 2 : _liveLogoSize;
    Widget logoOnlyName() => Align(
        alignment: Alignment.centerLeft,
        child: Text(channel.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11)));
    final row = HoldToActivate(
      onTap: () => isMoving
          ? _endChannelMove()
          : _selection.value != null
              ? _toggleSelected(channel)
              : _previewOrOpenChannel(channel),
      onHold: () => isMoving ? _endChannelMove() : _showChannelOptions(channel),
      child: _SelectableRow(
        selected: isSelected || isMoving,
        focusNode: isMoving
            ? _movingChannelFocusNode
            : isSelected
                ? _currentChannelFocusNode
                : (i == 0 ? _firstLiveChannelFocusNode : null),
        onTap: () => isMoving
            ? _endChannelMove()
            : _selection.value != null
                ? _toggleSelected(channel)
                : _previewOrOpenChannel(channel),
        onLongPress: () =>
            isMoving ? _endChannelMove() : _showChannelOptions(channel),
        leading: SizedBox(
          width: logoWidth,
          height: _liveLogoSize,
          child: (channel.logoUrl != null && channel.logoUrl!.isNotEmpty)
              ? CachedNetworkImage(
                  imageUrl: channel.logoUrl!,
                  fit: BoxFit.contain,
                  // Width only: with a height too the decode is stretched
                  // to that exact square (a wide logo came out squashed).
                  memCacheWidth:
                      (logoWidth * MediaQuery.of(context).devicePixelRatio)
                          .round(),
                  // Logos only: the name while the logo loads (a slow cache
                  // after Media Hub left the column blank) and when it
                  // doesn't load; the swap is instant, no fade per row.
                  placeholder: logoOnly ? (_, __) => logoOnlyName() : null,
                  fadeInDuration: logoOnly
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  fadeOutDuration: logoOnly
                      ? Duration.zero
                      : const Duration(milliseconds: 1000),
                  errorWidget: (_, __, ___) =>
                      logoOnly ? logoOnlyName() : const Icon(Icons.tv))
              : const Icon(Icons.tv),
        ),
        label: channel.name,
        // The programme takes the name's line.
        labelBuilder: logoOnly
            ? (style) =>
                _CurrentProgramLine(channelId: channel.epgId, style: style)
            : null,
        // epgId (rawId, or a manual override), not the composite `id`
        // — see
        // PlaylistManager.knownChannelIdsFor's doc comment.
        subtitle:
            logoOnly ? null : _CurrentProgramLine(channelId: channel.epgId),
        trailing: ExcludeFocus(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RecDot(channel: channel),
              Real4kTag(channelId: channel.id),
              _SelectionCheck(_selection, channel.id),
              if (isMoving)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.swap_vert, color: Colors.amber),
                ),
              // No hide / favourite buttons (owner, 2026-11-14): both are
              // in the hold OK menu (_showChannelOptions), like the
              // Timeline guide.
            ],
          ),
        ),
      ),
    );
    // Listen-only (CLAUDE.md §10): the description card follows focus.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (has) {
        if (has) {
          _liveListFocused.value = channel;
          _scheduleFocusPreview(
              channel, () => _liveListFocused.value?.id == channel.id);
        } else if (_liveListFocused.value?.id == channel.id) {
          _liveListFocused.value = null;
        }
      },
      child: row,
    );
  }

  // --- Movies / TV Shows: poster-row browse ---------------------------------
  //
  // No group-picker column — the browse view already organizes everything
  // by category via row headers, so a separate "pick a group" step was
  // just showing an empty row until that one category happened to be
  // fetched. Straight from the tab into the catalog instead.

  /// A "Continue Watching" row built from [PlaybackService.recentlyPlayed],
  /// filtered to items of the right content type (movies vs. episodes, via
  /// their `xt_vod_`/`xt_ep_` id prefix from [XtreamApiService]) that
  /// actually have a saved resume position. Null when there's nothing to
  /// resume, so callers can skip it entirely rather than render an empty row.
  Widget? _buildContinueWatchingRow(
      {required String idPrefix, required void Function(Channel) onTap}) {
    final playback = context.watch<PlaybackService>();
    final storage = context.read<StorageService>();
    final playlist = context.read<PlaylistManager>();
    var items = playback.recentlyPlayed
        .where((c) =>
            c.rawId.startsWith(idPrefix) && storage.getLastPosition(c.id) > 0)
        .toList();

    // Episodes: one card per *show*, not per episode. recentlyPlayed is
    // newest-first, so the first episode seen for a given series is the
    // one actually being resumed — without this, finishing episode 4 and
    // starting episode 5 of the same show showed up as two separate
    // cards, and the older one no longer even reflected where playback
    // actually was.
    final isEpisodes = idPrefix == 'xt_ep_';
    if (isEpisodes) {
      final seenSeries = <int>{};
      items = [
        for (final c in items)
          if (c.seriesId == null || seenSeries.add(c.seriesId!)) c
      ];
    } else {
      items = TrackerSync.instance.withPausedMovies(items, storage);
    }

    if (items.isEmpty) return null;
    return KeyedSubtree(
      key: _continueWatchingRowKey,
      child: _CategoryRow<Channel>(
        title: tr('Continue Watching'),
        items: items,
        itemBuilder: (c, index) {
          // A show resumes into its season/episode list (so the user can
          // actually see what's next and how far along they are), not
          // straight back into playback the way a movie does.
          final asSeries = isEpisodes && c.seriesId != null;
          final title = asSeries ? (c.seriesName ?? c.name) : c.name;
          final imageUrl =
              asSeries ? (c.seriesCoverUrl ?? c.logoUrl) : c.logoUrl;
          XtreamSeries show() => XtreamSeries(
                seriesId: c.seriesId!,
                playlistId: c.playlistId,
                name: c.seriesName ?? c.name,
                categoryId: '',
                coverUrl: c.seriesCoverUrl,
              );
          return PosterCard(
            title: title,
            imageUrl: imageUrl,
            rating: c.rating,
            watched: storage.isFullyWatched(c.id),
            progressFraction: storage.getWatchedFraction(c.id),
            cardWidth: _browsePosterWidth,
            cardPosterHeight: _browsePosterHeight,
            wideStyle: _wideBrowseCards,
            backdropUrl: asSeries ? null : c.anyBackdropUrl,
            artKey: c.id,
            loadBackdrop: asSeries ? null : _movieBackdropLoader(c),
            tapToPreview: _touchPreview,
            focusNode: index == 0 ? _continueWatchingFirstFocusNode : null,
            // Hold OK: the title's menu, with Open in external player for
            // what OK would resume (owner on 1158: the row had no hold).
            // Details first: the title's own page (an episode with no show
            // to open has none).
            onToggleFavorite: () => asSeries
                ? _holdSeries(show(), resume: c, details: true, inHistory: true)
                : _holdMovie(c,
                    details: idPrefix == 'xt_vod_', inHistory: true),
            onTap: () => asSeries ? _openSeries(show()) : onTap(c),
            onFocusGained: () {
              // asSeries alone isn't a safe "definitely a movie" proxy —
              // an episode with no resolvable seriesId still isn't a
              // movie, and would hit the wrong API call (get_vod_info on
              // an episode's raw id) if it fell into that branch below.
              if (asSeries) {
                final series = XtreamSeries(
                  seriesId: c.seriesId!,
                  playlistId: c.playlistId,
                  name: c.seriesName ?? c.name,
                  categoryId: '',
                  coverUrl: c.seriesCoverUrl,
                );
                _updateBrowseFocus(
                  playlist: playlist,
                  id: series.id,
                  title: title,
                  imageUrl: imageUrl,
                  backdropUrl: c.backdropUrl ?? series.anyBackdropUrl,
                  backdropOf: () => series.anyBackdropUrl,
                  fetchDescription: () =>
                      playlist.getHeroSeriesDescription(series),
                );
              } else if (idPrefix == 'xt_vod_') {
                _updateBrowseFocus(
                  playlist: playlist,
                  id: c.id,
                  title: title,
                  imageUrl: imageUrl,
                  backdropUrl: c.anyBackdropUrl,
                  backdropOf: () => c.anyBackdropUrl,
                  fetchDescription: () => playlist.getHeroVodDescription(c),
                );
              } else {
                // An episode with no seriesId to resolve — nothing
                // sensible to fetch a plot for.
                _updateBrowseFocus(
                  playlist: playlist,
                  id: c.id,
                  title: title,
                  imageUrl: imageUrl,
                  backdropUrl: c.backdropUrl,
                  fetchDescription: () => Future.value(null),
                );
              }
              _ensureRowVisible(_continueWatchingRowKey);
              // Always row 0 when present — see _browseRowKeys' doc
              // comment, it's always inserted first.
              _setFocusedBrowseRow(0);
            },
          );
        },
      ),
    );
  }

  /// Pseudo-group title of the browse "Watch list" row in
  /// [_browseRowKeys] (playlistId ''), like [_favoritesRowTitle].
  static const _watchListRowTitle = '__watch_list__';

  void _watchListChanged() {
    if (mounted) setState(() {});
  }

  /// This tab's titles on the viewer's watch list (Movies: IPTV movies,
  /// TV Shows: IPTV shows), newest first.
  List<WatchListItem> _watchListFor(String tab) => [
        for (final i in WatchList.instance.load(context.read<StorageService>()))
          if (tab == 'Movies'
              ? i.channel != null && !i.channel!.isLive
              : i.series != null)
            i
      ];

  /// Hold OK on a card in the Watch list row: Mark as done (a check, the
  /// title moves after the others) / Remove from watch list.
  Future<void> _watchListMenu(WatchListItem item) =>
      showWatchListItemMenu(context, item);

  /// The "Watch list" row under Continue Watching (not in the Favourites
  /// view): the viewer's own list, filled from a movie / show page's Watch
  /// list button or by Vesper AI. Hold OK on a card: Mark as done / Remove
  /// from watch list.
  Widget? _buildWatchListRow<T>({
    required List<T> items,
    required int rowIndex,
    required Widget Function(T item, _FavoriteCardExtras extras) card,
  }) {
    if (items.isEmpty) return null;
    final rowKey = _keyForGroup('', _watchListRowTitle);
    return KeyedSubtree(
      key: rowKey,
      child: _CategoryRow<T>(
        title: tr('Watch list'),
        items: items,
        itemBuilder: (item, index) => card(
          item,
          (
            focusNode: index == 0
                ? _firstPosterFocusNodeForGroup('', _watchListRowTitle)
                : null,
            onFocused: () {
              _ensureRowVisible(rowKey);
              _setFocusedBrowseRow(rowIndex);
            },
            row: (playlistId: '', title: _watchListRowTitle),
          ),
        ),
      ),
    );
  }

  /// Pseudo-group title of the browse "Favourites" rows in
  /// [_browseRowKeys] (playlistId = the row's playlist), so they reuse the
  /// per-group row key / first-poster focus node machinery.
  static const _favoritesRowTitle = '__favorites__';

  /// The starred movies/shows, right under Continue Watching (this
  /// replaced the old Favorites tab): one row, or one row per playlist
  /// ("Favourites · name") when they come from two or more playlists —
  /// the favorite getters already group items by playlist.
  /// [firstRowIndex] = the first row's index in the browse rows. The
  /// Favourites tab names its rows Movies / TV Shows ([label]) under their
  /// own pseudo-group titles ([rowTitle]).
  ({List<Widget> rows, List<({String playlistId, String title})> keys})
      _buildFavoritesBrowseRows<T>({
    required List<T> items,
    required int firstRowIndex,
    required String Function(T) playlistIdOf,
    required String Function(T) nameOf,
    required Widget Function(T item, _FavoriteCardExtras extras) card,
    String rowTitle = _favoritesRowTitle,
    String? label,
  }) {
    final title = label ?? tr('Favourites');
    final chunks = <List<T>>[];
    if (_mixFavorites) {
      // One A-Z row across playlists (Settings > General > Favourites).
      if (items.isNotEmpty) chunks.add(sortedByName(items, nameOf));
    } else {
      for (final item in items) {
        if (chunks.isEmpty ||
            playlistIdOf(chunks.last.first) != playlistIdOf(item)) {
          chunks.add([item]);
        } else {
          chunks.last.add(item);
        }
      }
    }
    final playlist = context.read<PlaylistManager>();
    final rows = <Widget>[];
    final keys = <({String playlistId, String title})>[];
    for (final (i, chunk) in chunks.indexed) {
      final playlistId = playlistIdOf(chunk.first);
      final rowKey = _keyForGroup(playlistId, rowTitle);
      final rowIndex = firstRowIndex + i;
      final name = playlist.playlistNameFor(playlistId);
      keys.add((playlistId: playlistId, title: rowTitle));
      rows.add(KeyedSubtree(
        key: rowKey,
        child: _CategoryRow<T>(
          title:
              chunks.length > 1 && name.isNotEmpty ? '$title · $name' : title,
          items: chunk,
          itemBuilder: (item, index) => card(
            item,
            (
              focusNode: index == 0
                  ? _firstPosterFocusNodeForGroup(playlistId, rowTitle)
                  : null,
              onFocused: () {
                _ensureRowVisible(rowKey);
                _setFocusedBrowseRow(rowIndex);
              },
              row: (playlistId: playlistId, title: rowTitle),
            ),
          ),
        ),
      ));
    }
    return (rows: rows, keys: keys);
  }

  /// Pseudo-group titles of the Favourites tab's rows in [_browseRowKeys]
  /// (playlistId = the row's playlist), like [_favoritesRowTitle].
  static const _favouriteMoviesRowTitle = '__favourite_movies__';
  static const _favouriteShowsRowTitle = '__favourite_shows__';

  /// The Favourites tab (Settings > Appearance > Tabs > Favourites, owner
  /// 2026-12-05): the favourite movies, then the favourite shows, as the
  /// Movies / TV Shows tabs' Favourites view lists them (starred titles,
  /// one row per playlist or one A-Z row with Mix playlists; not the
  /// favourite groups). A kind whose tab is hidden stays out. OK opens the
  /// title's page (Back lands on its row again), hold OK its menu, Remove
  /// from Favourites first. Rebuilt on every PlaylistManager change like
  /// the other browse tabs ([_onPlaylistChanged]): a removed star goes at
  /// once.
  Widget _buildFavouritesBrowse(PlaylistManager playlist) {
    unawaited(playlist.ensureFavoriteCatalogLoaded());
    final prefs = context.read<AppPreferences>();
    final storage = context.read<StorageService>();
    PosterCard movieCard(Channel c, _FavoriteCardExtras x,
            {bool plot = true}) =>
        PosterCard(
          title: c.name,
          imageUrl: c.logoUrl,
          rating: c.rating,
          watched: storage.isFullyWatched(c.id),
          progressFraction: storage.getWatchedFraction(c.id),
          cardWidth: _browsePosterWidth,
          cardPosterHeight: _browsePosterHeight,
          wideStyle: _wideBrowseCards,
          backdropUrl: c.anyBackdropUrl,
          artKey: c.id,
          loadBackdrop: _movieBackdropLoader(c),
          tapToPreview: _touchPreview,
          focusNode: x.focusNode,
          isFavorite: true,
          onToggleFavorite: () => _holdMovie(c),
          onTap: () => _openMovie(c,
              groupPlaylistId: x.row.playlistId, groupTitle: x.row.title),
          onFocusGained: () {
            _updateBrowseFocus(
              playlist: playlist,
              id: c.id,
              title: c.name,
              imageUrl: c.logoUrl,
              backdropUrl: plot ? c.anyBackdropUrl : c.backdropUrl,
              backdropOf: plot ? () => c.anyBackdropUrl : null,
              // An M3U show outside the catalog database has no plot to
              // ask for (the TV Shows tab's own rows do the same).
              fetchDescription: plot
                  ? () => playlist.getHeroVodDescription(c)
                  : () => Future.value(null),
            );
            x.onFocused();
          },
        );
    final movies = _buildFavoritesBrowseRows<Channel>(
      items: prefs.hideMovies ? const [] : playlist.favoriteMovies,
      firstRowIndex: 0,
      rowTitle: _favouriteMoviesRowTitle,
      label: tr('Movies'),
      playlistIdOf: (c) => c.playlistId,
      nameOf: (c) => c.name,
      card: movieCard,
    );
    // The TV Shows tab's choice: catalog shows, else M3U show entries.
    final shows = playlist.hasCatalogDb
        ? _buildFavoritesBrowseRows<XtreamSeries>(
            items: prefs.hideShows ? const [] : playlist.favoriteSeries,
            firstRowIndex: movies.rows.length,
            rowTitle: _favouriteShowsRowTitle,
            label: tr('TV Shows'),
            playlistIdOf: (s) => s.playlistId,
            nameOf: (s) => s.name,
            card: (s, x) => PosterCard(
              title: s.name,
              imageUrl: s.coverUrl,
              rating: s.rating,
              cardWidth: _browsePosterWidth,
              cardPosterHeight: _browsePosterHeight,
              wideStyle: _wideBrowseCards,
              backdropUrl: s.anyBackdropUrl,
              artKey: s.id,
              loadBackdrop: _seriesBackdropLoader(s),
              tapToPreview: _touchPreview,
              focusNode: x.focusNode,
              isFavorite: true,
              onToggleFavorite: () => _holdSeries(s),
              onTap: () => _openSeries(s,
                  groupPlaylistId: x.row.playlistId, groupTitle: x.row.title),
              onFocusGained: () {
                _updateBrowseFocus(
                  playlist: playlist,
                  id: s.id,
                  title: s.name,
                  imageUrl: s.coverUrl,
                  backdropUrl: s.anyBackdropUrl,
                  backdropOf: () => s.anyBackdropUrl,
                  fetchDescription: () => playlist.getHeroSeriesDescription(s),
                );
                x.onFocused();
              },
            ),
          )
        : _buildFavoritesBrowseRows<Channel>(
            items: prefs.hideShows ? const [] : playlist.favoriteShowChannels,
            firstRowIndex: movies.rows.length,
            rowTitle: _favouriteShowsRowTitle,
            label: tr('TV Shows'),
            playlistIdOf: (c) => c.playlistId,
            nameOf: (c) => c.name,
            card: (c, x) => movieCard(c, x, plot: false),
          );
    final rows = [...movies.rows, ...shows.rows];
    // See _browseRowKeys' doc comment: parallel to `rows`, same order.
    _browseRowKeys = [...movies.keys, ...shows.keys];
    return _buildBrowseScaffold(
      rows: rows,
      emptyText: rows.isEmpty ? tr('No favourites yet.') : null,
    );
  }

  Widget _buildMoviesBrowse(PlaylistManager playlist) {
    if (_showHistory) return _buildHistoryBrowse(playlist);
    if (_showFavorites) unawaited(playlist.ensureFavoriteCatalogLoaded());
    // !isHidden matters here, not just in the groups quick-jump column —
    // without it, a category filtered out via the content filter or Group
    // Management still showed up in the actual catalog, just missing from
    // the shortcut list pointing at it.
    final storage = context.read<StorageService>();
    final visibleGroups = _withoutHiddenPlaylists(
        playlist.vodGroups.where((g) =>
            !g.isHidden &&
            !playlist.vodCategoryHiddenByGroups('vod', g.playlistId, g.title)),
        'vod');
    // Kick off the first load for every visible category that isn't
    // loaded yet (fire-and-forget, concurrency-capped — see
    // ensureCategoriesLoaded's doc comment for why a plain per-category
    // loop here caused a real ANR on a brand-new provider with hundreds of
    // categories). Needed since disabling the automatic background warm-up
    // (a real ANR fix on a large catalog) otherwise left nothing to ever
    // trigger a category's *first* load on a plain relaunch: this row list
    // only shows categories that already have items, and the groups
    // quick-jump column requires the same — with nothing pre-populating
    // them, Movies/TV Shows was stuck forever on "Loading movie
    // categories...". Grouped by playlistId first — ensureCategoriesLoaded
    // now targets one specific playlist's session, so a merged list
    // spanning more than one playlist needs one call per playlist.
    for (final entry
        in _groupByPlaylist(visibleGroups.where((g) => g.channels.isEmpty))) {
      unawaited(playlist.ensureCategoriesLoaded(
          entry.playlistId, entry.groups.map((g) => g.title), 'vod'));
    }
    if (_showWhatsNew) {
      return _WhatsNewCarousel<Channel>(
        // A wider pool: the carousel shows the ones with backdrops first.
        loadItems: () => playlist.whatsNewVod(limit: 10),
        titleOf: (c) => c.name,
        imageUrlOf: (c) => c.posterUrl ?? c.logoUrl,
        backdropUrlOf: (c) => c.anyBackdropUrl,
        ratingOf: (c) => c.rating,
        yearOf: (c) => c.knownYear,
        art: _whatsNewArt,
        ownBackdrop: _compact,
        // One get_vod_info per shown slide per session (cached) — brings
        // the provider's backdrop when TMDB has none.
        prefetch: playlist.getHeroVodDescription,
        onOpen: _openMovie,
        playFocusNode: _moviesWhatsNewPlayFocusNode,
        emptyText: tr('No recently added movies yet'),
      );
    }
    // Favourites view: starred movies, then only the favourited groups.
    final groupsWithItems = visibleGroups
        .where((g) =>
            g.channels.isNotEmpty &&
            (!_showFavorites ||
                playlist.isGroupFavorited(g.playlistId, g.title)))
        .toList();
    final continueRow = _showFavorites
        ? null
        : _buildContinueWatchingRow(idPrefix: 'xt_vod_', onTap: _openMovie);
    final watchItems =
        _showFavorites ? const <WatchListItem>[] : _watchListFor('Movies');
    final watchRow = _buildWatchListRow<WatchListItem>(
      items: watchItems,
      rowIndex: continueRow != null ? 1 : 0,
      card: (i, x) {
        final c = i.channel!;
        return PosterCard(
          title: c.name,
          imageUrl: c.logoUrl,
          rating: c.rating,
          watched: i.isDone || storage.isFullyWatched(c.id),
          progressFraction: storage.getWatchedFraction(c.id),
          cardWidth: _browsePosterWidth,
          cardPosterHeight: _browsePosterHeight,
          wideStyle: _wideBrowseCards,
          backdropUrl: c.anyBackdropUrl,
          artKey: c.id,
          loadBackdrop: _movieBackdropLoader(c),
          tapToPreview: _touchPreview,
          focusNode: x.focusNode,
          onToggleFavorite: () => _watchListMenu(i),
          onTap: () => _openMovie(c),
          onFocusGained: () {
            _updateBrowseFocus(
              playlist: playlist,
              id: c.id,
              title: c.name,
              imageUrl: c.logoUrl,
              backdropUrl: c.anyBackdropUrl,
              backdropOf: () => c.anyBackdropUrl,
              fetchDescription: () => playlist.getHeroVodDescription(c),
            );
            x.onFocused();
          },
        );
      },
    );
    final aboveFavorites =
        (continueRow != null ? 1 : 0) + (watchRow != null ? 1 : 0);
    final groupSuffix = _favoriteGroupSuffix(groupsWithItems);
    final favorites = _buildFavoritesBrowseRows<Channel>(
      items: _showFavorites ? playlist.favoriteMovies : const [],
      firstRowIndex: aboveFavorites,
      playlistIdOf: (c) => c.playlistId,
      nameOf: (c) => c.name,
      card: (c, x) => PosterCard(
        title: c.name,
        imageUrl: c.logoUrl,
        rating: c.rating,
        watched: storage.isFullyWatched(c.id),
        progressFraction: storage.getWatchedFraction(c.id),
        cardWidth: _browsePosterWidth,
        cardPosterHeight: _browsePosterHeight,
        wideStyle: _wideBrowseCards,
        backdropUrl: c.anyBackdropUrl,
        artKey: c.id,
        loadBackdrop: _movieBackdropLoader(c),
        tapToPreview: _touchPreview,
        focusNode: x.focusNode,
        isFavorite: true,
        onToggleFavorite: () => _holdMovie(c),
        onTap: () => _openMovie(c),
        onFocusGained: () {
          _updateBrowseFocus(
            playlist: playlist,
            id: c.id,
            title: c.name,
            imageUrl: c.logoUrl,
            backdropUrl: c.anyBackdropUrl,
            backdropOf: () => c.anyBackdropUrl,
            fetchDescription: () => playlist.getHeroVodDescription(c),
          );
          x.onFocused();
        },
      ),
    );
    // The viewer's own groups, after Favourites (not in the Favourites
    // view).
    final mine = _showFavorites
        ? (
            rows: const <Widget>[],
            keys: const <({String playlistId, String title})>[]
          )
        : _buildMyVodGroupRows(playlist,
            firstRowIndex: aboveFavorites + favorites.rows.length);
    final topRows = aboveFavorites + favorites.rows.length + mine.rows.length;
    // See _browseRowKeys' doc comment — parallel to `rows` below, same
    // order (Continue Watching first when present, then Favourites, then
    // one entry per category), rebuilt fresh on every call.
    _browseRowKeys = [
      if (continueRow != null) null,
      if (watchRow != null) (playlistId: '', title: _watchListRowTitle),
      ...favorites.keys,
      ...mine.keys,
      for (final group in groupsWithItems)
        (playlistId: group.playlistId, title: group.title),
    ];
    return _buildBrowseScaffold(
      rows: [
        if (continueRow != null) continueRow,
        if (watchRow != null) watchRow,
        ...favorites.rows,
        ...mine.rows,
        for (final (groupIndex, group) in groupsWithItems.indexed)
          KeyedSubtree(
            key: _keyForGroup(group.playlistId, group.title),
            child: _CategoryRow<Channel>(
              // The real category size (which can be well past the
              // _maxItemsPerCategory render cap that group.channels.length
              // is limited to) when known — see
              // PlaylistManager.vodCategoryTotalCount's doc comment.
              title:
                  '${group.shownTitle} (${playlist.vodCategoryTotalCount(group.playlistId, group.title) ?? group.channels.length})${groupSuffix(group)}',
              items: group.channels,
              itemBuilder: (c, index) => PosterCard(
                title: c.name,
                imageUrl: c.logoUrl,
                rating: c.rating,
                watched: storage.isFullyWatched(c.id),
                progressFraction: storage.getWatchedFraction(c.id),
                cardWidth: _browsePosterWidth,
                cardPosterHeight: _browsePosterHeight,
                wideStyle: _wideBrowseCards,
                backdropUrl: c.anyBackdropUrl,
                artKey: c.id,
                loadBackdrop: _movieBackdropLoader(c),
                tapToPreview: _touchPreview,
                focusNode: index == 0
                    ? _firstPosterFocusNodeForGroup(
                        group.playlistId, group.title)
                    : null,
                isFavorite: c.isFavorite,
                onToggleFavorite: () => _holdMovie(c),
                onTap: () => _openMovie(c,
                    groupPlaylistId: group.playlistId, groupTitle: group.title),
                onFocusGained: () {
                  _updateBrowseFocus(
                    playlist: playlist,
                    id: c.id,
                    title: c.name,
                    imageUrl: c.logoUrl,
                    backdropUrl: c.anyBackdropUrl,
                    backdropOf: () => c.anyBackdropUrl,
                    fetchDescription: () => playlist.getHeroVodDescription(c),
                  );
                  _ensureRowVisible(
                      _keyForGroup(group.playlistId, group.title));
                  _setFocusedBrowseRow(topRows + groupIndex);
                },
              ),
            ),
          ),
      ],
      emptyText: _showFavorites
          ? (groupsWithItems.isEmpty && favorites.rows.isEmpty
              ? tr(
                  'No favourites yet. Hold Select on a poster or a group to add one.')
              : null)
          : groupsWithItems.isEmpty && mine.rows.isEmpty
              ? (playlist.vodCategoriesHidden('vod')
                  ? null
                  : tr('Loading movie categories...'))
              : null,
    );
  }

  /// Favourites view only: " · playlist" after each group row's title
  /// when the favourited groups come from two or more playlists.
  String Function(M3uGroup) _favoriteGroupSuffix(List<M3uGroup> groups) {
    if (!_showFavorites || groups.map((g) => g.playlistId).toSet().length < 2) {
      return (_) => '';
    }
    final playlist = context.read<PlaylistManager>();
    return (g) {
      final name = playlist.playlistNameFor(g.playlistId);
      return name.isEmpty ? '' : ' · $name';
    };
  }

  /// Splits a merged group list back out by playlist — used wherever an
  /// operation (`ensureCategoriesLoaded`) targets one specific playlist's
  /// session and needs one call per playlist rather than one call for a
  /// list that might span several.
  Iterable<({String playlistId, List<M3uGroup> groups})> _groupByPlaylist(
      Iterable<M3uGroup> groups) {
    final byId = <String, List<M3uGroup>>{};
    for (final g in groups) {
      byId.putIfAbsent(g.playlistId, () => []).add(g);
    }
    return byId.entries.map((e) => (playlistId: e.key, groups: e.value));
  }

  Widget _buildShowsBrowse(PlaylistManager playlist) {
    if (_showHistory) return _buildHistoryBrowse(playlist);
    if (_showFavorites) unawaited(playlist.ensureFavoriteCatalogLoaded());
    // Temporary diagnostic — see _buildMoviesBrowse's matching comment.
    debugPrint('BuildShows at ${DateTime.now().toIso8601String()}');
    final groups = _withoutHiddenPlaylists(
        playlist.seriesGroups.where((g) =>
            !g.isHidden &&
            !playlist.vodCategoryHiddenByGroups(
                'series', g.playlistId, g.title)),
        'series');
    final rows = <Widget>[];
    // Episodes resume straight into playback (no detail screen in between)
    // — the user already picked this episode once, "Continue Watching"
    // means "keep watching it", not "go re-browse its season".
    final continueRow = _showFavorites
        ? null
        : _buildContinueWatchingRow(idPrefix: 'xt_ep_', onTap: _selectChannel);
    if (continueRow != null) rows.add(continueRow);
    // See _browseRowKeys' doc comment — parallel to `rows`, same order.
    // Built imperatively alongside it (not derived from `groups` by
    // index) because empty groups are skipped below via `continue`, so a
    // group's position in `groups` doesn't match its actual row index.
    final rowKeys = <({String playlistId, String title})?>[
      if (continueRow != null) null,
    ];
    final watchRow = _buildWatchListRow<WatchListItem>(
      items:
          _showFavorites ? const <WatchListItem>[] : _watchListFor('TV Shows'),
      rowIndex: rows.length,
      card: (i, x) {
        final s = i.series!;
        return PosterCard(
          title: s.name,
          imageUrl: s.coverUrl,
          rating: s.rating,
          watched: i.isDone,
          cardWidth: _browsePosterWidth,
          cardPosterHeight: _browsePosterHeight,
          wideStyle: _wideBrowseCards,
          backdropUrl: s.anyBackdropUrl,
          artKey: s.id,
          loadBackdrop: _seriesBackdropLoader(s),
          tapToPreview: _touchPreview,
          focusNode: x.focusNode,
          onToggleFavorite: () => _watchListMenu(i),
          onTap: () => _openSeries(s),
          onFocusGained: () {
            _updateBrowseFocus(
              playlist: playlist,
              id: s.id,
              title: s.name,
              imageUrl: s.coverUrl,
              backdropUrl: s.anyBackdropUrl,
              backdropOf: () => s.anyBackdropUrl,
              fetchDescription: () => playlist.getHeroSeriesDescription(s),
            );
            x.onFocused();
          },
        );
      },
    );
    if (watchRow != null) {
      rows.add(watchRow);
      rowKeys.add((playlistId: '', title: _watchListRowTitle));
    }
    final favorites = playlist.hasCatalogDb
        ? _buildFavoritesBrowseRows<XtreamSeries>(
            items: _showFavorites ? playlist.favoriteSeries : const [],
            firstRowIndex: rows.length,
            playlistIdOf: (s) => s.playlistId,
            nameOf: (s) => s.name,
            card: (s, x) => PosterCard(
              title: s.name,
              imageUrl: s.coverUrl,
              rating: s.rating,
              cardWidth: _browsePosterWidth,
              cardPosterHeight: _browsePosterHeight,
              wideStyle: _wideBrowseCards,
              backdropUrl: s.anyBackdropUrl,
              artKey: s.id,
              loadBackdrop: _seriesBackdropLoader(s),
              tapToPreview: _touchPreview,
              focusNode: x.focusNode,
              isFavorite: true,
              onToggleFavorite: () => _holdSeries(s),
              onTap: () => _openSeries(s),
              onFocusGained: () {
                _updateBrowseFocus(
                  playlist: playlist,
                  id: s.id,
                  title: s.name,
                  imageUrl: s.coverUrl,
                  backdropUrl: s.anyBackdropUrl,
                  backdropOf: () => s.anyBackdropUrl,
                  fetchDescription: () => playlist.getHeroSeriesDescription(s),
                );
                x.onFocused();
              },
            ),
          )
        : _buildFavoritesBrowseRows<Channel>(
            items: _showFavorites ? playlist.favoriteShowChannels : const [],
            firstRowIndex: rows.length,
            playlistIdOf: (c) => c.playlistId,
            nameOf: (c) => c.name,
            card: (c, x) => PosterCard(
              title: c.name,
              imageUrl: c.logoUrl,
              cardWidth: _browsePosterWidth,
              cardPosterHeight: _browsePosterHeight,
              wideStyle: _wideBrowseCards,
              backdropUrl: c.anyBackdropUrl,
              artKey: c.id,
              loadBackdrop: _movieBackdropLoader(c),
              tapToPreview: _touchPreview,
              focusNode: x.focusNode,
              isFavorite: true,
              onToggleFavorite: () => _holdMovie(c),
              onTap: () => _openMovie(c),
              onFocusGained: () {
                _updateBrowseFocus(
                  playlist: playlist,
                  id: c.id,
                  title: c.name,
                  imageUrl: c.logoUrl,
                  backdropUrl: c.backdropUrl,
                  fetchDescription: () => Future.value(null),
                );
                x.onFocused();
              },
            ),
          );
    rows.addAll(favorites.rows);
    rowKeys.addAll(favorites.keys);
    // The viewer's own groups, after Favourites (not in the Favourites
    // view).
    if (!_showFavorites) {
      final mine = _buildMyVodGroupRows(playlist, firstRowIndex: rows.length);
      rows.addAll(mine.rows);
      rowKeys.addAll(mine.keys);
    }
    // See the identical kick-off in _buildMoviesBrowse (concurrency-capped
    // via ensureCategoriesLoaded — a plain per-category loop here fired
    // every category's network fetch at once on a brand-new provider,
    // confirmed to cause a real ANR). Grouped by playlist — see
    // _groupByPlaylist's doc comment.
    final emptyGroups = groups.where((g) => playlist
        .visibleSeries(playlistId: g.playlistId, categoryName: g.title)
        .isEmpty);
    for (final entry in _groupByPlaylist(emptyGroups)) {
      unawaited(playlist.ensureCategoriesLoaded(
          entry.playlistId, entry.groups.map((g) => g.title), 'series'));
    }
    if (_showWhatsNew) {
      return _WhatsNewCarousel<XtreamSeries>(
        loadItems: () => playlist.whatsNewSeries(limit: 10),
        titleOf: (s) => s.name,
        imageUrlOf: (s) => s.posterUrl ?? s.coverUrl,
        backdropUrlOf: (s) => s.anyBackdropUrl,
        ratingOf: (s) => s.rating,
        yearOf: (s) => s.knownYear,
        art: _whatsNewArt,
        ownBackdrop: _compact,
        prefetch: playlist.getHeroSeriesDescription,
        onOpen: _openSeries,
        playFocusNode: _showsWhatsNewPlayFocusNode,
        emptyText: tr('No recently added shows yet'),
      );
    }
    // Favourites view: starred shows above, then only favourited groups.
    final shownGroups = _showFavorites
        ? groups
            .where((g) => playlist.isGroupFavorited(g.playlistId, g.title))
            .toList()
        : groups;
    final groupSuffix = _favoriteGroupSuffix(shownGroups);
    for (final group in shownGroups) {
      final items = playlist.visibleSeries(
          playlistId: group.playlistId, categoryName: group.title);
      if (items.isEmpty) continue;
      final rowIndex = rowKeys.length;
      rowKeys.add((playlistId: group.playlistId, title: group.title));
      rows.add(KeyedSubtree(
        key: _keyForGroup(group.playlistId, group.title),
        child: _CategoryRow<XtreamSeries>(
          // See _buildMoviesBrowse's identical fix for why this isn't
          // just items.length.
          title:
              '${group.shownTitle} (${playlist.seriesCategoryTotalCount(group.playlistId, group.title) ?? items.length})${groupSuffix(group)}',
          items: items,
          itemBuilder: (s, index) => PosterCard(
            title: s.name,
            imageUrl: s.coverUrl,
            rating: s.rating,
            cardWidth: _browsePosterWidth,
            cardPosterHeight: _browsePosterHeight,
            wideStyle: _wideBrowseCards,
            backdropUrl: s.anyBackdropUrl,
            artKey: s.id,
            loadBackdrop: _seriesBackdropLoader(s),
            tapToPreview: _touchPreview,
            focusNode: index == 0
                ? _firstPosterFocusNodeForGroup(group.playlistId, group.title)
                : null,
            isFavorite: s.isFavorite,
            onToggleFavorite: () => _holdSeries(s),
            onTap: () => _openSeries(s,
                groupPlaylistId: group.playlistId, groupTitle: group.title),
            onFocusGained: () {
              _updateBrowseFocus(
                playlist: playlist,
                id: s.id,
                title: s.name,
                imageUrl: s.coverUrl,
                backdropUrl: s.anyBackdropUrl,
                backdropOf: () => s.anyBackdropUrl,
                fetchDescription: () => playlist.getHeroSeriesDescription(s),
              );
              _ensureRowVisible(_keyForGroup(group.playlistId, group.title));
              _setFocusedBrowseRow(rowIndex);
            },
          ),
        ),
      ));
    }
    _browseRowKeys = rowKeys;
    return _buildBrowseScaffold(
      rows: rows,
      emptyText: rows.isEmpty
          ? (_showFavorites
              ? tr(
                  'No favourites yet. Hold Select on a poster or a group to add one.')
              : tr('Loading TV show categories...'))
          : null,
    );
  }

  Widget _buildBrowseScaffold({required List<Widget> rows, String? emptyText}) {
    return LayoutBuilder(
        builder: (context, box) => Column(
      children: [
        _BrowseHero(
            title: _focusedTitle == null
                ? null
                : cleanDisplayTitle(_focusedTitle!),
            imageUrl: _focusedArtPending ? null : _focusedImageUrl,
            backdropUrl: _focusedBackdropUrl,
            description: _focusedDescription,
            available: box.maxHeight),
        Expanded(
          child: emptyText != null
              ? Center(child: Text(emptyText))
              : ListView.builder(
                  controller: _browseScrollController,
                  itemCount: rows.length,
                  // Every row is exactly _categoryRowHeight tall (see its
                  // own doc comment) — telling Flutter that explicitly
                  // lets it compute scroll geometry analytically instead
                  // of needing to lay out every row to know where they
                  // are, which is what makes _scrollToBrowseGroup's
                  // direct jumpTo to an unbuilt row exact.
                  itemExtent: _categoryRowHeight,
                  itemBuilder: (context, i) => rows[i],
                ),
        ),
      ],
    ));
  }
}

/// What [_TvHomeScreenState._buildFavoritesBrowseRow] hands each card;
/// [row] = its row's identity in `_browseRowKeys` (Back from a title's
/// page lands on it: `_lastOpenedBrowseGroup`).
typedef _FavoriteCardExtras = ({
  FocusNode? focusNode,
  VoidCallback onFocused,
  ({String playlistId, String title}) row,
});

/// Lays the live list / guide out once per column slide instead of on every
/// frame of it: a passed column's 200 ms width animation re-laid out every
/// guide row about 12 times (Homatics, 2026-11-12). While the columns move,
/// [child] keeps the wider of its old and new widths, left-aligned and
/// clipped by the slot, then takes the slot's width when the slide ends.
/// Off ([enabled] false) it simply follows the slot.
class _SlideSteadyWidth extends StatefulWidget {
  const _SlideSteadyWidth(
      {required this.enabled, required this.columnsWidth, required this.child});

  final bool enabled;

  /// Where the columns left of the slot are heading: a change = a slide.
  final double columnsWidth;
  final Widget child;

  @override
  State<_SlideSteadyWidth> createState() => _SlideSteadyWidthState();
}

class _SlideSteadyWidthState extends State<_SlideSteadyWidth> {
  /// Slot + columns, measured while settled.
  double? _rowWidth;
  double? _slot;

  /// [child]'s width during a slide; null = the slot's.
  double? _held;

  /// Ends a slide that never lands on its width (window resized mid-way).
  Timer? _giveUp;

  @override
  void didUpdateWidget(_SlideSteadyWidth old) {
    super.didUpdateWidget(old);
    final row = _rowWidth, slot = _slot;
    if (!widget.enabled) {
      _held = null;
      return;
    }
    if (widget.columnsWidth == old.columnsWidth ||
        row == null ||
        slot == null) {
      return;
    }
    _held = math.max(_held ?? slot, row - widget.columnsWidth);
    _giveUp?.cancel();
    _giveUp = Timer(const Duration(milliseconds: 400), () {
      if (mounted && _held != null) setState(() => _held = null);
    });
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: LayoutBuilder(builder: (context, constraints) {
          final slot = constraints.maxWidth;
          _slot = slot;
          final row = _rowWidth;
          if (_held != null &&
              row != null &&
              (slot - (row - widget.columnsWidth)).abs() < 0.5) {
            _held = null; // landed
          }
          if (_held == null) _rowWidth = slot + widget.columnsWidth;
          final width = _held ?? slot;
          return OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: width,
            maxWidth: width,
            child: widget.child,
          );
        }),
      );
}

/// A tab/group/channel row styled with a solid highlight bar when selected,
/// instead of relying on default `ListTile` selected-tint (which reads as
/// too subtle at 10-foot viewing distance). Collapses to an icon-only
/// square when [collapsed].
class _SelectableRow extends StatefulWidget {
  const _SelectableRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.collapsed = false,
    this.icon,
    this.leading,
    this.subtitle,
    this.trailing,
    this.fontSize,
    this.focusNode,
    this.onHighlight,
    this.labelBuilder,
    this.tint,
    this.liveStyleId,
  });

  final String label;

  /// Favourites / History / Catch-up / Recently added wear a colour
  /// (hold OK > Colour…) like a group: a fade while the remote is
  /// elsewhere ([_GroupRow.tint]) or a live style ([_GroupRow.liveStyleId]).
  final Color? tint;
  final String? liveStyleId;

  /// Draws the label in place of plain [label] text, given the row's label
  /// style (the Sports Trak tab's small gold "Trak").
  final Widget Function(TextStyle style)? labelBuilder;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  /// Called when the row gets focus (groups column: Show channels while
  /// moving through groups).
  final VoidCallback? onHighlight;
  final VoidCallback? onLongPress;
  final IconData? icon;
  final Widget? leading;
  final Widget? subtitle;
  final Widget? trailing;

  /// Only needed by the currently-playing channel row (see
  /// `_restoreLiveFocus`), so it can be re-focused explicitly after
  /// returning from fullscreen — every other row leaves this null and gets
  /// its own internal node from `InkWell` as usual.
  final FocusNode? focusNode;

  /// Defaults to the ambient text style's size when null (tabs/channel
  /// list rows) — group rows pass a smaller explicit size instead.
  final double? fontSize;

  @override
  State<_SelectableRow> createState() => _SelectableRowState();
}

class _SelectableRowState extends State<_SelectableRow> {
  bool _focused = false;

  Widget _label(TextStyle style) =>
      widget.labelBuilder?.call(style) ??
      WholeWordsText(widget.label,
          maxLines: 2, overflow: TextOverflow.ellipsis, style: style);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Every palette now gets the same contour + diagonal gradient-sheen
    // focus treatment — border + a dark->accent->dark gradient using this
    // palette's own `scheme.primary` as the accent — instead of a flat
    // solid fill, confirmed directly on real hardware as reading
    // "creamy"/pastel for Dark/Gold specifically, then extended to every
    // palette once that one looked right: "all palettes should reflect
    // these new themes... make sure all tabs all rows all groups guide
    // etc matched the gold theme." Minimalist's previous frosted-glass
    // blur treatment is retired in favor of this, for the same reason —
    // `useGlass` stays false now, and `scheme.primary` already resolves
    // to white for Minimalist (see `buildPaletteColorScheme`), so this
    // needs no palette-specific branching at all. The persistent
    // "selected" border below already gave this row a contour; this just
    // extends that same language to the live D-pad focus state too,
    // distinguishing the two via a soft glow (the outer Container near
    // the bottom) rather than a filled block.
    // Focus (where the D-pad cursor currently is) and "selected" (this is
    // the channel actually playing, which stays true while focus has moved
    // on to browse something else) are different facts and were rendered
    // identically — a solid primary fill — which read as "multiple things
    // highlighted at once" whenever something was playing in the
    // background while the cursor sat elsewhere. Only the live D-pad
    // cursor gets the solid fill now; "currently playing" gets a quieter
    // tinted/outlined treatment instead.
    final isPlaying = widget.selected && !_focused;
    // OLED black: no wash behind a row the remote isn't on.
    // Deep blue too: the rows read like the guide's channel names.
    final unfocusedColor =
        isPlaying || OledBlack.of(context) || DeepBlue.of(context)
        ? Colors.transparent
        : Colors.white.withValues(alpha: 0.04);
    // Focus style Quiet (FocusLook): tint + off-white outline + white text
    // on focus, the selected / playing row's mark is a side bar.
    final quiet = FocusLook.of(context);
    // B2B Haven: violet-to-pink focus fill, pink edge on the playing row.
    final haven = !quiet && HavenLook.on(context);
    // Frost theme (FrostScope): the focused row is a white tile, the
    // selected one a lighter glass tile; Quiet keeps its own focus look.
    final frost = FrostScope.of(context) && !quiet && !haven;
    final focusedForeground = haven
        ? Colors.white
        : frost
        ? Frost.onFocus
        : FocusLook.focusedText(context, scheme.primary);
    final foregroundColor = _focused
        ? focusedForeground
        : (isPlaying && !quiet && !frost ? scheme.primary : Colors.white);
    // `scheme.tertiary` — a dedicated icon/symbol-glyph accent, separate
    // from the text/border/gradient accent (`scheme.primary`) — see
    // `buildPaletteColorScheme`'s own doc comment for why (Habs: white
    // contour/text, blue icons).
    final iconColor = quiet || (haven && _focused)
        ? (_focused || isPlaying ? Colors.white : Colors.white70)
        : frost && _focused
            ? Frost.ink(scheme.primary)
            : (_focused || isPlaying)
                ? scheme.tertiary
                : Colors.white70;
    final leadingWidget = widget.leading ??
        Icon(widget.icon, color: iconColor, size: _rowIconSize);
    // Compact UI: one size smaller than the row's own (14 = body text).
    final fontSize = _compactUi ? (widget.fontSize ?? 14) - 1 : widget.fontSize;

    // Collapsed strip (56 px, 46 inside a Frost panel): the expanded row's
    // 8 + 12 px side padding left 6-16 px for a 24 px icon, which then sat
    // off centre (Ruben2020's Windows photo, Frost, 2026-12-18).
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: widget.collapsed ? 4 : 8, vertical: _rowOuterPadding),
      child: Container(
        // Always present (even with an empty shadow list) rather than
        // conditionally wrapped — MinimalGlassFocus's own doc comment just
        // below has the full story on why changing a focus widget's
        // ancestor shape between builds corrupts its FocusNode on real
        // hardware; the same rule applies one level up, here.
        decoration: haven
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: _focused ? HavenLook.focusGradient : null,
                boxShadow:
                    GlassBlur.shadows(_focused ? HavenLook.glow() : const []),
              )
            : frost
            ? const BoxDecoration()
            : quiet
            ? (_focused
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: FocusLook.tint)
                : widget.selected
                    ? FocusLook.selectedBar(scheme.primary,
                        base: BoxDecoration(
                            borderRadius: BorderRadius.circular(8)))
                    : BoxDecoration(borderRadius: BorderRadius.circular(8)))
            : RefinedFinish.decorate(
            context,
            BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              // A flat `Colors.black87` fill here photographed as a much
              // bigger gold wash than it read live (the glow below bleeding
              // into a near-opaque black in a phone camera's auto-exposure) —
              // reported directly as still looking "filled". A real diagonal
              // sheen (dark -> accent-tinted -> dark), using this palette's own
              // `scheme.primary`, is what the owner actually asked for
              // ("shiny/mirror"); this paints it, and Material's own `color`
              // below turns transparent to let it show through only when
              // focused. Every palette uses this now, including Minimalist —
              // see this method's own history for why its previous distinct
              // frosted-glass treatment was retired in favor of the same look
              // everything else gets.
              gradient: _focused
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.black,
                        Color.lerp(Colors.black, scheme.primaryContainer, 0.4)!,
                        Colors.black,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    )
                  : null,
              boxShadow: GlassBlur.shadows(_focused
                  ? [
                      BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.35),
                          blurRadius: 10)
                    ]
                  : const []),
            ),
            focused: _focused),
        // The stable wrapper adds focus blur only for the opt-in glass finish.
        // Its interactive child keeps the same slot when the finish changes.
        child: _FrostOrGlassFocus(
          // Frost: the glass tile is painted from its baked image.
          frost: frost
              ? (_focused
                  ? FrostKind.focus
                  : widget.selected
                      ? FrostKind.selected
                      : FrostKind.none)
              : null,
          active: RefinedFinish.of(context) && _focused,
          child: Material(
            color: _focused || frost ? Colors.transparent : unfocusedColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              // A persistent marker for "this is actually the active tab /
              // now playing", independent of D-pad focus — confirmed on
              // hardware as a real gap: once focus moved to a different row,
              // there was no visible difference between "the cursor is
              // resting here" and "this is genuinely selected", since both
              // states used the identical solid fill. Reported directly: the
              // cursor sat on Movies while TV Shows was still the real
              // active tab (its content was still on screen) and Movies
              // looked selected instead. A border persists through focus
              // changes, unlike the fill — and now also shows it for the
              // live focus state itself, since that state no longer has a
              // solid fill of its own to lean on.
              side: haven
                  ? (!_focused && widget.selected
                      ? BorderSide(
                          color: HavenLook.pink.withValues(alpha: 0.7),
                          width: 1.5)
                      : BorderSide.none)
                  : frost
                  ? BorderSide.none
                  : _focused
                  ? (quiet
                      ? const BorderSide(
                          color: FocusLook.outline,
                          width: FocusLook.outlineWidth)
                      : BorderSide(color: scheme.primary, width: 2.5))
                  : widget.selected && !quiet
                      ? BorderSide(color: scheme.primary, width: 1.5)
                      : BorderSide.none,
            ),
            child: InkWell(
              focusNode: widget.focusNode,
              borderRadius: BorderRadius.circular(8),
              focusColor: quiet || frost ? Colors.transparent : null,
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onFocusChange: (f) {
                setState(() => _focused = f);
                if (f) _ensureVisible(context);
                if (f) widget.onHighlight?.call();
              },
              child: _StyledRowBox(
                  liveStyleId: widget.liveStyleId,
                  // Quiet: live styles keep their rest frame.
                  animate: _focused && !quiet,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: widget.tint == null || _focused
                        ? null
                        : groupColorFade(widget.tint!),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: widget.collapsed ? 0 : 12,
                        vertical: _rowInnerPadding),
                    child: widget.collapsed
                        ? Center(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                leadingWidget,
                                if (isPlaying)
                                  Positioned(
                                    right: -3,
                                    top: -3,
                                    child: Icon(Icons.circle,
                                        size: 8, color: scheme.tertiary),
                                  ),
                              ],
                            ),
                          )
                        : Row(
                            children: [
                              leadingWidget,
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        if (isPlaying) ...[
                                          Icon(Icons.play_arrow,
                                              size: 14, color: scheme.tertiary),
                                          const SizedBox(width: 4),
                                        ],
                                        Expanded(
                                          child: _label(
                                            TextStyle(
                                              color: foregroundColor,
                                              fontSize: fontSize,
                                              fontWeight:
                                                  (_focused || isPlaying)
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                              // The Live TV list floats translucent
                                              // over the video now — a shadow keeps
                                              // the name readable no matter how
                                              // bright/busy whatever's playing
                                              // behind it is. Harmless on the solid
                                              // backgrounds this row is also used
                                              // on (tabs, groups).
                                              // Frost: none on the white tile.
                                              shadows: GlassBlur.shadows(
                                                  frost && _focused
                                                      ? null
                                                      : const [
                                                          Shadow(
                                                              color:
                                                                  Colors.black,
                                                              blurRadius: 4)
                                                        ]),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (widget.subtitle != null)
                                      DefaultTextStyle.merge(
                                        style: TextStyle(
                                          color: _focused
                                              ? frost
                                                  ? Frost.onFocusDim
                                                  : focusedForeground
                                                      .withValues(alpha: 0.85)
                                              : Colors.white54,
                                        ),
                                        child: widget.subtitle!,
                                      ),
                                  ],
                                ),
                              ),
                              if (widget.trailing != null) widget.trailing!,
                            ],
                          ),
                  )),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row's focus surface: the Frost theme's baked glass tile ([frost] set:
/// none / selected / focus), else Refined finish's [MinimalGlassFocus].
/// Both looks keep the row's focus subtree in one shape while focus moves.
class _FrostOrGlassFocus extends StatelessWidget {
  const _FrostOrGlassFocus(
      {required this.frost, required this.active, required this.child});

  final FrostKind? frost;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kind = frost;
    if (kind != null) {
      return FrostGlass(kind: kind, radius: 8, child: child);
    }
    return MinimalGlassFocus(active: active, borderRadius: 8, child: child);
  }
}

/// A group row's colour layer: its fade ([decoration]) and, for a live
/// style, the moving background under the row's content.
class _StyledRowBox extends StatelessWidget {
  const _StyledRowBox({
    required this.decoration,
    required this.liveStyleId,
    required this.animate,
    required this.child,
  });

  final Decoration decoration;
  final String? liveStyleId;
  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = liveStyleId;
    return DecoratedBox(
      decoration: decoration,
      child: style == null
          ? child
          : Stack(
              children: [
                Positioned.fill(
                  child: LiveStyleBackground(colorId: style, animate: animate),
                ),
                child,
              ],
            ),
    );
  }
}

/// Marks a transition between two playlists' groups in a merged column —
/// reported directly: with two playlists enabled, their groups landed in
/// one flat list with nothing showing where one ended and the other
/// began. Deliberately not focusable/selectable (this is a label, not a
/// row) and not shown at all in [collapsed] mode — there's no room for a
/// name in the icon-only strip, so it collapses to a plain divider line
/// instead of trying to cram text in.
class _PlaylistDividerRow extends StatelessWidget {
  const _PlaylistDividerRow({required this.name, required this.collapsed});

  final String name;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    if (collapsed) {
      return Divider(height: 16, color: _columnLineColor ?? Colors.white24);
    }
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(8, _compactUi ? 10 : (_largeUi ? 20 : 16), 8,
          _compactUi ? 4 : (_largeUi ? 8 : 6)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          name.isEmpty ? tr('Playlist') : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: scheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

/// A real category row (unlike "All"/"Favourites", which are pseudo-entries
/// with no group-level actions) — long-press brings up "add/remove
/// favorites" and "hide" for the whole group.
///
/// Deliberately its own widget rather than adding this to [_SelectableRow]:
/// touch long-press is trivial (`GestureDetector.onLongPress` already
/// works), but there's no equivalent for a D-pad — Flutter doesn't have a
/// "key held for N ms" primitive, so this hand-rolls one from raw
/// KeyDownEvent/KeyUpEvent timing instead of reusing `InkWell`'s built-in
/// Enter/Select activation (which fires immediately on key-down and can't
/// be delayed to distinguish a tap from a hold). Keeping that experiment
/// contained to group rows means every other list in the app (tabs,
/// channels, settings) keeps using the already-proven `_SelectableRow`
/// untouched.
class _GroupRow extends StatefulWidget {
  const _GroupRow({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.collapsed,
    required this.onTap,
    required this.onLongPress,
    this.count,
    this.isFavorited = false,
    this.isPendingHide = false,
    this.fontSize,
    this.moving = false,
    this.onMove,
    this.onMoveDone,
    this.focusOnBuild = false,
    this.onFocusedOnBuild,
    this.onHighlight,
    this.tint,
    this.liveStyleId,
    this.detail,
    this.iconWrap,
  });

  final IconData icon;
  final String label;

  /// Select… on the groups column: the row's icon, or its tick while
  /// selecting ([_GroupSelectionIcon]).
  final Widget Function(Widget icon)? iconWrap;

  /// A small line under [label] (Mix playlists in groups: its playlist).
  final String? detail;

  /// Hold OK > Colour… > Live styles… (`style:<id>`, [LiveGroupStyles]):
  /// a moving background, still while the remote is elsewhere, moving on
  /// focus (owner, 2026-11-26). Null = none ([tint] then).
  final String? liveStyleId;

  /// Hold OK > Colour… (`GroupColor`): the outline, name and icon while the
  /// row is neither focused nor the open group (those keep the usual
  /// highlight). Null = the usual white row.
  final Color? tint;

  /// Called when the row gets focus (Show channels while moving through
  /// groups).
  final VoidCallback? onHighlight;

  /// Channels/movies/shows in the group, shown after its name (Settings >
  /// Interface > Tabs > Show group counts); null = no count.
  final int? count;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool isFavorited;
  final bool isPendingHide;
  final double? fontSize;

  /// "Move Up / Down" mode — see `_TvHomeScreenState._movingGroupKey`.
  final bool moving;
  final ValueChanged<int>? onMove;
  final VoidCallback? onMoveDone;

  /// Request focus once built (after "Move to Top"), then report back.
  final bool focusOnBuild;
  final VoidCallback? onFocusedOnBuild;

  @override
  State<_GroupRow> createState() => _GroupRowState();
}

class _GroupRowState extends State<_GroupRow> {
  bool _focused = false;
  Timer? _longPressTimer;
  bool _longPressFired = false;

  static const _longPressDuration = Duration(milliseconds: 550);

  /// Rows built right now, by their key (`_groupKey`): the Playlists jump
  /// measures where a built row really sits to correct its scroll estimate.
  static final Map<String, _GroupRowState> built = {};

  String? get _rowKey => switch (widget.key) {
        final ValueKey<String> k => k.value,
        _ => null,
      };

  @override
  void dispose() {
    final key = _rowKey;
    if (key != null && built[key] == this) built.remove(key);
    _longPressTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  /// Set by an activate-key *down* while moving, so the key-*up* left over
  /// from picking "Move Up / Down" in the menu doesn't instantly confirm.
  bool _activateDownWhileMoving = false;

  final FocusNode _focusNode = FocusNode(debugLabel: 'group-row');

  @override
  void initState() {
    super.initState();
    final key = _rowKey;
    if (key != null) built[key] = this;
    _maybeFocusOnBuild();
  }

  @override
  void didUpdateWidget(_GroupRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.moving) _activateDownWhileMoving = false;
    if (widget.focusOnBuild && !oldWidget.focusOnBuild) _maybeFocusOnBuild();
  }

  void _maybeFocusOnBuild() {
    if (!widget.focusOnBuild) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
      widget.onFocusedOnBuild?.call();
    });
  }

  KeyEventResult _handleMovingKey(KeyEvent event, bool isActivateKey) {
    final key = event.logicalKey;
    final isPress = event is KeyDownEvent || event is KeyRepeatEvent;
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown) {
      if (isPress) {
        widget.onMove?.call(key == LogicalKeyboardKey.arrowUp ? -1 : 1);
      }
      return KeyEventResult.handled;
    }
    // Stay on the row while moving.
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.handled;
    }
    if (isActivateKey) {
      if (event is KeyDownEvent) _activateDownWhileMoving = true;
      if (event is KeyUpEvent && _activateDownWhileMoving) {
        _activateDownWhileMoving = false;
        widget.onMoveDone?.call();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.goBack ||
        key == LogicalKeyboardKey.browserBack) {
      if (event is KeyUpEvent) widget.onMoveDone?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final isActivateKey = event.logicalKey == LogicalKeyboardKey.select ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter ||
        event.logicalKey == LogicalKeyboardKey.gameButtonA;
    if (widget.moving) return _handleMovingKey(event, isActivateKey);
    if (!isActivateKey) return KeyEventResult.ignored;

    if (event is KeyDownEvent) {
      _longPressFired = false;
      _longPressTimer?.cancel();
      _longPressTimer = Timer(_longPressDuration, () {
        _longPressFired = true;
        widget.onLongPress();
      });
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) {
      _longPressTimer?.cancel();
      if (!_longPressFired) widget.onTap();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlighted = widget.selected || _focused;
    // Every palette now gets the same contour + gradient-sheen treatment
    // — see `_SelectableRow`'s doc comment for the full story. This is
    // the real playlist groups list specifically — confirmed directly as
    // the one place the original `_SelectableRow` contour fix never
    // reached, since this is a wholly separate widget (only the
    // "Favourites" pseudo-entry and the sidebar tabs go through
    // `_SelectableRow`; every actual group from the playlist renders
    // through here instead).
    // Focus style Quiet (FocusLook): see _SelectableRow.
    final quiet = FocusLook.of(context);
    // Frost theme: white tile on focus, lighter glass when open.
    final frost = FrostScope.of(context) && !quiet && !widget.moving;
    final focusedForeground = frost
        ? (_focused ? Frost.onFocus : Colors.white)
        : FocusLook.focusedText(context, scheme.primary);
    // Focused or merely selected, both are border-only now (see `side:`
    // below) rather than a filled block — see `_SelectableRow`'s doc
    // comment for the full story.
    // Apple TV: half the white wash (no blur behind it there: rows read as
    // grey slabs; owner's photo, 2026-11-30).
    // OLED black: none behind a row the remote isn't on either.
    final backgroundColor =
        (_focused ||
                widget.selected ||
                OledBlack.of(context) ||
                DeepBlue.of(context) ||
                frost)
            ? Colors.transparent
            : Colors.white
                .withValues(alpha: GlassBlur.cheapShadows ? 0.02 : 0.04);
    // The group's own colour as a fine fade behind the row (owner,
    // 2026-11-25: a gradient instead of an outline and coloured name),
    // whenever the remote isn't on it: on it, the usual highlight.
    final tint = _focused || widget.moving ? null : widget.tint;
    final foregroundColor = highlighted ? focusedForeground : Colors.white;
    // `scheme.tertiary` — a dedicated icon/symbol-glyph accent, separate
    // from the text/border/gradient accent (`focusedForeground`) — see
    // `buildPaletteColorScheme`'s own doc comment for why (Habs: white
    // contour/text, blue icons).
    final iconColor = frost && _focused
        ? Frost.ink(scheme.primary)
        : highlighted
            ? (quiet ? Colors.white : scheme.tertiary)
            : Colors.white70;

    // Compact UI: one size smaller (see _SelectableRow).
    final fontSize = _compactUi ? (widget.fontSize ?? 14) - 1 : widget.fontSize;
    final plainIcon = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(widget.moving ? Icons.swap_vert : widget.icon,
            color: iconColor, size: _rowIconSize),
        if (widget.isFavorited)
          Positioned(
            right: -4,
            top: -4,
            child: Icon(Icons.star,
                size: 12, color: highlighted ? scheme.tertiary : Colors.amber),
          ),
      ],
    );
    final iconWidget = widget.iconWrap?.call(plainIcon) ?? plainIcon;

    return Opacity(
      opacity: widget.isPendingHide ? 0.4 : 1.0,
      child: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: 8, vertical: _rowOuterPadding),
        child: Focus(
          focusNode: _focusNode,
          onKeyEvent: _handleKeyEvent,
          onFocusChange: (f) {
            setState(() => _focused = f);
            if (f) _ensureVisible(context);
            if (f && !widget.moving) widget.onHighlight?.call();
            // Clicked/tapped away mid-move: treat as done.
            if (!f && widget.moving) widget.onMoveDone?.call();
          },
          child: GestureDetector(
            onTap: widget.moving ? widget.onMoveDone : widget.onTap,
            onLongPress: widget.moving ? null : widget.onLongPress,
            child: Container(
              // Always present (even with an empty shadow list) rather
              // than conditionally wrapped — MinimalGlassFocus's own doc
              // comment just below has the full story on why changing a
              // focus widget's ancestor shape between builds corrupts its
              // FocusNode on real hardware.
              decoration: frost
                  ? const BoxDecoration()
                  : quiet && !widget.moving
                  ? (_focused
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: FocusLook.tint)
                      : widget.selected
                          ? FocusLook.selectedBar(scheme.primary,
                              base: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8)))
                          : BoxDecoration(
                              borderRadius: BorderRadius.circular(8)))
                  : RefinedFinish.decorate(
                  context,
                  BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    // Same diagonal sheen as `_SelectableRow` — see its doc
                    // comment for the full story (every palette, including
                    // Minimalist, gets this now).
                    gradient: _focused
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.black,
                              Color.lerp(
                                  Colors.black, scheme.primaryContainer, 0.4)!,
                              Colors.black,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          )
                        : null,
                    boxShadow: GlassBlur.shadows(_focused
                        ? [
                            BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.35),
                                blurRadius: 10)
                          ]
                        : const []),
                  ),
                  focused: _focused),
              // The stable wrapper adds focus blur only for the opt-in glass finish.
              // Its interactive child keeps the same slot when the finish changes.
              child: _FrostOrGlassFocus(
                frost: frost
                    ? (_focused
                        ? FrostKind.focus
                        : widget.selected
                            ? FrostKind.selected
                            : FrostKind.none)
                    : null,
                active: RefinedFinish.of(context) && _focused,
                child: Material(
                  color: backgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    // Same persistent-marker reasoning as `_SelectableRow`'s
                    // own `side:` — see its doc comment.
                    side: widget.moving
                        ? BorderSide(color: scheme.tertiary, width: 3)
                        : frost
                        ? BorderSide.none
                        : _focused
                            ? (quiet
                                ? const BorderSide(
                                    color: FocusLook.outline,
                                    width: FocusLook.outlineWidth)
                                : BorderSide(color: scheme.primary, width: 2.5))
                            : widget.selected && !quiet
                                ? BorderSide(color: scheme.primary, width: 1.5)
                                : BorderSide.none,
                  ),
                  // Its own layer, always there: the Refined finish paints
                  // over the row's own decoration, and the tree keeps one
                  // shape whatever the colour.
                  child: _StyledRowBox(
                    liveStyleId: widget.moving ? null : widget.liveStyleId,
                    // Quiet: live styles keep their rest frame.
                    animate: _focused && !quiet,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: tint == null ? null : groupColorFade(tint),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: _rowInnerPadding),
                      child: widget.collapsed
                          ? Center(child: iconWidget)
                          : Row(
                              children: [
                                iconWidget,
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _withDetail(
                                    widget.detail,
                                    highlighted ? foregroundColor : null,
                                    fontSize,
                                    Text(
                                      widget.label,
                                      maxLines: widget.detail == null ? 2 : 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: foregroundColor,
                                        fontSize: fontSize,
                                        fontWeight: highlighted
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        // Readable over a live style.
                                        shadows: GlassBlur.shadows(
                                            widget.liveStyleId == null
                                                ? null
                                                : const [
                                                    Shadow(
                                                        color: Colors.black,
                                                        blurRadius: 4)
                                                  ]),
                                      ),
                                    ),
                                  ),
                                ),
                                if (widget.count case final n?
                                    when !widget.moving) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    NumberFormat.decimalPattern().format(n),
                                    style: TextStyle(
                                      color: frost && _focused
                                          ? Frost.onFocusDim
                                          : highlighted
                                              ? foregroundColor
                                              : Colors.white54,
                                      fontSize: (fontSize ?? 14) * 0.85,
                                    ),
                                  ),
                                ],
                                // Mouse/touch equivalents of the remote's
                                // Up/Down/Select while moving — not
                                // focusable, so they never steal the row's
                                // focus from the remote.
                                if (widget.moving) ...[
                                  _moveTapIcon(Icons.keyboard_arrow_up,
                                      () => widget.onMove?.call(-1), iconColor),
                                  _moveTapIcon(Icons.keyboard_arrow_down,
                                      () => widget.onMove?.call(1), iconColor),
                                  _moveTapIcon(
                                      Icons.check,
                                      () => widget.onMoveDone?.call(),
                                      iconColor),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [label] with [detail] in a small line under it (or alone).
  Widget _withDetail(
      String? detail, Color? color, double? fontSize, Widget label) {
    if (detail == null || detail.isEmpty) return label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label,
        Text(
          detail,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color ?? Colors.white54,
            fontSize: (fontSize ?? 14) * 0.72,
          ),
        ),
      ],
    );
  }

  Widget _moveTapIcon(IconData icon, VoidCallback onTap, Color color) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // 44 dp: Android's minimum touch target (was 30 x 22).
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 24, color: color),
        ),
      );
}

/// Windows gets noticeably larger browse posters than the TV-tuned
/// defaults ([PosterCard.width]/[PosterCard.posterHeight]) — the same
/// 1.8x bump [_BrowseHero]'s own height uses, so the grid under that much
/// bigger hero banner doesn't still read as tuned for a TV screen. Plain
/// top-level getters, not `static const` like [PosterCard]'s own fields —
/// those need to stay compile-time constants (used as default parameter
/// values), which a `Platform.isWindows` check can't be.
// Was 1.8 — reduced ~30% per direct feedback that the first pass at
// this was too big.
const double _windowsPosterScale = 1.26;

/// Settings > Interface > Tabs > Wide cards (16:9 backdrop cards, a little
/// taller than the posters too). Set at the top of every TV home build.
bool _wideBrowseCards = false;
const double _wideCardScale = PosterCard.wideStyleScale;

/// Wide cards on a portrait phone (the TV home's `_compact`) are drawn at
/// [_phoneWideCardFit] of their size: a whole 235 px card + its gap on a
/// 390 px screen showed one card and a sliver; this is about 1.8 across at
/// size 100 % (owner, 2026-12-18: Wide never showed on his phone). 1 on
/// every other screen. Set each TV home build, like [_wideBrowseCards].
double _wideBrowseFit = 1;
const double _phoneWideCardFit = PosterLook.phoneWideRowFit;

/// Settings > Interface > Tabs > Compact UI (per viewer; owner, 2026-11-10:
/// some apps use a smaller UI and users like that). Tighter tab, group and
/// channel rows, narrower tabs/groups/guide channel columns, the slim top
/// bar and 40 px Timeline rows. Set at the top of every TV home build, like
/// [_wideBrowseCards].
bool _compactUi = false;

/// Settings > Appearance > Interface size > Large (per viewer; owner,
/// 2026-11-11: for older viewers with weaker eyesight). Wider tabs/groups/
/// guide channel columns, taller rows, bigger icons and logos, and text
/// 1.2x through `_TvHomeScreenState._uiText`. Movies/TV Shows posters,
/// Home, Settings and the player are unchanged. Set each TV home build.
bool _largeUi = false;
const double _largeUiTextScale = 1.2;

/// The Timeline's channel column for Settings > Appearance > Live TV >
/// Channel name width: [base] for 'normal', 1.3x 'wide', 1.6x 'wider', never
/// more than 45 % of the [screen] width (and never narrower than [base]).
@visibleForTesting
double guideColumnWidth(double base, String nameWidth, double screen) {
  final factor = switch (nameWidth) {
    'wide' => 1.3,
    'wider' => 1.6,
    _ => 1.0,
  };
  if (factor == 1.0) return base;
  return math.max(base, math.min(base * factor, screen * 0.45)).roundToDouble();
}

/// Settings > Appearance > Live TV > Logos only (per viewer; owner,
/// 2026-12-04: "hide channel names keeping the logos only", "narrower and
/// logo is the way"): the live list and the Timeline show each channel's
/// logo, bigger, without its name; the Timeline's channel column narrows to
/// the logos ([_ChannelLabel.logosOnlyColumnWidth]). A channel with no logo,
/// or one that doesn't load, keeps its name. Set each TV home and Timeline
/// build.
bool _logosOnly = false;

/// Settings > Appearance > Column lines (per viewer): the colour of the
/// lines between the columns and the guide's own; null = the theme's. Set
/// each TV home build, like [_largeUi].
Color? _columnLineColor;

/// Settings > Appearance > Guide text (`guideTextColorOf`): the Timeline
/// guide's programme titles and channel names; null = white. Set by
/// [_TvHomeScreenState.build] like [_columnLineColor].
Color? _guideTextColor;

/// Tab / group / live-list row metrics for the three interface sizes.
double get _rowIconSize => _compactUi ? 18 : (_largeUi ? 26 : 20);
double get _rowOuterPadding => _compactUi ? 1.5 : (_largeUi ? 4 : 3);
double get _rowInnerPadding => _compactUi ? 6 : (_largeUi ? 13 : 10);

double get _browseScale =>
    (isDesktop ? _windowsPosterScale : 1.0) *
    (_wideBrowseCards ? _wideCardScale * _wideBrowseFit : 1.0);
// Wide: 16:9 at the poster look's size, then its width factor (its height
// factor makes the card taller, not wider).
double get _browsePosterWidth => _wideBrowseCards
    ? PosterCard.wideStyleWidth *
        (isDesktop ? _windowsPosterScale : 1.0) *
        _wideBrowseFit
    : PosterCard.width * _browseScale;
double get _browsePosterHeight => PosterCard.posterHeight * _browseScale;
// PosterCard scales its title row the same way (by height when wide).
double get _browseCardHeight =>
    _browsePosterHeight + PosterCard.titleHeight * _browseScale;

/// [_CategoryRow]'s own section-title bar — a fixed height (not left to
/// whatever `SectionLabel`'s text happens to measure out to) specifically
/// so [_categoryRowHeight] below is an exact, enforced number rather than
/// a guess about font-metric-dependent text layout.
const double _categoryRowHeaderHeight = 40;
/// 10, plus the poster look's extra spacing (rows sit as far apart as the
/// cards do).
double get _categoryRowBottomPadding =>
    (10 + PosterCard.extraGap).clamp(2.0, 40.0);

/// Room above/below the poster strip for a focused card's 1.10x scale —
/// without it the strip's own clip cut the 2nd line of the focused title.
const double _posterFocusPad = 9;

/// Every `_CategoryRow` is *made* to be exactly this tall (see its own
/// `build`, which wraps its content in a `SizedBox` of this height) —
/// deliberately computed from the exact same values that actually
/// determine the row's real layout, not a separately hand-tuned constant
/// that can silently drift out of sync with them (confirmed as a real,
/// shipped bug: an old hand-picked value survived two later poster-size
/// changes, each shrinking the real row without this being updated to
/// match — reported directly, after a first fix attempt, as "math will
/// always be wrong if groups are added or removed"). `index * this` is
/// exactly where that row sits — used instead of `Scrollable.ensureVisible`
/// for [_TvHomeScreenState._scrollToBrowseGroup] because that approach
/// fundamentally can't reach a row the `ListView.builder` hasn't built
/// yet (its `GlobalKey.currentContext` is null until it scrolls near the
/// viewport). Also handed to that same `ListView.builder` as its
/// `itemExtent` (see `_buildBrowseScaffold`) — telling Flutter the exact,
/// true per-item height lets it compute scroll geometry (including
/// `maxScrollExtent`) analytically, without needing to lay out every
/// intervening row, which is what makes a direct, unbuilt-row `jumpTo`
/// exact instead of an estimate in the first place.
double get _categoryRowHeight => _categoryRowHeightFor(PosterLook.current);

/// [_categoryRowHeight] for any poster look (the browse banner compares the
/// one in use with the standard one).
double _categoryRowHeightFor(PosterLook look) =>
    (10 + look.extraGap).clamp(2.0, 40.0) +
    _categoryRowHeaderHeight +
    (look.posterHeight + look.titleHeight) * _browseScale +
    2 * _posterFocusPad;

/// One horizontally-scrolling row of [PosterCard]s under a category title
/// — the Netflix/Apple-TV "browse" pattern. Builds cards lazily as they
/// scroll into view — a category can hold thousands of items.
class _CategoryRow<T> extends StatelessWidget {
  const _CategoryRow(
      {required this.title, required this.items, required this.itemBuilder});

  final String title;
  final List<T> items;

  /// Takes the index too — the caller (see [_buildMoviesBrowse]/
  /// [_buildShowsBrowse]) gives the first card in each row a dedicated
  /// [FocusNode] so the groups quick-jump can focus it directly.
  final Widget Function(T item, int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    // The *whole row* is pinned to _categoryRowHeight (header slot +
    // poster strip + bottom padding, exactly the values that make up
    // that getter) rather than letting it size to its own intrinsic
    // content — see _categoryRowHeight's own doc comment for why this
    // enforcement, not just a matching number elsewhere, is the actual
    // point: it's what makes that getter *true* instead of a guess.
    return SizedBox(
      height: _categoryRowHeight,
      child: Padding(
        padding: EdgeInsets.only(bottom: _categoryRowBottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: _categoryRowHeaderHeight,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SectionLabel(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
              ),
            ),
            SizedBox(
              // Was 210 — ~20% smaller per feedback that the catalog read
              // too large. Windows scales back up from there — see
              // _browseCardHeight's own doc comment.
              height: _browseCardHeight + 2 * _posterFocusPad,
              // Computers: drag with the mouse + arrows at both ends, as
              // Media Hub's rows (owner, 2026-12-18).
              child: _MouseRow(
                arrowTop: _posterFocusPad,
                arrowHeight: _browsePosterHeight,
                builder: (controller) => ListView.builder(
                controller: controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: _posterFocusPad),
                itemCount: items.length,
                // Flutter's default (250px, ~2 cards) only starts
                // building/decoding a card just barely before it's
                // visible, so a steady scroll still shows the grey-then-
                // fade-in pop-in right at the edge of the screen. Roughly
                // 5 cards' worth gives posters a head start decoding
                // before they're seen — some extra memory (the image
                // cache ceiling still bounds the total), traded for a
                // visibly smoother scroll.
                scrollCacheExtent:
                    ScrollCacheExtent.pixels(_browsePosterWidth * 5),
                itemBuilder: (context, i) => itemBuilder(items[i], i),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Computers: a poster row the mouse can drag, with arrows at both ends
/// ([DesktopRowScroller], as Media Hub's rows). TV boxes / phones: the row
/// as it is (a null controller).
class _MouseRow extends StatefulWidget {
  const _MouseRow(
      {required this.builder, this.arrowTop = 0, this.arrowHeight});

  final Widget Function(ScrollController? controller) builder;
  final double arrowTop;
  final double? arrowHeight;

  @override
  State<_MouseRow> createState() => _MouseRowState();
}

class _MouseRowState extends State<_MouseRow> {
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isDesktopTarget) return widget.builder(null);
    final controller = _controller ??= ScrollController();
    return DesktopRowScroller(
      controller: controller,
      arrowTop: widget.arrowTop,
      arrowHeight: widget.arrowHeight,
      child: widget.builder(controller),
    );
  }
}

/// Big backdrop header showing whatever poster card currently has D-pad
/// focus, with its title overlaid — mirrors the hero-banner pattern from
/// Apple TV / Android TV browse screens.
class _BrowseHero extends StatelessWidget {
  const _BrowseHero(
      {required this.title,
      required this.imageUrl,
      this.backdropUrl,
      this.description,
      this.available = double.infinity});

  final String? title;

  /// The browse area's height (hero + rows): with big poster look cards
  /// the hero gets shorter so one whole row still fits under it
  /// ([heightIn]).
  final double available;

  /// The usual banner height, less what a tall row needs (owner,
  /// 2026-12-12: 150 % cards on a 960 x 540 box). Under 72 px there is no
  /// room for even the title line: no banner at all.
  static double heightIn(BuildContext context, double available) =>
      PosterLook.fitBanner(
          usual: usualHeight(context),
          available: available,
          need: _categoryRowHeightFor(PosterLook.current) + _bottomGap,
          standardNeed: _categoryRowHeightFor(PosterLook.standard) + _bottomGap,
          hideBelow: 72);

  /// The banner before the poster look: 210 on a TV, a third of a
  /// computer's window.
  static double usualHeight(BuildContext context) => isDesktop
      ? (MediaQuery.of(context).size.height * 0.32).clamp(220.0, 480.0)
      : 210.0;

  /// A portrait poster/logo — the safe fallback image when [backdropUrl]
  /// isn't available yet (used by Android/TV's full-bleed crop, which
  /// already reads fine at its small fixed height, and by Windows' own
  /// poster-beside-text layout, which exists specifically to avoid
  /// stretching a portrait image edge-to-edge).
  final String? imageUrl;

  /// A true landscape TMDB backdrop — see `Channel.backdropUrl`'s doc
  /// comment. When this is set, both platforms prefer it over [imageUrl]
  /// for the full-bleed background; Windows additionally switches its
  /// *whole layout* to the full-bleed style for it (see [build]) instead
  /// of the poster-beside-text compromise, since a real landscape image
  /// doesn't have that layout's stretching problem to work around in the
  /// first place.
  final String? backdropUrl;

  /// Null while nothing's been focused yet, while it's still being
  /// fetched (see `_TvHomeScreenState._updateBrowseFocus`'s debounce), or
  /// when the title genuinely has none — the description area just shows
  /// nothing in all three cases, same as leaving a field blank rather
  /// than showing a misleading "no description" for something that might
  /// still arrive a moment later.
  final String? description;

  /// How far the backdrop continues below the banner, fading out behind
  /// the first category row (owner: no bottom border, picture going lower).
  static double get _bleed => _categoryRowHeight * 0.75;

  static const double _bottomGap = 18;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final height = heightIn(context, available);
    if (height == 0) return const SizedBox.shrink();
    // A computer's big text needs its usual banner; a squeezed one takes
    // the TV's text.
    final big = isDesktop && height >= 200;
    if (!big || (backdropUrl != null && backdropUrl!.isNotEmpty)) {
      // Fixed-height slot; the backdrop overflows it downward (painted
      // first, so the rows draw on top) and the title/description stay
      // exactly where they were. Overflow isn't hit-tested, so the rows
      // underneath keep their taps.
      return SizedBox(
        height: height + _bottomGap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: height + _bottomGap + _bleed,
              child: _buildFadingBackdrop(scheme, height),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: height,
              child: _buildHeroText(scheme,
                  big: big, lines: height >= 150 ? 3 : (height >= 110 ? 1 : 0)),
            ),
          ],
        ),
      );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      // Was 130 (before that, 200 — tall enough that its bottom-edge
      // title overlapped the Continue Watching row's own label right
      // underneath). Grown again for the description text below the
      // title now that it has one; the larger bottom margin below is the
      // same "don't collide with the row label" guard scaled up with it.
      // Windows got a fixed-pixel bump on top of that in two earlier
      // passes (680px total) — reported directly as sized for a 4K
      // monitor specifically (what this was actually being tuned
      // against) and wildly too tall on a plain 1080p one, where a fixed
      // pixel count is a much bigger fraction of the whole window. A
      // fraction of the actual available height instead — scales with
      // whatever this resizable window's real size is, 4K or 1080p or
      // anything between, rather than a constant tuned for one specific
      // screen. Clamped so a very short or very tall window still gets
      // something reasonable at either end.
      height: height,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // Was a custom-painted gradient border (GradientBoxBorder) — a
        // Canvas shader repainting every time this rebuilds (every focus
        // change while scrolling) turned out to be part of the same
        // flicker cost as _SelectableRow's Ink change. A blended flat
        // color border keeps the duo-tone edge with a plain, cheap Border.
        border: Border.all(
            color: Color.lerp(scheme.primary, scheme.secondary, 0.5)!,
            width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      // Windows only gets the full-bleed look when a real landscape
      // [backdropUrl] is actually available — without one, the only image
      // on hand is a portrait poster/logo, and stretching that edge-to-
      // edge across this whole wide banner is the exact "hand and a desk"
      // crop bug reported directly with a screenshot the first time this
      // was tried. The poster-beside-text layout exists purely as the
      // fallback for that case. Android/TV's much shorter, fixed 210px
      // height never made a poster crop read as broken the same way, so
      // it always uses the full-bleed style (now preferring a real
      // backdrop over the poster crop when one's available).
      // Only reached on Windows without a backdrop (see above).
      child: _buildWindowsHeroContent(scheme),
    );
  }

  Widget _buildWindowsHeroContent(ColorScheme scheme) {
    return ColoredBox(
      color: Colors.grey.shade900,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            // Standard poster aspect — matches PosterCard's own ~0.70
            // width:height ratio elsewhere in this app.
            aspectRatio: 2 / 3,
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? Builder(
                    builder: (context) => HdNetworkImage(
                      url: imageUrl!,
                      key: ValueKey(imageUrl),
                      kind: ImageKind.poster,
                      // The banner is at most 480 tall -> 320-wide poster.
                      decodeWidth: HdNetworkImage.cardDecodeWidth(context, 320,
                          oversample: 1),
                      errorWidget: (_) =>
                          Container(color: Colors.grey.shade900),
                    ),
                  )
                : Container(color: Colors.grey.shade900),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color.alphaBlend(scheme.primary.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.92)),
                    Color.alphaBlend(scheme.secondary.withValues(alpha: 0.2),
                        Colors.black.withValues(alpha: 0.8)),
                  ],
                ),
              ),
              // A scrollable, not a plain Column — at the larger text
              // sizes requested directly (title 44px, description 34px),
              // a long title/description plus this box's own responsive
              // (so, sometimes short) height made a fixed Column
              // genuinely overflow its bounds on a short window instead
              // of just looking cramped. This never engages at all once
              // everything actually fits — it only ever matters at the
              // small/large-text extremes.
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                            width: 5, height: 36, color: scheme.secondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            title ?? tr('Browse'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 44,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: description == null
                          ? const SizedBox.shrink()
                          : Padding(
                              key: ValueKey(description),
                              padding: const EdgeInsets.only(left: 17),
                              child: Text(
                                description!,
                                maxLines: 6,
                                overflow: TextOverflow.ellipsis,
                                // Requested directly: "at least 32-38" — 34
                                // sits in the middle of that range.
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 34,
                                    height: 1.35),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Full-bleed, TiviMate-style hero — a real landscape backdrop behind a
  /// bottom-anchored gradient and title/description, text sized and
  /// padded larger ([big]) on Windows' much taller banner than Android/
  /// TV's compact 210px one. Prefers [backdropUrl] (a true landscape
  /// image, safe to `BoxFit.cover`) over [imageUrl] (a portrait poster/
  /// logo, used only until this item's own backdrop has been enriched) —
  /// see [backdropUrl]'s doc comment for why cropping a portrait image
  /// this way was the actual bug this exists to avoid repeating.
  ///
  /// Split in two: [_buildFadingBackdrop] (image + border, running [_bleed]
  /// past the banner and masked to transparent, so there's no bottom
  /// border) and [_buildHeroText] (unchanged spot inside the banner).
  Widget _buildFadingBackdrop(ColorScheme scheme, double bannerHeight) {
    final effectiveImageUrl = (backdropUrl != null && backdropUrl!.isNotEmpty)
        ? backdropUrl
        : imageUrl;
    final total = bannerHeight + _bottomGap + _bleed;
    final textBottom = bannerHeight / total;
    final tint =
        Color.alphaBlend(scheme.primary.withValues(alpha: 0.35), Colors.black);
    // RepaintBoundary: the mask's layer only redraws when the focused title
    // changes, not while the rows above it scroll.
    return RepaintBoundary(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Colors.white, Colors.white, Colors.transparent],
          stops: [0, textBottom * 0.8, 1],
        ).createShader(rect),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: Color.lerp(scheme.primary, scheme.secondary, 0.5)!,
                width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (effectiveImageUrl != null && effectiveImageUrl.isNotEmpty)
                // No ValueKey: HdSwapImage keeps the previous title's image
                // painted until the newly focused one has loaded, so moving
                // across posters (or the late poster -> backdrop upgrade)
                // never flashes an empty banner. Decode capped at the
                // screen width (1920 max on Android, 3840 on Windows).
                Builder(
                  builder: (context) => HdSwapImage(
                    url: effectiveImageUrl,
                    kind: (backdropUrl != null && backdropUrl!.isNotEmpty)
                        ? ImageKind.backdrop
                        : ImageKind.poster,
                    decodeWidth: HdNetworkImage.screenDecodeWidth(
                        context, MediaQuery.of(context).size.width),
                    // Same reasoning as _WhatsNewCarousel's identical fix:
                    // key-art subjects sit in the upper part of a backdrop.
                    alignment: Alignment.topCenter,
                    fadeInDuration: const Duration(milliseconds: 250),
                  ),
                ),
              // Darkest right under the title/description, then eased off
              // so the picture still shows behind the first row.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      tint.withValues(alpha: 0.85),
                      tint.withValues(alpha: 0.6),
                    ],
                    stops: [0, textBottom, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// [lines]: the description's lines (fewer, or none, in a banner squeezed
  /// by big cards).
  Widget _buildHeroText(ColorScheme scheme,
      {required bool big, int lines = 3}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: big ? 28 : 20,
          bottom: big ? 24 : 16,
          right: big ? 28 : 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                      width: big ? 5 : 4,
                      height: big ? 36 : 22,
                      color: scheme.secondary),
                  SizedBox(width: big ? 12 : 10),
                  Expanded(
                    child: Text(
                      title ?? tr('Browse'),
                      maxLines: big ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: big ? 44 : 22,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(height: big ? 12 : 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: description == null || lines == 0
                    ? const SizedBox.shrink()
                    : Padding(
                        key: ValueKey(description),
                        padding: EdgeInsets.only(left: big ? 17 : 14),
                        child: Text(
                          description!,
                          // Bottom-anchored, not filling the whole banner
                          // the way the poster-beside-text layout's own
                          // scrollable column did — fewer lines keeps the
                          // text block short enough to actually fit above
                          // the bottom edge on a shorter window instead of
                          // needing to scroll to be readable at all.
                          maxLines: lines,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: big ? 34 : 14,
                              height: big ? 1.35 : 1.3),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// An opt-in view for the Movies/TV Shows tabs, reached via the pinned
/// "What's New" row in the groups column (not shown by default — see
/// [_TvHomeScreenState._showWhatsNew]): the handful of titles the
/// provider added most recently, as an auto-advancing slideshow that fills
/// the content area, in [_BrowseHero]'s visual language scaled up from a
/// header strip to a full page.
///
/// Generic over the item type for the same reason [_CategoryRow] is — the
/// movies and TV shows variants differ only in which field holds the title
/// and the artwork, not in any of the paging/focus behavior below.
/// What's New's full-screen picture: a landscape backdrop, or (when the
/// title has none) its poster.
typedef _WhatsNewArt = ({String url, bool poster});

/// Paints [art] the detail-page way. A poster isn't stretched to the
/// screen's width (soft, cropped to a slice): it fills the full height on
/// the right, uncropped, and fades into black toward the text and the
/// small poster beside the title (owner's request). Plain gradients only —
/// no blur (Fire Stick GPUs).
class _WhatsNewBackdrop extends StatelessWidget {
  const _WhatsNewBackdrop({required this.art});

  final _WhatsNewArt? art;

  @override
  Widget build(BuildContext context) {
    final art = this.art;
    if (art == null || !art.poster) {
      return DetailBackdrop(url: art?.url, fadeLeft: true);
    }
    return LayoutBuilder(builder: (context, c) {
      // Full height, poster-shaped, but at least half the screen wide (a
      // little top/bottom crop then) so the fade has room on a wide TV.
      final w = math.max(c.maxHeight * 2 / 3, c.maxWidth * 0.5);
      return ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: w,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HdNetworkImage(
                    url: art.url,
                    kind: ImageKind.poster,
                    decodeWidth: HdNetworkImage.cardDecodeWidth(context, w,
                        oversample: 1),
                    alignment: Alignment.topCenter,
                    errorWidget: (_) => const SizedBox.shrink(),
                  ),
                  // Fades into the black toward the text, and a little at
                  // the bottom where the buttons sit.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black,
                          Color(0x99000000),
                          Color(0x00000000)
                        ],
                        stops: [0.0, 0.3, 0.65],
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xCC000000)],
                        stops: [0.6, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _WhatsNewCarousel<T> extends StatefulWidget {
  const _WhatsNewCarousel({
    required this.loadItems,
    required this.titleOf,
    required this.imageUrlOf,
    this.backdropUrlOf,
    this.ratingOf,
    this.yearOf,
    required this.art,
    this.ownBackdrop = false,
    this.prefetch,
    required this.onOpen,
    required this.playFocusNode,
    required this.emptyText,
  });

  /// A loader, deliberately not an already-created `Future`: this widget's
  /// parent rebuilds on every `PlaylistManager` notification, and taking a
  /// future directly would hand the `FutureBuilder` below a brand-new one
  /// each time — flashing back to the loading state over and over while
  /// the catalog is busy.
  final Future<List<T>> Function() loadItems;

  final String Function(T item) titleOf;
  final String? Function(T item) imageUrlOf;

  /// A true landscape TMDB backdrop, preferred over [imageUrlOf]'s
  /// portrait poster/logo when set — see `Channel.backdropUrl`'s doc
  /// comment. Optional (not every `_WhatsNewCarousel` instantiation needs
  /// to pass one, though both current ones do) since this carousel is
  /// generic over item type and some future one might have nothing of the
  /// kind to offer.
  final String? Function(T item)? backdropUrlOf;

  final String? Function(T item)? ratingOf;
  final int? Function(T item)? yearOf;

  /// Owned by `_TvHomeScreenState`, which paints it full screen behind
  /// everything (detail-page style). Set here only from callbacks, never
  /// during build — the listener lives earlier in the same tree.
  final ValueNotifier<_WhatsNewArt?> art;

  /// Portrait phone (no full-screen layer there): paint the backdrop
  /// inside this area instead.
  final bool ownBackdrop;

  /// Run once per slide as it's shown (the provider-info fetch that also
  /// stamps the provider's backdrop onto the item and returns its plot);
  /// the slide rebuilds when it completes, so a late backdrop and the
  /// description appear then.
  final Future<Object?> Function(T item)? prefetch;
  final void Function(T item) onOpen;

  /// Owned by `_TvHomeScreenState` — see its own doc comment on why the
  /// Play button's focus is requested from out there rather than
  /// autofocused from in here.
  final FocusNode playFocusNode;

  final String emptyText;

  @override
  State<_WhatsNewCarousel<T>> createState() => _WhatsNewCarouselState<T>();
}

class _WhatsNewCarouselState<T> extends State<_WhatsNewCarousel<T>>
    with RouteAware {
  /// Was 4 s with a title only; a slide now carries a description to read.
  static const _advanceInterval = Duration(seconds: 7);

  final FocusNode _prevFocusNode = FocusNode(debugLabel: 'whats-new-prev');
  final FocusNode _nextFocusNode = FocusNode(debugLabel: 'whats-new-next');
  late final Future<List<T>> _itemsFuture;
  Timer? _timer;
  int _index = 0;
  int _itemCount = 0;

  /// Slides shown, picked from the larger pool [loadItems] returns.
  static const _shown = 6;

  @override
  void initState() {
    super.initState();
    _itemsFuture = widget.loadItems().then(_preferArt).then((items) {
      if (mounted) {
        _itemCount = items.length;
        _items = items;
        _startTimer();
        _publishArt();
      }
      return items;
    });
  }

  List<T> _items = const [];

  /// Plots returned by [prefetch], per item.
  final Map<Object?, String> _plots = {};

  /// Fetches every candidate's info up front (at most ~5 s, cached per
  /// session) and puts the titles with a real landscape backdrop first —
  /// owner: a slide with only a poster on black looked empty. The rest
  /// still fill in when fewer than [_shown] have one.
  Future<List<T>> _preferArt(List<T> pool) async {
    final prefetch = widget.prefetch;
    if (prefetch != null && pool.isNotEmpty) {
      await Future.wait([
        for (final item in pool)
          prefetch(item).then((plot) {
            if (plot is String && plot.trim().isNotEmpty) {
              _plots[item] = plot.trim();
            }
          }, onError: (_) {}),
      ]).timeout(const Duration(seconds: 5), onTimeout: () => const []);
    }
    final withArt = [
      for (final i in pool)
        if (_backdropOf(i) != null) i
    ];
    final rest = [
      for (final i in pool)
        if (_backdropOf(i) == null) i
    ];
    return [...withArt, ...rest].take(_shown).toList();
  }

  String? _backdropOf(T item) {
    final b = widget.backdropUrlOf?.call(item);
    return (b != null && b.isNotEmpty) ? b : null;
  }

  /// Hands the current slide's picture to the full-screen layer: its
  /// backdrop, else its poster (drawn dimmed there).
  void _publishArt() {
    if (_items.isEmpty) return;
    widget.art.value = _artOf(_items[_index.clamp(0, _items.length - 1)]);
  }

  _WhatsNewArt? _artOf(T item) {
    final backdrop = _backdropOf(item);
    if (backdrop != null) return (url: backdrop, poster: false);
    final poster = widget.imageUrlOf(item);
    return (poster != null && poster.isNotEmpty)
        ? (url: poster, poster: true)
        : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<void>) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _timer?.cancel();
    _prevFocusNode.dispose();
    _nextFocusNode.dispose();
    super.dispose();
  }

  /// Something now covers this screen (a movie/series detail screen, the
  /// fullscreen player). An auto-advance that keeps firing `setState` on a
  /// covered-but-still-mounted carousel is pure waste for as long as that
  /// route is up — the same "timer outlives what it's actually for" bug
  /// class already fixed for the player's seek buttons, avoided here by
  /// design rather than patched afterwards.
  @override
  void didPushNext() => _timer?.cancel();

  @override
  void didPopNext() => _startTimer();

  void _startTimer() {
    _timer?.cancel();
    if (_itemCount < 2) return;
    _timer = Timer.periodic(_advanceInterval, (_) => _goTo(_index + 1));
  }

  /// Modulo, so the slideshow wraps around instead of stopping after the
  /// last title. A plain index (no PageView): the picture is the
  /// full-screen layer behind the whole screen, so slides cross-fade.
  void _goTo(int target) {
    if (_itemCount == 0 || !mounted) return;
    setState(() => _index = target % _itemCount);
    _publishArt();
  }

  void _step(int delta) {
    _goTo(_index + delta);
    // Restarted, not left running: a deliberate press shouldn't be
    // overridden a fraction of a second later by the next auto-tick.
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(child: Text(tr('Loading...')));
        }
        final items = snapshot.data ?? <T>[];
        if (items.isEmpty) return Center(child: Text(widget.emptyText));
        final item = items[_index.clamp(0, items.length - 1)];
        // Same scale rule as the detail pages, from the screen size (this
        // area narrows while the side columns are open).
        final size = MediaQuery.sizeOf(context);
        final s = math
            .min(size.width / 960, size.height / 540)
            .clamp(1.0, 2.2)
            .toDouble();
        return GestureDetector(
          // Touch: swipe between titles (the PageView used to do this).
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 200) _step(v < 0 ? 1 : -1);
          },
          child: LayoutBuilder(builder: (context, c) {
            final content = Padding(
              // Bottom clearance: LiveResumeHint (the "Hold -> to resume"
              // pill) is a global overlay 24px from the screen's bottom.
              padding: EdgeInsets.fromLTRB(16 * s, 0, 16 * s, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.bottomLeft,
                      children: [...previous, if (current != null) current],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey<Object?>(item),
                      child: _buildInfo(context, item, s, c.maxWidth),
                    ),
                  ),
                  SizedBox(height: 16 * s),
                  _buildNavRow(context, item, s, c.maxWidth - 32 * s),
                  SizedBox(height: 12 * s),
                  _buildDots(context, items.length, s),
                ],
              ),
            );
            if (!widget.ownBackdrop) return content;
            return Stack(
              fit: StackFit.expand,
              children: [
                _WhatsNewBackdrop(art: _artOf(item)),
                content,
              ],
            );
          }),
        );
      },
    );
  }

  /// Title, rating/year chips and plot, detail-page style.
  Widget _buildInfo(BuildContext context, T item, double s, double maxW) {
    final scheme = Theme.of(context).colorScheme;
    final rawRating = widget.ratingOf?.call(item);
    final ratingValue = rawRating == null ? null : double.tryParse(rawRating);
    final rating = (ratingValue != null && ratingValue > 0) ? rawRating : null;
    final year = widget.yearOf?.call(item);
    final plot = _plots[item];
    // No landscape backdrop: the poster card beside the title (the same
    // poster also fills the right side behind, faded — _WhatsNewBackdrop).
    final poster = _backdropOf(item) == null ? widget.imageUrlOf(item) : null;
    final showPoster = poster != null && poster.isNotEmpty;
    final posterW = 130 * s;
    final textW =
        math.min(560 * s, maxW * 0.55 - (showPoster ? posterW + 20 * s : 0));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (showPoster) ...[
          DetailPoster(url: poster, width: posterW),
          SizedBox(width: 20 * s),
        ],
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: math.max(textW, 120)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cleanDisplayTitle(widget.titleOf(item)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34 * s,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  shadows: GlassBlur.shadows(
                      const [Shadow(color: Colors.black87, blurRadius: 12)]),
                ),
              ),
              if (rating != null || year != null) ...[
                SizedBox(height: 10 * s),
                Wrap(
                  spacing: 6 * s,
                  runSpacing: 6 * s,
                  children: [
                    if (rating != null)
                      DetailMetaChip(
                        scale: s,
                        leading: Icon(Icons.star_rounded,
                            size: 14 * s, color: scheme.primary),
                        label: rating,
                        strong: true,
                      ),
                    if (year != null) DetailMetaChip(scale: s, label: '$year'),
                  ],
                ),
              ],
              if (plot != null) ...[
                SizedBox(height: 10 * s),
                Text(
                  plot,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 13.5 * s,
                    height: 1.4,
                    shadows: GlassBlur.shadows(
                        const [Shadow(color: Colors.black, blurRadius: 8)]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDots(BuildContext context, int count, double s) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: (i == _index ? 18 : 7) * s,
            height: 7 * s,
            margin: EdgeInsets.only(right: 6 * s),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4 * s),
              color: i == _index ? scheme.primary : Colors.white30,
            ),
          ),
      ],
    );
  }

  /// Play first (where focus lands), then Previous / Next. Left/Right
  /// between them is ordinary directional traversal, same as the detail
  /// pages' pill row. The artwork itself isn't focusable.
  Widget _buildNavRow(
      BuildContext context, T current, double s, double room) {
    final play = tr('Play');
    final previous = tr('Previous');
    final next = tr('Next');
    // Previous / Next keep only their arrows where the three words don't
    // fit (Large, longer languages, the tabs in a left column); one line
    // either way, so Left / Right stay as they are.
    final words = [play, previous, next].fold<double>(20 * s,
            (w, label) => w + DetailPillButton.labelledWidth(context, label, s)) <=
        room;
    Widget step(FocusNode node, IconData icon, String label, int delta) =>
        Semantics(
          label: words ? null : label,
          child: DetailPillButton(
            focusNode: node,
            scale: s,
            icon: icon,
            label: words ? label : null,
            onPressed: () => _step(delta),
          ),
        );
    // Scaled down should even that be too wide: never past the edge.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DetailPillButton(
            focusNode: widget.playFocusNode,
            scale: s,
            icon: Icons.play_arrow_rounded,
            label: play,
            emphasized: true,
            onPressed: () => widget.onOpen(current),
          ),
          SizedBox(width: 10 * s),
          step(_prevFocusNode, Icons.chevron_left, previous, -1),
          SizedBox(width: 10 * s),
          step(_nextFocusNode, Icons.chevron_right, next, 1),
        ],
      ),
    );
  }
}

/// Just the app name/clock — Search, Update Content, and Settings live in
/// the tabs rail now (below Favorites), not as top-right icon buttons.
/// Those buttons were effectively unreachable by remote: nothing in the
/// main content area ever handed D-pad focus up to them, so they needed a
/// mouse/touch to use at all. The tabs rail is already a single reliably
/// D-pad-navigable list, so putting them there instead — with Search
/// pinned at the very top of it, "at the top and accessible from
/// everywhere" the way a search entry point should be — costs nothing and
/// actually works with a remote.
/// Top pill: the clock and the Updating… spinner inside the pill, after a
/// thin line (nothing when neither shows). Home's pill shows it too.
class PillBarStatus extends StatelessWidget {
  const PillBarStatus({super.key, required this.showClock});

  final bool showClock;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<PlaylistManager, bool>((p) => p.isLoading);
    if (!showClock && !isLoading) return const SortJobPill();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const SortJobPill(),
      Container(width: 1, height: 26, color: Colors.white24),
      const SizedBox(width: 14),
      if (isLoading)
        const SizedBox(
          width: 14,
          height: 14,
          child:
              CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
        ),
      if (isLoading && showClock) const SizedBox(width: 10),
      if (showClock)
        const _TvClockText(
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600)),
      const SizedBox(width: 18),
    ]);
  }
}

class _TvTopBar extends StatelessWidget {
  const _TvTopBar({required this.showClock, this.onBack, this.dense = false});

  /// A phone held sideways ([_TvHomeScreenState._shortScreen]): no
  /// vertical padding, a smaller back button and wordmark.
  final bool dense;
  final bool showClock;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    // Its own: the TV screen no longer rebuilds for every catalog step.
    final isLoading = context.select<PlaylistManager, bool>((p) => p.isLoading);
    // Deliberately the palette's own colors, not `Theme.of(context)
    // .colorScheme` — for the Minimalist palette specifically, that
    // scheme's primary/secondary are a neutral white/light-gray (see
    // `withTvThemeIfNeeded`), which would otherwise turn the wordmark
    // plain white too. Every other palette's `primary`/`secondary` are
    // already identical to what the scheme derives from them, so this
    // changes nothing for them.
    final palette = context.watch<AppPreferences>().palette;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 0 : 8),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              tooltip: tr('Back'),
              onPressed: onBack,
              visualDensity: dense ? VisualDensity.compact : null,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          // Shrinks (never overflows) with a phone's largest font.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(colors: [
                  palette.primary,
                  if (palette.highlight != null) palette.highlight!,
                  palette.secondary,
                ]).createShader(bounds),
                child: Text(
                  kAppDisplayName,
                  // Was bumped to 64 thinking this was the launcher banner text
                  // — it wasn't, that's a separate Android TV banner asset.
                  // Back to the original in-app header size.
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: dense ? 18 : 22,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          if (showClock) ...[
            const SizedBox(width: 16),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _TvClockText(
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.white70)),
              ),
            ),
          ],
          const Spacer(),
          // The streaming-service sort, while it runs (its own listener).
          const Flexible(child: SortJobPill()),
          if (isLoading) ...[
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white70),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(tr('Updating…'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }
}

class _TvClockText extends StatefulWidget {
  const _TvClockText({this.style});
  final TextStyle? style;

  @override
  State<_TvClockText> createState() => _TvClockTextState();
}

class _TvClockTextState extends State<_TvClockText> {
  @override
  void initState() {
    super.initState();
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 30));
      if (!mounted) return false;
      setState(() {});
      return true;
    });
  }

  @override
  Widget build(BuildContext context) =>
      Text(TimeFormat.hm.format(DateTime.now()), style: widget.style);
}

class _CurrentProgramLine extends StatelessWidget {
  const _CurrentProgramLine({required this.channelId, this.style});
  final String channelId;

  /// The row's name style when the line takes the name's place (Logos
  /// only); else the small grey subtitle.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final epg = context.watch<EpgService>();
    final current = epg.getCurrentProgram(channelId);
    final style = this.style ?? const TextStyle(fontSize: 12);
    if (current == null)
      return Text(
          epg.guideLoading ? tr('Loading guide…') : tr('No program data'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style);
    return Text(current.title,
        maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
  }
}

/// Right-panel program info card — current show, time range with a
/// progress bar, description, and the next show.
class _ProgramDetails extends StatelessWidget {
  const _ProgramDetails({required this.channel, required this.epg});

  final Channel channel;
  final EpgService epg;

  @override
  Widget build(BuildContext context) {
    // epgId (rawId, or a manual override), not the composite `id`
    // — see
    // PlaylistManager.knownChannelIdsFor's doc comment.
    final current = epg.getCurrentProgram(channel.epgId);
    final next = epg.getNextProgram(channel.epgId);
    final timeFormat = TimeFormat.hm;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(channel.name,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          if (current != null) ...[
            Text(current.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 4),
            Builder(builder: (context) {
              final now = DateTime.now();
              final totalMs =
                  current.stop.difference(current.start).inMilliseconds;
              final elapsedMs = now.difference(current.start).inMilliseconds;
              final ratio =
                  totalMs == 0 ? 0.0 : (elapsedMs / totalMs).clamp(0.0, 1.0);
              return Row(
                children: [
                  Text(
                      '${timeFormat.format(current.start)} - ${timeFormat.format(current.stop)}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(width: 12),
                  Expanded(child: LinearProgressIndicator(value: ratio)),
                ],
              );
            }),
            if (current.description != null) ...[
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(current.description!,
                      style: const TextStyle(color: Colors.white70)),
                ),
              ),
            ],
          ] else
            Text(noGuideDataLabel(epg.guideLoading),
                style: const TextStyle(color: Colors.white70)),
          if (next != null) ...[
            const SizedBox(height: 8),
            Text(
                tr('Next: {title} ({p})',
                    {'title': next.title, 'p': timeFormat.format(next.start)}),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}

/// The Timeline Guide's description header — the programme currently
/// focused in the grid, not only the one playing. Kept separate from
/// [_ProgramDetails] rather than parameterising it: that one always
/// describes a channel's *live* programme plus what's next, while this one
/// has to describe any block the D-pad lands on, including ones hours
/// ahead, where a progress bar would be meaningless.
class _GuideNowPanel extends StatelessWidget {
  const _GuideNowPanel({
    required this.focusedChannel,
    required this.focusedProgram,
    required this.playingChannel,
    required this.epg,
    this.compact = false,
  });

  /// Full-video mode: a small shrink-wrapped card (smaller title, two
  /// description lines) instead of filling the 160px header row.
  final bool compact;

  final Channel? focusedChannel;
  final EpgProgram? focusedProgram;
  final Channel? playingChannel;
  final EpgService epg;

  @override
  Widget build(BuildContext context) {
    final timeFormat = TimeFormat.hm;
    // Whichever channel the guide is actually focused on, even if that
    // row turned out to have no programme data (focusedProgram null but
    // focusedChannel set) — only falls back to whatever's playing when
    // nothing in the guide has been focused at all yet.
    final channel = focusedChannel ?? playingChannel;
    // epgId (rawId, or a manual override), not the composite `id`
    // — see
    // PlaylistManager.knownChannelIdsFor's doc comment.
    final program = focusedProgram ??
        (channel == null
            ? null
            : epg.getCurrentProgram(channel.epgId) ??
                epg.getNextProgram(channel.epgId));

    if (channel == null && program == null) {
      return Center(
        child: Text(tr('Focus a program to see details'),
            style: const TextStyle(color: Colors.white70)),
      );
    }

    final now = DateTime.now();
    return Padding(
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 6, 12, 8)
          : const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(program?.title ?? channel!.name,
              style: (compact
                      ? Theme.of(context).textTheme.titleSmall
                      : Theme.of(context).textTheme.titleLarge)
                  ?.copyWith(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          if (program != null && channel != null)
            Text(channel.name,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          if (program != null) ...[
            Row(
              children: [
                Text(
                    '${timeFormat.format(program.start)} - ${timeFormat.format(program.stop)}',
                    style: TextStyle(
                        color: Colors.white70, fontSize: compact ? 12 : null)),
                if (program.isNowPlaying(now)) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Builder(builder: (context) {
                      final totalMs =
                          program.stop.difference(program.start).inMilliseconds;
                      final elapsedMs =
                          now.difference(program.start).inMilliseconds;
                      final ratio = totalMs == 0
                          ? 0.0
                          : (elapsedMs / totalMs).clamp(0.0, 1.0);
                      return LinearProgressIndicator(value: ratio);
                    }),
                  ),
                ],
              ],
            ),
            if (program.description != null && compact) ...[
              const SizedBox(height: 4),
              Text(program.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ] else if (program.description != null) ...[
              const SizedBox(height: 6),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(program.description!,
                      style: const TextStyle(color: Colors.white70)),
                ),
              ),
            ],
          ] else
            Text(noGuideDataLabel(epg.guideLoading),
                style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

/// Opt-in alternate Live TV view (Settings > Theme > "Guide view") — every
/// visible channel at once on a scrollable schedule grid, instead of one
/// channel's now/next at a time. Plugs into [_buildLiveRegion] in place of
/// the normal channel-list-over-video content; the column/focus-depth
/// structure around it is unchanged (still lives at `_focusDepth == 2`).
///
/// Deliberately a *fixed* time window (from shortly before "now" to a few
/// hours after), computed once at [initState] — not an infinitely
/// scrollable calendar. `EpgService.getPrograms` already holds each
/// channel's full multi-day schedule in memory, so nothing here needs to
/// fetch anything; this only ever decides what to draw from data that's
/// already there.
/// In place of a locked group's channels (list and guide).
class _LockedGroupNotice extends StatelessWidget {
  const _LockedGroupNotice();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, size: 40, color: Colors.white70),
              const SizedBox(height: 12),
              Text(tr('This group is locked with the PIN.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(tr('Select the group to enter the PIN.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
}

class _TimelineGuide extends StatefulWidget {
  const _TimelineGuide(
      {super.key,
      required this.channels,
      required this.epg,
      required this.onOpen,
      required this.onFocusChanged,
      required this.onShowOptions,
      this.movingChannelId,
      this.selection,
      this.playlistTags = true,
      required this.filterFocusNode,
      required this.onFilterToggle,
      this.dayFocusNode,
      this.dayLabel,
      this.onPickDay,
      this.onReachedTop,
      this.onWindowStale,
      this.anchor,
      this.initialRow,
      this.initialCursor,
      this.onShiftWindow,
      this.initialScrollTop,
      this.onOpenCatchup,
      this.holdFocus,
      this.translucent = false,
      this.rowDetails = false,
      this.detailsGrow,
      this.empty});

  /// See `_TvHomeScreenState._guideHoldFocus`.
  final FocusNode? holdFocus;

  /// Shown with no channel rows instead of "No channels found." (a group
  /// locked with the PIN).
  final Widget? empty;

  /// Full-video guide (Settings > Interface > Guide > Programme details in
  /// the guide): the highlight resting on a programme for 1 s opens its
  /// details under the row, like TiviMate's guide (owner photo, 2026-11-20).
  final bool rowDetails;

  /// The 3-row full-video guide: grows upward by the details' height (the
  /// parent's box listens) so its rows stay on screen. Null = the guide
  /// keeps its height and the rows under the details move down (Expand).
  final _GuideDetailsGrow? detailsGrow;

  /// Full-video mode (`_TvHomeScreenState._fullVideo`): lighter "now"
  /// blocks so the video shows through the grid.
  final bool translucent;

  /// The time this window is centred on when it shows the past (catch-up)
  /// or hours past the usual window's end (null = the usual window, an
  /// hour back to five ahead; Right goes on up to a week). The window is
  /// fixed per State (see [_TimelineGuideState._windowStart]), so moving
  /// it means [onShiftWindow] -> a remount; a wider window instead would
  /// build every row's blocks for days (they're not lazy within a row).
  final DateTime? anchor;

  /// After such a remount: the row and time column to focus.
  final int? initialRow;
  final DateTime? initialCursor;

  /// Left past the window's start on a catch-up row (or Right past its end
  /// while in the past, or Back to now): remount on [anchor] (null = now)
  /// with the cursor on [row] at [cursor] (null = now). A swipe past the
  /// edge passes row -1 (nothing to focus), [cursor] = the time at the
  /// view's left edge and [scrollTop] = the vertical scroll, so the new
  /// window opens exactly where the old one was.
  final void Function(DateTime? anchor, int row, DateTime? cursor,
      {double? scrollTop})? onShiftWindow;

  /// See [onShiftWindow]'s scrollTop.
  final double? initialScrollTop;

  /// OK on a programme that has ended and is still in the channel's
  /// catch-up, or on an hour of catch-up the guide has no listing for.
  final void Function(Channel channel, DateTime at)? onOpenCatchup;

  final List<Channel> channels;
  final EpgService epg;
  final void Function(Channel channel) onOpen;
  final void Function(Channel channel, EpgProgram? program) onFocusChanged;

  /// Hold-Select on a block — see [_TvHomeScreenState._showChannelOptions].
  final void Function(Channel channel) onShowOptions;

  /// Row in "Move Up / Down" mode (marked in the channel column).
  final String? movingChannelId;

  /// Ticked rows while selecting ([_TvHomeScreenState._selection]).
  final ValueListenable<Map<String, Channel>?>? selection;

  /// Playlist name tags on mixed-playlist rows (off when the user mixes
  /// Favourites across playlists on purpose).
  final bool playlistTags;

  /// Backs the filter toggle button rendered above the channel column
  /// (`_TimelineFilterButton`). A dedicated node, not shared with the
  /// filter field's own — see
  /// `_TvHomeScreenState._timelineFilterButtonFocusNode`'s doc comment
  /// for why that sharing was tried and abandoned.
  final FocusNode filterFocusNode;

  /// Select on the filter button — see
  /// `_TvHomeScreenState._openTimelineFilter`.
  final VoidCallback onFilterToggle;

  /// The Catch-up group's day button, right of the search button (null
  /// elsewhere): [dayLabel] = the day on screen, OK = [onPickDay]
  /// (`_TvHomeScreenState._openCatchupDays`).
  final FocusNode? dayFocusNode;
  final String? dayLabel;
  final VoidCallback? onPickDay;

  /// Up pressed while already at the top row ([_TimelineGuideState
  /// .moveVertical]'s `targetRow < 0` case) — hands focus to whichever of
  /// the button/field is actually showing instead of the previous no-op.
  /// Confirmed safe to repurpose: nothing else ever lived above the guide
  /// for Up to reach (the preview box there is deliberately
  /// `ExcludeFocus`ed).
  final VoidCallback? onReachedTop;

  /// This instance's fixed [_TimelineGuideState._windowStart]/`_windowEnd`
  /// has gone (or is about to go) stale — see that field's own doc
  /// comment for why. The parent's only real fix is discarding this whole
  /// widget/State and mounting a fresh one (a new key), which is outside
  /// what this State can do to itself.
  final VoidCallback? onWindowStale;

  @override
  State<_TimelineGuide> createState() => _TimelineGuideState();
}

class _TimelineGuideState extends State<_TimelineGuide> with RouteAware {
  /// Same inputs = the very same row widget, so Flutter skips the row. The
  /// guide rebuilds on every page pushed over it or popped (its
  /// `ModalRoute.of` dependency) and when the home screen shows again, and
  /// rebuilding every row and programme block cost ~250 ms + their semantics
  /// in one frame on the Homatics: the glide to full screen and back held
  /// still for 0.5-1.3 s (timeline trace, 2026-11-13). The row's callbacks
  /// read `widget` when called, so a kept row never calls an old guide.
  final Map<int, (_RowInputs, Widget)> _rowCache = {};

  Widget _cachedRow(int i, bool epgLoading, _TimelineRow Function() build) {
    final channel = widget.channels[i];
    final inputs = _RowInputs(
      channel: channel,
      programs: widget.epg.getPrograms(channel.epgId),
      windowStart: _windowStart,
      windowEnd: _windowEnd,
      pixelsPerMinute: _pixelsPerMinute,
      // Interface size / Compact guide (the blocks read _compactUi too).
      rowHeight: _rowHeight,
      epgLoading: epgLoading,
      translucent: widget.translucent,
      catchup: widget.onOpenCatchup != null,
      onFocusChanged: widget.onFocusChanged,
      // Blocks show "now" and replayable past from the clock and texts
      // through tr(): a row is rebuilt at least once a minute.
      minute: DateTime.now().millisecondsSinceEpoch ~/ 60000,
      language: L10n.code,
    );
    final kept = _rowCache[i];
    if (kept != null && kept.$1 == inputs) return kept.$2;
    if (_rowCache.length > 200) _rowCache.clear();
    final row = build();
    _rowCache[i] = (inputs, row);
    return row;
  }

  List<Channel>? _tagsFor;
  bool _mixedPlaylists = false;

  /// The playlist name on the first channel of each playlist's run when
  /// the rows mix playlists (Favourites) — a tag inside the label cell,
  /// not an extra row, so row indexes keep matching the programme rows.
  String? _playlistTagFor(int i) {
    final channels = widget.channels;
    if (!identical(_tagsFor, channels)) {
      _tagsFor = channels;
      _mixedPlaylists = channels.map((c) => c.playlistId).toSet().length > 1;
    }
    if (!_mixedPlaylists || !widget.playlistTags) return null;
    if (i > 0 && channels[i - 1].playlistId == channels[i].playlistId) {
      return null;
    }
    final name =
        context.read<PlaylistManager>().playlistNameFor(channels[i].playlistId);
    return name.isEmpty ? tr('Playlist') : name;
  }

  static const double _pixelsPerMinute = 6;
  static const Duration _windowBefore = Duration(hours: 1);
  static const Duration _windowAfter = Duration(hours: 5);

  /// 64 normally, shorter with Theme > Compact guide, shorter again with
  /// Compact UI (set each build).
  static double _rowHeight = _normalRowHeight;
  static const double _normalRowHeight = 64;
  static const double _compactUiRowHeight = 40;
  static const double _largeUiRowHeight = 84;

  /// Narrower with Compact UI (set each build).
  static double _channelColumnWidth = 160;

  /// A phone: the old two-line channel column, no number ([build]).
  static bool _phoneColumn = false;

  /// Settings > Interface > Guide > Long channel names on two lines. Set
  /// each build, like [_phoneColumn].
  static bool _twoLineNames = false;
  static const double _rulerHeight = 32;

  /// How often the "now" line (and every row's now/later styling) redraws
  /// — a `setState` tick, not a re-fetch of anything. Cheap enough that
  /// this doesn't need the same tight care as the actual data-loading
  /// timers elsewhere in this file, but still paused while covered (see
  /// [didPushNext]/[didPopNext]) on the same "don't run a timer for a
  /// screen nobody can see" principle as [_WhatsNewCarouselState].
  static const Duration _nowTickInterval = Duration(seconds: 30);

  /// Fixed for this State's whole lifetime, computed once in [initState]
  /// from whatever "now" was at that moment — every pixel offset, scroll
  /// position, and registered block's start/end in this whole class is
  /// relative to this. That's fine for how long a *typical* visit to the
  /// guide lasts, but this screen can legitimately be left open/playing
  /// for hours (reported directly: left the TV running, came back to the
  /// guide showing a "now" position hours in the past — the red "now"
  /// line had run clean off the right edge of this fixed window, with
  /// nothing re-deriving it because [_startNowTimer]'s own tick only
  /// ever `setState`s this same State, never rebuilds these `late final`
  /// fields). [_checkWindowStale] is this class's own half of the fix —
  /// it can't re-window itself in place (every scroll position, focused
  /// block, and cursor slot is keyed to the old one), so it just tells
  /// [_TimelineGuide.onWindowStale] to throw this whole widget away and
  /// mount a fresh one instead (the parent does that by swapping in a new
  /// `GlobalKey` for it), which gets a correctly fresh window for free
  /// through the exact same [initState] path a first-ever open takes.
  late final DateTime _windowStart;
  late final DateTime _windowEnd;
  late final double _totalWidth;

  /// Half the width of a catch-up (past) or later window around its anchor.
  static const Duration _pastHalfWindow = Duration(hours: 3);

  /// How far ahead Right can go: a later window past the usual one's
  /// five hours (Unbeaten82, 2026-11-21: "only looks 6 hours into the
  /// future"). Rows past the provider's guide show no data.
  static const Duration _furthestAhead = Duration(days: 7);

  /// The window that shows [time]: null = the usual one (an hour back to
  /// five ahead), else one around [time].
  DateTime? _anchorFor(DateTime time) {
    final now = DateTime.now();
    final usual = !time.isBefore(_floorToSlot(now.subtract(_windowBefore))) &&
        time.isBefore(now.add(_windowAfter));
    return usual ? null : time;
  }

  /// Moves to the window that shows [time], focus on [row] at [time].
  /// False past [_furthestAhead] or without [_TimelineGuide.onShiftWindow].
  bool _shiftTo(DateTime time, int row) {
    final shift = widget.onShiftWindow;
    final now = DateTime.now();
    if (shift == null || !time.isBefore(now.add(_furthestAhead))) {
      return false;
    }
    widget.holdFocus?.requestFocus();
    shift(_anchorFor(time), row, time == _floorToSlot(now) ? null : time,
        scrollTop: _gridVScroll.hasClients ? _gridVScroll.offset : null);
    return true;
  }

  bool _staleReported = false;

  // Two independent controller pairs (ruler mirrors the grid horizontally,
  // the channel-label column mirrors it vertically) rather than sharing
  // one `ScrollController` across scroll views — a single controller can
  // only usefully drive `jumpTo` across multiple attachments, actual drag
  // gestures on one view never move the others. Only the grid itself is
  // interactive; the ruler and label column just mirror it via listeners,
  // the same "one side drives, the other follows" shape as everywhere
  // else two things need to move in lockstep in this app.
  final ScrollController _gridHScroll = ScrollController();
  final ScrollController _rulerHScroll = ScrollController();
  final ScrollController _gridVScroll = ScrollController();
  final ScrollController _labelVScroll = ScrollController();

  /// Wraps the programme grid (see [build]) so [didUpdateWidget] can check
  /// whether focus is genuinely, currently inside the grid right now —
  /// `.hasFocus` is true if *any* block anywhere inside currently has it.
  /// Deliberately not inferred from [_focusedRowIndex] (tried first): that
  /// field only records the *last* row that was ever focused and is never
  /// cleared on blur, so once the guide had been browsed even once, it
  /// stayed truthy forever after — reported directly: opening the
  /// Timeline filter and typing stole focus back into the guide on every
  /// single keystroke, not just the first, because each wrongly-triggered
  /// `focusEntry()` call below re-set `_focusedRowIndex` itself, making
  /// the *next* keystroke's check true all over again.
  final FocusScopeNode _gridFocusScope =
      FocusScopeNode(debugLabel: 'timeline-grid');

  /// Frost theme: the row the remote is on in the grid (null = elsewhere),
  /// for [_FrostRowBand].
  final ValueNotifier<int?> _frostRow = ValueNotifier(null);

  void _frostRowFocus() {
    if (!_gridFocusScope.hasFocus) _frostRow.value = null;
  }
  Timer? _nowTimer;

  // [GuideTagCheck]: one line 2 s after the playing channel changed, or
  // after Back from a page it changed under.
  PlaybackService? _tagPlayback;
  String? _tagChannel;
  Timer? _tagTimer;

  void _onPlaybackForTags() {
    final id = _tagPlayback?.liveChannel?.id;
    if (id == _tagChannel) return;
    _tagChannel = id;
    _checkTagsSoon();
  }

  void _checkTagsSoon() {
    _tagTimer?.cancel();
    _tagTimer = Timer(GuideTagCheck.after, () {
      _tagTimer = null;
      // Covered: checked on the way back ([didPopNext]).
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      debugPrint(GuideTagCheck.read(context, _tagPlayback?.liveChannel?.id));
    });
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_noteDownRelease);
    _gridFocusScope.addListener(_frostRowFocus);
    final now = DateTime.now();
    final anchor = widget.anchor;
    if (anchor == null) {
      _windowStart = now.subtract(_windowBefore);
      _windowEnd = now.add(_windowAfter);
    } else {
      // The past (catch-up) or later hours: the same six hours around it.
      final centre = _floorToSlot(anchor);
      _windowStart = centre.subtract(_pastHalfWindow);
      final end = centre.add(_pastHalfWindow);
      final latest = now.add(_furthestAhead);
      _windowEnd = end.isAfter(latest) ? latest : end;
    }
    final cursor = widget.initialCursor;
    _cursorSlot = cursor == null ? null : _floorToSlot(cursor);
    _tickSlot = _floorToSlot(now);
    final initialRow = widget.initialRow;
    _focusedRowIndex =
        initialRow != null && initialRow >= 0 ? initialRow : null;
    _totalWidth =
        _windowEnd.difference(_windowStart).inMinutes * _pixelsPerMinute;
    _gridHScroll.addListener(_mirrorRuler);
    _gridVScroll.addListener(_mirrorLabels);
    _gridFocusScope.addListener(_onGridFocus);
    // Guide rows load from the EPG database on demand — see
    // EpgService.getPrograms. Repaints only this guide when they arrive.
    widget.epg.guideRowsLoaded.addListener(_onGuideRowsLoaded);
    _startNowTimer();
    // Android only: elsewhere the mini player plays, not this service.
    if (!usesMediaKitTarget) {
      _tagPlayback = context.read<PlaybackService>()
        ..addListener(_onPlaybackForTags);
      _tagChannel = _tagPlayback!.liveChannel?.id;
    }
    // Opens scrolled to "now", not the window's start — matching what the
    // user actually wants to see first. jumpTo, not animateTo: an
    // animated scroll on a real device was confirmed elsewhere in this
    // file as the direct cause of an ANR-length freeze on a long list;
    // that lesson applies here just as much.
    // A scroll position has no extents until the first layout (on a slow box
    // this callback ran earlier: "Null check operator" in maxScrollExtent, the
    // guide then opened at its start instead of "now" — owner's Formuler,
    // LOG-NDQPJU). Wait for the layout, a few frames at most — or, while
    // another page covers this one, for as long as it does: a covered page
    // is never laid out. With Open on: Home the guide was built under Home,
    // gave up after 5 frames and opened an hour back (at its start, in the
    // catch-up past) when the owner left Home (2026-11-05 photo).
    void jumpToNow(int triesLeft) {
      if (!mounted) return;
      final covered = ModalRoute.of(context)?.isCurrent == false;
      if (!_gridHScroll.hasClients ||
          !_gridHScroll.position.hasContentDimensions) {
        if (triesLeft > 0 || covered) {
          WidgetsBinding.instance.addPostFrameCallback(
              (_) => jumpToNow(covered ? triesLeft : triesLeft - 1));
        }
        return;
      }
      final swiped = widget.initialRow == -1 && widget.initialCursor != null;
      _gridHScroll.jumpTo(_xFor(swiped
              ? widget.initialCursor!
              : _cursorSlot ?? _floorToSlot(DateTime.now()))
          .clamp(0.0, _gridHScroll.position.maxScrollExtent));
      final top = widget.initialScrollTop;
      if (top != null && _gridVScroll.hasClients) {
        _gridVScroll
            .jumpTo(top.clamp(0.0, _gridVScroll.position.maxScrollExtent));
      }
      if (swiped) _cursorSlot = null;
      // After a window shift: the same row, at the cursor's column.
      final row = widget.initialRow;
      if (row != null && row >= 0 && row < widget.channels.length) {
        _focusedRowIndex = row;
        _ensureRowVisible(row);
        // The exact time: one press past a programme crossing the window's
        // edge lands on the next one, even when that starts mid-slot.
        _focusRowAt(row, widget.initialCursor ?? _timeForSlot(_cursorSlot), 5);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => jumpToNow(5));
  }

  /// The focused block was rebuilt away (its programme list changed under
  /// it, or the guide is remounting): park focus on the holder, then put
  /// it back on that row at the cursor's column.
  void _onFocusedBlockGone(int row) {
    widget.holdFocus?.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _restoreAgain() || row >= widget.channels.length) return;
      final primary = FocusManager.instance.primaryFocus;
      if (primary != null && primary != widget.holdFocus) return;
      _focusRowAt(row, _timeForSlot(_cursorSlot), 4);
    });
  }

  /// Focuses [row]'s block at [time] once that row is built (a few frames
  /// at most).
  void _focusRowAt(int row, DateTime time, int triesLeft) {
    if (!mounted) return;
    // Never under a dialog (see _focusPlayingInGuide).
    if (ModalRoute.of(context)?.isCurrent == false) {
      _restoreSkipped = true;
      return;
    }
    final blocks = _rowBlocks[row];
    final best = blocks == null ? null : _bestBlockFor(blocks, time);
    if (best != null) {
      _focusBlock(best.node);
    } else if (triesLeft > 0) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _focusRowAt(row, time, triesLeft - 1));
    }
  }

  /// The oldest half-hour [channel]'s catch-up reaches, or null without.
  DateTime? _catchupFloor(Channel channel) => channel.hasCatchup
      ? _floorToSlot(
              DateTime.now().subtract(Duration(days: channel.catchupDays)))
          .add(_slot)
      : null;

  bool _swipeShifted = false;

  /// Touch / mouse drag past the grid's left edge loads the window before
  /// (catch-up rows only — the D-pad does the same with Left), past its
  /// right edge while in the past the window after. The view stays where
  /// it was; dragging on just carries on into the new hours.
  bool _onGridOverscroll(OverscrollNotification n) {
    if (n.dragDetails == null ||
        n.metrics.axis != Axis.horizontal ||
        n.overscroll == 0) {
      return false;
    }
    return _shiftPastEdge(n.overscroll > 0);
  }

  /// A computer's sideways wheel (Shift + wheel, a trackpad) at the grid's
  /// edge: the same as a drag past it. A wheel never overscrolls, so it
  /// stopped at the window's end (the usual one: five hours ahead).
  void _wheelPastEdge(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_gridHScroll.hasClients) return;
    final pos = _gridHScroll.position;
    if (!pos.hasContentDimensions) return;
    var dx = event.scrollDelta.dx;
    if (dx == 0 &&
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.isShiftPressed) {
      dx = event.scrollDelta.dy;
    }
    if (dx > 0 && pos.pixels >= pos.maxScrollExtent - 1) {
      _shiftPastEdge(true);
    } else if (dx < 0 && pos.pixels <= pos.minScrollExtent + 1) {
      _shiftPastEdge(false);
    }
  }

  bool _shiftPastEdge(bool forward) {
    final shift = widget.onShiftWindow;
    if (_swipeShifted || shift == null || !_gridHScroll.hasClients) {
      return false;
    }
    final left = _windowStart.add(Duration(
        seconds: (_gridHScroll.offset / _pixelsPerMinute * 60).round()));
    final top = _gridVScroll.hasClients ? _gridVScroll.offset : null;
    if (!forward && (widget.anchor?.isAfter(DateTime.now()) ?? false)) {
      // A later window: the one before it (the usual one once that
      // reaches it).
      _swipeShifted = true;
      shift(
          _anchorFor(_windowStart.subtract(_slot)) == null
              ? null
              : _windowStart,
          -1,
          left,
          scrollTop: top);
      return true;
    }
    if (!forward) {
      DateTime? oldest;
      for (final c in widget.channels) {
        final floor = _catchupFloor(c);
        if (floor != null && (oldest == null || floor.isBefore(oldest))) {
          oldest = floor;
        }
      }
      if (oldest == null || !_windowStart.isAfter(oldest)) return false;
      _swipeShifted = true;
      shift(_windowStart, -1, left, scrollTop: top);
      return true;
    }
    if (forward && _windowEnd.isBefore(DateTime.now().add(_furthestAhead))) {
      // The window after: from the past, the usual one once it reaches
      // back to the view; else one around this window's end.
      final past = widget.anchor?.isBefore(DateTime.now()) ?? false;
      final usual = past && _anchorFor(left) == null;
      _swipeShifted = true;
      shift(usual ? null : _windowEnd, -1, left, scrollTop: top);
      return true;
    }
    return false;
  }

  /// The Catch-up group's day button: the window that shows [time], the
  /// remote on the first row at [time] (the rows may have changed).
  bool jumpTo(DateTime time) {
    final shift = widget.onShiftWindow;
    if (shift == null) return false;
    widget.holdFocus?.requestFocus();
    shift(_anchorFor(time), 0, time, scrollTop: 0);
    return true;
  }

  /// Back in the guide: back to now when it looks at another time. True
  /// when it did something (the caller then stops there).
  bool backToNow() {
    final row = _focusedRowIndex ?? 0;
    if (widget.anchor != null) {
      if (_gridFocusScope.hasFocus) widget.holdFocus?.requestFocus();
      widget.onShiftWindow?.call(null, row, null);
      return widget.onShiftWindow != null;
    }
    final now = DateTime.now();
    final slot = _cursorSlot;
    // The view counts too: Left back onto the programme on now leaves the
    // cursor live while the view can still show another time (a long
    // programme pages to its start), and Back then left the guide.
    final atLiveView = !_gridHScroll.hasClients ||
        !_gridHScroll.position.hasContentDimensions ||
        (_gridHScroll.offset -
                    _xFor(_floorToSlot(now))
                        .clamp(0.0, _gridHScroll.position.maxScrollExtent))
                .abs() <
            1;
    if ((slot == null || slot == _floorToSlot(now)) && atLiveView) {
      return false;
    }
    _cursorSlot = null;
    if (_gridHScroll.hasClients) {
      _gridHScroll.jumpTo(_xFor(_floorToSlot(now))
          .clamp(0.0, _gridHScroll.position.maxScrollExtent));
    }
    if (_gridFocusScope.hasFocus) _focusRowAt(row, now, 3);
    setState(() {});
    return true;
  }

  @override
  void didUpdateWidget(_TimelineGuide old) {
    super.didUpdateWidget(old);
    // Switched off, or another layout (Expand, the filter keyboard): the
    // details close (after this build: the old box listens to its grow).
    if (_detailsRow != null &&
        (!widget.rowDetails ||
            old.detailsGrow != widget.detailsGrow ||
            _detailsRow! >= widget.channels.length)) {
      _detailsTimer?.cancel();
      _detailsTimer = null;
      _detailsRow = null;
      _detailsProgram = null;
      _detailsExtent = 0;
      final grow = old.detailsGrow;
      final now = widget.detailsGrow;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        grow?.set(0);
        now?.set(0);
      });
    }
    final oldGroup = old.channels.isEmpty ? null : old.channels.first.group;
    final newGroup =
        widget.channels.isEmpty ? null : widget.channels.first.group;
    // Length is also checked, not just group — the Timeline filter bar
    // narrows/widens this same group's own channel list without changing
    // its group at all, and would otherwise leave _focusedRowIndex/
    // _rowBlocks pointing at rows that no longer exist (or no longer mean
    // what they used to) in the filtered list.
    if (oldGroup == newGroup && old.channels.length == widget.channels.length) {
      return;
    }
    // Whether the guide's grid genuinely holds focus *right now* — not
    // whether _focusedRowIndex happens to be non-null, which only records
    // the *last* row ever focused and is never cleared on blur. That
    // first version caused exactly the bug this comment used to describe
    // fixing, except it kept happening on *every* keystroke, not just the
    // first: once the guide had been browsed even once this session (an
    // entirely normal thing to do before opening the filter),
    // _focusedRowIndex stayed non-null forever, so the very first
    // keystroke still wrongly called focusEntry() below — which itself
    // re-set _focusedRowIndex via the normal focus-tracking callback,
    // making the *next* keystroke's stale check true all over again, each
    // time. _gridFocusScope.hasFocus reports the real, current state
    // instead (true only while a block somewhere in the grid actually has
    // focus this instant), so it can't fall out of sync like that.
    final hadRowFocus = _gridFocusScope.hasFocus;
    // A different group's channel list was swapped in (not just the same
    // group's own content refreshing) — reset scroll/focus memory instead
    // of carrying over wherever the *previous* group had been scrolled
    // to. Reported directly: picking a new group from the groups column
    // left the guide scrolled down to roughly how far the old one had
    // been browsed, landing on an unrelated channel instead of the new
    // group's first one. jumpTo, not animateTo — same ANR-avoidance
    // reasoning as everywhere else in this file.
    if (!jumpToIfLaidOut(_gridVScroll, 0)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) jumpToIfLaidOut(_gridVScroll, 0);
      });
    }
    _focusedRowIndex = null;
    _focusedProgram = null;
    // A past (catch-up) window keeps its time; "now" is outside it.
    final anchor = widget.anchor;
    _cursorSlot = anchor == null ? null : _floorToSlot(anchor);
    if (anchor == null) {
      // ...and the view goes back to the live half-hour too: it kept the
      // old group's column, often the half-hour the guide first opened on
      // (owner photo, 2026-11-14: a group opened at 07:30 at 08:18).
      if (!_jumpToLive()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _cursorSlot == null) _jumpToLive();
        });
      }
    } else if (oldGroup != newGroup) {
      // Another group while looking at the past: it opens at live, on a
      // fresh window (the remount scrolls it to now).
      if (hadRowFocus) widget.holdFocus?.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.anchor != null) {
          widget.onShiftWindow?.call(null, hadRowFocus ? 0 : -1, null);
        }
      });
      return;
    }
    if (!hadRowFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_restoreAgain()) focusEntry();
    });
  }

  void _mirrorRuler() {
    jumpToIfLaidOut(_rulerHScroll, _gridHScroll.offset);
  }

  void _mirrorLabels() {
    jumpToIfLaidOut(_labelVScroll, _gridVScroll.offset);
  }

  /// A wheel over the channel names: the grid takes it.
  void _scrollFromLabels(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(
        event, (e) => _scrollGridBy((e as PointerScrollEvent).scrollDelta.dy));
  }

  void _scrollGridBy(double dy) {
    if (dy == 0 || !_gridVScroll.hasClients) return;
    final pos = _gridVScroll.position;
    final to =
        (pos.pixels + dy).clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if (to != pos.pixels) _gridVScroll.jumpTo(to);
  }

  void _onGuideRowsLoaded() {
    if (mounted) setState(() {});
  }

  void _startNowTimer() {
    _nowTimer?.cancel();
    _nowTimer = Timer.periodic(_nowTickInterval, (_) {
      if (!mounted) return;
      _checkWindowStale();
      _followLive();
      setState(() {});
    });
  }

  /// Scrolls the view to the live half-hour; false before the first layout.
  bool _jumpToLive() {
    final slot = _floorToSlot(DateTime.now());
    _tickSlot = slot;
    if (!_gridHScroll.hasClients ||
        !_gridHScroll.position.hasContentDimensions) {
      return false;
    }
    _gridHScroll
        .jumpTo(_xFor(slot).clamp(0.0, _gridHScroll.position.maxScrollExtent));
    return true;
  }

  /// The live half-hour as of the last [_followLive].
  DateTime? _tickSlot;

  /// The guide follows the clock while it sits at live (no Left/Right
  /// away from the live column, no drag): when "now" moves into the next
  /// half-hour the view steps with it, and a focused programme that has
  /// ended hands focus to the one on now in its row. It used to keep the
  /// half-hour it opened on, the red line drifting right for hours (owner
  /// photo, 2026-11-14). Runs on each now tick and back from a covering
  /// page.
  void _followLive() {
    if (widget.anchor != null) return;
    final now = DateTime.now();
    final slot = _floorToSlot(now);
    final last = _tickSlot;
    _tickSlot = slot;
    final cursor = _cursorSlot;
    // Stepped Right onto a half-hour that is now the live one: at live.
    if (cursor != null && cursor == slot) _cursorSlot = null;
    if (last != null &&
        slot != last &&
        (cursor == null || cursor == last) &&
        _gridHScroll.hasClients &&
        _gridHScroll.position.hasContentDimensions) {
      final pos = _gridHScroll.position;
      final lastX = _xFor(last).clamp(0.0, pos.maxScrollExtent);
      // Within 5 minutes of the old live column: not dragged elsewhere.
      if ((pos.pixels - lastX).abs() <= _pixelsPerMinute * 5) {
        _cursorSlot = null;
        _gridHScroll.jumpTo(_xFor(slot).clamp(0.0, pos.maxScrollExtent));
      }
    }
    final row = _focusedRowIndex;
    final program = _focusedProgram;
    if (_cursorSlot == null &&
        row != null &&
        row < widget.channels.length &&
        program != null &&
        !program.stop.isAfter(now) &&
        _gridFocusScope.hasFocus) {
      _focusRowAt(row, now, 2);
    }
  }

  /// See [_windowStart]'s doc comment. Triggered with an hour of margin
  /// before "now" would actually leave the window — not right at the
  /// edge — so the remount happens while everything still looks fine,
  /// never as a visible jump cutting off whatever's on screen. Reports
  /// once per State (guarded by [_staleReported]): the parent's remount
  /// destroys this whole State shortly after anyway, and without the
  /// guard every 30s tick between here and that remount actually landing
  /// would call it again for nothing.
  void _checkWindowStale() {
    // A past (catch-up) window doesn't follow the clock; Back to now does.
    if (_staleReported || widget.anchor != null) return;
    if (!DateTime.now()
        .isBefore(_windowEnd.subtract(const Duration(hours: 1)))) {
      _staleReported = true;
      widget.onWindowStale?.call();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<void>) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPushNext() {
    _nowTimer?.cancel();
    // Full screen / a page over the guide: the details close.
    _detailsTimer?.cancel();
    _detailsTimer = null;
    _closeDetails();
  }

  @override
  void didPopNext() {
    // Checked immediately, not just left to the next 30s tick — covering
    // fullscreen (this guide sitting covered, hence this timer paused)
    // for long enough to go stale itself.
    _checkWindowStale();
    _followLive();
    _startNowTimer();
    if (_tagPlayback != null) _checkTagsSoon();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_noteDownRelease);
    _gridFocusScope.removeListener(_frostRowFocus);
    _frostRow.dispose();
    appRouteObserver.unsubscribe(this);
    _nowTimer?.cancel();
    _tagTimer?.cancel();
    _tagPlayback?.removeListener(_onPlaybackForTags);
    _restoringTimer?.cancel();
    _detailsTimer?.cancel();
    _gridFocusScope.removeListener(_onGridFocus);
    if (_detailsRow != null) {
      // Not now: the tree is locked while it unmounts.
      final grow = widget.detailsGrow;
      WidgetsBinding.instance.addPostFrameCallback((_) => grow?.set(0));
    }
    widget.epg.guideRowsLoaded.removeListener(_onGuideRowsLoaded);
    _gridHScroll.removeListener(_mirrorRuler);
    _gridVScroll.removeListener(_mirrorLabels);
    _gridHScroll.dispose();
    _rulerHScroll.dispose();
    _gridVScroll.dispose();
    _labelVScroll.dispose();
    _gridFocusScope.dispose();
    super.dispose();
  }

  double _xFor(DateTime t) =>
      t.difference(_windowStart).inMinutes * _pixelsPerMinute;

  /// Scrolls the grid vertically only as far as needed to bring
  /// [rowIndex] fully into view — flush against whichever edge it crossed,
  /// never re-aligned to the top. Runs before each block's own
  /// `Scrollable.ensureVisible`, whose default `alignment: 0.0` otherwise
  /// snapped the newly-focused row to the viewport's top on every step
  /// past the bottom edge: a whole page-flip per Down press, reported on
  /// real hardware as "the guide moves up instead of the selector going
  /// down". Once this has run, that call's vertical half is a no-op and
  /// it only ever handles the horizontal axis.
  void _ensureRowVisible(int rowIndex) {
    // Focus is moving: open details close in the next frame, so measure
    // rows and the view as they will be then (a grown 3-row guide shrinks
    // back by [_builtGrow]; rows under the details move back up).
    final grown = _builtGrow;
    _closeDetails();
    if (!_gridVScroll.hasClients) return;
    final pos = _gridVScroll.position;
    // Backing out of fullscreen can reach here with the grid attached but not laid out yet.
    if (!pos.hasViewportDimension) return;
    final viewport = pos.viewportDimension - grown;
    final top = rowIndex * _rowHeight;
    final bottom = top + _rowHeight;
    final viewTop = pos.pixels;
    final viewBottom = viewTop + viewport;
    if (top < viewTop) {
      _gridVScroll.jumpTo(top.clamp(0.0, pos.maxScrollExtent));
    } else if (bottom > viewBottom) {
      _gridVScroll.jumpTo((bottom - viewport).clamp(0.0, pos.maxScrollExtent));
    }
  }

  // ---- Programme details under the row (full-video guide) ----

  /// How long the highlight rests on a programme before its details open.
  static const Duration _detailsDelay = Duration(seconds: 1);
  Timer? _detailsTimer;

  /// The row whose details are open (the gap under it), its programme and
  /// the gap's height. Null / 0 = closed. Any focus move closes them.
  int? _detailsRow;
  EpgProgram? _detailsProgram;
  double _detailsExtent = 0;

  /// How much the last build grew the guide ([_TimelineGuide.detailsGrow]):
  /// what the laid-out view is taller by right now.
  double _builtGrow = 0;

  static bool _sameProgram(EpgProgram? a, EpgProgram? b) =>
      a != null &&
      b != null &&
      a.start == b.start &&
      a.stop == b.stop &&
      a.title == b.title;

  /// A block took focus ([_trackFocus], after [_ensureRowVisible] closed any
  /// open details): its programme's details open after [_detailsDelay]
  /// with no other move. Placeholder / catch-up hour blocks have none.
  void _scheduleDetails(int row, EpgProgram? program) {
    _detailsTimer?.cancel();
    _detailsTimer = null;
    if (!widget.rowDetails || program == null) return;
    _detailsTimer = Timer(_detailsDelay, () => _openDetails(row, program));
  }

  void _onGridFocus() {
    if (_gridFocusScope.hasFocus) return;
    // Left to the groups, Up to the filter, a block rebuilt away...
    _detailsTimer?.cancel();
    _detailsTimer = null;
    _closeDetails();
  }

  void _openDetails(int row, EpgProgram program) {
    _detailsTimer = null;
    if (!mounted ||
        !widget.rowDetails ||
        !_gridFocusScope.hasFocus ||
        _focusedRowIndex != row ||
        !_sameProgram(_focusedProgram, program) ||
        row >= widget.channels.length ||
        widget.movingChannelId != null ||
        widget.selection?.value != null ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    final extent = _detailsHeightFor(program);
    // A short screen with no room to grow: the corner card has it.
    if (extent < 40) return;
    setState(() {
      _detailsRow = row;
      _detailsProgram = program;
      _detailsExtent = extent;
    });
    widget.detailsGrow?.set(extent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _detailsRow == row) _revealDetails(row);
    });
  }

  void _closeDetails() {
    if (_detailsRow == null || !mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // Mid-build / layout: after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _closeDetails());
      return;
    }
    setState(() {
      _detailsRow = null;
      _detailsProgram = null;
      _detailsExtent = 0;
    });
    widget.detailsGrow?.set(0);
  }

  /// The gap's height: title, times, and up to three lines of description
  /// (two in Compact UI), at the guide's text size; no more than the 3-row
  /// guide has room to grow.
  double _detailsHeightFor(EpgProgram program) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final hasText = (program.description ?? '').trim().isNotEmpty;
    // Margins + padding, then the text lines (see _GuideRowDetails).
    final fixed = _compactUi ? 22.0 : 29.0;
    final text = _compactUi ? (hasText ? 66.0 : 32.0) : (hasText ? 87.0 : 36.0);
    var extent = (fixed + text * scale).ceilToDouble();
    final grow = widget.detailsGrow;
    if (grow != null && extent > grow.limit) extent = grow.limit;
    return extent;
  }

  /// Expand (the guide doesn't grow): details opened under the view's
  /// bottom edge scroll up into it, the row itself staying in view.
  void _revealDetails(int row) {
    if (!_gridVScroll.hasClients) return;
    final pos = _gridVScroll.position;
    if (!pos.hasViewportDimension) return;
    final top = row * _rowHeight;
    final bottom = top + _rowHeight + _detailsExtent;
    if (bottom <= pos.pixels + pos.viewportDimension) return;
    _gridVScroll.jumpTo(math
        .min(bottom - pos.viewportDimension, top)
        .clamp(0.0, pos.maxScrollExtent));
  }

  // Every currently-mounted programme block registers its own FocusNode
  // here on mount (see _ProgramBlockState.initState/dispose) — lets
  // moveVertical/restoreFocusToChannel below jump straight to a specific
  // block instead of trusting Flutter's default directional traversal.
  final Map<int, List<({DateTime start, DateTime end, FocusNode node})>>
      _rowBlocks = {};

  void _registerBlock(
      int rowIndex, DateTime start, DateTime end, FocusNode node) {
    (_rowBlocks[rowIndex] ??= []).add((start: start, end: end, node: node));
  }

  void _unregisterBlock(int rowIndex, FocusNode node) {
    _rowBlocks[rowIndex]?.removeWhere((b) => b.node == node);
  }

  /// Whichever block last took focus, as a row + the programme itself
  /// (not a fixed moment in time) — [moveVertical] derives its actual
  /// reference moment fresh, on every call, via [_referenceTime]. Two
  /// earlier attempts at a fixed reference both broke on a currently-
  /// airing programme that started well before "now" (a long block —
  /// its own `start` landed Down/Up on whatever aired back then instead
  /// of "now"; clamping to the scroll position instead landed on
  /// whatever a since-changed scroll offset happened to show, which
  /// drifted the *other* direction once `Scrollable.ensureVisible`
  /// re-aligned it for an over-wide block). Neither a stored time survives
  /// contact with "the wall clock keeps advancing while a block sits
  /// focused" anyway. [null] for a placeholder block with no real
  /// programme.
  int? _focusedRowIndex;
  EpgProgram? _focusedProgram;

  /// The remote is on the programme airing now (or the live slot of a row
  /// without one) in today's guide: Left there is a tap for the groups or
  /// a hold for earlier programmes (TvHomeScreen._handleTimelineLeft).
  /// False on a day picked in Go to a day (Left steps as before).
  bool get focusOnNow {
    if (_focusedRowIndex == null || widget.anchor != null) return false;
    final program = _focusedProgram;
    if (program != null) return program.isNowPlaying(DateTime.now());
    return _cursorSlot == null;
  }

  void _trackFocus(int rowIndex, EpgProgram? program) {
    if (rowIndex != _wrapArmedRow) _wrapArmedRow = null;
    _focusedRowIndex = rowIndex;
    _frostRow.value = rowIndex;
    _focusedProgram = program;
    _scheduleDetails(rowIndex, program);
    if (_guideDrivenFocus) {
      _guideDrivenFocus = false;
      return;
    }
    // Focus arrived from outside the guide's own Up/Down/Left/Right
    // (a tap, or default traversal): adopt that block's column so the
    // next Up/Down stays on it.
    final now = DateTime.now();
    if (program == null || program.isNowPlaying(now)) {
      _cursorSlot = null;
    } else {
      final start =
          program.start.isBefore(_windowStart) ? _windowStart : program.start;
      _cursorSlot = _floorToSlot(start);
    }
  }

  /// The time column Up/Down keep: the start of the programme Left/Right
  /// last moved to (or a slot's start at the window's edges, see
  /// [moveHorizontal]). Null means the live slot (follows the clock;
  /// "now"). Left/Right stepped one 30-minute slot per press until
  /// 2026-11-21 (an earlier report: "only move the guide by 30 min blocks");
  /// the owner then asked for the highlight to move instead of the guide.
  DateTime? _cursorSlot;

  static const Duration _slot = Duration(minutes: 30);

  // Local time: catch-up hands over UTC playheads.
  DateTime _floorToSlot(DateTime time) {
    final t = time.toLocal();
    return DateTime(t.year, t.month, t.day, t.hour, t.minute - t.minute % 30);
  }

  /// The moment to look for blocks at, for [slot] (null = live/"now").
  DateTime _timeForSlot(DateTime? slot) {
    final now = DateTime.now();
    return (slot == null || slot == _floorToSlot(now)) ? now : slot;
  }

  /// Left (-1) / Right (+1) in the guide. Returns false when there's
  /// nowhere further that way (the edge of the guide's time window), so the
  /// caller can fall back to its own edge behaviour.
  ///
  /// Left/Right go to the previous / next programme in the row, and the
  /// view stays put unless that programme would barely show (owner +
  /// Reddit, 2026-11-21: stepping by 30-minute slots moved the whole guide
  /// on every press, crawled through a long title with the highlight
  /// standing still, and never reached a short programme that doesn't cover
  /// a :00 / :30 mark, like a 10-minute news). The slot steps below remain
  /// for the window's edges (catch-up into the past, the next window).
  bool moveHorizontal(int dir) {
    _endRestore();
    final rowIndex = _focusedRowIndex;
    if (rowIndex == null) return false;
    final blocks = _rowBlocks[rowIndex];
    final focused = blocks?.where((b) => b.node.hasFocus).firstOrNull;
    if (blocks == null || focused == null) return _moveBySlot(dir);
    ({DateTime start, DateTime end, FocusNode node})? next;
    for (final b in blocks) {
      if (b.node == focused.node) continue;
      if (dir > 0
          ? b.start.isAfter(focused.start) &&
              (next == null || b.start.isBefore(next.start))
          : b.start.isBefore(focused.start) &&
              (next == null || b.start.isAfter(next.start))) {
        next = b;
      }
    }
    if (next == null) {
      // A programme running past the window's edge: one press to the
      // programme on the other side, in the window that shows it (slot
      // steps crawled through it half an hour per press). Into the past
      // stays with the catch-up steps.
      if (dir > 0 &&
          !focused.end.isBefore(_windowEnd) &&
          _shiftTo(focused.end, rowIndex)) {
        return true;
      }
      final later = widget.anchor?.isAfter(DateTime.now()) ?? false;
      if (dir < 0 && later && focused.start.isBefore(_windowStart)) {
        final before = focused.start.subtract(const Duration(minutes: 1));
        final soonest = _floorToSlot(DateTime.now().subtract(_windowBefore));
        if (!before.isBefore(soonest) && _shiftTo(before, rowIndex)) {
          return true;
        }
      }
      return _moveBySlot(dir);
    }
    final now = DateTime.now();
    final start = next.start.isBefore(_windowStart) ? _windowStart : next.start;
    final end = next.end.isAfter(_windowEnd) ? _windowEnd : next.end;
    final live = !next.start.isAfter(now) && next.end.isAfter(now);
    _cursorSlot = live ? null : start;
    if (_gridHScroll.hasClients && _gridHScroll.position.hasContentDimensions) {
      final pos = _gridHScroll.position;
      final viewLeft = pos.pixels;
      final viewRight = viewLeft + pos.viewportDimension;
      final left = _xFor(start);
      final right = _xFor(end);
      final shown = (right < viewRight ? right : viewRight) -
          (left > viewLeft ? left : viewLeft);
      final wanted = right - left < _slot.inMinutes * _pixelsPerMinute
          ? right - left
          : _slot.inMinutes * _pixelsPerMinute;
      if (live && widget.anchor == null) {
        // Back on the programme airing now: the guide's live position,
        // wherever the steps before left the view. Paging to that block's
        // own start put the view up to an hour back on a long programme,
        // so walking back from later hours never ended in the usual view
        // (owner, 2026-11-21: rows of different lengths).
        pos.jumpTo(_xFor(_floorToSlot(now)).clamp(0.0, pos.maxScrollExtent));
      } else if (shown < wanted - 1) {
        _gridHScroll
            .jumpTo(_xFor(_floorToSlot(start)).clamp(0.0, pos.maxScrollExtent));
      }
    }
    _focusBlock(next.node);
    return true;
  }

  /// One 30-minute slot left (-1) or right (+1): the window's edges.
  bool _moveBySlot(int dir) {
    final rowIndex = _focusedRowIndex;
    if (rowIndex == null) return false;
    final now = DateTime.now();
    final program = _focusedProgram;
    // Floored: a programme step leaves the cursor on a block's own start.
    final current = _cursorSlot != null
        ? _floorToSlot(_cursorSlot!)
        : _floorToSlot((program == null || program.isNowPlaying(now))
            ? now
            : (program.start.isBefore(_windowStart)
                ? _windowStart
                : program.start));
    final target = current.add(_slot * dir);
    final shift = widget.onShiftWindow;
    if (target.isBefore(_floorToSlot(_windowStart))) {
      // Back from later hours: the window before (the usual one once it
      // shows the target).
      final later = widget.anchor?.isAfter(now) ?? false;
      if (later &&
          !target.isBefore(_floorToSlot(now.subtract(_windowBefore)))) {
        return _shiftTo(target, rowIndex);
      }
      // Into the past on a catch-up row: a window further back.
      final floor = _catchupFloor(widget.channels[rowIndex]);
      if (shift != null && floor != null && !target.isBefore(floor)) {
        widget.holdFocus?.requestFocus();
        shift(target, rowIndex, target);
        return true;
      }
      return false;
    }
    if (!target.isBefore(_windowEnd)) {
      // Forward: out of a past window, the next one or the usual window
      // once that reaches back to the target. The usual window was fixed
      // when this guide mounted and only remounts with an hour left
      // ([_checkWindowStale]): a guide left open for hours stopped an hour
      // ahead (owner + user, 2026-11-15), so a fresh one reaches further.
      // Past its five hours: a later window, up to [_furthestAhead].
      return _shiftTo(target, rowIndex);
    }
    final live = target == _floorToSlot(now);
    _cursorSlot = live ? null : target;
    if (_gridHScroll.hasClients) {
      // The slot's own start, live slot included — aligning the live
      // one to "now" instead cut the current block off at the edge
      // (reported directly: it should show the whole 9:00-9:30 block).
      _gridHScroll.jumpTo(
          _xFor(target).clamp(0.0, _gridHScroll.position.maxScrollExtent));
    }
    final blocks = _rowBlocks[rowIndex];
    final best = blocks == null
        ? null
        : _bestBlockFor(blocks, _timeForSlot(_cursorSlot));
    if (best != null) {
      _focusBlock(best.node);
    }
    return true;
  }

  /// "Now" for a programme that's actually airing right now (recomputed
  /// fresh, never the stale value from whenever focus first landed on
  /// it) — that's the case that actually matters, since it's what makes
  /// Down/Up from a long "now playing" block land on the *other*
  /// channel's own currently-airing block instead of on whatever aired
  /// back when the focused block's own (possibly hours-old) start time
  /// was. A block deliberately drilled into via Left/Right (a future or
  /// past slot, not currently airing) instead keeps its own start —
  /// staying on that same time column is exactly what's wanted there.
  ///
  /// The time column is owned by [_cursorSlot] alone (null = live/"now"),
  /// never re-derived from whichever block a vertical move happened to
  /// land on. Deriving it from the landed block's own `start` made the
  /// column drift: landing on a row with a gap at "now" fell back to the
  /// nearest block (possibly hours away), and the *next* Up/Down then
  /// followed that block's start instead of the column the user was on.
  /// A focus that didn't come from the guide's own moves (touch, default
  /// traversal) re-seeds the column in [_trackFocus] instead.
  DateTime _referenceTime(EpgProgram? program) => _timeForSlot(_cursorSlot);

  /// Set right before the guide itself calls `requestFocus`, so
  /// [_trackFocus] can tell a guide-driven focus change (keep the column)
  /// from an external one (adopt the block's column). Cleared by the next
  /// [_trackFocus] or, if focus didn't actually change (already on that
  /// node), after the frame.
  bool _guideDrivenFocus = false;

  void _focusBlock(FocusNode node) {
    _guideDrivenFocus = true;
    node.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _guideDrivenFocus = false;
    });
  }

  ({DateTime start, DateTime end, FocusNode node})? _bestBlockFor(
      List<({DateTime start, DateTime end, FocusNode node})> blocks,
      DateTime time) {
    if (blocks.isEmpty) return null;
    for (final b in blocks) {
      if (!b.start.isAfter(time) && b.end.isAfter(time)) return b;
    }
    // A gap at [time]: nearest block by distance to its *interval* (its
    // start or its end, whichever is closer) — not just its start, which
    // preferred a block hours ahead over the one that ended a minute ago.
    Duration gap(({DateTime start, DateTime end, FocusNode node}) b) =>
        time.isBefore(b.start)
            ? b.start.difference(time)
            : time.difference(b.end);
    return blocks.reduce((a, c) => gap(c) < gap(a) ? c : a);
  }

  /// Explicit Up/Down dispatch, bound in [_TvHomeScreenState.build] in
  /// place of default directional traversal. Default traversal picks the
  /// nearest widget by on-screen rect overlap, which reliably picks the
  /// wrong block once rows have very differently-sized programmes:
  /// focused on a channel's 2-hour block and pressing Down into a row
  /// full of 30-minute ones landed near the *end* of that 2-hour span
  /// instead of "now" — reported directly on real hardware. This tracks
  /// the actual moment in time the guide is "looking at" via
  /// [_trackFocus] and finds whichever block in the target row covers
  /// that same moment, so moving between rows stays on the same time
  /// column instead of following block geometry.
  /// Remote fast-forward / rewind: [delta] channels at once, stopping at
  /// the first / last one ([moveVertical] past the top leaves the guide).
  void jumpVertical(int delta) {
    final rowIndex = _focusedRowIndex;
    if (rowIndex == null || widget.channels.isEmpty) return;
    final target = (rowIndex + delta).clamp(0, widget.channels.length - 1);
    if (target != rowIndex) moveVertical(target - rowIndex);
  }

  /// The double Down that wraps from the last channel to the first (see
  /// [moveVertical]): the row it was armed on, when, and whether Down was
  /// let go since (so a held Down can't wrap).
  int? _wrapArmedRow;
  DateTime? _wrapArmedAt;
  bool _downReleasedSinceArmed = false;
  static const _wrapWindow = Duration(seconds: 2);

  /// HardwareKeyboard runs this before the shortcuts that call
  /// [moveVertical]; it only watches, never handles.
  bool _noteDownRelease(KeyEvent event) {
    if (_wrapArmedRow != null &&
        event is KeyUpEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _downReleasedSinceArmed = true;
    }
    return false;
  }

  void moveVertical(int delta) {
    _endRestore();
    final rowIndex = _focusedRowIndex;
    if (rowIndex == null) return;
    var targetRow = rowIndex + delta;
    if (targetRow < 0) {
      widget.onReachedTop?.call();
      return;
    }
    if (targetRow >= widget.channels.length) {
      // Down on the last channel: back to the first (Reddit + owner,
      // 2026-11-21). Up on the first still goes to the search button, and
      // a 10-row jump (jumpVertical) stops at the end.
      if (delta != 1 || widget.channels.length < 2) return;
      // Only on a second Down there (owner, 2026-11-23: one press too many
      // jumped to the top by mistake): the first one stops, a new press
      // within [_wrapWindow] wraps. A held Down's repeats never do.
      final armedAt = _wrapArmedAt;
      final now = DateTime.now();
      if (_wrapArmedRow != rowIndex ||
          !_downReleasedSinceArmed ||
          armedAt == null ||
          now.difference(armedAt) > _wrapWindow) {
        _wrapArmedRow = rowIndex;
        _wrapArmedAt = now;
        _downReleasedSinceArmed = false;
        return;
      }
      _wrapArmedRow = null;
      targetRow = 0;
    }
    final time = _referenceTime(_focusedProgram);
    _ensureRowVisible(targetRow);
    final blocks = _rowBlocks[targetRow];
    final best = blocks == null ? null : _bestBlockFor(blocks, time);
    if (best != null) {
      _focusBlock(best.node);
      return;
    }
    // Target row wasn't already built (a rarer case for a single-row
    // move than for restoreFocusToChannel below, but possible right
    // after the guide first opens) — give layout one frame to build it
    // from the jump above, then retry once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final retry = _rowBlocks[targetRow];
      final retryBest = retry == null ? null : _bestBlockFor(retry, time);
      if (retryBest != null) _focusBlock(retryBest.node);
    });
  }

  /// Called when focus is moving into the guide from the groups column
  /// (see [_TvHomeScreenState._moveColumnFocus]): focuses the block at the
  /// current time column, in the row last focused (or the top visible
  /// row) — instead of letting the scope land on the leftmost block of
  /// the first row, which dragged the view back to the start of the
  /// window (reported directly). Returns false if there's nothing to
  /// focus, so the caller can fall back to plain scope focus.
  bool focusEntry() {
    if (widget.channels.isEmpty) return false;
    var rowIndex = _focusedRowIndex;
    if (rowIndex == null || rowIndex >= widget.channels.length) {
      rowIndex = _gridVScroll.hasClients
          ? (_gridVScroll.offset / _rowHeight)
              .ceil()
              .clamp(0, widget.channels.length - 1)
          : 0;
    }
    final row = rowIndex;
    final time = _referenceTime(_focusedProgram);
    _ensureRowVisible(row);
    final blocks = _rowBlocks[row];
    final best = blocks == null ? null : _bestBlockFor(blocks, time);
    if (best != null) {
      _focusBlock(best.node);
      return true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final retry = _rowBlocks[row];
      final r = retry == null ? null : _bestBlockFor(retry, time);
      if (r != null) _focusBlock(r.node);
    });
    return true;
  }

  /// Called after backing out of fullscreen (see
  /// [_TvHomeScreenState.didPopNext]) — the guide has no equivalent of
  /// the plain live list's dedicated "currently playing" FocusNode
  /// (`_currentChannelFocusNode`), so without this, leaving fullscreen
  /// just restored whatever was focused before Select was pressed, not
  /// the channel actually playing. Reported directly as "brings us back
  /// to where we last were, not the current channel."
  /// A programme block (a row) has focus.
  bool get hasRowFocus => _gridFocusScope.hasFocus;

  /// The channel [restoreFocusToChannel] is bringing the remote to, for a
  /// moment: a list that changed just before (Back from full screen on a
  /// channel of another group, the search cleared) or a row whose programme
  /// was replaced meanwhile also ask for focus, a frame later, and won: the
  /// remote went to the top row on screen or back to the old one
  /// (2026-12-14). Over once the viewer moves.
  ({String id, DateTime? at})? _restoring;
  Timer? _restoringTimer;

  bool _restoreAgain() {
    final r = _restoring;
    return r != null && _focusChannel(r.id, at: r.at);
  }

  void _endRestore() {
    _restoringTimer?.cancel();
    _restoringTimer = null;
    _restoring = null;
  }

  /// A row focus held back under a dialog (the TV home reruns its restore).
  bool _restoreSkipped = false;
  bool takeRestoreSkipped() {
    final was = _restoreSkipped;
    _restoreSkipped = false;
    return was;
  }

  /// False when [channelId] isn't in this guide's list (yet).
  bool restoreFocusToChannel(String channelId, {DateTime? at}) {
    _endRestore();
    if (!_focusChannel(channelId, at: at)) return false;
    _restoring = (id: channelId, at: at);
    _restoringTimer = Timer(const Duration(milliseconds: 400), _endRestore);
    return true;
  }

  bool _focusChannel(String channelId, {DateTime? at}) {
    final rowIndex = widget.channels.indexWhere((c) => c.id == channelId);
    if (rowIndex < 0) return false;
    final live = at == null ||
        DateTime.now().difference(at) <= const Duration(minutes: 2);
    // Back to live from catch-up (LIVE, Fast-forward): the guide follows.
    if (live && widget.anchor != null) {
      widget.holdFocus?.requestFocus();
      widget.onShiftWindow?.call(null, rowIndex, null);
      return true;
    }
    // Back from a catch-up programme: its row at the playhead (another
    // window when that is outside this one).
    if (at != null &&
        DateTime.now().difference(at) > const Duration(minutes: 2)) {
      if (at.isBefore(_windowStart) || !at.isBefore(_windowEnd)) {
        widget.onShiftWindow?.call(at, rowIndex, at);
        return true;
      }
      _ensureRowVisible(rowIndex);
      _cursorSlot = _floorToSlot(at);
      if (_gridHScroll.hasClients) {
        _gridHScroll.jumpTo(_xFor(_cursorSlot!)
            .clamp(0.0, _gridHScroll.position.maxScrollExtent));
      }
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _focusRowAt(rowIndex, at, 3));
      return true;
    }
    _ensureRowVisible(rowIndex);
    // Always deferred, not tried synchronously first — unlike
    // moveVertical's single-row step, this jump can be arbitrarily far
    // from wherever the guide happened to be scrolled, so the target row
    // is very unlikely to already be built. A few frames more when it
    // still isn't (the guide's first build after a launch).
    void focusRow(int tries) {
      if (!mounted) return;
      // Never under a dialog (see _focusPlayingInGuide).
      if (ModalRoute.of(context)?.isCurrent == false) {
        _restoreSkipped = true;
        return;
      }
      final blocks = _rowBlocks[rowIndex];
      final best =
          blocks == null ? null : _bestBlockFor(blocks, DateTime.now());
      debugPrint('GuideFocus: row $rowIndex '
          '${best == null ? 'not built (${blocks?.length ?? 0} blocks)' : 'focused'}');
      if (best == null) {
        if (tries > 0) {
          _ensureRowVisible(rowIndex);
          WidgetsBinding.instance
              .addPostFrameCallback((_) => focusRow(tries - 1));
          WidgetsBinding.instance.scheduleFrame();
        }
        return;
      }
      _cursorSlot = null;
      // Back to the current time, not wherever the focused block's own
      // left edge is — a long programme that began earlier used to drag
      // the view back to its start on return (reported directly: "brings
      // us back to the time the channel started, not the current time
      // block"). Same slot-aligned position the guide opens on.
      if (_gridHScroll.hasClients) {
        _gridHScroll.jumpTo(_xFor(_floorToSlot(DateTime.now()))
            .clamp(0.0, _gridHScroll.position.maxScrollExtent));
      }
      _focusBlock(best.node);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => focusRow(4));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // A phone held sideways always gets the Compact guide's rows.
    final prefs = context.watch<AppPreferences>();
    // Large: its own taller rows even with Compact guide on (the text is
    // 1.2x; 48 px rows would cut it).
    _rowHeight = prefs.compactUi
        ? _compactUiRowHeight
        : prefs.largeUi
            ? _largeUiRowHeight
            : prefs.guideCompact || _isShortPhoneScreen(context)
                ? 48
                : _normalRowHeight;
    // Number + logo + name on one line, like TiviMate (owner photo,
    // 2026-11-19): wider than the old two-line column (136/160/210).
    // Phones keep that old column: one-line names left the programmes a
    // sliver of a 390 px screen (owner's phone, +891).
    _twoLineNames = prefs.guideTwoLineNames;
    _logosOnly = prefs.guideLogosOnly;
    _phoneColumn = !prefs.isTelevision &&
        !isDesktopTarget &&
        MediaQuery.sizeOf(context).shortestSide < 600;
    // The provider's numbers can be 5 digits (the owner's Tuliprox: 55910):
    // their box widens to the widest one.
    final providerNumbers = prefs.providerChannelNumbers;
    final numberDigits = providerNumbers
        ? ChannelNumbers.widestDigits(widget.channels, provider: true)
        : null;
    _channelColumnWidth = _phoneColumn
        ? (prefs.compactUi ? 136 : (prefs.largeUi ? 210 : 160))
        // +20 / +24 / +32 for the wider logo box (_ChannelLabel), so names
        // keep their room.
        : (prefs.compactUi ? 210 : (prefs.largeUi ? 332 : 264));
    // Channel name width (Discord suggestion, owner's photo 2026-12-04:
    // "EPL | Chelsea vs Liverpool | Dec 5 @ 1..." cut even on two lines):
    // 1.3x / 1.6x, at most 45 % of the screen so a phone keeps programmes.
    _channelColumnWidth = guideColumnWidth(_channelColumnWidth,
        prefs.guideNameWidth, MediaQuery.sizeOf(context).width);
    // Logos only: the column is as wide as the number and the logo.
    if (_logosOnly) {
      _channelColumnWidth = _ChannelLabel.logosOnlyColumnWidth(
          numbered:
              !_phoneColumn && (providerNumbers || prefs.guideChannelNumbers),
          numberDigits: numberDigits);
    }
    if (widget.channels.isEmpty) {
      return widget.empty ?? Center(child: Text(tr('No channels found.')));
    }
    final nowX = _xFor(DateTime.now()).clamp(0.0, _totalWidth);
    // Distinguishes "still fetching, give it a moment" from "this channel
    // genuinely has none" for a row with nothing to show — reported on
    // real hardware as every row rendering completely empty (nothing to
    // focus, so Down couldn't even reach past it) during the window
    // before EPG had loaded at all. Only while an update runs (or the first
    // one is due): "Loading guide…" for good after a failed first update
    // read as broken too.
    final epgLoading = widget.epg.guideLoading;
    // Open programme details: the gap under that row in both lists.
    final detailsRow = _detailsRow;
    final gapRow = detailsRow != null &&
            detailsRow < widget.channels.length &&
            _detailsExtent > 0
        ? detailsRow
        : null;
    final gap = gapRow == null ? 0.0 : _detailsExtent;
    _builtGrow = widget.detailsGrow == null ? 0 : gap;
    // Frosted tab bar (phones): room under the last row in both lists, so
    // it scrolls up above the see-through pill.
    final pillGap = PhonePillInset.of(context);
    return Column(
      children: [
        SizedBox(
          height: _rulerHeight,
          child: Row(
            children: [
              if (widget.onPickDay case final onPickDay?)
                SizedBox(
                  width: _channelColumnWidth,
                  child: Row(
                    children: [
                      _TimelineFilterButton(
                        focusNode: widget.filterFocusNode,
                        onPressed: widget.onFilterToggle,
                        width: _rulerHeight + 12,
                      ),
                      Expanded(
                        child: _CatchupDayButton(
                          focusNode: widget.dayFocusNode!,
                          label: widget.dayLabel ?? '',
                          onPressed: onPickDay,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _TimelineFilterButton(
                  focusNode: widget.filterFocusNode,
                  onPressed: widget.onFilterToggle,
                ),
              VerticalDivider(width: 1, color: _guideLine(context)),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRect(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          controller: _rulerHScroll,
                          physics: const NeverScrollableScrollPhysics(),
                          child: SizedBox(
                            width: _totalWidth,
                            child: _TimeRuler(
                                windowStart: _windowStart,
                                windowEnd: _windowEnd,
                                pixelsPerMinute: _pixelsPerMinute),
                          ),
                        ),
                      ),
                    ),
                    // The right end: "Updating TV guide…" while an update
                    // runs (its own layer + listener: the rows never rebuild
                    // for it), and in the past, a way back to now for touch
                    // / mouse (the remote has Back). Out of D-pad traversal.
                    Positioned(
                      right: 4,
                      top: 2,
                      bottom: 2,
                      child: ExcludeFocus(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
                              child: GuideUpdatingCue(
                                  progress: widget.epg.updating),
                            ),
                            if (widget.anchor != null) ...[
                              const SizedBox(width: 6),
                              _GuideNowChip(onPressed: () => backToNow()),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: _guideLine(context)),
        Expanded(
          // Always a Stack (the rows keep their place in the tree): the
          // open details card sits over the gap.
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Frost theme: the focused channel's whole row a touch
              // lighter. Its own layer: a press repaints this band only.
              if (FrostScope.of(context))
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: _FrostRowBand(
                        row: _frostRow,
                        scroll: _gridVScroll,
                        rowHeight: _rowHeight,
                        gapRow: gapRow,
                        gap: gap,
                      ),
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _channelColumnWidth,
                    // The names only follow the grid: a mouse wheel or a
                    // trackpad over them scrolls the grid (Windows user,
                    // 2026-11-14: the scrollbar showed, the list never moved).
                    child: Listener(
                      onPointerSignal: _scrollFromLabels,
                      onPointerPanZoomUpdate: (e) =>
                          _scrollGridBy(-e.panDelta.dy),
                      child: ClipRect(
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(scrollbars: false),
                          // The grid's rows and gap, so they line up.
                          child: CustomScrollView(
                            controller: _labelVScroll,
                            physics: const NeverScrollableScrollPhysics(),
                            slivers: [
                              GapExtentList(
                                rowExtent: _rowHeight,
                                gapAfter: gapRow,
                                gapExtent: gap,
                                delegate: SliverChildBuilderDelegate(
                                  // Always aligned to the top, so the row with
                                  // the gap is the same widget either way.
                                  (context, i) => Align(
                                    alignment: Alignment.topCenter,
                                    child: _ChannelLabel(
                                        channel: widget.channels[i],
                                        // The provider's numbers (Settings >
                                        // Your provider's channel numbers),
                                        // else the row's place.
                                        number: _phoneColumn
                                            ? null
                                            : ChannelNumbers.shown(
                                                widget.channels, i,
                                                provider: providerNumbers,
                                                positions:
                                                    prefs.guideChannelNumbers),
                                        numberDigits: numberDigits,
                                        playlistTag: _playlistTagFor(i),
                                        moving: widget.channels[i].id ==
                                            widget.movingChannelId,
                                        selection: widget.selection),
                                  ),
                                  childCount: widget.channels.length,
                                ),
                              ),
                              if (pillGap > 0)
                                SliverToBoxAdapter(
                                    child: SizedBox(height: pillGap)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  VerticalDivider(width: 1, color: _guideLine(context)),
                  Expanded(
                    child: FocusScope(
                      node: _gridFocusScope,
                      child: NotificationListener<OverscrollNotification>(
                        onNotification: _onGridOverscroll,
                        child: Listener(
                          onPointerSignal: _wheelPastEdge,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            controller: _gridHScroll,
                            // iOS bounces by default, and a bounce sends no
                            // OverscrollNotification: dragging past the left edge
                            // never reached the catch-up past.
                            physics: const ClampingScrollPhysics(),
                            child: SizedBox(
                              width: _totalWidth,
                              height: widget.channels.length * _rowHeight +
                                  gap +
                                  pillGap,
                              child: Stack(
                                children: [
                                  CustomScrollView(
                                    controller: _gridVScroll,
                                    // Like the sideways scroll: iOS / tvOS bounce
                                    // otherwise, and the rows could rest off
                                    // their places.
                                    physics: const ClampingScrollPhysics(),
                                    slivers: [
                                      GapExtentList(
                                        rowExtent: _rowHeight,
                                        gapAfter: gapRow,
                                        gapExtent: gap,
                                        delegate: SliverChildBuilderDelegate(
                                          childCount: widget.channels.length,
                                          (context, i) => Align(
                                            alignment: Alignment.topLeft,
                                            child: _cachedRow(
                                                i,
                                                epgLoading,
                                                () => _TimelineRow(
                                                      rowIndex: i,
                                                      channel:
                                                          widget.channels[i],
                                                      programs: widget.epg
                                                          .getPrograms(widget
                                                              .channels[i]
                                                              .epgId),
                                                      windowStart: _windowStart,
                                                      windowEnd: _windowEnd,
                                                      pixelsPerMinute:
                                                          _pixelsPerMinute,
                                                      onOpen: () =>
                                                          widget.onOpen(widget
                                                              .channels[i]),
                                                      onOpenCatchup: widget
                                                                  .onOpenCatchup ==
                                                              null
                                                          ? null
                                                          : (at) => widget
                                                                  .onOpenCatchup!(
                                                              widget
                                                                  .channels[i],
                                                              at),
                                                      onShowOptions: () =>
                                                          widget.onShowOptions(
                                                              widget
                                                                  .channels[i]),
                                                      ensureRowVisible:
                                                          _ensureRowVisible,
                                                      onFocusChanged:
                                                          widget.onFocusChanged,
                                                      onFocusTracked:
                                                          _trackFocus,
                                                      onFocusedBlockGone:
                                                          _onFocusedBlockGone,
                                                      onRegisterBlock:
                                                          _registerBlock,
                                                      onUnregisterBlock:
                                                          _unregisterBlock,
                                                      hScroll: _gridHScroll,
                                                      epgLoading: epgLoading,
                                                      translucent:
                                                          widget.translucent,
                                                    )),
                                          ),
                                        ),
                                      ),
                                      if (pillGap > 0)
                                        SliverToBoxAdapter(
                                            child: SizedBox(height: pillGap)),
                                    ],
                                  ),
                                  Positioned(
                                    left: nowX,
                                    top: 0,
                                    bottom: 0,
                                    child: const IgnorePointer(
                                      child: SizedBox(
                                        width: 2,
                                        child:
                                            ColoredBox(color: Colors.redAccent),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (gapRow != null && _detailsProgram != null)
                // Follows the grid's vertical scroll; over the programmes
                // only (past the channel column and its divider), stays put
                // horizontally.
                ListenableBuilder(
                  listenable: _gridVScroll,
                  builder: (context, child) => Positioned(
                    left: _channelColumnWidth + 1 + 4,
                    right: 4,
                    top: (gapRow + 1) * _rowHeight -
                        (_gridVScroll.hasClients ? _gridVScroll.offset : 0.0),
                    height: gap,
                    child: child!,
                  ),
                  child: IgnorePointer(
                    child: _GuideRowDetails(
                      key: ValueKey(gapRow),
                      program: _detailsProgram!,
                      channel: gapRow < widget.channels.length
                          ? widget.channels[gapRow]
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Hour/half-hour tick labels across the guide's fixed time window —
/// visually paired with the grid via [_TimelineGuideState._mirrorRuler],
/// not an independently-scrolled view of its own.
/// The guide's own lines (under the ruler, beside the names): the Column
/// lines colour, or under the Frost theme a soft one when none is chosen.
Color? _guideLine(BuildContext context) =>
    _columnLineColor ?? (FrostScope.of(context) ? Frost.line : null);

/// Frost theme: a light band behind the guide row the remote is on ([row];
/// null = the remote is elsewhere), following the rows' scroll.
class _FrostRowBand extends StatelessWidget {
  const _FrostRowBand({
    required this.row,
    required this.scroll,
    required this.rowHeight,
    required this.gapRow,
    required this.gap,
  });

  final ValueListenable<int?> row;
  final ScrollController scroll;
  final double rowHeight;
  final int? gapRow;
  final double gap;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([row, scroll]),
        builder: (context, _) {
          final at = row.value;
          if (at == null) return const SizedBox.shrink();
          final gapRow = this.gapRow;
          final top = at * rowHeight +
              (gapRow != null && at > gapRow ? gap : 0) -
              (scroll.hasClients ? scroll.offset : 0.0);
          return Stack(children: [
            Positioned(
              left: 0,
              right: 0,
              top: top,
              height: rowHeight,
              child: const ColoredBox(color: Frost.focusedRow),
            ),
          ]);
        },
      );
}

class _TimeRuler extends StatelessWidget {
  const _TimeRuler(
      {required this.windowStart,
      required this.windowEnd,
      required this.pixelsPerMinute});

  final DateTime windowStart;
  final DateTime windowEnd;
  final double pixelsPerMinute;

  @override
  Widget build(BuildContext context) {
    final timeFormat = TimeFormat.hm;
    final firstTick = DateTime(
            windowStart.year,
            windowStart.month,
            windowStart.day,
            windowStart.hour,
            windowStart.minute - windowStart.minute % 30)
        .add(const Duration(minutes: 30));
    final ticks = <DateTime>[
      for (var t = firstTick;
          t.isBefore(windowEnd);
          t = t.add(const Duration(minutes: 30)))
        t,
    ];
    return Stack(
      children: [
        for (final tick in ticks)
          Positioned(
            left: tick.difference(windowStart).inMinutes * pixelsPerMinute,
            top: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(timeFormat.format(tick),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Sits above the channel column, where [_TimelineGuideState]'s ruler row
/// previously had nothing but a bare spacer — opens
/// [_TvHomeScreenState._buildTimelineFilterBar] to narrow a large group's
/// channel list by name. Its own [FocusNode] is handed in by the parent
/// (see [_TimelineGuide.filterFocusNode]'s doc comment for why it's shared
/// with the filter text field rather than owned here).
class _TimelineFilterButton extends StatefulWidget {
  const _TimelineFilterButton(
      {required this.focusNode,
      required this.onPressed,
      this.width,
      this.icon = Icons.search,
      this.label,
      this.semanticLabel});

  final FocusNode focusNode;
  final VoidCallback onPressed;

  /// Null = the whole channel column. The Catch-up group's day button
  /// ([_CatchupDayButton]) is this button with [icon], [label] and a ▾.
  final double? width;
  final IconData icon;
  final String? label;
  final String? semanticLabel;

  @override
  State<_TimelineFilterButton> createState() => _TimelineFilterButtonState();
}

class _TimelineFilterButtonState extends State<_TimelineFilterButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Every palette now gets the same contour + diagonal sheen as
    // `_SelectableRow`/`_GroupRow` for this exact focus state — see
    // `_SelectableRow`'s doc comment for the full story. This button was
    // the one spot the original fix never reached, confirmed directly on
    // real hardware.
    final iconColor = _focused ? scheme.tertiary : Colors.white70;
    final label = widget.label;
    return SizedBox(
      width: widget.width ?? _TimelineGuideState._channelColumnWidth,
      height: _TimelineGuideState._rulerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        // HoldToActivate, not a plain InkWell — reported directly: Select
        // did nothing at all here, on real hardware, since this button's
        // very first version (even the plain-TextField one, before any
        // keyboard work). This is the exact already-solved problem
        // _ProgramBlockState's own identical wrapping exists for: this
        // app's remotes send a variety of different "Select"-equivalent
        // keys (select/enter/numpadEnter/gameButtonA) depending on the
        // device, and a plain InkWell's default keyboard activation
        // doesn't recognize all of them — HoldToActivate checks every
        // variant explicitly instead of relying on that default.
        child: HoldToActivate(
          onTap: () {
            widget.focusNode.requestFocus();
            widget.onPressed();
          },
          child: Focus(
            focusNode: widget.focusNode,
            onFocusChange: (f) => setState(() => _focused = f),
            // Icon only: TalkBack needs the name.
            child: Semantics(
              button: true,
              label: widget.semanticLabel ?? tr('Search channels'),
              child: InkWell(
                // requestFocus() explicitly, not left to InkWell's own tap
                // handling — confirmed elsewhere in this file
                // (_ProgramBlockState) that a tap does NOT reliably focus its
                // wrapping Focus node on its own here.
                onTap: () {
                  widget.focusNode.requestFocus();
                  widget.onPressed();
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  decoration: RefinedFinish.decorate(
                      context,
                      BoxDecoration(
                        color: _focused
                            ? null
                            : Colors.white.withValues(alpha: 0.06),
                        gradient: _focused
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.black,
                                  Color.lerp(Colors.black,
                                      scheme.primaryContainer, 0.4)!,
                                  Colors.black,
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              )
                            : null,
                        border: Border.all(
                            color: _focused ? scheme.primary : Colors.white24),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      focused: _focused,
                      focusOnly: true),
                  alignment: Alignment.center,
                  // `scheme.tertiary` — a dedicated icon/symbol-glyph
                  // accent, separate from the border/gradient accent
                  // (`scheme.primary`) — see `buildPaletteColorScheme`'s
                  // own doc comment for why (Habs: white contour, blue
                  // icons).
                  child: label == null
                      ? Icon(widget.icon, size: 16, color: iconColor)
                      // A phone's narrow column: the day keeps the room.
                      : LayoutBuilder(
                          builder: (context, c) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              children: [
                                Icon(widget.icon, size: 16, color: iconColor),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: _focused
                                              ? Colors.white
                                              : Colors.white70)),
                                ),
                                if (c.maxWidth >= 120)
                                  Icon(Icons.arrow_drop_down,
                                      size: 18, color: iconColor),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Catch-up group's day button, right of the guide's search button (owner
/// 2026-12-02: "filter the catch-up group by time/days"): the day on screen
/// and a ▾; OK opens the day menu (`_TvHomeScreenState._openCatchupDays`).
class _CatchupDayButton extends StatelessWidget {
  const _CatchupDayButton(
      {required this.focusNode, required this.label, required this.onPressed});

  final FocusNode focusNode;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _TimelineFilterButton(
        focusNode: focusNode,
        onPressed: onPressed,
        width: double.infinity,
        icon: Icons.calendar_month,
        label: label,
        semanticLabel: tr('Go to a day'),
      );
}

/// A D-pad-navigable on-screen keyboard for the Timeline guide's channel
/// filter on real TV/remote-control devices — see
/// `_TvHomeScreenState._buildTimelineFilterBar`'s doc comment for why this
/// exists instead of a `TextField` + system keyboard there (confirmed
/// unreliable on real hardware even after fixing a genuine focus-steal
/// bug that was also contributing to it). Modeled directly on
/// `lib/widgets/pin_pad.dart`'s already-proven pattern: explicit
/// `CallbackShortcuts` row/column arithmetic (never default Flutter
/// traversal — see CLAUDE.md's D-pad rule) via [_moveFocus], and no real
/// `TextField` anywhere in the grid at all, which also sidesteps Fire
/// OS's "TextField swallows Back while focused" bug (same reasoning
/// `pin_pad.dart`'s own doc comment gives for why it avoids one too).
class _TimelineVirtualKeyboard extends StatelessWidget {
  const _TimelineVirtualKeyboard({
    required this.scope,
    required this.nodes,
    required this.onChar,
    required this.onSpace,
    required this.onBackspace,
    required this.onClose,
    required this.onExitDown,
  });

  /// A-Z, 0-9, space/backspace/close — three uniform rows of 13 so the
  /// row/column arithmetic in [_moveFocus] stays as simple as
  /// `pin_pad.dart`'s own (no ragged rows to special-case, same reason
  /// its 4x3 grid is uniform).
  static const keyRows = [
    ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M'],
    ['N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'],
    [
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', //
      'space', 'back', 'close',
    ],
  ];

  /// Reports true if *any* key in the grid currently has focus — see its
  /// own field doc comment in `_TvHomeScreenState` for why the Up/Down
  /// focus-coordination with the guide needs this instead of a single
  /// node's `hasFocus`.
  final FocusScopeNode scope;

  /// Index-matched to [keyRows]; owned by `_TvHomeScreenState` (not this
  /// widget) so "focus the first key" can be requested from outside
  /// (opening the filter, or Up from the guide's top row) without a
  /// `GlobalKey`/`State` reference into this widget.
  final List<List<FocusNode>> nodes;

  final void Function(String char) onChar;
  final VoidCallback onSpace;
  final VoidCallback onBackspace;
  final VoidCallback onClose;

  /// Down from the bottom row — exits into the (now live-filtered) guide
  /// below instead of clamping, via the same `focusEntry()` path Up from
  /// the guide's top row already uses to come back here. See this
  /// widget's instantiation site for the exact callback wiring.
  final VoidCallback onExitDown;

  void _moveFocus(int rowDelta, int colDelta) {
    final current = FocusManager.instance.primaryFocus;
    for (var r = 0; r < nodes.length; r++) {
      for (var c = 0; c < nodes[r].length; c++) {
        if (nodes[r][c] != current) continue;
        final nr = r + rowDelta;
        if (nr >= nodes.length) {
          onExitDown();
          return;
        }
        final clampedR = nr.clamp(0, nodes.length - 1);
        final clampedC = (c + colDelta).clamp(0, nodes[clampedR].length - 1);
        nodes[clampedR][clampedC].requestFocus();
        return;
      }
    }
  }

  void _handleKey(String value) {
    switch (value) {
      case 'space':
        onSpace();
      case 'back':
        onBackspace();
      case 'close':
        onClose();
      default:
        onChar(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _moveFocus(-1, 0),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _moveFocus(1, 0),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _moveFocus(0, -1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _moveFocus(0, 1),
      },
      child: FocusScope(
        node: scope,
        child: Column(
          children: [
            for (var r = 0; r < keyRows.length; r++)
              Expanded(
                child: Row(
                  children: [
                    for (var c = 0; c < keyRows[r].length; c++)
                      Expanded(
                        child: _TimelineKeyboardKey(
                          focusNode: nodes[r][c],
                          label: keyRows[r][c],
                          onPressed: () => _handleKey(keyRows[r][c]),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineKeyboardKey extends StatefulWidget {
  const _TimelineKeyboardKey(
      {required this.focusNode, required this.label, required this.onPressed});

  final FocusNode focusNode;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_TimelineKeyboardKey> createState() => _TimelineKeyboardKeyState();
}

class _TimelineKeyboardKeyState extends State<_TimelineKeyboardKey> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final display = switch (widget.label) {
      'space' => tr('Space'),
      'back' => '⌫',
      'close' => '✕',
      final c => c,
    };
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: _focused ? scheme.primary : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
        // HoldToActivate, not a plain InkWell's own keyboard activation —
        // see _TimelineFilterButton's identical doc comment for why: a
        // plain InkWell doesn't reliably respond to every "Select"-
        // equivalent key this app's real remotes send.
        child: HoldToActivate(
          onTap: () {
            widget.focusNode.requestFocus();
            widget.onPressed();
          },
          child: InkWell(
            // requestFocus() explicitly, not left to InkWell's own tap
            // handling — same reasoning as _TimelineFilterButton/
            // _ProgramBlockState elsewhere in this file.
            focusNode: widget.focusNode,
            onFocusChange: (f) => setState(() => _focused = f),
            onTap: () {
              widget.focusNode.requestFocus();
              widget.onPressed();
            },
            borderRadius: BorderRadius.circular(6),
            child: Center(
              child: Text(
                display,
                style: TextStyle(
                  fontSize: widget.label == 'space' ? 10 : 13,
                  fontWeight: FontWeight.w600,
                  color: _focused ? scheme.onPrimary : Colors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The left column's per-row channel identity — purely informational, not
/// itself focusable; D-pad focus lives entirely on the programme blocks in
/// [_TimelineRow], same as the plain channel list never puts focus on a
/// row's logo.
/// The gold check on a ticked row while selecting (hold OK > Select);
/// nothing otherwise. Listens itself: a tick repaints only this.
/// A live group's icon, or its tick while Select… on the groups column runs.
class _GroupSelectionIcon extends StatelessWidget {
  const _GroupSelectionIcon(this.selection, this.id, this.icon);
  final ValueListenable<Map<String, M3uGroup>?> selection;
  final String id;
  final Widget icon;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Map<String, M3uGroup>?>(
        valueListenable: selection,
        builder: (context, ticked, _) => ticked == null
            ? icon
            : Icon(
                ticked.containsKey(id)
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 20,
                color: ticked.containsKey(id)
                    ? Theme.of(context).colorScheme.primary
                    : Colors.white38),
      );
}

class _SelectionCheck extends StatelessWidget {
  const _SelectionCheck(this.selection, this.id);
  final ValueListenable<Map<String, Channel>?> selection;
  final String id;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Map<String, Channel>?>(
        valueListenable: selection,
        builder: (context, ticked, _) => ticked == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(
                    ticked.containsKey(id)
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: ticked.containsKey(id)
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white38),
              ),
      );
}

/// [_TvHomeScreenState._guideDetailsGrow]: how much taller the 3-row
/// full-video guide is while a programme's details are open, and how much
/// it may grow (the see-through space above it, set by its layout).
class _GuideDetailsGrow extends ValueNotifier<double> {
  _GuideDetailsGrow() : super(0);

  double limit = double.infinity;
  bool _disposed = false;

  void set(double extent) {
    if (!_disposed) value = extent;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// A programme's details under its row in the full-video guide (TiviMate's
/// guide, owner photo 2026-11-20): title, times, progress + minutes left
/// while it airs, and as many description lines as the gap holds.
/// [_TimelineGuideState._detailsHeightFor] sizes the gap for this layout.
class _GuideRowDetails extends StatefulWidget {
  const _GuideRowDetails(
      {super.key, required this.program, this.channel});

  final EpgProgram program;

  /// Its row's channel: the programme's picture from the guide, or the
  /// game Sports Trak knows it shows ([ProgrammePictureBuilder], no TMDB),
  /// left of the words.
  final Channel? channel;

  @override
  State<_GuideRowDetails> createState() => _GuideRowDetailsState();
}

class _GuideRowDetailsState extends State<_GuideRowDetails> {
  /// Fades in once (the rows move at once: one layout, not one per frame).
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final program = widget.program;
    final scheme = Theme.of(context).colorScheme;
    final small = _compactUi;
    final words = _words(program);
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      child: Container(
        margin: const EdgeInsets.fromLTRB(1, 2, 1, 6),
        padding: EdgeInsets.fromLTRB(10, small ? 5 : 7, 10, small ? 5 : 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: ProgrammePictureBuilder(
          channel: widget.channel,
          start: program.start,
          stop: program.stop,
          title: program.title,
          tmdb: false,
          builder: (context, picture) => _withPicture(picture, words),
        ),
      ),
    );
  }

  /// The picture (16:9, the card's height) left of [words].
  Widget _withPicture(ProgrammePicture? picture, Widget words) {
    final Widget? art = switch (picture) {
      ProgrammePicture(imageUrl: final url?) =>
        ProgrammeImageFill(url: url, fallback: const SizedBox.shrink()),
      ProgrammePicture(game: final game?) => GamePoster(game: game),
      _ => null,
    };
    if (art == null) return words;
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight.isFinite ? box.maxHeight : 90.0;
      return Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
              width: math.min(h * 16 / 9, box.maxWidth * 0.4),
              height: h,
              child: art),
        ),
        const SizedBox(width: 10),
        Expanded(child: words),
      ]);
    });
  }

  Widget _words(EpgProgram program) {
    final small = _compactUi;
    // Own line heights: the theme's taller default made the title + times
    // 2 px higher than [_TimelineGuideState._detailsHeightFor]'s gap in
    // Compact UI with no description (the time line was cut).
    const shadows = [Shadow(color: Colors.black, blurRadius: 4)];
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final live = program.isNowPlaying(now);
    final total = program.stop.difference(program.start).inSeconds;
    final ratio = total <= 0
        ? 0.0
        : (now.difference(program.start).inSeconds / total).clamp(0.0, 1.0);
    final left = (program.stop.difference(now).inSeconds / 60).ceil();
    final description = (program.description ?? '').trim();
    final lineStyle = TextStyle(
        color: Colors.white70,
        fontSize: small ? 11 : 12,
        height: 1.25,
        shadows: GlassBlur.shadows(shadows));
    final descStyle = lineStyle.copyWith(height: 1.3);
    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              program.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: small ? 13 : 15,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  shadows: GlassBlur.shadows(shadows)),
            ),
            SizedBox(height: small ? 1 : 2),
            Row(
              children: [
                Text(
                    '${TimeFormat.hm.format(program.start.toLocal())} – '
                    '${TimeFormat.hm.format(program.stop.toLocal())}',
                    style: lineStyle),
                if (live) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 72,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 3,
                        color: scheme.primary,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      tr('{minutes} min left', {'minutes': '$left'}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: lineStyle,
                    ),
                  ),
                ],
              ],
            ),
            if (description.isNotEmpty) ...[
              SizedBox(height: small ? 3 : 4),
              Expanded(
                child: LayoutBuilder(builder: (context, box) {
                  final line = descStyle.fontSize! *
                      descStyle.height! *
                      MediaQuery.textScalerOf(context).scale(1);
                  final lines = (box.maxHeight / line).floor();
                  if (lines < 1) return const SizedBox.shrink();
                  return Text(
                    description,
                    maxLines: lines,
                    overflow: TextOverflow.ellipsis,
                    style: descStyle,
                  );
                }),
              ),
            ],
          ],
        );
  }
}

/// A guide row's channel name. A name on two lines kept running under the
/// 4K tag in the row's top-right corner (owner photos, 2026-11-21: "TNT
/// Sports Ultimate 4K UHD"): when a 4K channel's name doesn't fit on one
/// line, it stops short of the tag. A one-line name sits under it, centred,
/// and keeps the full width (owner, 2026-10-20).
@visibleForTesting
class GuideChannelName extends StatelessWidget {
  const GuideChannelName(
      {required this.channel, required this.twoLines, required this.style});

  final Channel channel;
  final bool twoLines;
  final TextStyle style;

  /// The compact 4K tag (~24 px) + its 4 px from the edge.
  static const double tagRoom = 30;

  @override
  Widget build(BuildContext context) {
    Text name() => Text(
          channel.name,
          maxLines: twoLines ? 2 : 1,
          softWrap: twoLines,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
    if (!twoLines) return name();
    return ValueListenableBuilder<Set<String>>(
      valueListenable: Real4kChannels.ids,
      builder: (context, ids, _) {
        if (!ids.contains(channel.id)) return name();
        return LayoutBuilder(builder: (context, constraints) {
          final painter = TextPainter(
            text: TextSpan(text: channel.name, style: style),
            maxLines: 1,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          final wraps = painter.didExceedMaxLines;
          painter.dispose();
          if (!wraps) return name();
          return Padding(
              padding: const EdgeInsets.only(right: tagRoom), child: name());
        });
      },
    );
  }
}

class _ChannelLabel extends StatelessWidget {
  const _ChannelLabel(
      {required this.channel,
      this.number,
      this.numberDigits,
      this.playlistTag,
      this.moving = false,
      this.selection});

  final Channel channel;

  /// Position in the list shown (1-based), or the provider's channel
  /// number, before the logo like TiviMate's.
  final int? number;

  /// Digits of the widest number in the list (provider's numbers only):
  /// sizes the number's box. Null = room for 3-4 digits, as before.
  final int? numberDigits;

  /// Ticked rows while selecting: a check after the name.
  final ValueListenable<Map<String, Channel>?>? selection;

  /// "Move Up / Down" in progress on this row: gold outline + arrows.
  final bool moving;

  /// Gold playlist name in the top-left corner (see
  /// _TimelineGuideState._playlistTagFor).
  final String? playlistTag;

  /// The programme titles' size (12): 14 cut most names short (owner
  /// photo, +875).
  static double get _fontSize => _compactUi ? 11.0 : (_largeUi ? 14.0 : 12.0);

  /// The number's box: room for [numberDigits] (null = 3-4 digits).
  static double _numberWidth(int? numberDigits) =>
      _fontSize * math.max(2.2, 0.62 * (numberDigits ?? 0) + 0.2);
  static double get _numberGap => _compactUi ? 6 : 10;

  /// [_logosOnly]: the logo's box, two thirds of the row's height and twice
  /// as wide (wide logos show big, a square one fills the height).
  static Size get logoOnlyBox {
    final h = (_TimelineGuideState._rowHeight * 0.66).roundToDouble();
    return Size(h * 2, h);
  }

  /// [_logosOnly]: the room kept above the logo on a row with a playlist
  /// name, so the name never covers it (owner photo, 2026-12-11: the old
  /// Now playing tag ran over CP24's logo).
  static const double logoOnlyTopRoom = 18;

  /// [_logosOnly]: the logo's height, [logoOnlyBox]'s unless the row is
  /// too short to hold it under [logoOnlyTopRoom] (Compact UI's 40 px).
  /// The same size on rows without a playlist name.
  static double get logoOnlyHeight => math.min(logoOnlyBox.height,
      _TimelineGuideState._rowHeight - logoOnlyTopRoom - 2);

  /// [_logosOnly]: the channel column = the row's padding, the number (when
  /// the guide shows numbers) and the logo; never narrower than the search
  /// and Catch-up day buttons above it.
  static double logosOnlyColumnWidth(
      {required bool numbered, int? numberDigits}) {
    final width = 8 +
        (numbered ? _numberWidth(numberDigits) + _numberGap : 0) +
        logoOnlyBox.width +
        8;
    return math.max(width, _TimelineGuideState._rulerHeight + 12 + 64);
  }

  /// [_logosOnly]: the logo in [logoOnlyBox], centred in the room after the
  /// number (Discord suggestion, 2026-12-07); a channel without one, or
  /// whose logo doesn't load, shows its name there instead (two lines where
  /// they fit).
  Widget _logoOnly(BuildContext context, double fontSize) {
    final url = channel.logoUrl;
    // Under the playlist name on the row that has one; otherwise centred in
    // the row (GitHub #46). REC / 4K come and go in the top-right corner
    // and may touch the logo's corner: the logo never moves for them.
    final room =
        EdgeInsets.only(top: playlistTag == null ? 0 : logoOnlyTopRoom);
    final noLogo = url == null || url.isEmpty;
    // One line where two don't fit (Compact UI's 20 px logo box): the second
    // came out cut in half.
    final height =
        noLogo ? _TimelineGuideState._rowHeight - room.top : logoOnlyHeight;
    final twoLines =
        height >= 2 * 1.2 * MediaQuery.textScalerOf(context).scale(fontSize);
    Widget name() => Align(
          alignment: Alignment.centerLeft,
          child: GuideChannelName(
              channel: channel,
              twoLines: twoLines,
              style: TextStyle(
                  color: _guideTextColor ?? Colors.white,
                  fontSize: fontSize)),
        );
    if (noLogo) {
      return Padding(padding: room, child: name());
    }
    final box = logoOnlyBox;
    return Padding(
      padding: room,
      child: Center(
        child: SizedBox(
          key: const ValueKey('guide-logo-only'),
          width: box.width,
          height: logoOnlyHeight,
          child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              // Decoded at the box's size (see the logo below).
              memCacheWidth:
                  (box.width * MediaQuery.of(context).devicePixelRatio)
                      .round(),
              // The name while the logo loads, so a slow image cache never
              // leaves the column blank (back from Media Hub, its posters
              // had pushed the logos out: 1303, 2026-12-14), and when it
              // doesn't load. A logo in memory shows at once (no name);
              // the swap is instant, no fade per row while scrolling.
              placeholder: (_, __) => name(),
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              errorWidget: (_, __, ___) => name()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _IfPlaying(
      channelId: channel.id,
      builder: (context, playing) => _content(context, playing));

  /// [playing]: this channel is the one playing (see [_IfPlaying]): a
  /// faint fill. Its NOW PLAYING tag is on the programme row
  /// ([_BlockNowPlaying]): in the column it ran over Logos only's logo.
  Widget _content(BuildContext context, bool playing) {
    final tag = playlistTag;
    // The top strip (playlist name, REC, 4K) takes room above the row's
    // content; Logos only makes that room above its logo itself.
    final strip = tag != null;
    // Number, logo and name on one line (TiviMate's guide); Compact UI
    // smaller.
    final logo = _compactUi ? 24.0 : (_largeUi ? 42.0 : 32.0);
    // Wide logos (Sky's bars, most providers' banners) shrank to a thin
    // strip in a square box (Apple TV tester, 2026-11-20): the box is wider
    // than tall, so they show 1.75x bigger; a square logo keeps its size.
    // Phones keep the square box in their narrow column.
    final logoWidth = _TimelineGuideState._phoneColumn ? logo : logo * 1.75;
    final fontSize = _fontSize;
    // Phones: the name on two lines in the narrow column (before +886).
    final phone = _TimelineGuideState._phoneColumn;
    // Two lines on phones, or on TV with Long channel names on two lines
    // (owner, 2026-11-20: long names were cut).
    final wrap = phone || _TimelineGuideState._twoLineNames;
    final row = SizedBox(
      height: _TimelineGuideState._rowHeight,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            8, !strip || _logosOnly ? 0 : (_compactUi ? 11 : 12), 8, 0),
        child: Row(
          children: [
            if (number case final n?)
              SizedBox(
                width: _numberWidth(numberDigits),
                child: Text(
                  '$n',
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.white60, fontSize: fontSize),
                ),
              ),
            if (number != null) SizedBox(width: _numberGap),
            if (_logosOnly)
              Expanded(child: _logoOnly(context, fontSize))
            else ...[
              SizedBox(
                width: logoWidth,
                height: logo,
                child: (channel.logoUrl != null && channel.logoUrl!.isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: channel.logoUrl!,
                        fit: BoxFit.contain,
                        // Decoded at the box's size, not the file's (often
                        // 500-1000 px): full-size logos filled the weak boxes'
                        // image cache, so rows coming into view decoded them
                        // again (Homatics, 2026-11-12). Width only, see the
                        // live list.
                        memCacheWidth: (logoWidth *
                                MediaQuery.of(context).devicePixelRatio)
                            .round(),
                        errorWidget: (_, __, ___) => const Icon(Icons.tv))
                    : const Icon(Icons.tv),
              ),
              SizedBox(width: _compactUi || phone ? 6 : 10),
              Expanded(
                child: GuideChannelName(
                  channel: channel,
                  twoLines: wrap && !(_compactUi && strip),
                  style: TextStyle(
                      color: _guideTextColor ?? Colors.white,
                      fontSize: fontSize),
                ),
              ),
            ],
            if (moving) const Icon(Icons.swap_vert, color: Colors.amber),
            if (selection case final sel?) _SelectionCheck(sel, channel.id),
          ],
        ),
      ),
    );
    final scheme = Theme.of(context).colorScheme;
    // The playing channel: a faint fill. No bar on its left edge any more
    // (Kal-el23, 2026-12-11: "it would look cleaner"; the NOW PLAYING tag
    // already marks the row). The amber "moving" outline stays outermost.
    final shown = !playing
        ? row
        : DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
            ),
            child: row,
          );
    final marked = moving
        ? DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.amber, width: 2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: shown,
          )
        : shown;
    // The 4K tag sits in the top-right corner, over the row, so it never
    // takes width from the channel name (owner photo, 2026-10-20).
    final corner = Positioned(
      top: 2,
      right: 4,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RecDot(channel: channel, size: 7),
          Real4kTag(channelId: channel.id, compact: true),
        ],
      ),
    );
    if (tag == null) return Stack(children: [marked, corner]);
    // One strip for the playlist name and the corner, so they never
    // overlap: the name keeps its ellipsis, the corner (REC, 4K) stays.
    final tagChip = Flexible(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                tag,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          );
    return Stack(
      children: [
        marked,
        Positioned(
          top: 2,
          left: 6,
          right: 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              tagChip,
              Flexible(
                flex: 2,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RecDot(channel: channel, size: 7),
                    Real4kTag(channelId: channel.id, compact: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tells its [builder] whether [channelId] is the live channel playing
/// (a catch-up programme counts as its live channel). One `select` per
/// label: a zap rebuilds only the two labels whose answer changes, never
/// the TV screen (CLAUDE.md §10, frame cost). Apple TV / iPhone / computers
/// play nothing through PlaybackService: there the mini player's channel
/// answers (the rule of `_playingLive` in the TV screen).
class _IfPlaying extends StatelessWidget {
  const _IfPlaying({required this.channelId, required this.builder});

  final String channelId;
  final Widget Function(BuildContext context, bool playing) builder;

  @override
  Widget build(BuildContext context) {
    final byPlayback = context.select<PlaybackService, bool>(
        (p) => p.liveChannel?.id == channelId);
    if (byPlayback || !usesMediaKitTarget) {
      return _ShownAsPlaying(
          channelId: channelId,
          playing: byPlayback,
          child: builder(context, byPlayback));
    }
    return ValueListenableBuilder<Channel?>(
      valueListenable: DesktopMiniPlayer.instance.channel,
      builder: (context, mini, _) => builder(context, mini?.id == channelId),
    );
  }
}

/// What a guide row was last built as, for [GuideTagCheck]. Draws nothing.
class _ShownAsPlaying extends StatelessWidget {
  const _ShownAsPlaying(
      {required this.channelId,
      required this.playing,
      this.block = false,
      required this.child});

  final String channelId;
  final bool playing;

  /// A programme block's NOW PLAYING, else the channel column's fill.
  final bool block;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Send log, after a channel change: which channels the guide shows as
/// playing. On the owner's Homatics the old channel kept its NOW PLAYING and
/// its column fill beside the new one (photo, 2026-12-13) until the remote
/// landed on it. Widget tests, pixel comparisons and the emulator all move
/// them at once, so this line tells the two possible causes apart: the old
/// channel named here = its row was not rebuilt; only the new one named while
/// the TV still shows both = the screen kept an old picture of the row.
@visibleForTesting
class GuideTagCheck {
  /// Long enough for the zap's rebuilds on a weak box.
  static const after = Duration(seconds: 2);

  /// The line for the guide under [guide], [playing] = the channel id that
  /// should be shown.
  static String read(BuildContext guide, String? playing) {
    final blocks = <String>{}, columns = <String>{};
    void visit(Element e) {
      final w = e.widget;
      if (w is _ShownAsPlaying) {
        if (w.playing) (w.block ? blocks : columns).add(w.channelId);
        // Nothing to find further down.
        return;
      }
      e.visitChildren(visit);
    }

    guide.visitChildElements(visit);
    final stale = {...blocks, ...columns}.where((id) => id != playing);
    return 'GuideTag: ${stale.isEmpty ? 'ok' : 'STALE'} playing=$playing '
        'tags=${blocks.toList()} columns=${columns.toList()}';
  }
}

/// One channel's programmes for the visible window, each a real
/// [Positioned] focusable block sized to its actual duration — no nested
/// scrollable per row; the shared horizontal offset in
/// [_TimelineGuideState] already provides one. Left/Right and Up/Down
/// between blocks use plain default Flutter focus traversal (each block
/// is its own [Focus]/`InkWell`, no per-row [FocusScope] — nesting one per
/// row was tried elsewhere in this file for a similar row-of-rows layout
/// and confirmed to break Up/Down between rows entirely).
/// What a [_TimelineRow] is built from ([_TimelineGuideState._cachedRow]).
/// Objects compare by identity: the guide service hands out the same
/// programme list until that channel's guide changes.
class _RowInputs {
  const _RowInputs({
    required this.channel,
    required this.programs,
    required this.windowStart,
    required this.windowEnd,
    required this.pixelsPerMinute,
    required this.rowHeight,
    required this.epgLoading,
    required this.translucent,
    required this.catchup,
    required this.onFocusChanged,
    required this.minute,
    required this.language,
  });

  final Channel channel;
  final List<EpgProgram> programs;
  final DateTime windowStart;
  final DateTime windowEnd;
  final double pixelsPerMinute;
  final double rowHeight;
  final bool epgLoading;
  final bool translucent;
  final bool catchup;
  final Object? onFocusChanged;
  final int minute;
  final String language;

  @override
  bool operator ==(Object other) =>
      other is _RowInputs &&
      identical(channel, other.channel) &&
      identical(programs, other.programs) &&
      windowStart == other.windowStart &&
      windowEnd == other.windowEnd &&
      pixelsPerMinute == other.pixelsPerMinute &&
      rowHeight == other.rowHeight &&
      epgLoading == other.epgLoading &&
      translucent == other.translucent &&
      catchup == other.catchup &&
      onFocusChanged == other.onFocusChanged &&
      minute == other.minute &&
      language == other.language;

  @override
  int get hashCode => Object.hash(identityHashCode(channel),
      identityHashCode(programs), windowStart, minute);
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.rowIndex,
    required this.channel,
    required this.programs,
    required this.windowStart,
    required this.windowEnd,
    required this.pixelsPerMinute,
    required this.onOpen,
    required this.onShowOptions,
    required this.ensureRowVisible,
    required this.onFocusChanged,
    required this.onFocusTracked,
    required this.onRegisterBlock,
    required this.onUnregisterBlock,
    required this.hScroll,
    required this.epgLoading,
    this.onOpenCatchup,
    this.onFocusedBlockGone,
    this.translucent = false,
  });

  final bool translucent;

  /// A focused block of this row was disposed (see
  /// [_TimelineGuideState._onFocusedBlockGone]).
  final void Function(int rowIndex)? onFocusedBlockGone;

  /// See [_TimelineGuide.onOpenCatchup].
  final void Function(DateTime at)? onOpenCatchup;
  final int rowIndex;
  final Channel channel;
  final List<EpgProgram> programs;
  final DateTime windowStart;
  final DateTime windowEnd;
  final double pixelsPerMinute;
  final VoidCallback onOpen;
  final VoidCallback onShowOptions;
  final void Function(int rowIndex)? ensureRowVisible;
  final void Function(Channel channel, EpgProgram? program)? onFocusChanged;

  /// Feeds [_TimelineGuideState._trackFocus] — see its own doc comment.
  final void Function(int rowIndex, EpgProgram? program)? onFocusTracked;
  final void Function(
          int rowIndex, DateTime start, DateTime end, FocusNode node)
      onRegisterBlock;
  final void Function(int rowIndex, FocusNode node) onUnregisterBlock;

  /// Shared with every block in the grid — drives the sticky-label fix
  /// in [_ProgramBlockState] (each block reacts to the same horizontal
  /// scroll position independently).
  final ScrollController hScroll;

  /// Whether the EPG fetch hasn't completed at all yet — vs. having
  /// completed with genuinely nothing for this channel (a duplicate with
  /// no EPG mapping, commonly). Only changes which placeholder label an
  /// empty row shows below; doesn't affect real programme blocks.
  final bool epgLoading;

  @override
  Widget build(BuildContext context) {
    // Frost theme: TiviMate's blocks, 2 px apart; with Refined finish the
    // glass bubbles, 6 px apart (else 8).
    final inset = FrostScope.of(context)
        ? (RefinedFinish.of(context) ? 3.0 : 1.0)
        : 4.0;
    final now = DateTime.now();
    // Deduped by (start, stop) — a provider/merged-EPG duplicate entry
    // (two programmes with identical start/stop for the same channel) used
    // to reach the Stack below with two equally-keyed Positioned children,
    // which Flutter's own key-uniqueness check throws on (reported live:
    // "Duplicate keys found", repeating on every rebuild of that channel's
    // row and corrupting the guide's element tree badly enough to cascade
    // into unrelated assertion failures elsewhere). First occurrence wins
    // — rendering both would just be two fully overlapping blocks anyway.
    final seenSlots = <String>{};
    final visible = programs
        .where(
            (p) => p.stop.isAfter(windowStart) && p.start.isBefore(windowEnd))
        .where((p) => seenSlots.add(
            '${p.start.millisecondsSinceEpoch}-${p.stop.millisecondsSinceEpoch}'))
        .toList();
    // Catch-up: ended programmes still in the archive replay on OK, and
    // the archive's hours the guide has no listing for (the provider's
    // guide often reaches back less far than its catch-up) get an hour
    // block each.
    final catchupFrom = onOpenCatchup != null && channel.hasCatchup
        ? now.subtract(Duration(days: channel.catchupDays))
        : null;
    bool replayable(EpgProgram p) =>
        catchupFrom != null &&
        !p.stop.isAfter(now) &&
        !p.start.isBefore(catchupFrom);
    final gaps = catchupFrom == null
        ? const <({DateTime start, DateTime end})>[]
        : _catchupGaps(visible, catchupFrom, now);
    if (visible.isEmpty && gaps.isNotEmpty) {
      return SizedBox(
        height: _TimelineGuideState._rowHeight,
        child: Stack(children: [
          for (final g in gaps) _gapBlock(g, inset),
          _liveRestBlock(gaps.last.end, inset),
        ]),
      );
    }
    if (visible.isEmpty) {
      // A row with nothing to show used to render a totally empty Stack
      // — no focusable child at all, so the D-pad had nowhere to land on
      // that channel and Down couldn't move past it ("stuck in the black
      // void", reported on real hardware). One full-window placeholder
      // block keeps every row focusable regardless of EPG state, and
      // still opens the channel on Select like a real block would.
      final totalWidth =
          windowEnd.difference(windowStart).inMinutes * pixelsPerMinute;
      return SizedBox(
        height: _TimelineGuideState._rowHeight,
        child: Padding(
          padding: EdgeInsets.only(top: inset, bottom: inset),
          child: _ProgramBlock(
            program: null,
            placeholderLabel: noGuideDataLabel(epgLoading),
            isNow: false,
            nowMark: _markFor(windowStart, windowEnd, now),
            translucent: translucent,
            onOpen: onOpen,
            onShowOptions: onShowOptions,
            blockLeft: 0,
            blockWidth: totalWidth,
            hScroll: hScroll,
            onRegister: (node) =>
                onRegisterBlock(rowIndex, windowStart, windowEnd, node),
            onUnregister: (node) => onUnregisterBlock(rowIndex, node),
            onFocusedDispose: () => onFocusedBlockGone?.call(rowIndex),
            onFocusGained: () {
              ensureRowVisible?.call(rowIndex);
              onFocusChanged?.call(channel, null);
              onFocusTracked?.call(rowIndex, null);
            },
          ),
        ),
      );
    }
    double leftFor(EpgProgram p) => p.start.isBefore(windowStart)
        ? 0.0
        : p.start.difference(windowStart).inMinutes * pixelsPerMinute;
    double widthFor(EpgProgram p) =>
        (p.stop.isAfter(windowEnd) ? windowEnd : p.stop)
            .difference(p.start.isBefore(windowStart) ? windowStart : p.start)
            .inMinutes *
        pixelsPerMinute;
    return SizedBox(
      height: _TimelineGuideState._rowHeight,
      child: Stack(
        children: [
          for (final program in visible)
            Positioned(
              // Keyed by the programme's own span: a block's registered
              // start/end (see _registerBlock) is captured once at mount,
              // so after an EPG refresh an unkeyed block would be matched
              // by position to a *different* programme and keep answering
              // Up/Down lookups with the old one's times.
              key: ValueKey(
                  '${program.start.millisecondsSinceEpoch}-${program.stop.millisecondsSinceEpoch}'),
              left: leftFor(program),
              width: widthFor(program),
              top: inset,
              bottom: inset,
              child: _ProgramBlock(
                program: program,
                channel: channel,
                isNow: program.isNowPlaying(now),
                ended: !program.stop.isAfter(now),
                replayable: replayable(program),
                nowMark: _markFor(program.start, program.stop, now,
                    replayable: replayable(program)),
                translucent: translucent,
                onOpen: replayable(program)
                    ? () => onOpenCatchup!(program.start)
                    : onOpen,
                onShowOptions: onShowOptions,
                blockLeft: leftFor(program),
                blockWidth: widthFor(program),
                hScroll: hScroll,
                onRegister: (node) => onRegisterBlock(
                    rowIndex, program.start, program.stop, node),
                onUnregister: (node) => onUnregisterBlock(rowIndex, node),
                onFocusedDispose: () => onFocusedBlockGone?.call(rowIndex),
                onFocusGained: () {
                  ensureRowVisible?.call(rowIndex);
                  onFocusChanged?.call(channel, program);
                  onFocusTracked?.call(rowIndex, program);
                },
              ),
            ),
          for (final g in gaps) _gapBlock(g, inset),
          // The window's stretches no programme covers: a part-time
          // channel's guide lists only its events (ESPN 4K: a game at
          // 9:00), and the rest of its row was empty, nothing to see or
          // land on (owner's photo, 2026-11-26: two blank rows in the
          // guide). Same placeholder as an empty row; on a catch-up row,
          // the past part replays like a catch-up hour.
          for (final h in _holes(visible, gaps))
            if (catchupFrom != null &&
                !h.end.isAfter(now) &&
                !h.start.isBefore(catchupFrom))
              _gapBlock(h, inset)
            else
              _holeBlock(h, inset),
        ],
      ),
    );
  }

  /// What lets a block wear NOW PLAYING ([_BlockNowPlaying]): the block on
  /// now (a programme or a placeholder), or one catch-up can replay. Null
  /// for every other block: no `select` there.
  _NowMark? _markFor(DateTime start, DateTime end, DateTime now,
      {bool replayable = false}) {
    final live = !start.isAfter(now) && end.isAfter(now);
    if (!live && !replayable) return null;
    return _NowMark(
        channelId: channel.id, start: start, end: end, live: live);
  }

  /// A hole shorter than this stays empty (a guide's rounding between two
  /// programmes, too thin for a label).
  static const _minHole = Duration(minutes: 5);

  /// The stretches of the window that neither [listed] nor [gaps] cover,
  /// each at least [_minHole]; a catch-up row's are split at now (the past
  /// part replays, the rest is live).
  List<({DateTime start, DateTime end})> _holes(
      List<EpgProgram> listed, List<({DateTime start, DateTime end})> gaps) {
    final spans = <({DateTime start, DateTime end})>[
      for (final p in listed) (start: p.start, end: p.stop),
      ...gaps,
    ]..sort((a, b) => a.start.compareTo(b.start));
    final found = <({DateTime start, DateTime end})>[];
    var at = windowStart;
    for (final s in spans) {
      if (s.start.difference(at) >= _minHole) {
        found.add((start: at, end: s.start));
      }
      if (s.end.isAfter(at)) at = s.end;
    }
    if (windowEnd.difference(at) >= _minHole) {
      found.add((start: at, end: windowEnd));
    }
    if (onOpenCatchup == null || !channel.hasCatchup) return found;
    final now = DateTime.now();
    return [
      for (final h in found)
        if (h.start.isBefore(now) && h.end.isAfter(now)) ...[
          if (now.difference(h.start) >= _minHole) (start: h.start, end: now),
          if (h.end.difference(now) >= _minHole) (start: now, end: h.end),
        ] else
          h,
    ];
  }

  /// "No program data available" over [h] ("Loading guide…" while the
  /// guide updates): OK plays the channel live.
  Widget _holeBlock(({DateTime start, DateTime end}) h, double inset) {
    final left = _leftOf(h.start);
    final width = h.end.difference(h.start).inMinutes * pixelsPerMinute;
    return Positioned(
      key: ValueKey('hole-${h.start.millisecondsSinceEpoch}'),
      left: left,
      width: width,
      top: inset,
      bottom: inset,
      child: _ProgramBlock(
        program: null,
        placeholderLabel: noGuideDataLabel(epgLoading),
        isNow: false,
        ended: !h.end.isAfter(DateTime.now()),
        nowMark: _markFor(h.start, h.end, DateTime.now()),
        translucent: translucent,
        onOpen: onOpen,
        onShowOptions: onShowOptions,
        blockLeft: left,
        blockWidth: width,
        hScroll: hScroll,
        onRegister: (node) => onRegisterBlock(rowIndex, h.start, h.end, node),
        onUnregister: (node) => onUnregisterBlock(rowIndex, node),
        onFocusedDispose: () => onFocusedBlockGone?.call(rowIndex),
        onFocusGained: () {
          ensureRowVisible?.call(rowIndex);
          onFocusChanged?.call(channel, null);
          onFocusTracked?.call(rowIndex, null);
        },
      ),
    );
  }

  double _leftOf(DateTime t) => t.isBefore(windowStart)
      ? 0.0
      : t.difference(windowStart).inMinutes * pixelsPerMinute;

  /// Whole-hour stretches of catch-up inside the window, from [from] to
  /// [now], that no listed programme overlaps.
  List<({DateTime start, DateTime end})> _catchupGaps(
      List<EpgProgram> listed, DateTime from, DateTime now) {
    final out = <({DateTime start, DateTime end})>[];
    final first = from.isAfter(windowStart) ? from : windowStart;
    final firstLocal = first.toLocal();
    var h = DateTime(
        firstLocal.year, firstLocal.month, firstLocal.day, firstLocal.hour);
    final last = now.isBefore(windowEnd) ? now : windowEnd;
    while (h.isBefore(last)) {
      var start = h.isBefore(first) ? first : h;
      var end = h.add(const Duration(hours: 1));
      if (end.isAfter(last)) end = last;
      final covered =
          listed.any((p) => p.start.isBefore(end) && p.stop.isAfter(start));
      if (!covered && end.difference(start) >= const Duration(minutes: 5)) {
        out.add((start: start, end: end));
      }
      h = h.add(const Duration(hours: 1));
    }
    return out;
  }

  /// An hour of catch-up with no listing: "Catch-up 14:00", OK plays it.
  Widget _gapBlock(({DateTime start, DateTime end}) g, double inset) {
    final left = _leftOf(g.start);
    final width = g.end.difference(g.start).inMinutes * pixelsPerMinute;
    return Positioned(
      key: ValueKey('gap-${g.start.millisecondsSinceEpoch}'),
      left: left,
      width: width,
      top: inset,
      bottom: inset,
      child: _ProgramBlock(
        program: null,
        placeholderLabel: tr('Catch-up {time}',
            {'time': TimeFormat.hm.format(g.start.toLocal())}),
        isNow: false,
        ended: true,
        replayable: true,
        nowMark: _markFor(g.start, g.end, DateTime.now(), replayable: true),
        translucent: translucent,
        onOpen: () => onOpenCatchup!(g.start),
        onShowOptions: onShowOptions,
        blockLeft: left,
        blockWidth: width,
        hScroll: hScroll,
        onRegister: (node) => onRegisterBlock(rowIndex, g.start, g.end, node),
        onUnregister: (node) => onUnregisterBlock(rowIndex, node),
        onFocusedDispose: () => onFocusedBlockGone?.call(rowIndex),
        onFocusGained: () {
          ensureRowVisible?.call(rowIndex);
          onFocusChanged?.call(channel, null);
          onFocusTracked?.call(rowIndex, null);
        },
      ),
    );
  }

  /// A catch-up row with no listing at all: from [from] to the window's
  /// end, the live channel (OK plays it, like the plain placeholder).
  Widget _liveRestBlock(DateTime from, double inset) {
    final left = _leftOf(from);
    final width = windowEnd.difference(from).inMinutes * pixelsPerMinute;
    return Positioned(
      key: const ValueKey('live-rest'),
      left: left,
      width: width,
      top: inset,
      bottom: inset,
      child: _ProgramBlock(
        program: null,
        placeholderLabel: noGuideDataLabel(epgLoading),
        isNow: false,
        nowMark: _markFor(from, windowEnd, DateTime.now()),
        translucent: translucent,
        onOpen: onOpen,
        onShowOptions: onShowOptions,
        blockLeft: left,
        blockWidth: width,
        hScroll: hScroll,
        onRegister: (node) => onRegisterBlock(rowIndex, from, windowEnd, node),
        onUnregister: (node) => onUnregisterBlock(rowIndex, node),
        onFocusedDispose: () => onFocusedBlockGone?.call(rowIndex),
        onFocusGained: () {
          ensureRowVisible?.call(rowIndex);
          onFocusChanged?.call(channel, null);
          onFocusTracked?.call(rowIndex, null);
        },
      ),
    );
  }
}

/// "Now" on the guide's ruler while it shows the past (touch / mouse).
class _GuideNowChip extends StatelessWidget {
  const _GuideNowChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.amber,
          backgroundColor: Colors.black87,
          side: const BorderSide(color: Colors.amber),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          visualDensity: VisualDensity.compact,
        ),
        icon: const Icon(Icons.fast_forward, size: 16),
        label: Text(tr('Now')),
        onPressed: onPressed,
      );
}

class _ProgramBlock extends StatefulWidget {
  const _ProgramBlock(
      {required this.program,
      required this.isNow,
      required this.onOpen,
      required this.onShowOptions,
      required this.blockLeft,
      required this.blockWidth,
      required this.hScroll,
      this.onFocusGained,
      this.placeholderLabel,
      this.onRegister,
      this.onUnregister,
      this.ended = false,
      this.replayable = false,
      this.onFocusedDispose,
      this.channel,
      this.nowMark,
      this.translucent = false});

  /// Set on a block that may wear NOW PLAYING ([_BlockNowPlaying]).
  final _NowMark? nowMark;

  /// Disposed while focused (see [_TimelineRow.onFocusedBlockGone]).
  final VoidCallback? onFocusedDispose;

  /// The row's channel: a red dot on a programme scheduled to record.
  final Channel? channel;

  final bool translucent;

  /// Already over: drawn dimmer. [replayable] (in the channel's catch-up)
  /// adds a gold replay mark and OK plays it from its start.
  final bool ended;
  final bool replayable;

  /// Null for a row with no EPG data at all — [placeholderLabel] is shown
  /// instead of a title, but this block is still focusable and selectable
  /// (Select still opens the channel) exactly like a real one.
  final EpgProgram? program;
  final String? placeholderLabel;
  final bool isNow;
  final VoidCallback onOpen;

  /// Hold-Select — see [_TvHomeScreenState._showChannelOptions]'s doc
  /// comment for why this needs to exist at all here (the focused thing
  /// is a time slot, not the channel itself, so a bare hold-to-favorite
  /// like the plain live list's had nothing to act on).
  final VoidCallback onShowOptions;
  final VoidCallback? onFocusGained;

  /// This block's own left/width within the shared horizontally-scrolled
  /// region — the same values [_TimelineRow] used to position its
  /// `Positioned` wrapper. Needed to keep the title visible once the
  /// block is wider than the viewport and has scrolled partway
  /// off-screen (see the sticky-label [ListenableBuilder] below).
  final double blockLeft;
  final double blockWidth;
  final ScrollController hScroll;

  /// Registers/unregisters this block's own [FocusNode] with
  /// [_TimelineGuideState] on mount/unmount — lets
  /// [_TimelineGuideState.moveVertical]/[_TimelineGuideState
  /// .restoreFocusToChannel] jump straight to a specific block instead of
  /// trusting default directional traversal (see [_TimelineGuideState
  /// .moveVertical]'s doc comment for why that's unreliable here).
  final void Function(FocusNode node)? onRegister;
  final void Function(FocusNode node)? onUnregister;

  @override
  State<_ProgramBlock> createState() => _ProgramBlockState();
}

/// Full-video guide: the dark fill of a programme on now at this guide
/// opacity ([AppPreferences.guideOverlayOpacity]). The original cell
/// contrast at 45 % transparency (0.45); from about 63 % on it stays a dark
/// box ([guideNowFillFloor]) instead of fading to nothing at 100 %: the
/// shows on now lost their box while the later ones kept theirs (Kal-el23,
/// 2026-12-11).
@visibleForTesting
double guideNowFillAlpha(double overlayOpacity) =>
    math.max(guideNowFillFloor, overlayOpacity * (0.45 / 0.55));

/// The least dark fill a programme on now keeps (see [guideNowFillAlpha]).
@visibleForTesting
const double guideNowFillFloor = 0.3;

class _ProgramBlockState extends State<_ProgramBlock> {
  String _spokenLabel() {
    final p = widget.program;
    if (p == null) {
      return widget.placeholderLabel ?? tr('No guide information');
    }
    return '${p.title}, ${TimeFormat.hm.format(p.start.toLocal())} – '
        '${TimeFormat.hm.format(p.stop.toLocal())}';
  }

  bool _focused = false;
  final FocusNode _node = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.onRegister?.call(_node);
  }

  @override
  void didUpdateWidget(_ProgramBlock old) {
    super.didUpdateWidget(old);
    if (old.program?.start != widget.program?.start ||
        old.program?.stop != widget.program?.stop) {
      old.onUnregister?.call(_node);
      widget.onRegister?.call(_node);
    }
  }

  @override
  void dispose() {
    widget.onUnregister?.call(_node);
    // _focused, not _node.hasFocus: the Focus widget below may already
    // have detached the node (focus moves on in a microtask).
    if (_focused) widget.onFocusedDispose?.call();
    _node.dispose();
    super.dispose();
  }

  /// Scrolls horizontally only when this block is entirely off-screen. A
  /// block that overlaps the view at all stays put — a long programme
  /// that started earlier used to yank the whole guide back to its start
  /// on every arrival (reported directly, more than once); the sticky
  /// label keeps its title readable instead. Left/Right and Up/Down are
  /// dispatched explicitly (see [_TimelineGuideState.moveHorizontal]),
  /// which position the view themselves.
  ///
  /// Sideways only: `Scrollable.ensureVisible` also scrolled the rows,
  /// putting the block's top (4 px inside its row) at the view's top, so
  /// every row sat 4 px off: the top one cut, the next one peeking under
  /// the last (Unbeaten82's photos, 2026-11-21). The row itself is
  /// already in view ([_TimelineGuideState._ensureRowVisible], called
  /// first by onFocusGained).
  void _revealHorizontally() {
    if (!widget.hScroll.hasClients) return;
    final pos = widget.hScroll.position;
    if (!pos.hasContentDimensions) return;
    final viewLeft = pos.pixels;
    final viewRight = viewLeft + pos.viewportDimension;
    final overlaps = widget.blockLeft < viewRight &&
        widget.blockLeft + widget.blockWidth > viewLeft;
    if (overlaps) return;
    pos.jumpTo(widget.blockLeft.clamp(0.0, pos.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Every palette now gets the same contour + gradient-sheen treatment
    // — see `_SelectableRow`'s doc comment for the full story. Originally
    // Dark/Gold-only: this guide, with several blocks simultaneously
    // solid-filled at once (one "now playing" badge per visible channel
    // row), read as a wall of pastel wash — "a big bunch of colours" —
    // rather than a backdrop with the odd gold accent.
    final accent = scheme.primary;
    // Dedicated gradient-sheen accent — see `buildPaletteColorScheme`'s
    // own doc comment for why it's kept separate from `accent` (Habs:
    // the gradient was blending toward the focus-text white instead of
    // the actual brand red before this split existed).
    final gradientAccent = scheme.primaryContainer;
    // Focus style Quiet (FocusLook): the focused cell gets the tint, the
    // off-white outline and white text; no sheen, no glow.
    final quiet = FocusLook.of(context);
    // B2B Haven: tiles without outlines, violet-to-pink focus.
    final haven = !quiet && HavenLook.on(context);
    // Frost theme: the block's baked glass (rounded TiviMate), white when
    // focused. Quiet: only the focused block wears Quiet's own look.
    final frost = FrostScope.of(context) && !(quiet && _focused) && !haven;
    final focusText = haven
        ? Colors.white
        : frost
            ? Frost.onFocus
            : FocusLook.focusedText(context, accent);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      // Same HoldToActivate-over-InkWell shape as the plain live list's
      // rows — a held Select here now opens _showChannelOptions, the
      // one thing that plain hold-to-favorite couldn't do for a block
      // (the focused thing is a time slot, not the channel).
      child: HoldToActivate(
        onTap: widget.onOpen,
        onHold: widget.onShowOptions,
        child: Focus(
          focusNode: _node,
          onFocusChange: (f) {
            setState(() => _focused = f);
            // Instant, not animated — the same "jumpTo, never animateTo
            // on a real device" reasoning as the rest of this widget;
            // only relevant once these blocks are numerous enough to
            // scroll. onFocusGained runs first so the vertical axis has
            // already been edge-scrolled (see
            // _TimelineGuideState._ensureRowVisible) by the time
            // ensureVisible looks at it — leaving it only the horizontal
            // axis to settle.
            if (f) {
              widget.onFocusGained?.call();
              _revealHorizontally();
            }
          },
          // TalkBack reads the programme and its time (the painted title
          // can be scrolled out of the block).
          child: Semantics(
            button: true,
            label: _spokenLabel(),
            child: InkWell(
              // One click/tap = preview in the corner box, a second one on
              // the now-playing channel = fullscreen — that logic lives in
              // onOpen (TvHomeScreen._previewOrOpenChannel), so a mouse
              // double-click is simply two clicks and no onDoubleTap is
              // needed (it would also delay every single click). The
              // explicit requestFocus is still needed: InkWell doesn't focus
              // a block on click by itself here (checked on Windows — no
              // focus, no details panel).
              onTap: () {
                _node.requestFocus();
                widget.onOpen();
              },
              // A block wider than the viewport (a long "now playing"
              // programme, or one that started before the guide's visible
              // window and got clamped to the left edge) used to render as
              // a solid block of color with its title anchored at the
              // block's own literal left edge, which is exactly what
              // scrolls out of view first: "I can't see what's currently
              // playing there." The whole box (fill, outline, focus ring,
              // title) now starts where the view does: it moves right by
              // however far the view has scrolled past this block's left
              // edge, keeping at least 40 px - a plain sticky-header
              // effect. Moving only the title left the focus ring's left
              // side under the channel column (owner photo, Fire Stick,
              // 2026-11-29: "The highlight is being cut").
              child: ListenableBuilder(
                listenable: widget.hScroll,
                builder: (context, _) {
                  final scrollX =
                      widget.hScroll.hasClients ? widget.hScroll.offset : 0.0;
                  final maxInset =
                      (widget.blockWidth - 40.0).clamp(0.0, double.infinity);
                  final inset =
                      (scrollX - widget.blockLeft).clamp(0.0, maxInset);
                  final title = Text(
                    widget.program?.title ?? widget.placeholderLabel ?? '',
                    // Compact UI's 40 px row holds one line.
                    maxLines: _compactUi ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        // Guide text (Settings > Appearance): the chosen
                        // colour, dimmed like white for placeholders and
                        // past programmes; focus keeps the theme's.
                        color: _focused
                            ? focusText
                            : widget.program == null
                                ? (_guideTextColor?.withValues(alpha: 0.54) ??
                                    Colors.white54)
                                : widget.ended
                                    ? (_guideTextColor?.withValues(
                                            alpha: 0.6) ??
                                        Colors.white60)
                                    : (_guideTextColor ?? Colors.white),
                        fontSize: 12,
                        fontStyle: widget.program == null
                            ? FontStyle.italic
                            : FontStyle.normal,
                        // Readable over the video in full-video mode.
                        shadows: GlassBlur.shadows(
                            widget.translucent && !(frost && _focused)
                                ? const [
                                    Shadow(color: Colors.black, blurRadius: 4)
                                  ]
                                : null)),
                  );
                  // The marks only where they fit beside some title (a
                  // few-minute block at the window's edge is narrow).
                  final fits = widget.blockWidth - inset >= 56;
                  final replay = widget.replayable && fits;
                  final rec = fits &&
                      RecordingService.supported &&
                      !widget.ended &&
                      widget.channel != null &&
                      widget.program != null;
                  return Padding(
                    padding: EdgeInsets.only(left: inset),
                    child: _withPlaceLine(_frostBlock(frost, Container(
                      clipBehavior: frost ? Clip.none : Clip.antiAlias,
                      decoration: haven
                          ? BoxDecoration(
                              color: _focused
                                  ? null
                                  : widget.translucent
                                      ? Colors.black.withValues(
                                          alpha: widget.isNow ? 0.62 : 0.5)
                                      : HavenLook.tile(now: widget.isNow),
                              gradient:
                                  _focused ? HavenLook.focusGradient : null,
                              border: Border.all(
                                  color: !_focused && widget.isNow
                                      ? HavenLook.lilac.withValues(alpha: 0.45)
                                      : Colors.transparent,
                                  width: 1),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: GlassBlur.shadows(
                                  _focused ? HavenLook.glow() : const []),
                            )
                          : frost
                              ? null
                              : RefinedFinish.decorate(
                          context,
                          BoxDecoration(
                            color: _focused
                                ? (quiet ? FocusLook.tint : null)
                                : widget.isNow
                                    ? (widget.translucent
                                        ? (DeepBlue.of(context)
                                                ? DeepBlue.panel
                                                : Colors.black)
                                            .withValues(
                                            alpha: guideNowFillAlpha(
                                                context
                                                    .read<AppPreferences>()
                                                    .guideOverlayOpacity))
                                        // Deep blue: a see-through navy,
                                        // not a black box (owner's 1354
                                        // photo).
                                        : DeepBlue.of(context)
                                            ? DeepBlue.panelFill
                                            : Colors.black87)
                                    : Colors.white.withValues(alpha: 0.06),
                            // Same real diagonal sheen as `_SelectableRow`'s own focus
                            // fix — see its doc comment for why a flat `black87` fill
                            // photographed as more "filled" than it read live.
                            gradient: _focused && !quiet
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.black,
                                      Color.lerp(
                                          Colors.black, gradientAccent, 0.4)!,
                                      Colors.black,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  )
                                : null,
                            // Column lines (Settings > Appearance) colour the
                            // grid's outlines too; the focused cell keeps its own.
                            // Transparent lines: no outlines (withValues would
                            // turn transparent black into a black line).
                            border: Border.all(
                              color: _focused
                                  ? (quiet ? FocusLook.outline : accent)
                                  : _columnLineColor?.a == 0
                                      ? Colors.transparent
                                      : widget.isNow
                                          ? (_columnLineColor ?? accent)
                                              .withValues(alpha: 0.85)
                                          : _columnLineColor?.withValues(
                                                  alpha: 0.45) ??
                                              Colors.white24,
                              width: _focused ? 2 : (widget.isNow ? 1.5 : 1),
                            ),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: GlassBlur.shadows(_focused && !quiet
                                ? [
                                    BoxShadow(
                                        color: accent.withValues(alpha: 0.5),
                                        blurRadius: 10)
                                  ]
                                : const []),
                          ),
                          focused: _focused,
                          focusOnly: true),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
                      child: _BlockNowPlaying.wrap(
                          widget.nowMark,
                          replay || rec
                              ? Row(children: [
                                  if (rec)
                                    _ProgrammeRecMark(
                                        channel: widget.channel!,
                                        program: widget.program!),
                                  if (replay)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 4),
                                      child: Icon(Icons.history,
                                          size: 13, color: Colors.amber),
                                    ),
                                  Expanded(child: title),
                                ])
                              : title),
                    ))),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A past programme left part-way in catch-up ([CatchupResume]): a cyan
  /// line along its bottom up to where it was left (OK carries on there).
  /// Not gold: gold is the theme's focus and the replay mark (owner,
  /// 2026-11-30: "Another progress line colour maybe ?").
  /// Frost theme: [box] on the block's baked glass (white when focused):
  /// TiviMate's rounded blocks, or with Refined finish on the glass
  /// bubbles (owner, 2026-12-14: the bubbles only in the guide).
  Widget _frostBlock(bool frost, Widget box) {
    if (!frost) return box;
    final bubbles = RefinedFinish.of(context);
    return FrostGlass(
        kind: _focused
            ? (bubbles ? FrostKind.bubbleFocus : FrostKind.focusFlat)
            : bubbles
                ? (widget.translucent
                    ? FrostKind.bubbleOnVideo
                    : FrostKind.bubble)
                : widget.translucent
                    ? FrostKind.blockOnVideo
                    : FrostKind.block,
        radius: bubbles ? 9 : 5,
        child: box);
  }

  Widget _withPlaceLine(Widget box) {
    final p = widget.program;
    final ch = widget.channel;
    if (!widget.replayable || p == null || ch == null) return box;
    return ValueListenableBuilder<int>(
      valueListenable: CatchupResume.changes,
      child: box,
      builder: (context, _, box) {
        final watched = CatchupResume.watchedFraction(ch.id, p.start, p.stop);
        if (watched == null) return box!;
        return Stack(fit: StackFit.expand, children: [
          box!,
          Positioned(
            left: 6,
            right: 6,
            bottom: 2,
            height: 3,
            child: CatchupPlaceLine(watched: watched),
          ),
        ]);
      },
    );
  }
}

/// A guide block that may wear NOW PLAYING ([_TimelineRow._markFor]).
class _NowMark {
  const _NowMark(
      {required this.channelId,
      required this.start,
      required this.end,
      required this.live});

  final String channelId;
  final DateTime start;
  final DateTime end;

  /// The block covers now (when the row was built).
  final bool live;
}

/// NOW PLAYING at the right end of the playing channel's block that is on
/// now, or, in catch-up, of the block being watched (owner, 2026-12-11: in
/// the channel column it ran over Logos only's logo). The title keeps the
/// room before it and goes first: the tag shrinks, then hides, in a narrow
/// block. One `select` per marked block (a few per screen), so a zap
/// rebuilds only the blocks whose answer changes (CLAUDE.md §10, frame
/// cost 3), as [_IfPlaying] does for the channel column.
class _BlockNowPlaying extends StatelessWidget {
  const _BlockNowPlaying({required this.mark, required this.child});

  final _NowMark mark;
  final Widget child;

  static Widget wrap(_NowMark? mark, Widget child) =>
      mark == null ? child : _BlockNowPlaying(mark: mark, child: child);

  /// The title's room kept before the tag; under it the tag hides.
  static const double minTitle = 56;

  /// The tag under this width hides (shrunk any more, it can't be read).
  static const double minTag = 40;

  bool _covers(DateTime t) => !t.isBefore(mark.start) && t.isBefore(mark.end);

  @override
  Widget build(BuildContext context) {
    final byPlayback = context.select<PlaybackService, bool>((p) {
      final cu = p.catchup;
      // Catch-up: the block holding the point it was opened at.
      if (cu != null) {
        return cu.live.id == mark.channelId &&
            _covers(cu.playhead(cu.startOffset));
      }
      return mark.live && p.currentChannel?.id == mark.channelId;
    });
    if (byPlayback || !usesMediaKitTarget || !mark.live) {
      return _ShownAsPlaying(
          channelId: mark.channelId,
          playing: byPlayback,
          block: true,
          child: _withTag(context, byPlayback));
    }
    // Apple TV / iPhone / computers: the mini player's channel (live).
    return ValueListenableBuilder<Channel?>(
      valueListenable: DesktopMiniPlayer.instance.channel,
      builder: (context, mini, _) =>
          _withTag(context, mini?.id == mark.channelId),
    );
  }

  Widget _withTag(BuildContext context, bool playing) {
    if (!playing) return child;
    // Settings > Appearance > Now playing tag (theme colour by default).
    final color = nowPlayingTagColorOf(
        context.select<AppPreferences, String>((p) => p.nowPlayingTagColor),
        Theme.of(context).colorScheme);
    return LayoutBuilder(builder: (context, box) {
      final room = box.maxWidth - minTitle;
      if (!box.hasBoundedWidth || room < minTag) return child;
      return Row(children: [
        Expanded(child: child),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: room - 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              key: const ValueKey('guide-block-now-playing'),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                border: Border.all(color: color),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                tr('Now playing').toUpperCase(),
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: color,
                  fontSize: _largeUi ? 10 : 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ]);
    });
  }
}

/// How much of a catch-up programme was watched when it was left: a thin
/// cyan bar on a faint track ([CatchupResume]; the guide's programmes).
class CatchupPlaceLine extends StatelessWidget {
  const CatchupPlaceLine({super.key, required this.watched});

  /// 0..1.
  final double watched;

  static const color = Color(0xFF4FC3F7);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(1.5),
        child: Stack(fit: StackFit.expand, children: [
          const ColoredBox(color: Color(0x26FFFFFF)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: watched.clamp(0.0, 1.0),
            child: const ColoredBox(color: color),
          ),
        ]),
      );
}

/// A red dot before a Timeline programme that is scheduled to record (or
/// recording): hold OK on it > Record this show / Record series.
class _ProgrammeRecMark extends StatelessWidget {
  const _ProgrammeRecMark({required this.channel, required this.program});
  final Channel channel;
  final EpgProgram program;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: RecordingService.instance,
        builder: (context, _) =>
            RecordingService.instance.entryForProgramme(channel, program) ==
                    null
                ? const SizedBox.shrink()
                : Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Colors.redAccent),
                  ),
      );
}

/// A phone held sideways: not a TV box or a computer, landscape, under 500
/// points tall. See [_TvHomeScreenState._shortScreen].
bool _isShortPhoneScreen(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.height < 500 &&
      size.width > size.height &&
      !context.read<AppPreferences>().isTelevision &&
      !isDesktopTarget;
}
