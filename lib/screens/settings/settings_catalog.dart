import 'poster_look_screen.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../b2b/b2b_panel.dart';
import '../../b2b/panel_flags.dart';
import '../../services/phone_pairing_service.dart';
import '../../services/music/music_player.dart';
import '../music/music_settings_screen.dart';
import '../../l10n/l10n.dart';
import 'wireguard_screen.dart';
import '../../services/tv_pip.dart';
import '../../services/playlist_wireguard.dart';
import '../../models/playlist_profile.dart';
import '../../services/aether/player_engine.dart';
import '../../services/sports_helper.dart';
import '../../services/app_preferences.dart';
import '../../services/archive_service.dart';
import '../../services/audio_delay.dart';
import '../../services/backup_service.dart';
import '../../services/content_updates.dart';
import '../../services/desktop_mini_player.dart';
import '../../services/desktop_stream_setup.dart';
import '../../services/desktop_timeshift.dart' show copyLimitGb;
import '../../services/device_defaults.dart';
import '../../services/external_player.dart';
import '../../services/launcher_channels.dart';
import '../../services/launcher_search.dart';
import '../../services/playback_service.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/app_restart.dart';
import '../../services/viewer_profile_service.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../services/playlist_manager.dart';
import '../../services/home_rows.dart';
import '../../services/recording_service.dart';
import '../../services/tuliprox.dart';
import '../../services/dispatcharr.dart';
import '../../services/apple_tv_remote.dart';
import '../../services/auto_start.dart';
import '../../widgets/settings_scaffold.dart';
import '../../services/remote_buttons.dart';
import '../../services/storage_service.dart';
import '../../services/subtitle_tracks.dart';
import '../../services/title_link.dart';
import '../../services/vod_buffering.dart';
import '../../services/faster_downloads.dart';
import '../../widgets/mode_button.dart';
import '../../services/live_timeshift.dart';
import '../../utils/skip_step.dart';
import '../../utils/subtitle_style.dart';
import '../../utils/app_store.dart';
import '../../utils/constants.dart';
import '../../utils/data_overlay_options.dart';
import '../../utils/desktop_platform.dart';
import '../../utils/group_colors.dart';
import '../../widgets/audio_delay_adjuster.dart';
import '../../widgets/goal_overlay_probe_settings.dart';
import '../../widgets/goals_alert_overlay.dart';
import '../../widgets/live_buffer_picker.dart';
import '../../widgets/download_sheet.dart';
import '../../widgets/live_resume_hint.dart';
import '../../widgets/phone_pill_bar.dart';
import '../../utils/time_format.dart';
import '../../services/vesper_ai/vesper_ai.dart';
import '../../services/youtube_streams.dart';
import '../vesper_ai/phone_mic_sheet.dart';
import 'addons_screen.dart';
import 'archive_posters_screen.dart';
import 'stream_badges_screen.dart';
import 'my_live_styles_screen.dart';
import 'archive_sources_screen.dart';
import 'backup_screen.dart';
import 'check_updates_screen.dart';
import 'release_notes_screen.dart';
import 'community_screen.dart';
import 'dispatcharr_screen.dart';
import 'tuliprox_screen.dart';
import 'debrid_settings_screen.dart';
import 'epg_settings_screen.dart';
import 'home_wallpaper_screen.dart';
import 'network_folder_screen.dart';
import 'playlist_editor_screen.dart';
import 'playlist_manager_screen.dart';
import 'profiles_screen.dart';
import 'add_playlist_screen.dart';
import 'remote_buttons_screen.dart';
import 'remote_tips_screen.dart';
import 'send_log_screen.dart';
import 'remote_assist_screen.dart';
import '../../services/remote_assist/assist_host.dart';
import '../remote_assist/assist_helper_screen.dart';
import 'reset_app_screen.dart';
import 'speed_test_screen.dart';
import 'storage_screen.dart';
import 'sports_country_settings_screen.dart';
import 'support_screen.dart';
import 'sync_screen.dart';
import 'sync/sync_how_it_works.dart';
import 'tmdb_settings_screen.dart';
import 'trackers_screen.dart';
import 'transfer_screen.dart';
import 'vesper_ai_settings_screen.dart';
import '../walkthrough/walkthrough_screen.dart';
import '../vesper_remote/vesper_remote_screen.dart';
import '../vesper_remote/web_remote_qr_screen.dart';
import '../../services/news/news_service.dart';
import '../news/news_settings_category.dart';
import '../../services/app_purchase.dart';
import '../purchase/paywall_screen.dart';
import '../../services/stream_dashboard/stream_dashboard.dart';
import '../../widgets/stream_dashboard_qr.dart';

/// One row of a Settings category. [title] stays short, [subtitle] is one
/// line at most, and [help] (the full explanation) shows under the list
/// while the row has focus (owner, 2026-11-10: Settings that a newcomer
/// can read at a glance).
sealed class SettingsItem {
  const SettingsItem(
      {required this.id,
      required this.icon,
      required this.title,
      this.subtitle,
      this.help});

  /// Stable, for tests and (later) search.
  final String id;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? help;
}

/// Opens its own page: a real tool (playlists, profiles, guide matching).
class SettingsLink extends SettingsItem {
  const SettingsLink(
      {required super.id,
      required super.icon,
      required super.title,
      super.subtitle,
      super.help,
      required this.page,
      this.value,
      this.keywords,
      this.floating = false});

  final WidgetBuilder page;
  final String? value;

  /// Extra words Settings search matches (a row that opens a page named
  /// differently from itself).
  final String? keywords;

  /// A short page (a form, a QR code): a glass panel over Settings on a TV
  /// box or computer instead of a page of its own ([openSettingsPage]).
  final bool floating;
}

/// An on/off setting: OK flips it in place.
class SettingsToggle extends SettingsItem {
  const SettingsToggle(
      {required super.id,
      required super.icon,
      required super.title,
      super.subtitle,
      super.help,
      required this.value,
      required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;
}

class SettingsOption {
  const SettingsOption(this.value, this.label, {this.subtitle, this.dimmed});

  final String value;
  final String label;
  final String? subtitle;
  final bool? dimmed;
}

/// One of a few values: OK rolls the choices down beside the row. With
/// [onStep], Left/Right also move through them while the row has focus.
class SettingsChoice extends SettingsItem {
  const SettingsChoice(
      {required super.id,
      required super.icon,
      required super.title,
      super.subtitle,
      super.help,
      required this.options,
      required this.selected,
      required this.onPick,
      this.onStep,
      this.valueText});

  final List<SettingsOption> options;
  final String selected;
  final ValueChanged<String> onPick;
  final ValueChanged<int>? onStep;

  /// Shown instead of the picked option's label (a value between options).
  final String? valueText;

  String get valueLabel =>
      valueText ??
      options.where((o) => o.value == selected).firstOrNull?.label ??
      '';
}

/// Does something (clear history, a test popup, a dialog of its own).
class SettingsAction extends SettingsItem {
  const SettingsAction(
      {required super.id,
      required super.icon,
      required super.title,
      super.subtitle,
      super.help,
      required this.run,
      this.value});

  final Future<void> Function(BuildContext context) run;
  final String? value;
}

/// A widget of its own inside the list (the Goals alert overlay probe, the
/// version footer).
class SettingsCustom extends SettingsItem {
  const SettingsCustom({required super.id, required this.builder})
      : super(icon: Icons.circle, title: '');

  final WidgetBuilder builder;
}

class SettingsSection {
  const SettingsSection(this.items, {this.title, this.highlight = false});

  final String? title;
  final List<SettingsItem> items;

  /// Drawn as a gold-edged card (Start here).
  final bool highlight;
}

/// A category that is one page of its own ([SettingsCategory.page]): [entry]
/// = Settings' right pane (the node its Right from the categories focuses,
/// [help] its help line); both null = the page opened on its own (a phone).
typedef SettingsPageBuilder = Widget Function(BuildContext context,
    {FocusNode? entry, ValueNotifier<String?>? help});

class SettingsCategory {
  const SettingsCategory(
      {required this.id,
      required this.icon,
      required this.title,
      required this.description,
      required this.sections,
      this.advanced = false,
      this.page});

  final String id;
  final IconData icon;
  final String title;
  final String description;
  final List<SettingsSection> sections;

  /// Shown last, after a divider: fixes and tools most people never need.
  final bool advanced;

  /// The category is this page (Sync, box 1348: one layout, owner): shown in
  /// Settings' right pane instead of [sections], opened at once on a phone.
  /// [sections] still feed Settings search (each row opens its tab).
  final SettingsPageBuilder? page;

  Iterable<SettingsItem> get items => sections.expand((s) => s.items);
}

/// Every Settings category and row, read fresh on each build (values come
/// straight from [AppPreferences] / [StorageService]). Same keys and
/// defaults as before the 2026-11-10 rework: only where things live and how
/// they look changed. [refresh] rebuilds the screen after a row that saves
/// to storage only (no [AppPreferences] notification).
class SettingsCatalog {
  SettingsCatalog(this.context,
      {required this.refresh, this.nativeStatus, this.volumes = const []});

  final BuildContext context;
  final VoidCallback refresh;

  /// The native video surface's live state, for its help line (testers).
  final String? nativeStatus;

  /// Where recordings / downloads can go (loaded by the screen: async).
  final List<RecordingVolume> volumes;

  AppPreferences get _prefs => context.read<AppPreferences>();
  StorageService get _storage => _prefs.storage;

  /// Language settings in the picker, in order (native names, never
  /// translated).
  static const languages = [
    ('auto', ''),
    ('en', 'English'),
    ('fr', 'Français'),
    ('es', 'Español'),
    ('it', 'Italiano'),
    ('el', 'Ελληνικά'),
    ('de', 'Deutsch'),
    ('pl', 'Polski'),
    ('uk', 'Українська'),
    ('pt', 'Português (Portugal)'),
  ];

  static String languageLabel(String setting) => setting == 'auto'
      ? tr('Automatic')
      : languages.firstWhere((l) => l.$1 == setting).$2;

  /// The viewer these rows were read for ([_saveViewer]).
  int _viewer = -1;

  /// Music only (V-Musik settings > App): what VesperTV's Settings keep.
  /// Live TV, movies, guides, sources and the player have nothing to do.
  static const musicOnlyRows = {
    'language',
    'clock_24h',
    'show_clock',
    'music_settings',
    'profiles',
    'launch_with_profiles',
    'profile_relock',
    'auto_start',
    'ask_before_exit',
    'sync',
    'sync_restart',
    'sync_join',
    'sync_add',
    'sync_this_device',
    'sync_profiles',
    'sync_add_profile',
    'sync_how',
    'sync_devices',
    'sync_advanced',
    'transfer',
    'backup',
    'updates',
    'release_notes',
    'play_on_tv',
    'play_on_tv_forget',
    'discord',
    'send_log',
    'support',
    'reset_app',
  };

  /// [categories] with only [musicOnlyRows] (custom rows, such as the
  /// version footer, stay); Vesper stays whole (its music tool).
  @visibleForTesting
  static List<SettingsCategory> musicOnly(List<SettingsCategory> categories) =>
      [
        for (final c in categories)
          if (c.id == 'vesper')
            c
          else if (const {'appearance', 'profiles', 'sync', 'devices', 'help'}
              .contains(c.id))
            SettingsCategory(
              id: c.id,
              icon: c.icon,
              title: c.title,
              description: c.description,
              advanced: c.advanced,
              page: c.page,
              sections: [
                for (final section in c.sections)
                  if (section.items.any((i) =>
                      i is! SettingsCustom && musicOnlyRows.contains(i.id)))
                    SettingsSection(
                      [
                        for (final i in section.items)
                          if (i is SettingsCustom ||
                              musicOnlyRows.contains(i.id))
                            i
                      ],
                      title: section.title,
                      highlight: section.highlight,
                    ),
              ],
            ),
      ].where((c) => c.sections.isNotEmpty).toList();

  /// Faster downloads (Android), one switch per kind of source (owner,
  /// 2026-12-13: "off by default for IPTV a separate one for media hub is
  /// fine since they don't have the same kind of restrictions").
  @visibleForTesting
  List<SettingsToggle> fasterDownloads() {
    final one = _iptvConnections().oneOnly;
    return [
      SettingsToggle(
          id: 'read_ahead',
          icon: Icons.speed,
          title: tr('Faster downloads: Media Hub'),
          help: tr(
              "Movies and episodes from your Media Hub sources load over up to 3 connections at once when one connection is slower than they play, so a slow server doesn't freeze the picture."),
          value: _storage.getReadAhead(),
          onChanged: (v) => _save(() async {
                await _storage.setReadAhead(v);
                VodBuffering.readAhead = v;
              })),
      SettingsToggle(
          id: 'read_ahead_iptv',
          icon: Icons.speed,
          title: tr('Faster downloads: IPTV'),
          help: tr(
              'Big movies and episodes from your playlists load over up to 3 connections at once. Only turn it on if your provider allows more than one connection: with one, it cuts the movie.'),
          // Turned on, and an account allows 1 (now): its movies stay on
          // it ([VodStallLog.readAheadPlan]).
          subtitle: _storage.getReadAheadIptv() && one.isNotEmpty
              ? tr('Off for {names}: 1 connection', {'names': one.join(', ')})
              : null,
          value: _storage.getReadAheadIptv(),
          onChanged: (v) async {
            if (v && !await _allowIptvDownloads()) return;
            await _save(() async {
              await _storage.setReadAheadIptv(v);
              VodBuffering.readAheadIptv = v;
            });
          }),
    ];
  }

  FasterDownloadsCheck _iptvConnections() => FasterDownloadsCheck(
      context.read<PlaylistManager?>()?.shownProfiles ?? const []);

  /// Turning Faster downloads: IPTV on: refused when every playlist allows
  /// 1 connection, else asked first (Cancel focused).
  Future<bool> _allowIptvDownloads() async {
    final check = _iptvConnections();
    final refused = check.answer == FasterDownloadsAnswer.refuse;
    final one = check.oneOnly;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        // ModeButton: clear D-pad focus (see CheckUpdatesScreen).
        Widget button(String label, bool answer, {bool autofocus = false}) =>
            Expanded(
              child: ModeButton(
                label: label,
                selected: false,
                autofocus: autofocus,
                onTap: () => Navigator.of(dialogContext).pop(answer),
              ),
            );
        return AlertDialog(
          title: Text(tr('Faster downloads: IPTV')),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(switch (check.answer) {
                  FasterDownloadsAnswer.refuse => tr(
                      'Your provider allows 1 connection. A second one would cut the movie, so this stays off.'),
                  FasterDownloadsAnswer.warn => tr(
                      "A heavy movie can take up to {n} of your provider's connections at once. If someone else uses the same account, a stream can be cut.",
                      {'n': '${check.most}'}),
                  FasterDownloadsAnswer.unknown => tr(
                      "VesperTV can't see how many connections your provider allows. Only turn it on if it allows more than one."),
                }),
                if (!refused && one.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(tr('Stays on 1 connection: {names}.',
                      {'names': one.join(', ')})),
                ],
                const SizedBox(height: 20),
                Row(children: [
                  if (refused)
                    button(tr('OK'), false, autofocus: true)
                  else ...[
                    button(tr('Turn on'), true),
                    const SizedBox(width: 12),
                    button(tr('Cancel'), false, autofocus: true),
                  ],
                ]),
              ],
            ),
          ),
        );
      },
    );
    return ok == true;
  }

  List<SettingsCategory> build() {
    final prefs = context.watch<AppPreferences>();
    _viewer = _storage.viewerGeneration;
    if (AppPreferences.musicOnly) return musicOnly(_all(prefs));
    return _all(prefs);
  }

  List<SettingsCategory> _all(AppPreferences prefs) {
    return [
      _sources(),
      _appearance(prefs),
      _playback(prefs),
      _sports(prefs),
      // News (Android + computers; never in an App Store build).
      if (!kAppStoreBinary && NewsService.instance != null)
        newsSettingsCategory(prefs, NewsService.instance!, refresh),
      _profiles(prefs),
      _sync(),
      if (RecordingService.downloadsSupported)
        _recordings()
      else if (RecordingService.networkBrowseOnly)
        _networkFolderOnly(),
      _vesper(),
      _devices(),
      _help(),
      _advanced(prefs),
    ];
  }

  // ---------------------------------------------------------------- sources

  SettingsCategory _sources() => SettingsCategory(
        id: 'sources',
        icon: Icons.video_library_outlined,
        title: tr('Playlists & sources'),
        description: tr('Where your channels, movies and shows come from.'),
        sections: [
          // Until the first playlist: the three things a newcomer needs.
          if (_storage.getPlaylists().isEmpty)
            SettingsSection(title: tr('Start here'), highlight: true, [
              SettingsLink(
                  id: 'start_add_playlist',
                  icon: Icons.add_circle_outline,
                  title: tr('Add Playlist'),
                  subtitle: tr('An M3U link or an Xtream Codes login'),
                  page: (_) => const AddPlaylistScreen()),
              _languageChoice('start_language', _prefs),
              _paletteChoice('start_palette', _prefs),
            ]),
          SettingsSection([
            SettingsLink(
                id: 'playlists',
                icon: Icons.video_library_outlined,
                title: tr('Playlist Manager'),
                subtitle: tr('Every playlist: login, groups, enable/disable'),
                page: (_) => const PlaylistManagerScreen()),
            SettingsLink(
                id: 'epg',
                icon: Icons.calendar_month_outlined,
                title: tr('TV guide (EPG)'),
                subtitle:
                    tr('Auto-refresh, channel matching & pairing, clear cache'),
                page: (_) => const EpgSettingsScreen()),
            SettingsLink(
                id: 'hub_sources',
                icon: Icons.local_movies_outlined,
                title: tr('Media Hub sources'),
                subtitle: appStoreBuild
                    ? tr('Your media server and Trakt / Simkl lists')
                    : tr('Add-on sources for the Media Hub tab'),
                page: (_) => const ArchiveSourcesScreen()),
            SettingsLink(
                id: 'trackers',
                floating: true,
                icon: Icons.playlist_add_check,
                title: tr('Trakt & Simkl'),
                subtitle: tr('Track what you watch, lists in the Media Hub'),
                page: (_) => const TrackersScreen()),
            // Online subtitles: both players (Windows' own since its
            // Subtitles button, desktop_subtitles.dart).
            // App Store build: no subtitle add-ons.
            if (!appStoreBuild)
              SettingsLink(
                  id: 'addons',
                  floating: true,
                  icon: Icons.subtitles_outlined,
                  title: tr('Online subtitles'),
                  subtitle: tr('Online subtitles in more languages'),
                  page: (_) => const AddonsScreen()),
            SettingsLink(
                id: 'playlist_editor',
                floating: true,
                icon: Icons.edit_note,
                title: tr('Playlist editor (Test flight)'),
                subtitle: tr(
                    'Rename, hide copies, fallbacks and stream test, from your phone or PC'),
                page: (_) => const PlaylistEditorScreen()),
            // Last: few users run a Dispatcharr (owner, 2026-11-18).
            SettingsLink(
                id: 'dispatcharr',
                floating: true,
                icon: Icons.alt_route,
                title: 'Dispatcharr',
                subtitle:
                    tr("Every stream of a channel in the player's Sources"),
                page: (_) => const DispatcharrScreen()),
            SettingsLink(
                id: 'tuliprox',
                floating: true,
                icon: Icons.call_split,
                title: 'Tuliprox',
                subtitle: tr(
                    "Switch a channel's providers from the player's Sources"),
                page: (_) => const TuliproxScreen()),
            // WireGuard per playlist (owner, 2026-12-04): Android only, the
            // engine is an Android program.
            if (PlaylistWireGuard.supported)
              SettingsLink(
                  id: 'wireguard',
                  icon: Icons.vpn_lock_outlined,
                  title: tr('WireGuard'),
                  subtitle: tr(
                      'A playlist through a WireGuard tunnel (VPN), on this device only'),
                  page: (_) => const WireGuardScreen()),
          ]),
        ],
      );

  // ------------------------------------------------------------- appearance

  SettingsCategory _appearance(AppPreferences prefs) {
    final timeline = prefs.guideViewMode == 'timeline';
    final archive = context.watch<ArchiveService?>();
    return SettingsCategory(
      id: 'appearance',
      icon: Icons.palette_outlined,
      title: tr('Appearance'),
      description: tr('Colours, language, Home, tabs and how lists look.'),
      sections: [
        SettingsSection(title: tr('Look'), [
          _paletteChoice('palette', prefs),
          SettingsToggle(
              id: 'refined_finish',
              icon: Icons.auto_awesome_outlined,
              title: tr('Refined finish'),
              help: tr(
                  'Glossy surfaces, reflections and blur. Uses more graphics resources.'),
              value: prefs.refinedFinish,
              onChanged: prefs.setRefinedFinish),
          // Owner, 2026-12-08: a "less flashy" look (FocusLook).
          SettingsChoice(
              id: 'focus_style',
              icon: Icons.center_focus_weak,
              title: tr('Focus style'),
              help: tr(
                  'How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.'),
              options: [
                SettingsOption('standard', tr('Standard')),
                SettingsOption('quiet', tr('Quiet')),
              ],
              selected: prefs.quietFocus ? 'quiet' : 'standard',
              onPick: (v) => prefs.setQuietFocus(v == 'quiet')),
          // Owner, 2026-12-14 (FrostScope): users find the app "not very
          // modern"; frosted glass beside plain black.
          SettingsToggle(
              id: 'frost_theme',
              icon: Icons.blur_on,
              title: tr('Frost theme'),
              help: tr(
                  'Frosted glass panels over a soft glow in your theme colours, or over your Home wallpaper. Just for this profile.'),
              value: prefs.frostTheme,
              onChanged: prefs.setFrostTheme),
          // Owner, 2026-12-18 (utils/deep_blue.dart): the original look,
          // the black made a night-sky blue with golden stars.
          SettingsToggle(
              id: 'deep_blue',
              icon: Icons.nights_stay_outlined,
              title: tr('Deep blue'),
              help: tr(
                  'The original look on a deep night-sky blue with golden stars, and now and then a shooting star. Turns Frost theme and OLED black off. Just for this profile.'),
              value: prefs.deepBlue,
              onChanged: prefs.setDeepBlue),
          SettingsToggle(
              id: 'minimalist',
              icon: Icons.crop_square,
              title: tr('Minimalist'),
              help: tr(
                  'A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.'),
              value: prefs.minimalist,
              onChanged: (v) => unawaited(prefs.setMinimalist(v))),
          SettingsChoice(
              id: 'ui_size',
              icon: Icons.format_size,
              title: tr('Interface size'),
              help: tr(
                  'Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.'),
              options: [
                SettingsOption('compact', tr('Compact')),
                SettingsOption('normal', tr('Normal')),
                SettingsOption('large', tr('Large')),
              ],
              selected: prefs.uiSize,
              onPick: prefs.setUiSize),
          // Owner, 2026-12-12: "quick toggle vertical or 16:9 as right now
          // and a make it your own setting where they can do more". Was the
          // Wide cards switch (Movies & TV Shows), per profile now.
          SettingsChoice(
              id: 'wide_cards',
              icon: Icons.crop_16_9,
              title: tr('Posters'),
              help: tr(
                  'How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.'),
              options: [
                SettingsOption('vertical', tr('Vertical')),
                SettingsOption('wide', tr('Wide (16:9)')),
              ],
              selected: prefs.wideCards ? 'wide' : 'vertical',
              onPick: (v) => prefs.setWideCards(v == 'wide'),
              onStep: (_) => prefs.setWideCards(!prefs.wideCards)),
          SettingsLink(
              id: 'poster_look',
              icon: Icons.tune,
              title: tr('Make it your own…'),
              subtitle: tr('Card size, rounded corners, spacing and titles'),
              keywords: 'posters cards size corners spacing titles',
              value: prefs.posterLook.isStandard ? null : tr('Custom'),
              page: (_) => const PosterLookScreen()),
          // Owner, 2026-11-29: "an optional Main tab style where our left
          // tab becomes a top pill style (similar to our bottom one on
          // phone)".
          SettingsChoice(
              id: 'main_tabs',
              icon: Icons.view_week_outlined,
              title: tr('Main tabs'),
              help: tr(
                  "Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile."),
              options: [
                SettingsOption('column', tr('Left column')),
                SettingsOption('pill', tr('Top pill')),
                SettingsOption('pill_auto', tr('Top pill, slides away')),
              ],
              selected: prefs.mainTabs,
              onPick: prefs.setMainTabs),
          // Owner, 2026-12-03 (a photo of a music app on an iPhone): "frosted
          // but see through ... an option in appearance". Phones only
          // (FrostedTabBar): a tablet's or a TV's layout has no tab pill.
          if (FrostedTabBar.device(television: prefs.isTelevision) &&
              MediaQuery.sizeOf(context).shortestSide < 600)
            SettingsToggle(
                id: 'frosted_tab_bar',
                icon: Icons.blur_on,
                title: tr('Frosted tab bar'),
                help: tr(
                    'The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.'),
                value: prefs.frostedTabBar,
                onChanged: prefs.setFrostedTabBar),
          // Owner, 2026-11-25: users want the lines between the columns in
          // a colour (not background colours).
          SettingsChoice(
              id: 'column_lines',
              icon: Icons.vertical_split_outlined,
              title: tr('Column lines'),
              help: tr(
                  'The colour of the lines between the columns and in the guide. Just for this profile.'),
              options: [
                SettingsOption('', tr('Default')),
                SettingsOption('accent', tr('Theme color')),
                SettingsOption('white', tr('White')),
                for (final c in GroupColor.presets)
                  SettingsOption(c.id, tr(c.name)),
                SettingsOption('none', tr('Transparent')),
              ],
              selected: prefs.columnLines,
              onPick: prefs.setColumnLines),
          // Owner, 2026-12-09 (a photo of the TV home): no dark-blue boxes
          // behind the rows, pure black.
          SettingsToggle(
              id: 'oled_black',
              icon: Icons.contrast,
              title: tr('OLED black'),
              help: tr(
                  'A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.'),
              value: prefs.oledBlack,
              onChanged: prefs.setOledBlack),
          // Owner, 2026-12-11: the guide's writing in the groups' colours
          // or the theme's.
          SettingsChoice(
              id: 'guide_text_color',
              icon: Icons.format_color_text,
              title: tr('Guide text'),
              help: tr(
                  'The colour of the programme titles and channel names in the Timeline guide. Just for this profile.'),
              options: [
                SettingsOption('', tr('Default')),
                SettingsOption('accent', tr('Theme match')),
                for (final c in GroupColor.presets)
                  SettingsOption(c.id, tr(c.name)),
              ],
              selected: prefs.guideTextColor,
              onPick: prefs.setGuideTextColor),
          // Owner, 2026-12-11: its own colour, apart from Guide text.
          SettingsChoice(
              id: 'now_playing_tag_color',
              icon: Icons.label_outline,
              title: tr('Now playing tag'),
              help: tr(
                  'The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.'),
              options: [
                SettingsOption('', tr('Theme match')),
                SettingsOption('white', tr('White')),
                for (final c in GroupColor.presets)
                  SettingsOption(c.id, tr(c.name)),
              ],
              selected: prefs.nowPlayingTagColor,
              onPick: prefs.setNowPlayingTagColor),
          // Owner, 2026-11-27: styles users make themselves.
          SettingsLink(
              id: 'my_live_styles',
              icon: Icons.auto_awesome_outlined,
              title: tr('Your live styles'),
              help: tr(
                  'Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….'),
              page: (_) => const MyLiveStylesScreen()),
          SettingsChoice(
              id: 'layout',
              icon: Icons.devices_outlined,
              title: tr('Layout'),
              help: tr(
                  'Auto picks phone vs TV layout by screen size — force one if your box isn\'t detected correctly.'),
              options: [
                SettingsOption('auto', tr('Auto')),
                SettingsOption('tv', tr('TV')),
              ],
              selected: prefs.layoutMode,
              onPick: prefs.setLayoutMode),
        ]),
        SettingsSection(title: tr('Language and clock'), [
          _languageChoice('language', prefs),
          SettingsToggle(
              id: 'clock_24h',
              icon: Icons.schedule,
              title: tr('24-hour clock'),
              subtitle: prefs.use24h
                  ? tr('Times show as 21:30')
                  : tr('Times show as 9:30 PM'),
              value: prefs.use24h,
              onChanged: prefs.setUse24h),
          SettingsToggle(
              id: 'show_clock',
              icon: Icons.access_time,
              title: tr('Show clock'),
              subtitle: tr('Displays the current time in the top bar'),
              value: prefs.showClock,
              onChanged: prefs.setShowClock),
          SettingsToggle(
              id: 'player_clock',
              icon: Icons.more_time,
              title: tr('Clock in full screen'),
              subtitle: tr(
                  'A small clock in the top-right corner of the full-screen player'),
              value: prefs.playerClock,
              onChanged: prefs.setPlayerClock),
        ]),
        SettingsSection(title: tr('Home'), [
          SettingsLink(
              id: 'wallpaper',
              floating: true,
              icon: Icons.wallpaper,
              title: tr('Home wallpaper'),
              subtitle: tr('A picture of your own behind Home.'),
              help: tr(
                  'A picture of your own behind Home and Settings, just for this profile.'),
              page: (_) => const HomeWallpaperScreen()),
          if (!_isPhone(prefs))
            SettingsToggle(
                id: 'home_mini_player',
                icon: Icons.picture_in_picture_outlined,
                title: tr('Mini player on Home'),
                help: tr(
                    'OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.'),
                value: prefs.homeMiniPlayer,
                onChanged: prefs.setHomeMiniPlayer),
          // Owner, 2026-12-08: one row by default (the look before
          // 2026-12-06); Critical (Discord) wanted them apart.
          SettingsChoice(
              id: 'home_continue_rows',
              icon: Icons.history,
              title: tr('Continue Watching'),
              help: tr(
                  "Your playlists' movies and shows and the Media Hub's together in one row, or in two rows you can move or hide on their own. Just for this profile."),
              options: [
                SettingsOption('one', tr('One row')),
                SettingsOption('apart', tr('Playlists and Media Hub apart')),
              ],
              selected: prefs.homeContinueApart ? 'apart' : 'one',
              onPick: (v) => prefs.setHomeContinueApart(v == 'apart')),
          // Media Hub's spotlight (HubSpotlight): needs a stream add-on, or on
          // Apple TV the viewer's own media server (owner, 2026-12-01). On
          // phones too since 2026-12-01 (the slideshow has a phone size).
          SettingsToggle(
              id: 'home_whats_new',
              icon: Icons.new_releases_outlined,
              title: tr("What's New on Home"),
              subtitle: tr('A slideshow of new movies and shows'),
              help: appStoreBuild
                  ? tr(
                      "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.")
                  : tr(
                      "The Media Hub's What's New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons."),
              value: prefs.homeWhatsNew,
              onChanged: prefs.setHomeWhatsNew),
          // Owner, 2026-12-12: "an option in the Home settings to show
          // recent recordings". The row's own switch (Home's row editors
          // have it too); off by default, only where VesperTV records.
          if (HomeRows.recordingsHere)
            SettingsToggle(
                id: 'home_recordings',
                icon: Icons.fiber_smart_record_outlined,
                title: tr('Recent recordings'),
                help: RecordingService.homeFromNetwork
                    ? tr(
                        'The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.')
                    : tr(
                        'Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.'),
                value: !HomeRows.load(_storage)
                    .hidden
                    .contains(HomeRowKind.recordings),
                onChanged: (v) async {
                  final rows = HomeRows.load(_storage)
                    ..setHidden(HomeRowKind.recordings, !v);
                  await rows.save(_storage);
                  HomeRows.editedElsewhere.value++;
                  refresh();
                }),
          SettingsToggle(
              id: 'home_profiles',
              icon: Icons.groups_outlined,
              title: tr('Profiles row on Home'),
              help: tr('The profile cards at the top of Home.'),
              value: !prefs.hideProfiles,
              onChanged: (v) => prefs.setHideProfiles(!v)),
        ]),
        SettingsSection(title: tr('Tabs'), [
          _tab(
              'tab_home',
              Icons.home_outlined,
              tr('Home'),
              tr('Removes the Home tab.'),
              !prefs.hideHome,
              (v) => prefs.setHideHome(!v)),
          _tab(
              'tab_live',
              Icons.live_tv_outlined,
              tr('Live TV'),
              tr('Removes the Live TV tab.'),
              !prefs.hideLiveTv,
              (v) => prefs.setHideLiveTv(!v)),
          // B2B VESPER TV: the panel hid On Demand for everyone.
          if (!B2BPanelFlags.hideOnDemand)
          _tab(
              'tab_movies',
              Icons.movie_outlined,
              tr('Movies'),
              tr('Removes the Movies tab and movie search results.'),
              !prefs.hideMovies,
              (v) => prefs.setHideMovies(!v)),
          if (!B2BPanelFlags.hideOnDemand)
          _tab(
              'tab_shows',
              Icons.tv_outlined,
              tr('TV Shows'),
              tr('Removes the TV Shows tab and show search results.'),
              !prefs.hideShows,
              (v) => prefs.setHideShows(!v)),
          // Off by default (owner, 2026-12-05: "a toggle to put movies and
          // tv shows favorites to the main tab"). With Movies and TV Shows
          // both hidden it has nothing to show (AppPreferences.isTabHidden).
          if (!prefs.hideMoviesShows)
            _tab(
                'tab_favourites',
                Icons.star_outline,
                tr('Favourites'),
                tr('Adds a tab with your favourite movies and shows.'),
                prefs.showFavouritesTab,
                prefs.setShowFavouritesTab),
          if (!kAppStoreBinary && NewsService.instance != null)
            _tab(
                'tab_news',
                Icons.newspaper,
                tr('News'),
                tr('Adds a News tab: headlines from public news feeds for your country and region (Settings > News).'),
                prefs.showNewsTab,
                prefs.setShowNewsTab),
          _tab(
              'tab_whats_new',
              Icons.new_releases_outlined,
              tr("What's New"),
              tr("Removes What's New from Movies and TV Shows: they open on All."),
              !prefs.hideWhatsNew,
              (v) => prefs.setHideWhatsNew(!v)),
          if (!prefs.sportsOff)
            _tab(
                'tab_sports',
                Icons.sports_outlined,
                AppConstants.sportsTabName,
                tr('Removes Sports Trak from navigation and turns off Sports Mode.'),
                !prefs.hideSportsTrak,
                (v) => prefs.setHideSportsTrak(!v)),
          _tab(
              'tab_hub',
              Icons.local_movies_outlined,
              tr('Media Hub'),
              tr('Removes the Media Hub tab.'),
              !prefs.hideArchive,
              (v) => prefs.setHideArchive(!v)),
          if (MusicPlayer.supported || MusicPlayer.serverOnly)
            _tab(
                'tab_music',
                Icons.graphic_eq,
                'V-Musik',
                kAppStoreBinary
                    ? tr(
                        'Removes the V-Musik tab (music from your V-Musik server).')
                    : tr('Removes the V-Musik tab (music from YouTube Music).'),
                !prefs.hideMusic,
                (v) => prefs.setHideMusic(!v)),
          // V-Musik's own settings (owner, 2026-12-05: "I also don't see the
          // settings for Musik"): the YouTube Music account, the sound.
          if ((MusicPlayer.supported || MusicPlayer.serverOnly) &&
              !prefs.hideMusic)
            SettingsLink(
                id: 'music_settings',
                icon: Icons.tune,
                title: tr('V-Musik settings'),
                subtitle: kAppStoreBinary
                    ? tr('Sound, look and storage')
                    : tr('YouTube Music account, bars, sound'),
                page: (_) => const MusicSettingsScreen()),
          // Apple TV: the Tuliprox / Dispatcharr server's recordings, once
          // its DVR is on, and the network folder's videos once one is set
          // up.
          if (RecordingService.downloadsSupported ||
              (RecordingService.serverRecordingsOnly &&
                  (Tuliprox.instance.serverDvr.value ||
                      DispatcharrDvr.instance.serverDvr.value ||
                      RecordingService.instance.networkFolderSet.value)))
            _tab(
                'tab_recordings',
                _recordingsTab
                    ? Icons.fiber_smart_record_outlined
                    : Icons.download_outlined,
                _recordingsTab ? tr('Recordings') : tr('Downloads'),
                _recordingsTab
                    ? tr('Removes the Recordings tab.')
                    : tr('Removes the Downloads tab.'),
                !prefs.hideRecordings,
                (v) => prefs.setHideRecordings(!v)),
          _tab(
              'tab_multiview',
              Icons.grid_view,
              tr('Multiview'),
              tr('Removes the Multiview row and the player\'s Open in Multiview button.'),
              !prefs.hideMultiview,
              (v) => prefs.setHideMultiview(!v)),
          // Apple TV: the Top Shelf (LauncherChannels.topShelf).
          if ((Platform.isAndroid || isAppleTv) && prefs.isTelevision)
            SettingsToggle(
                id: 'launcher_rows',
                icon: Icons.home_outlined,
                title: tr('Show on the TV home screen'),
                help: isAppleTv
                    ? tr(
                        "Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV's home screen when VesperTV is in its top row (Top Shelf).")
                    : tr(
                        "Continue watching and your Watch list in the launcher's Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy."),
                value: prefs.launcherRows,
                onChanged: (v) {
                  prefs.setLauncherRows(v);
                  unawaited(LauncherChannels.instance.publish(force: true));
                }),
          if (Platform.isAndroid &&
              prefs.isTelevision &&
              prefs.launcherRows &&
              !prefs.sportsOff)
            SettingsToggle(
                id: 'launcher_live',
                icon: Icons.sports_score_outlined,
                title: tr('Live games on the TV home screen'),
                help: tr(
                    "A \"Live now in Sports\" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game's channel."),
                value: prefs.launcherLive,
                onChanged: (v) {
                  prefs.setLauncherLive(v);
                  unawaited(LauncherChannels.instance.publish(force: true));
                }),
          // Android TV's global search (LauncherSearchProvider.kt).
          if (Platform.isAndroid && prefs.isTelevision)
            SettingsToggle(
                id: 'launcher_search',
                icon: Icons.manage_search,
                title: tr('Search from the TV home screen'),
                help: tr(
                    "The TV's own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners' apps."),
                value: prefs.launcherSearch,
                onChanged: (v) {
                  prefs.setLauncherSearch(v);
                  unawaited(LauncherSearch.instance.refresh(force: true));
                }),
        ]),
        SettingsSection(title: tr('Live TV'), [
          SettingsChoice(
              id: 'guide_style',
              icon: Icons.view_timeline_outlined,
              title: tr('Guide'),
              help: tr(
                  'Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel\'s now/next at a time.'),
              options: [
                SettingsOption('live', tr('Live')),
                SettingsOption('timeline', tr('Timeline')),
              ],
              selected: prefs.guideViewMode,
              onPick: prefs.setGuideViewMode),
          // Remote and keyboard only: a touch screen has no highlight to
          // follow (a tap already previews).
          if (prefs.isTelevision || isDesktopTarget)
            SettingsToggle(
                id: 'preview_on_highlight',
                icon: Icons.visibility_outlined,
                title: tr('Preview on highlight'),
                help: tr(
                    "The channel you stop on plays in the preview and in Home's mini player, without pressing OK. OK again opens it full screen."),
                value: prefs.guideFocusPreview,
                onChanged: prefs.setGuideFocusPreview),
          if (timeline)
            SettingsToggle(
                id: 'compact_guide',
                icon: Icons.density_medium,
                title: tr('Compact guide'),
                help: tr(
                    'Shorter Timeline rows so more channels fit in the same space.'),
                value: prefs.guideCompact,
                onChanged: prefs.setGuideCompact),
          // Android only for now — Windows' preview runs on its own
          // media_kit player and isn't wired for this yet.
          if (timeline && !isDesktopTarget) ...[
            SettingsToggle(
                id: 'guide_full_video',
                icon: Icons.fullscreen,
                title: tr('Full-screen video behind the guide'),
                help: tr(prefs.guideExpanded
                    ? 'The live channel fills the screen behind a see-through guide'
                    : 'The live channel fills the screen behind a see-through guide showing 3 rows'),
                value: prefs.guideFullVideo,
                onChanged: prefs.setGuideFullVideo),
            if (prefs.guideFullVideo) ...[
              SettingsChoice(
                  id: 'guide_transparency',
                  icon: Icons.opacity,
                  title: tr('Guide transparency'),
                  help: tr('0% is solid; 100% is clear.'),
                  options: [
                    for (var p = 0; p <= 100; p += 10)
                      SettingsOption('$p', tr('{percent}%', {'percent': '$p'})),
                  ],
                  selected: '${prefs.guideTransparency}',
                  // Left/Right step by 5, between the menu's 10s.
                  valueText: tr(
                      '{percent}%', {'percent': '${prefs.guideTransparency}'}),
                  onPick: (v) => prefs.setGuideTransparency(int.parse(v)),
                  onStep: (dir) => prefs.setGuideTransparency(
                      (prefs.guideTransparency + 5 * dir).clamp(0, 100))),
              SettingsToggle(
                  id: 'guide_expanded',
                  icon: Icons.unfold_more,
                  title: tr('Expand'),
                  help: tr('Fill the screen with the Timeline guide'),
                  value: prefs.guideExpanded,
                  onChanged: prefs.setGuideExpanded),
              SettingsToggle(
                  id: 'guide_row_details',
                  icon: Icons.subject,
                  title: tr('Programme details in the guide'),
                  help: tr(
                      'Stay on a programme for 1 second to see its description under it.'),
                  value: prefs.guideRowDetails,
                  onChanged: prefs.setGuideRowDetails),
            ],
          ],
          SettingsToggle(
              id: 'guide_channel_numbers',
              icon: Icons.format_list_numbered,
              title: tr('Channel numbers'),
              help: tr('Show a number before each channel in the guide.'),
              value: prefs.guideChannelNumbers,
              onChanged: prefs.setGuideChannelNumbers),
          SettingsToggle(
              id: 'provider_channel_numbers',
              icon: Icons.dialpad,
              title: tr("Your provider's channel numbers"),
              // The Siri Remote has no number keys: nothing to type there.
              help: isAppleTv
                  ? tr(
                      "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.")
                  : tr(
                      "The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote's number keys to change channel. A playlist without numbers counts its rows."),
              value: prefs.providerChannelNumbers,
              onChanged: (on) {
                prefs.setProviderChannelNumbers(on);
                if (on) {
                  unawaited(
                      context.read<PlaylistManager>().refreshLiveNumbers());
                }
              }),
          SettingsToggle(
              id: 'guide_logos_only',
              icon: Icons.image_outlined,
              title: tr('Logos only'),
              help: tr(
                  "The guide shows each channel's logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name."),
              value: prefs.guideLogosOnly,
              onChanged: prefs.setGuideLogosOnly),
          // .r.o.m.a.n. (Discord, 2026-12-07): only with the viewer's own
          // TMDB key (Settings > Media Hub > TMDB); hidden without one.
          if ((_storage.getTmdbApiKey() ?? '').trim().isNotEmpty)
            SettingsToggle(
                id: 'programme_art',
                icon: Icons.photo_library_outlined,
                title: tr('Programme pictures from TMDB'),
                help: tr(
                    "The preview box shows the programme's picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme's exact title."),
                value: prefs.programmeArt,
                onChanged: prefs.setProgrammeArt),
          // No names to wrap with Logos only.
          if (!prefs.guideLogosOnly)
            SettingsToggle(
                id: 'guide_two_line_names',
                icon: Icons.wrap_text,
                title: tr('Long channel names on two lines'),
                help: tr(
                    'Channel names that don\'t fit go on a second line in the guide.'),
                value: prefs.guideTwoLineNames,
                onChanged: prefs.setGuideTwoLineNames),
          // Discord suggestion (owner's photo, 2026-12-04): long names like
          // "EPL | Chelsea vs Liverpool | Dec 5 @ 12:30" cut on two lines.
          if (timeline && !prefs.guideLogosOnly)
            SettingsChoice(
                id: 'guide_name_width',
                icon: Icons.width_normal_outlined,
                title: tr('Channel name width'),
                help: tr(
                    "How wide the Timeline's channel column is. Wider fits long channel names; the programmes get less room."),
                options: [
                  SettingsOption('normal', tr('Normal')),
                  SettingsOption('wide', tr('Wide')),
                  SettingsOption('wider', tr('Wider')),
                ],
                selected: prefs.guideNameWidth,
                onPick: prefs.setGuideNameWidth),
          SettingsToggle(
              id: 'keep_groups_open',
              icon: Icons.view_sidebar_outlined,
              title: tr('Keep groups open'),
              help: tr(
                  "The TV tab's groups stay open beside the channels after you pick one."),
              value: prefs.keepGroupsOpen,
              onChanged: prefs.setKeepGroupsOpen),
          // Remote and keyboard only, like Preview on highlight.
          if (prefs.isTelevision || isDesktopTarget)
            SettingsToggle(
                id: 'groups_follow_focus',
                icon: Icons.low_priority,
                title: tr('Show channels while moving through groups'),
                help: tr(
                    'The channels of the group you move onto show right away, without pressing OK.'),
                value: prefs.groupsFollowFocus,
                onChanged: prefs.setGroupsFollowFocus),
          SettingsToggle(
              id: 'preview_badges',
              icon: Icons.hd_outlined,
              title: tr('Quality on the preview'),
              help: tr(
                  "HD, FHD or 4K and the frame rate in a corner of the guide's preview."),
              value: prefs.previewBadges,
              onChanged: prefs.setPreviewBadges),
          SettingsToggle(
              id: 'group_counts',
              icon: Icons.pin_outlined,
              title: tr('Show group counts'),
              help: tr(
                  'How many channels, movies or shows each group holds, beside its name.'),
              value: prefs.showGroupCounts,
              onChanged: prefs.setShowGroupCounts),
          SettingsToggle(
              id: 'recent_channels',
              icon: Icons.fiber_new_outlined,
              title: tr('Recently added channels'),
              help: tr(
                  'Adds a TV tab group with the channels your playlists added in the last 14 days.'),
              value: prefs.recentChannelsGroup,
              onChanged: prefs.setRecentChannelsGroup),
          SettingsToggle(
              id: 'history_group',
              icon: Icons.history,
              title: tr('History group'),
              help: tr(
                  'The TV tab\'s History row (the channels you watched last). Each profile has its own.'),
              value: !prefs.hideHistoryGroup,
              onChanged: (v) => prefs.setHideHistoryGroup(!v)),
          // Owner, 2026-12-17: "a toggle to allow search to look through
          // hidden groups" (Sports Trak had its own).
          SettingsToggle(
              id: 'search_hidden_groups',
              icon: Icons.manage_search,
              title: tr('Search in hidden groups'),
              help: tr(
                  'Search also finds the channels, movies and shows of the groups you hid. Channels you hid one by one and groups locked with the PIN stay out. Never on a Kids profile. Saved for this viewer.'),
              value: _storage.getSearchHiddenGroups(),
              onChanged: (v) =>
                  _saveViewer(() => _storage.setSearchHiddenGroups(v))),
          if (!isDesktop)
            SettingsToggle(
                id: 'catchup_group',
                icon: Icons.history_toggle_off,
                title: tr('Catch-up group'),
                help: tr(
                    'The TV tab\'s Catch-up row (every channel you can replay).'),
                value: !prefs.hideCatchupGroup,
                onChanged: (v) => prefs.setHideCatchupGroup(!v)),
          SettingsToggle(
              id: 'mix_favourites',
              icon: Icons.star_outline,
              title: tr('Mix playlists in Favourites'),
              help: tr(
                  'TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.'),
              value: prefs.mixFavoritePlaylists,
              onChanged: prefs.setMixFavoritePlaylists),
          SettingsToggle(
              id: 'mix_group_playlists',
              icon: Icons.merge_type,
              title: tr('Mix playlists in groups'),
              help: tr(
                  'The TV tab\'s groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.'),
              value: prefs.mixGroupPlaylists,
              onChanged: prefs.setMixGroupPlaylists),
        ]),
        SettingsSection(title: tr('Movies & TV Shows'), [
          if (archive != null)
            SettingsToggle(
                id: 'hub_whats_new_row',
                icon: Icons.fiber_new_outlined,
                title: tr("What's New"),
                // App Store builds have no add-ons or Cinemeta: the titles
                // play from the viewer's own media server (_digitalOn).
                help: appStoreBuild
                    ? tr(
                        "New digital releases of movies and shows in the Media Hub. They play from your own media server.")
                    : tr(
                        "New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta's catalog."),
                value: archive.whatsNewOn,
                onChanged: archive.setWhatsNewOn),
          SettingsToggle(
              id: 'hub_whats_new',
              icon: Icons.new_releases_outlined,
              title: tr("What's New slideshow"),
              help: tr(
                  "The slideshow of new movies and shows at the top of the Media Hub's Movies and TV Shows. Off: they open on their rows."),
              value: prefs.hubWhatsNew,
              onChanged: prefs.setHubWhatsNew),
          SettingsToggle(
              id: 'expanded_browse',
              icon: Icons.grid_view,
              title: tr('Open groups as expanded catalog'),
              help: tr(
                  'Movies and TV Shows groups open the full poster grid instead of the rows.'),
              value: prefs.expandedBrowse,
              onChanged: prefs.setExpandedBrowse),
          SettingsToggle(
              id: 'browse_history',
              icon: Icons.history,
              title: tr('History in Movies and TV Shows'),
              help: tr(
                  'A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.'),
              value: !prefs.hideBrowseHistory,
              onChanged: (v) => prefs.setHideBrowseHistory(!v)),
        ]),
      ],
    );
  }

  SettingsChoice _paletteChoice(String id, AppPreferences prefs) =>
      SettingsChoice(
          id: id,
          icon: Icons.palette_outlined,
          title: tr('Theme color'),
          help: tr(
              'The colour of the focus outline, the selected tab and badges. Each profile has its own.'),
          options: [
            for (final p in AppConstants.cyberpunkPalettes)
              SettingsOption(p.id, tr(p.label)),
          ],
          selected: prefs.palette.id,
          onPick: (id) => prefs.setPalette(
              AppConstants.cyberpunkPalettes.firstWhere((p) => p.id == id)));

  SettingsChoice _languageChoice(String id, AppPreferences prefs) =>
      SettingsChoice(
          id: id,
          icon: Icons.translate,
          title: tr('Language'),
          help: tr('Follows the device language'),
          options: [
            for (final (code, _) in languages)
              SettingsOption(code, languageLabel(code),
                  subtitle: code == 'auto'
                      ? tr('Follows the device language')
                      : null),
          ],
          selected: prefs.language,
          onPick: _setLanguage);

  SettingsToggle _tab(String id, IconData icon, String title, String help,
          bool shown, ValueChanged<bool> onChanged) =>
      SettingsToggle(
          id: id,
          icon: icon,
          title: title,
          help: help,
          value: shown,
          onChanged: onChanged);

  /// A phone (no remote, no Home mini player).
  bool _isPhone(AppPreferences prefs) =>
      !prefs.isTelevision && !isDesktopTarget;

  /// Back to home first: main.dart remounts home on a language change, but
  /// routes already pushed above it would keep their old-language strings.
  Future<void> _setLanguage(String value) async {
    if (value == L10n.setting) return;
    final prefs = _prefs;
    Navigator.of(context).popUntil((route) => route.isFirst);
    await prefs.setLanguage(value);
  }

  // --------------------------------------------------------------- playback

  SettingsCategory _playback(AppPreferences prefs) {
    final player = Platform.isAndroid || usesMediaKit;
    final audio = _storage.getPreferredAudioLanguage();
    final subtitles = _storage.getPreferredSubtitleLanguage();
    final subtitleLook = prefs.subtitleStyle;
    final styleHelp = tr(
        'Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player\'s Subtitles menu.');
    final archive = context.watch<ArchiveService?>();
    return SettingsCategory(
      id: 'playback',
      icon: Icons.play_circle_outline,
      title: tr('Playback'),
      description:
          tr('Video, audio, subtitles, trailers and player behaviour.'),
      sections: [
        SettingsSection(title: tr('Player'), [
          SettingsChoice(
              id: 'player_bar_transparency',
              icon: Icons.opacity,
              title: tr('Player bar transparency'),
              help: tr(
                  "The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear."),
              options: [
                for (var p = 0; p <= 100; p += 10)
                  SettingsOption('$p', tr('{percent}%', {'percent': '$p'})),
              ],
              selected: '${prefs.playerBarTransparency}',
              // Left/Right step by 5, between the menu's 10s.
              valueText: tr(
                  '{percent}%', {'percent': '${prefs.playerBarTransparency}'}),
              onPick: (v) => prefs.setPlayerBarTransparency(int.parse(v)),
              onStep: (dir) => prefs.setPlayerBarTransparency(
                  (prefs.playerBarTransparency + 5 * dir).clamp(0, 100))),
          SettingsChoice(
              id: 'player_options_transparency',
              icon: Icons.opacity,
              title: tr('Options row transparency'),
              help: tr(
                  "The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear."),
              options: [
                for (var p = 0; p <= 100; p += 10)
                  SettingsOption('$p', tr('{percent}%', {'percent': '$p'})),
              ],
              selected: '${prefs.playerOptionsTransparency}',
              // Left/Right step by 5, between the menu's 10s.
              valueText: tr('{percent}%',
                  {'percent': '${prefs.playerOptionsTransparency}'}),
              onPick: (v) => prefs.setPlayerOptionsTransparency(int.parse(v)),
              onStep: (dir) => prefs.setPlayerOptionsTransparency(
                  (prefs.playerOptionsTransparency + 5 * dir).clamp(0, 100))),
          SettingsChoice(
              id: 'skip_seconds',
              icon: Icons.replay_10,
              title: tr('Skip buttons'),
              help: tr(
                  'How far one press of the back / ahead buttons and the remote\'s Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.'),
              options: [
                for (final sec in SkipStep.choices)
                  SettingsOption(
                      '$sec', tr('{seconds} s', {'seconds': '$sec'})),
              ],
              selected: '${_storage.getSkipSeconds()}',
              onPick: (v) => _save(() async {
                    final sec = int.parse(v);
                    await _storage.setSkipSeconds(sec);
                    SkipStep.seconds = sec;
                  })),
          // TV boxes: VesperTV's PiP window or Android's own (TvSystemPip).
          if (TvPip.supported)
            SettingsChoice(
                id: 'pip_style',
                icon: Icons.picture_in_picture_alt_outlined,
                title: tr('PiP window style'),
                help:
                    '${tr("How the player's PiP plays over other apps. Automatic: VesperTV's own window when the box allows Display over other apps, else Android's picture in picture. Google TV's home screen hides VesperTV's window: pick Android's picture in picture there.")} '
                    '${tr('On this box: {style}.', {
                      'style': switch (TvPip.instance.styleNow) {
                        TvPipStyle.system => tr("Android's picture in picture"),
                        TvPipStyle.window => tr("VesperTV's window"),
                        _ => tr('No PiP'),
                      }
                    })}',
                options: [
                  SettingsOption(TvPipStyle.automatic.name, tr('Automatic')),
                  SettingsOption(
                      TvPipStyle.window.name, tr("VesperTV's window"),
                      dimmed: !TvPip.instance.windowAvailable,
                      subtitle: TvPip.instance.windowAvailable
                          ? null
                          : tr("This box doesn't offer it")),
                  SettingsOption(TvPipStyle.system.name,
                      tr("Android's picture in picture"),
                      dimmed: !TvPip.instance.systemAvailable,
                      subtitle: TvPip.instance.systemAvailable
                          ? null
                          : tr("This box doesn't offer it")),
                ],
                selected: TvPip.instance.style.name,
                onPick: (v) => _save(() => TvPip.instance.setStyle(
                    TvPipStyle.values.asNameMap()[v] ?? TvPipStyle.automatic))),
          // Android only: other systems keep their own player.
          if (ExternalPlayer.onAndroid()) ..._externalPlayer(),
        ]),
        // Windows: the same settings through mpv (DesktopAudio).
        if (player)
          SettingsSection(title: tr('Audio & subtitles'), [
            SettingsChoice(
                id: 'audio_language',
                icon: Icons.record_voice_over_outlined,
                title: tr('Preferred audio language'),
                help: tr(
                    'Movies and episodes use these languages when available. Your manual track choices take priority when resuming.'),
                options: [
                  SettingsOption('', tr('Source default')),
                  for (final code in trackLanguages)
                    SettingsOption(code, languageName(code)),
                ],
                selected: audio,
                onPick: (v) =>
                    _saveViewer(() => _storage.setPreferredAudioLanguage(v))),
            SettingsChoice(
                id: 'subtitle_language',
                icon: Icons.subtitles_outlined,
                title: tr('Preferred subtitle language'),
                help: tr(
                    'Movies and episodes use these languages when available. Your manual track choices take priority when resuming.'),
                options: [
                  SettingsOption('off', tr('Off')),
                  for (final code in trackLanguages)
                    SettingsOption(code, languageName(code)),
                ],
                selected: subtitles,
                onPick: (v) => _saveViewer(
                    () => _storage.setPreferredSubtitleLanguage(v))),
            // A user via the owner, 2026-11-29: "customize subtitles? Such
            // as font or removing the black box". Device-only (a TV and a
            // phone differ), like the size.
            SettingsChoice(
                id: 'subtitle_size',
                icon: Icons.format_size,
                title: tr('Subtitle size'),
                help: styleHelp,
                options: [
                  for (final (value, name) in AppPreferences.subtitleSizes)
                    SettingsOption('$value', tr(name)),
                ],
                selected:
                    '${AppPreferences.subtitleSizes.firstWhere((s) => s.$2 == AppPreferences.subtitleSizeName(prefs.subtitleScale)).$1}',
                onPick: (v) => prefs.setSubtitleScale(double.parse(v))),
            SettingsChoice(
                id: 'subtitle_background',
                icon: Icons.branding_watermark_outlined,
                title: tr('Subtitle background'),
                help: styleHelp,
                options: [
                  for (final (id, name) in SubtitleStyle.backgrounds)
                    SettingsOption(id, tr(name)),
                ],
                selected: subtitleLook.background,
                onPick: prefs.setSubtitleBackground),
            SettingsChoice(
                id: 'subtitle_colour',
                icon: Icons.format_color_text,
                title: tr('Subtitle colour'),
                help: styleHelp,
                options: [
                  for (final (id, name) in SubtitleStyle.colours)
                    SettingsOption(id, tr(name)),
                ],
                selected: subtitleLook.colour,
                onPick: prefs.setSubtitleColour),
            SettingsChoice(
                id: 'subtitle_font',
                icon: Icons.font_download_outlined,
                title: tr('Subtitle font'),
                help: styleHelp,
                options: [
                  for (final (id, name) in SubtitleStyle.fonts)
                    SettingsOption(id, tr(name)),
                ],
                selected: subtitleLook.font,
                onPick: prefs.setSubtitleFont),
            SettingsAction(
                id: 'audio_delay',
                icon: Icons.av_timer,
                title: tr('Audio delay'),
                value: AudioDelay.label(prefs.audioDelayMs),
                help: tr(
                    'For sound that is ahead of or behind the picture. Also in the player: Audio sync.'),
                run: showAudioDelayAdjuster),
            // Apple TV: mpv's tvOS audio output can't pass a bitstream
            // through (dev-notes/apple-tv-parity-plan.md point 4); 5.1 goes
            // out as multichannel PCM.
            if (!isAppleTv)
              SettingsToggle(
                  id: 'audio_passthrough',
                  icon: Icons.surround_sound_outlined,
                  title: tr('Surround passthrough (Dolby Atmos)'),
                  help: tr(
                      'Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.'),
                  value: prefs.audioPassthrough,
                  onChanged: prefs.setAudioPassthrough),
          ]),
        // iPhone / iPad / Apple TV on iOS / tvOS 18+ with AetherEngine in the
        // build (PlayerEngine, dev-notes/aether-engine.md).
        if ((isAppleTv || isIosTarget) && PlayerEngine.aetherAvailable)
          SettingsSection(title: tr('Video player'), [
            SettingsChoice(
                id: 'player_engine',
                icon: Icons.movie_filter_outlined,
                title: tr('Video player'),
                help: tr(
                    "Automatic: full screen goes on with mpv, on the preview's own stream, and uses AetherEngine (through Apple's own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can't open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie."),
                options: [
                  SettingsOption('auto', tr('Automatic')),
                  const SettingsOption('aether', 'AetherEngine'),
                  const SettingsOption('mpv', 'mpv'),
                ],
                selected: prefs.playerEngine.id,
                onPick: (id) =>
                    prefs.setPlayerEngine(PlayerEngineChoice.parse(id))),
          ]),
        // Android (DisplayMatch) and Apple TV (AppleTvDisplayMatch, frame
        // rate only); a computer follows its monitor.
        if (Platform.isAndroid || isAppleTv)
          SettingsSection(
              title:
                  isAppleTv ? tr('Frame rate') : tr('Frame rate & resolution'),
              [
                SettingsToggle(
                    id: 'match_frame_rate',
                    icon: Icons.slow_motion_video,
                    title: tr('Match frame rate'),
                    help: isAppleTv
                        ? tr(
                            'Switches the TV to the video\'s frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV\'s Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don\'t switch again.')
                        : tr(
                            'Switches the TV to the video\'s frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don\'t switch again. Leaving the app gives the TV its own setting back.'),
                    value: prefs.matchFrameRate,
                    onChanged: prefs.setMatchFrameRate),
                if (prefs.matchFrameRate)
                  SettingsToggle(
                      id: 'match_50_60',
                      icon: Icons.swap_vert,
                      title: tr('Only switch between 50 and 60 Hz'),
                      help: tr(
                          'Films at 24 frames per second keep the current rate, so fewer switches.'),
                      value: prefs.match5060Only,
                      onChanged: prefs.setMatch5060Only),
                // tvOS has no resolution matching: the Apple TV scales.
                if (!isAppleTv)
                  SettingsToggle(
                      id: 'match_resolution',
                      icon: Icons.hd_outlined,
                      title: tr('Match resolution'),
                      help: tr(
                          'Switches the TV to the video\'s resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.'),
                      value: prefs.matchResolution,
                      onChanged: prefs.setMatchResolution),
              ]),
        if (player)
          SettingsSection(title: tr('TV Shows'), [
            SettingsChoice(
                id: 'up_next',
                icon: Icons.queue_play_next,
                title: tr('Play the next episode'),
                help: tr(
                    'On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.'),
                options: [
                  SettingsOption('early', tr('30 seconds before the end')),
                  SettingsOption('end', tr('When the episode ends')),
                  SettingsOption('off', tr('Never')),
                ],
                selected: _storage.getUpNextMode(),
                onPick: (v) => _save(() => _storage.setUpNextMode(v))),
            SettingsToggle(
                id: 'skip_intro',
                icon: Icons.skip_next_outlined,
                title: tr('Skip intro and credits button'),
                help: tr(
                    'On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show\'s IMDb id, season and episode number, nothing else.'),
                value: _storage.getSkipSegments(),
                onChanged: (v) => _save(() => _storage.setSkipSegments(v))),
          ]),
        if (player)
          SettingsSection(title: tr('Live TV'), [
            SettingsChoice(
                id: 'live_buffer',
                icon: Icons.network_check,
                title: tr('Live buffer'),
                help: tr(
                    '{size}. Live channels store this much before playing, so short dropouts from the server don\'t show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.',
                    {'size': tr(liveBufferName(_storage.getLiveBufferMs()))}),
                options: [
                  for (final (ms, label) in liveBufferChoices())
                    SettingsOption('$ms', tr(label)),
                ],
                selected: '${_storage.getLiveBufferMs()}',
                onPick: (v) => _save(() async {
                      final ms = int.parse(v);
                      await _storage.setLiveBufferMs(ms);
                      await VodBuffering.setLiveBufferDefault(ms);
                    })),
            // The Android player (vendored ExoPlayer's Timeshift) and the
            // media_kit one (mpv's cache on disk, DesktopTimeshift).
            if (Platform.isAndroid || usesMediaKit)
              SettingsChoice(
                  id: 'live_rewind',
                  icon: Icons.history,
                  title: tr('Pause & rewind live TV'),
                  help: Platform.isAndroid
                      ? tr(
                          'Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don\'t have it. Applies from the next channel.')
                      : tr(
                          'Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.',
                          {'gb': '${copyLimitGb()}'}),
                  options: [
                    for (final m in LiveTimeshift.choices)
                      SettingsOption('$m',
                          m == 0 ? tr('Off') : tr('{m} min', {'m': '$m'})),
                  ],
                  selected: '${_storage.getLiveRewindMinutes()}',
                  onPick: (v) => _save(() async {
                        final m = int.parse(v);
                        await _storage.setLiveRewindMinutes(m);
                        LiveTimeshift.minutes = m;
                      })),
            // Reddit, 2026-12-11: the channel went on playing on Home and
            // Sports Trak. On by default (owner, 2026-10-20).
            if (!prefs.homeHidden || !prefs.sportsTabHidden)
              SettingsToggle(
                  id: 'keep_live_on_pages',
                  icon: Icons.play_circle_outline,
                  title: tr('Keep playing on Home and Sports Trak'),
                  help: tr(
                      'A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.',
                      {'tab': AppConstants.sportsTabName}),
                  value: prefs.keepLiveOnPages,
                  onChanged: prefs.setKeepLiveOnPages),
            SettingsToggle(
                id: 'panel_keep_open',
                icon: Icons.view_sidebar_outlined,
                title: tr('Keep the side panel open'),
                help: tr(
                    'Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.'),
                value: prefs.panelKeepOpen,
                onChanged: prefs.setPanelKeepOpen),
            SettingsToggle(
                id: 'panel_zap_on_move',
                icon: Icons.swap_vert,
                title: tr('Switch channels while moving in the side panel'),
                help: tr(
                    'The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.'),
                value: prefs.panelZapOnMove,
                onChanged: prefs.setPanelZapOnMove),
            SettingsToggle(
                id: 'catchup_keep_playing',
                icon: Icons.history_toggle_off,
                title: tr('Keep playing after the programme'),
                help: tr(
                    "Off: catch-up pauses when the programme you picked ends, so the next one doesn't start on its own; press Play to carry on. On: it keeps going like the channel did."),
                value: _storage.getCatchupKeepPlaying(),
                onChanged: (v) =>
                    _save(() => _storage.setCatchupKeepPlaying(v))),
            // Critical (#suggestions "Track connections", 2026-12-02);
            // owner: "behind a toggle in playback - call it: connection
            // check". Off: nothing is asked (ConnectionCheck.pick).
            SettingsToggle(
                id: 'connection_check',
                icon: Icons.lan_outlined,
                title: tr('Connection check'),
                help: tr(
                    'Before a live channel opens, VesperTV asks your provider how many of the account\'s connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.'),
                value: _storage.getConnectionCheck(),
                onChanged: (v) => _save(() => _storage.setConnectionCheck(v))),
            // HVACMike (onn 4K Pro): leaving with Home kept the provider's
            // connection for minutes. Owner, 2026-12-12: behind a switch,
            // off (warm returns stay as quick as before).
            // Apple TV: at once (tvOS suspends the app: AppleTvComeback).
            // Not iPhone / iPad: a live channel plays on in the background
            // there (its sound), so the connection is in use.
            if (Platform.isAndroid || isAppleTv)
              SettingsToggle(
                  id: 'free_connection_away',
                  icon: Icons.link_off,
                  title: tr('Free the connection when you leave'),
                  help: isAppleTv
                      ? tr(
                          'With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.')
                      : tr(
                          'With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.'),
                  value: _storage.getFreeConnectionAway(),
                  onChanged: (v) =>
                      _save(() => _storage.setFreeConnectionAway(v))),
          ]),
        SettingsSection(title: tr('Movies & TV Shows'), [
          if (archive != null)
            SettingsToggle(
                id: 'hub_largest_file',
                icon: Icons.sd_storage_outlined,
                title: tr('Automatically play the largest file'),
                help: tr(
                    'Use the largest known file size when starting a title. Resume keeps your selected stream.'),
                value: archive.autoPlayLargest,
                onChanged: archive.setAutoPlayLargest),
          if (archive != null)
            SettingsToggle(
                id: 'hub_iptv_sources',
                icon: Icons.live_tv_outlined,
                title: tr('IPTV copies in Sources'),
                help: tr(
                    'When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.'),
                value: archive.iptvSources,
                onChanged: archive.setIptvSources),
          // Vesper Home (KC900/vesper-home#9; owner, 2026-12-18): a
          // vespertv://title link from another app, when both Media Hub and
          // the playlists have the title (TitleLinkOpens). Title links reach
          // Android only (Apple TV's AppDelegate takes launcher links alone).
          if (archive != null && Platform.isAndroid)
            SettingsChoice(
                id: 'title_link_opens',
                icon: Icons.open_in_browser,
                title: tr('Titles opened from other apps'),
                help: tr(
                    'When another app (a launcher such as Vesper Home) opens a movie or show that both Media Hub and your playlists have: ask each time, or open its Media Hub page or its playlist page right away. A title only one of them has opens there.'),
                options: [
                  SettingsOption(TitleLinkOpens.ask.name, tr('Ask each time')),
                  SettingsOption(TitleLinkOpens.hub.name, tr('Media Hub')),
                  SettingsOption(
                      TitleLinkOpens.playlists.name, tr('My playlists')),
                ],
                selected: TitleLinkOpens.of(_storage.getTitleLinkOpens()).name,
                onPick: (v) =>
                    _saveViewer(() => _storage.setTitleLinkOpens(v))),
          // The Android player only (vendored ExoPlayer's ReadAhead).
          if (Platform.isAndroid) ...fasterDownloads(),
          SettingsLink(
              id: 'stream_badges',
              floating: true,
              icon: Icons.local_offer_outlined,
              title: tr('Stream badges'),
              subtitle:
                  tr('Picture badges on Media Hub sources (4K, HDR, Atmos…)'),
              page: (_) => const StreamBadgesScreen()),
          SettingsToggle(
              id: 'auto_trailers',
              icon: Icons.movie_outlined,
              title: tr('Automatic trailers'),
              help: [
                tr('Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.'),
                if (!kAppStoreBinary && Platform.isAndroid)
                  tr("On Fire TV sticks, a trailer that needs YouTube's own player plays full screen."),
              ].join(' '),
              value: prefs.autoTrailers,
              onChanged: prefs.setAutoTrailers),
          if (YouTubeStreams.supported)
            SettingsToggle(
                id: 'card_trailers',
                icon: Icons.slideshow_outlined,
                title: tr('Trailers on Media Hub cards'),
                help: tr(
                    "Resting on a title in Media Hub's rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide)."),
                value: prefs.cardTrailers,
                onChanged: prefs.setCardTrailers),
        ]),
      ],
    );
  }

  /// Player app + Open in the external player automatically
  /// (ExternalPlayer, device-only). Open in external player in the hold
  /// menus and the player's tile work whatever the automatic choice is.
  List<SettingsItem> _externalPlayer() {
    final mode = ExternalPlayerMode.fromName(_storage.getExternalPlayerMode());
    final chosen = _storage.externalPlayerAppChosen();
    final saved = _storage.getExternalPlayerApp();
    final listed = ExternalPlayer.instance.apps;
    final apps = listed ?? const <ExternalPlayerApp>[];
    final savedLabel = _storage.getExternalPlayerAppLabel() ?? saved ?? '';
    return [
      SettingsChoice(
          id: 'external_player_app',
          icon: Icons.apps,
          title: tr('Player app'),
          help: [
            tr('The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android\'s list. Once one is chosen, the player\'s options row has an External player button.'),
            // VLC hands back nothing: VesperTV reads its place from VLC's
            // playback service, which needs VLC's storage access.
            if (chosen && saved == ExternalPlayer.vlcPackage)
              tr('VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC\'s Settings > Audio.'),
          ].join(' '),
          // Never set: nothing ticked, "Not set" beside the row; it works
          // as Ask each time.
          valueText: chosen ? null : tr('Not set'),
          options: [
            SettingsOption('', tr('Ask each time')),
            for (final app in apps) SettingsOption(app.package, app.label),
            // Picked before: not installed any more (dimmed), or the list
            // is still loading.
            if (saved != null && !apps.any((a) => a.package == saved))
              SettingsOption(saved, savedLabel, dimmed: listed != null),
          ],
          selected: chosen ? saved ?? '' : _notChosen,
          onPick: (v) => _save(() => _storage.setExternalPlayerApp(v,
              label: apps.where((a) => a.package == v).firstOrNull?.label ??
                  (v == saved ? savedLabel : null)))),
      SettingsChoice(
          id: 'external_player',
          icon: Icons.open_in_new,
          title: tr('Open in the external player automatically'),
          help: tr(
              'Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player\'s External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV\'s player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV\'s own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don\'t work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.'),
          options: [
            SettingsOption(ExternalPlayerMode.off.name, tr('Off')),
            SettingsOption(ExternalPlayerMode.live.name, tr('Live TV')),
            SettingsOption(
                ExternalPlayerMode.vod.name, tr('Movies & episodes')),
            SettingsOption(ExternalPlayerMode.all.name, tr('Everything')),
          ],
          selected: mode.name,
          onPick: (v) => _save(() => _storage.setExternalPlayerMode(v))),
    ];
  }

  /// Player app's value while never set (no option has it).
  static const _notChosen = '-';

  // ----------------------------------------------------------------- sports

  SettingsCategory _sports(AppPreferences prefs) {
    final playlists = _storage.getPlaylists()
      ..sort((a, b) => a.sortOrderFor('tv').compareTo(b.sortOrderFor('tv')));
    final countries = _storage.getSportsPreferredCountries();
    final preferred = _storage.getSportsPreferredPlaylist();
    // On for this profile (a playlist another profile keeps is off here).
    final off = _storage.getPlaylistsOff();
    // Another profile's own playlist isn't offered (step 5).
    final viewer = _storage.getActiveViewerId();
    bool on(PlaylistProfile p) =>
        p.enabled &&
        !off.contains(p.id) &&
        (p.owner == null || p.owner == viewer);
    final preferredGone =
        preferred != null && !playlists.any((p) => p.id == preferred && on(p));
    return SettingsCategory(
      id: 'sports',
      icon: Icons.sports,
      title: AppConstants.sportsTabName,
      description: tr('Channel preferences and settings for {tab}.',
          {'tab': AppConstants.sportsTabName}),
      sections: [
        SettingsSection([
          SettingsToggle(
              id: 'sports_on',
              icon: Icons.sports_outlined,
              title: AppConstants.sportsTabName,
              help: tr(
                  "Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player's game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs."),
              value: !prefs.sportsOff,
              onChanged: (v) => prefs.setSportsOff(!v)),
        ]),
        if (!prefs.sportsOff) ...[
          SettingsSection([
            SettingsToggle(
                id: 'sports_mode',
                icon: Icons.sports,
                title: tr('Sports Mode'),
                help: tr(
                    'Make Sports Trak your home, with your top five leagues at the side.'),
                value: prefs.sportsMode,
                onChanged: _setSportsMode),
          ]),
          SettingsSection(title: tr('Games'), [
            SettingsChoice(
                id: 'sports_layout',
                icon: Icons.view_list,
                title: tr('Games layout'),
                help: tr(
                    'Guide lists the day\'s games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.'),
                options: [
                  SettingsOption('cards', tr('Cards'),
                      subtitle: tr('Game cards in rows')),
                  SettingsOption('guide', tr('Guide'),
                      subtitle: tr('A TV guide-style list, one game per row')),
                ],
                selected: _storage.getSportsLayout(),
                onPick: (v) => _saveViewer(() => _storage.setSportsLayout(v))),
            SettingsChoice(
                id: 'sports_card_size',
                icon: Icons.photo_size_select_large,
                title: tr('Game card size'),
                help: tr(
                    'Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.',
                    {
                      'tab': AppConstants.sportsTabName
                    }),
                options: [
                  SettingsOption('large', tr('Large'),
                      subtitle: tr(
                          'The original size, for watching from across the room')),
                  SettingsOption('medium', tr('Medium'),
                      subtitle: tr('Smaller cards, more games on screen')),
                  SettingsOption('small', tr('Small'),
                      subtitle: tr(
                          'The most games on screen, for sitting close to the TV')),
                ],
                selected: _storage.getSportsCardSize(),
                onPick: (v) =>
                    _saveViewer(() => _storage.setSportsCardSize(v))),
            SettingsToggle(
                id: 'sports_hide_empty',
                icon: Icons.filter_list,
                title: tr('Hide leagues with no games'),
                help: tr(
                    'Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.'),
                value: _storage.getSportsHideEmptyLeagues(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setSportsHideEmptyLeagues(v))),
            SettingsToggle(
                id: 'sports_open_favourite',
                icon: Icons.star_outline,
                title: tr('Open on my favourite league'),
                help: tr(
                    'Off: Sports Trak opens on All leagues. Your favourite league keeps its star.'),
                value: _storage.getSportsOpenFavourite(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setSportsOpenFavourite(v))),
            // App Store rules: no gambling content.
            if (!appStoreBuild)
              SettingsToggle(
                  id: 'sports_odds',
                  icon: Icons.trending_up,
                  title: tr('Show betting odds'),
                  help: tr(
                      'Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.',
                      {
                        'app': AppConstants.appName
                      }),
                  value: _storage.getSportsShowOdds(),
                  onChanged: (v) =>
                      _saveViewer(() => _storage.setSportsShowOdds(v))),
          ]),
          SettingsSection(title: tr('Channels'), [
            SettingsLink(
                id: 'sports_countries',
                floating: true,
                icon: Icons.flag_outlined,
                title: tr('Preferred channel countries'),
                subtitle: tr(
                    'Prefer local channels while keeping other matches available'),
                help: tr(
                    'Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.'),
                value: countries.isEmpty ? null : countries.join(', '),
                page: (_) => const SportsCountrySettingsScreen()),
            SettingsChoice(
                id: 'sports_playlist',
                icon: Icons.playlist_play,
                title: tr('Preferred playlist'),
                help: preferredGone
                    ? tr(
                        'Your preferred playlist is unavailable or disabled. Other matching playlists will be used.')
                    : tr(
                        'Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.'),
                options: [
                  SettingsOption('', tr('No playlist preference')),
                  // A disabled playlist can't be picked; the saved one still
                  // shows (dimmed) so the viewer sees why it is not used.
                  for (final p in playlists)
                    if (on(p) || p.id == preferred)
                      SettingsOption(p.id, p.name,
                          subtitle: on(p) ? null : tr('Disabled'),
                          dimmed: !on(p)),
                ],
                valueText: preferredGone
                    ? playlists
                        .where((p) => p.id == preferred)
                        .map((p) => '${p.name} · ${tr('Disabled')}')
                        .firstOrNull
                    : null,
                selected: preferred ?? '',
                onPick: (v) => _saveViewer(() =>
                    _storage.setSportsPreferredPlaylist(v.isEmpty ? null : v))),
            SettingsToggle(
                id: 'sports_quality',
                icon: Icons.high_quality_outlined,
                title: tr('Prefer highest quality'),
                help: tr('Prefer higher-quality channels among game matches'),
                value: _storage.getSportsPreferQuality(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setSportsPreferQuality(v))),
            SettingsToggle(
                id: 'sports_hidden_groups',
                icon: Icons.visibility_off_outlined,
                title: tr('Find games in hidden groups'),
                help: tr(
                    'Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.'),
                value: _storage.getSportsSearchHiddenGroups(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setSportsSearchHiddenGroups(v))),
            SettingsToggle(
                id: 'sports_redzone',
                icon: Icons.sports_football,
                title: tr('NFL RedZone button'),
                help: tr(
                    'The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.'),
                value: !_storage.getSportsHideRedZone(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setSportsHideRedZone(!v))),
          ]),
          // ESPN refuses most VPN servers (Reddit vpnify, Discord NordVPN,
          // 2026-12-03): the Sports helper add-on fetches the scores outside
          // the VPN for Sports Trak alone (SportsHelper).
          if (SportsHelper.supported)
            SettingsSection(title: tr('Scores with a VPN'), [
              SettingsAction(
                  id: 'sports_helper',
                  icon: Icons.vpn_lock_outlined,
                  title: SportsHelper.installed
                      ? tr('VPN helper installed')
                      : tr('Add the VPN helper'),
                  help: tr(
                      "ESPN, where Sports Trak gets its scores, and V-Musik's song lookups refuse most VPN servers. The free VesperTV VPN helper is a small separate app: leave it out of your VPN (split tunneling) and those requests skip the VPN, while VesperTV, your channels and your music stay in it. It only does that, only for VesperTV."),
                  value: SportsHelper.installed
                      ? tr('Leave it out of your VPN')
                      : null,
                  run: (context) async {
                    if (await SportsHelper.refresh() &&
                        SportsHelper.installedForMusic) {
                      _tell(tr(
                          'The VPN helper is installed. In your VPN app, leave VesperTV VPN helper out of the VPN (split tunneling).'));
                      return;
                    }
                    final message =
                        addonInstallMessage(await SportsHelper.install());
                    if (message != null && context.mounted) _tell(message);
                  }),
            ]),
          SettingsSection(title: tr('Goals alert'), [
            if (defaultTargetPlatform == TargetPlatform.android &&
                prefs.isTelevision)
              SettingsCustom(
                  id: 'goal_overlay_probe',
                  builder: (_) => const GoalOverlayProbeSettings()),
            SettingsToggle(
                id: 'goals_alert',
                icon: Icons.sports_score,
                title: tr('Goals alert'),
                help: tr(
                    'Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.'),
                value: prefs.goalsAlert,
                onChanged: prefs.setGoalsAlert),
            SettingsChoice(
                id: 'goal_alert_delay',
                icon: Icons.timer_outlined,
                title: tr('Goals alert delay'),
                help: tr(
                    'Wait before showing a goal, so the popup doesn\'t come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.'),
                options: [
                  SettingsOption('0', tr('No delay')),
                  for (final s in const [15, 30, 60])
                    SettingsOption('$s', tr('{n} seconds', {'n': '$s'})),
                ],
                selected: '${_storage.getGoalAlertDelay()}',
                onPick: (v) => _saveViewer(
                    () => _storage.setGoalAlertDelay(int.tryParse(v) ?? 0))),
            SettingsToggle(
                id: 'transparent_popups',
                icon: Icons.blur_on,
                title: tr('Transparent popups'),
                help: tr(
                    'Reminders and goal alerts lose their background and outline, keeping only the logo and text.'),
                value: prefs.transparentPopups,
                onChanged: prefs.setTransparentPopups),
            SettingsAction(
                id: 'test_popup',
                icon: Icons.visibility_outlined,
                title: tr('Show a test popup'),
                help: tr('A sample goal alert for 8 seconds.'),
                run: (_) async => GoalsAlertOverlay.previewRequests.value++),
            SettingsToggle(
                id: 'sports_auto_play',
                icon: Icons.play_circle_outline,
                title: tr('Watch game button'),
                help: tr(
                    'When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.',
                    {
                      'app': AppConstants.appName
                    }),
                value: _storage.getSportsAutoPlay(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setSportsAutoPlay(v))),
          ]),
          SettingsSection(title: tr('Phone notifications'), [
            SettingsToggle(
                id: 'phone_reminders',
                icon: Icons.notifications_outlined,
                title: tr('Game reminders'),
                help: tr(
                    'Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.'),
                value: _storage.getPhoneGameReminders(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setPhoneGameReminders(v))),
            SettingsToggle(
                id: 'phone_goals',
                icon: Icons.notifications_active_outlined,
                title: tr('Goal alerts'),
                help: tr(
                    'Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.'),
                value: _storage.getPhoneGoalAlerts(),
                onChanged: (v) =>
                    _saveViewer(() => _storage.setPhoneGoalAlerts(v))),
          ]),
        ],
      ],
    );
  }

  /// Sports Mode changes the home: stop what plays and go back to the root
  /// (was SportsModeToggle).
  Future<void> _setSportsMode(bool value) async {
    final prefs = _prefs;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await context.read<PlaybackService>().stop();
      if (usesMediaKit) DesktopMiniPlayer.instance.clear();
      await prefs.setSportsMode(value);
      if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
    } catch (_) {
      messenger?.showSnackBar(SnackBar(
          content: Text(tr('Could not change Sports Mode. Try again.'))));
    }
  }

  // --------------------------------------------------------------- profiles

  SettingsCategory _profiles(AppPreferences prefs) {
    final full = _storage.getResumeLastChannelAtStartup();
    final guide = !full && _storage.getResumeLastChannelInGuide();
    return SettingsCategory(
      id: 'profiles',
      icon: Icons.people_outline,
      title: tr('Profiles & startup'),
      description: tr('Who is watching, and what happens when the app opens.'),
      sections: [
        SettingsSection([
          SettingsLink(
              id: 'profiles',
              floating: true,
              icon: Icons.people_outline,
              title: tr('Profiles'),
              subtitle:
                  tr('Separate favorites, history & hidden groups per viewer'),
              page: (_) => const ProfilesScreen()),
          SettingsToggle(
              id: 'launch_with_profiles',
              icon: Icons.how_to_reg_outlined,
              title: tr('Launch with profiles selector'),
              help: tr(
                  'Choose a profile after the splash, before the app opens. Applies from the next start.'),
              value: prefs.launchWithProfiles,
              onChanged: prefs.setLaunchWithProfiles),
          SettingsChoice(
              id: 'profile_relock',
              icon: Icons.lock_clock_outlined,
              title: tr('Lock profiles again'),
              // Groups opened with the PIN follow the same clock.
              help:
                  '${tr('For profiles with Lock with PIN on: how long VesperTV can be left before it shows "Who is watching?" again.')} ${tr('Groups opened with the PIN lock again at the same time.')}',
              options: [
                SettingsOption('0', tr('Every time VesperTV is left')),
                SettingsOption('1', tr('After 1 minute')),
                for (final m in const [5, 15, 30])
                  SettingsOption('$m', tr('After {n} minutes', {'n': '$m'})),
                SettingsOption('60', tr('After 1 hour')),
              ],
              selected: '${prefs.profileRelockMinutes}',
              onPick: (v) => prefs.setProfileRelockMinutes(int.parse(v))),
        ]),
        SettingsSection(title: tr('Startup'), [
          SettingsChoice(
              id: 'start_section',
              icon: Icons.login,
              title: tr('Open on'),
              help: tr(
                  '{section}. Where the app opens after starting. With "Resume last channel in full screen" on, the channel then plays in the background instead.',
                  {
                    'section': prefs.startSection == 'music'
                        ? 'V-Musik'
                        : tr(AppPreferences.startSections
                            .firstWhere((s) => s.$1 == prefs.startSection,
                                orElse: () =>
                                    AppPreferences.startSections.first)
                            .$2)
                  }),
              options: [
                for (final (id, label) in prefs.availableStartSections)
                  id == 'music'
                      // A name, not translated; this device only (never
                      // synced), like every Open on choice.
                      ? SettingsOption(id, label,
                          subtitle: tr(
                              'No channel plays at start: music and live TV never play together.'))
                      : SettingsOption(id, tr(label)),
              ],
              selected: prefs.startSection,
              onPick: prefs.setStartSection),
          // One choice instead of two switches that turned each other off.
          SettingsChoice(
              id: 'resume_last_channel',
              icon: Icons.restore,
              title: tr('Resume last channel'),
              help: isDesktop
                  ? tr('What plays after the splash.')
                  : tr(
                      'What plays after the splash. Off: nothing plays at startup (a "Hold > to resume" reminder instead).'),
              options: [
                SettingsOption('full', tr('Full screen'),
                    subtitle: tr(
                        'Opens the last live channel full screen after the splash.')),
                SettingsOption('guide', tr('With the guide open'),
                    subtitle: tr(
                        'Plays the last live channel in the small preview, with the channel list.')),
                SettingsOption('off', tr('Off')),
              ],
              selected: full
                  ? 'full'
                  : guide
                      ? 'guide'
                      : 'off',
              onPick: (v) => _save(() async {
                    await _storage.setResumeLastChannelAtStartup(v == 'full');
                    await _storage.setResumeLastChannelInGuide(v == 'guide');
                  })),
          // Discord, 2026-11-27: open on Live TV after a restart / sleep.
          if (AutoStart.supported && prefs.isTelevision)
            SettingsChoice(
                id: 'auto_start',
                icon: Icons.power_settings_new,
                title: tr('Open by itself'),
                help: tr(
                    'Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.',
                    {'app': AppConstants.appName}),
                options: [
                  SettingsOption(AutoStart.off, tr('Off')),
                  SettingsOption(AutoStart.boot, tr('When the box starts'),
                      subtitle: tr('After a restart or a power cut.')),
                  SettingsOption(
                      AutoStart.wake, tr('When the box starts or wakes up'),
                      subtitle: tr(
                          'Waking up needs the free remote buttons add-on.')),
                ],
                selected: prefs.autoStart,
                onPick: _pickAutoStart),
          SettingsToggle(
              id: 'fast_startup',
              icon: Icons.bolt,
              title: tr('Fast startup'),
              help: tr(
                  'Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.'),
              value: prefs.fastStartup,
              onChanged: prefs.setFastStartup),
          // Android and Apple TV: a computer always asks, an iPhone never
          // exits. Apple TV: the first Menu shows a hint, a second one leaves
          // (owner, 2026-11-28; off by default: App Review expects one Menu).
          if (Platform.isAndroid || isAppleTv)
            SettingsToggle(
                id: 'ask_before_exit',
                icon: Icons.exit_to_app,
                title: tr('Ask before exiting'),
                help: isAppleTv
                    ? tr(
                        "Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn't close the app.")
                    : tr(
                        "Back on the first screen asks before leaving, so one Back too many doesn't close the app."),
                value: prefs.askBeforeExit,
                onChanged: prefs.setAskBeforeExit),
          SettingsToggle(
              id: 'background_sync',
              icon: Icons.sync,
              title: tr('Update in the background'),
              help: tr(
                  'When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.'),
              value: prefs.backgroundSync,
              onChanged: prefs.setBackgroundSync),
          if (ContentUpdates.switchShown)
            SettingsToggle(
                id: 'content_updates',
                icon: Icons.update,
                // Computers, iPhone, Apple TV: no update with the app
                // closed, only while it stays on screen unused.
                title: ContentUpdates.supported
                    ? tr('Update while VesperTV is closed')
                    : tr('Update while VesperTV is not in use'),
                help: ContentUpdates.supported
                    ? tr(
                        'The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.')
                    : tr(
                        'While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.'),
                value: prefs.contentUpdates,
                onChanged: prefs.setContentUpdates),
        ]),
      ],
    );
  }

  /// Open by itself as Settings picks it (the setup walkthrough's remote
  /// page): saved, then what this box still needs for it.
  Future<void> pickAutoStart(String choice) => _pickAutoStart(choice);

  /// Open by itself: saves the choice, then says what this box still needs
  /// for it (the add-on, or Android's Display over other apps), if anything.
  Future<void> _pickAutoStart(String choice) async {
    await _prefs.setAutoStart(choice);
    if (choice == AutoStart.off) return;
    final box = await RemoteKeys.status();
    final device = await AutoStart.status();
    final need = AutoStart.need(
        choice: choice,
        addon: box == null
            ? null
            : (
                installed: box.installed,
                connected: box.connected,
                version: box.version,
              ),
        device: device);
    if (!context.mounted) return;
    const app = AppConstants.appName;
    if (need == null) {
      _tell(choice == AutoStart.wake
          ? tr('Done: {app} opens by itself when the box starts or wakes up.',
              {'app': app})
          : tr('Done: {app} opens by itself when the box starts.',
              {'app': app}));
      return;
    }
    await _explainAutoStart(need);
  }

  void _tell(String text) => ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(text)));

  Future<void> _explainAutoStart(AutoStartNeed need) async {
    const app = AppConstants.appName;
    const name = '$app remote buttons';
    final (title, text, action) = switch (need) {
      AutoStartNeed.installAddon => (
          tr('Waking up needs the add-on'),
          tr('Android doesn\'t tell a sleeping app that the box woke up. The free "{name}" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android\'s Accessibility settings.',
              {'name': name, 'app': app}),
          tr('Install the add-on'),
        ),
      AutoStartNeed.updateAddon => (
          tr('Update the add-on'),
          tr('This needs the newest "{name}" add-on: it opens {app} when the box wakes up or starts.',
              {'name': name, 'app': app}),
          tr('Update the add-on'),
        ),
      AutoStartNeed.turnOnAddon => (
          tr('Turn on the add-on'),
          tr('Turn on "{name}" in Android\'s Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.',
              {'name': name}),
          tr('Open Remote buttons'),
        ),
      AutoStartNeed.allowOverlay => (
          tr('Allow Display over other apps'),
          tr('To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.',
              {'app': app}),
          tr('Open the setting'),
        ),
      AutoStartNeed.overlayHidden => (
          tr('One more step'),
          tr('This box hides Android\'s Display over other apps page. The free "{name}" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.',
              {'name': name, 'app': app}),
          tr('Open Remote buttons'),
        ),
    };
    final go = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('Later')),
          ),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
    switch (need) {
      case AutoStartNeed.installAddon || AutoStartNeed.updateAddon:
        final message = addonInstallMessage(await RemoteKeys.installAddon());
        if (message != null && context.mounted) _tell(message);
      case AutoStartNeed.turnOnAddon || AutoStartNeed.overlayHidden:
        await openSettingsPage<void>(
            context, (_) => const RemoteButtonsScreen());
      case AutoStartNeed.allowOverlay:
        if (!await AutoStart.openOverlaySettings() && context.mounted) {
          _tell(tr(
              'This box hides Android\'s Display over other apps page. The free "{name}" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.',
              {'name': name, 'app': app}));
        }
    }
  }

  // ------------------------------------------------------------- recordings

  /// Apple TV / iPhone: no recording or downloads, only the network folder
  /// to watch what another device (an Android box) saved there.
  SettingsCategory _networkFolderOnly() {
    final s = RecordingService.instance.settings;
    return SettingsCategory(
      id: 'recordings',
      icon: Icons.lan_outlined,
      title: tr('Network folder'),
      description: tr(
          'Watch what another device records or downloads to a shared folder'),
      sections: [
        SettingsSection([
          SettingsLink(
              id: 'network_folder',
              floating: true,
              icon: Icons.lan_outlined,
              title: s.network == null
                  ? tr('Set up a network folder')
                  : tr('Network folder settings'),
              subtitle: tr('A shared folder on a computer or NAS (SMB)'),
              value: s.network?.display,
              page: (_) => const NetworkFolderScreen()),
        ]),
      ],
    );
  }

  SettingsCategory _recordings() {
    final recording = RecordingService.supported;
    final s = RecordingService.instance.settings;
    return SettingsCategory(
      id: 'recordings',
      icon: recording
          ? Icons.fiber_smart_record_outlined
          : Icons.download_outlined,
      title: recording ? tr('Recordings & downloads') : tr('Downloads'),
      description: recording
          ? tr('Margins, space and where recordings are saved')
          : tr('Speed, space and where downloads are saved'),
      sections: [
        if (recording)
          SettingsSection(title: tr('Recordings'), [
            _minutes(
                'record_before',
                Icons.first_page,
                tr('Start early'),
                tr('Before a show\'s or game\'s scheduled start'),
                const [0, 2, 5, 10, 15],
                s.minutesBefore,
                (v) => s.copyWith(minutesBefore: v)),
            _minutes(
                'record_after',
                Icons.last_page,
                tr('Keep recording'),
                tr('After a show\'s or game\'s scheduled end, for overtime and late programmes. Ends sooner when another recording needs the connection.'),
                const [0, 5, 15, 30, 45, 60, 90],
                s.minutesAfter,
                (v) => s.copyWith(minutesAfter: v)),
          ]),
        SettingsSection(title: recording ? tr('Downloads') : null, [
          SettingsChoice(
              id: 'download_speed',
              icon: Icons.speed,
              title: tr('Speed limit'),
              help: tr('Always slower while you watch something.'),
              options: [
                for (final speed in RecordingSettings.downloadSpeeds)
                  SettingsOption(speed, downloadSpeedLabel(speed),
                      subtitle: switch (speed) {
                        'watch' => tr(
                            'About the video\'s own bitrate: to the provider it looks like someone watching. The safest choice.'),
                        'none' => tr(
                            'As fast as the source sends. Some providers don\'t allow this.'),
                        _ => tr('At most this speed.'),
                      }),
              ],
              selected: s.downloadSpeed,
              onPick: (v) => _saveRecording(s.copyWith(downloadSpeed: v))),
          SettingsChoice(
              id: 'download_start',
              icon: Icons.nightlight_round,
              title: tr('Suggested start'),
              help: tr(
                  'What Download offers first: overnight, while nobody watches'),
              options: [
                for (final at in const [0, 60, 120, 180, 240, 300, 1320, 1380])
                  SettingsOption(
                      '$at',
                      TimeFormat.hm
                          .format(DateTime(2000, 1, 1, at ~/ 60, at % 60))),
              ],
              selected: '${s.downloadAt}',
              onPick: (v) =>
                  _saveRecording(s.copyWith(downloadAt: int.parse(v)))),
        ]),
        SettingsSection(title: tr('Storage'), [
          SettingsChoice(
              id: 'recording_space',
              icon: Icons.storage,
              title: recording
                  ? tr('Space for recordings')
                  : tr('Space for downloads'),
              help: recording
                  ? tr(
                      '{used} used. Recording stops when this is full or the storage has less than 1 GB left.',
                      {
                          'used': _gb(RecordingService.instance.usedBytes)
                        })
                  : tr(
                      '{used} used. Downloads stop when this is full or the drive has less than 1 GB left.',
                      {'used': _gb(RecordingService.instance.usedBytes)}),
              options: [
                for (final gb in const [5, 10, 20, 50, 100, 200])
                  SettingsOption('$gb', '$gb GB'),
              ],
              selected: '${s.capGb}',
              onPick: (v) => _saveRecording(s.copyWith(capGb: int.parse(v)))),
          if (volumes.isNotEmpty)
            SettingsChoice(
                id: 'recording_folder',
                icon: Icons.folder_outlined,
                title: recording
                    ? tr('Save recordings and downloads to')
                    : tr('Save downloads to'),
                help: recording && volumes.where((v) => !v.network).length < 2
                    ? tr(
                        'Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.')
                    : null,
                options: [
                  for (final v in volumes)
                    SettingsOption(
                        v.path,
                        v.network
                            ? tr('Network folder')
                            : v.removable
                                ? tr('USB drive / SD card')
                                : recording
                                    ? tr('This device')
                                    : tr('This computer'),
                        subtitle: v.network
                            ? s.network?.display
                            : v.free < 0
                                ? null
                                : tr('{free} free of {total}', {
                                    'free': _gb(v.free),
                                    'total': _gb(v.total)
                                  })),
                ],
                selected:
                    (volumes.where((v) => v.path == s.folder).firstOrNull ??
                            volumes.where((v) => !v.network).firstOrNull ??
                            volumes.first)
                        .path,
                onPick: (v) => _saveRecording(s.copyWith(folder: v))),
          SettingsLink(
              id: 'network_folder',
              floating: true,
              icon: Icons.lan_outlined,
              title: s.network == null
                  ? tr('Set up a network folder')
                  : tr('Network folder settings'),
              subtitle: tr('A shared folder on a computer or NAS (SMB)'),
              value: s.network?.display,
              page: (_) => const NetworkFolderScreen()),
        ]),
      ],
    );
  }

  SettingsChoice _minutes(
          String id,
          IconData icon,
          String title,
          String help,
          List<int> options,
          int current,
          RecordingSettings Function(int) apply) =>
      SettingsChoice(
          id: id,
          icon: icon,
          title: title,
          help: help,
          options: [
            for (final m in options)
              SettingsOption('$m', tr('{min} min', {'min': m})),
          ],
          selected: '$current',
          onPick: (v) => _saveRecording(apply(int.parse(v))));

  Future<void> _saveRecording(RecordingSettings s) =>
      _save(() => RecordingService.instance.updateSettings(s));

  static String _gb(int bytes) =>
      '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';

  // ------------------------------------------------------------------ vesper

  SettingsCategory _vesper() => SettingsCategory(
        id: 'vesper',
        icon: Icons.auto_awesome,
        title: 'Vesper AI',
        description: tr(
            'Talk to VesperTV with your remote\'s microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.'),
        sections: [
          SettingsSection([
            SettingsAction(
                id: 'vesper_talk',
                icon: Icons.auto_awesome,
                title: tr('Talk to Vesper now'),
                subtitle: tr('Opens the Vesper panel'),
                run: (_) async => VesperAi.instance.openPanel()),
            SettingsAction(
                id: 'vesper_phone',
                icon: Icons.smartphone,
                title: tr('Talk from my phone'),
                subtitle: tr('A QR code for your phone: type or speak there'),
                run: (c) async => showPhoneMicSheet(c)),
            SettingsToggle(
                id: 'vesper_shortcut',
                icon: Icons.mic_none,
                title: tr('Vesper shortcut'),
                help: tr(
                    'A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).'),
                value: _prefs.vesperShortcut,
                onChanged: (v) => _save(() => _prefs.setVesperShortcut(v))),
            if (Platform.isAndroid)
              SettingsToggle(
                  id: 'vesper_voice_button',
                  icon: Icons.settings_voice_outlined,
                  title: tr('Remote voice button opens Vesper'),
                  help: tr(
                      "The microphone / search button of your remote, while VesperTV is open. Off: it opens the device's own assistant."),
                  value: _storage.getAiVoiceButton(),
                  onChanged: (v) => _save(() => _storage.setAiVoiceButton(v))),
            SettingsToggle(
                id: 'vesper_speak',
                icon: Icons.volume_up_outlined,
                title: tr('Read replies aloud'),
                value: _storage.getAiSpeakReplies(),
                onChanged: (v) => _save(() => _storage.setAiSpeakReplies(v))),
            // The rest (your own AI's key, AI apps, teaching the remote's
            // button) is a page: text fields, a connector address, tests.
            SettingsLink(
                id: 'vesper_ai',
                icon: Icons.tune,
                title: 'Vesper AI',
                subtitle: tr('Voice, your own AI, AI apps'),
                page: (_) => const VesperAiSettingsScreen()),
          ]),
        ],
      );

  /// The Recordings tab (Android; Apple TV: the Tuliprox server's), else
  /// Windows' Downloads.
  static bool get _recordingsTab =>
      RecordingService.supported || RecordingService.serverRecordingsOnly;

  // -------------------------------------------------------------------- sync

  /// Sync, its own category (owner, 2026-12-17: "intuitive for someone that
  /// doesn't really know what they're doing"). Off: one question and I have a
  /// code; on: the status (OK = Sync now), Add a device, This device,
  /// Devices, Advanced. The first row is `sync` either way (search, links).
  SettingsCategory _sync() {
    final sync = context.watch<CloudSyncService?>();
    final viewers = context.watch<ViewerProfileService?>();
    final on = sync?.status == SyncStatus.on;
    final status = sync == null ? null : syncStatusText(sync);
    return SettingsCategory(
      id: 'sync',
      icon: Icons.sync,
      title: tr('Sync'),
      description: tr(
          'Keep your playlists, favourites, settings and where you stopped the same on every device. No account needed.'),
      // Box 1348 (owner: "Left being the settings tab and right the new
      // layout"): the Sync page itself is the pane. The rows below are for
      // Settings search only.
      page: (context, {entry, help}) => SyncScreen(entry: entry, help: help),
      sections: [
        SettingsSection([
          if (on) ...[
            if (sync!.restartNeeded)
              SettingsAction(
                  id: 'sync_restart',
                  icon: Icons.restart_alt,
                  title: tr('Restart now'),
                  subtitle: tr(
                      'Your playlists and sources from your other devices are ready. Restart VesperTV to load them.'),
                  run: (_) => restartApp()),
            SettingsAction(
                id: 'sync',
                icon: Icons.sync,
                title: status!.title,
                subtitle: status.detail,
                help: tr('Press OK to sync now.'),
                run: syncNowFromSettings),
            SettingsAction(
                id: 'sync_add',
                icon: Icons.add_to_queue,
                title: tr('Add a device'),
                subtitle:
                    tr('Show a code to type or scan on the other device.'),
                run: openSyncAddDevice),
            if (syncThisDeviceOffered(sync, viewers))
              SettingsLink(
                  id: 'sync_this_device',
                  icon: Icons.tune,
                  title: tr('This device'),
                  subtitle:
                      tr('What this device syncs and which profiles it shows.'),
                  page: (_) => const SyncScreen()),
            if (viewers != null)
              SettingsLink(
                  id: 'sync_profiles',
                  icon: Icons.people_alt_outlined,
                  title: tr('Profiles'),
                  subtitle: tr(
                      'Each person\'s favourites, history and look, and the devices they use.'),
                  page: (_) => const SyncScreen(tab: SyncTab.profiles)),
            // Owner, 2026-12-18: the Sync page's tabs (Playlist Manager's
            // look); each row opens its tab.
            SettingsLink(
                id: 'sync_devices',
                icon: Icons.devices_other,
                title: tr('Devices'),
                subtitle: tr(
                    'Every device on this sync. Remove one you no longer use.'),
                page: (_) => const SyncScreen(tab: SyncTab.devices)),
            SettingsLink(
                id: 'sync_advanced',
                icon: Icons.settings_outlined,
                title: tr('Advanced'),
                subtitle: tr(
                    'Where the sync is stored, the recovery code, reset and stop.'),
                page: (_) => const SyncScreen(tab: SyncTab.advanced)),
          ] else ...[
            // Refused for the device limit: make room first.
            if (sync?.canListDevices ?? false)
              SettingsLink(
                  id: 'sync_devices',
                  icon: Icons.devices_other,
                  title: tr('Devices'),
                  subtitle: tr('Remove one to make room for this device.'),
                  page: (_) => syncDevicesPage()),
            SettingsLink(
                id: 'sync',
                icon: Icons.people_outline,
                title: tr('Who uses VesperTV on this device?'),
                subtitle:
                    status?.detail == null || sync?.status == SyncStatus.off
                        ? tr('Answer one question to start syncing.')
                        : status!.detail,
                help: status?.detail,
                page: (_) => const SyncScreen()),
            SettingsLink(
                id: 'sync_join',
                icon: Icons.input,
                title: tr('I have a code from another device'),
                subtitle:
                    tr('Another device already syncs: join it with its code.'),
                page: (_) => syncJoinPage()),
            SettingsAction(
                id: 'sync_how',
                icon: Icons.slideshow_outlined,
                title: tr('New to sync? See how it works'),
                subtitle: tr('Five short slides, for someone new to sync.'),
                run: openSyncHowItWorks),
            if (viewers != null) _addProfileRow(),
          ],
        ]),
      ],
    );
  }

  SettingsLink _addProfileRow() => SettingsLink(
      id: 'sync_add_profile',
      icon: Icons.person_add_alt,
      title: tr('Add a profile from another home'),
      subtitle: tr('Someone shared their profile with this TV: type its code.'),
      page: (_) => syncAddProfilePage());

  // ----------------------------------------------------------------- devices

  SettingsCategory _devices() => SettingsCategory(
        id: 'devices',
        icon: Icons.devices,
        title: tr('Backup & devices'),
        description: _prefs.isTelevision
            ? tr(
                'Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.')
            : tr(
                'Move your whole setup to another device, keep a backup of it, and update VesperTV.'),
        sections: [
          SettingsSection([
            SettingsLink(
                id: 'transfer',
                icon: Icons.devices,
                title: tr('Transfer to another device'),
                subtitle: tr('Copy all of your data to another device'),
                page: (_) => const TransferScreen()),
            if (BackupService.supported)
              SettingsLink(
                  id: 'backup',
                  icon: Icons.settings_backup_restore,
                  title: tr('Backup & restore'),
                  subtitle: tr('Save everything to a file on this device'),
                  page: (_) => const BackupScreen()),
            // Discord (EyePeeTeeVee, an old TCL Fire TV): "Are there any
            // settings to keep it less than 1GB". Every platform.
            SettingsLink(
                id: 'storage',
                icon: Icons.sd_storage_outlined,
                title: tr('Storage'),
                subtitle: tr('What VesperTV keeps on this device, and room to free'),
                page: (_) => const StorageScreen()),
            // App Store rules: Apple installs the updates.
            if (!appStoreBuild)
              SettingsLink(
                  id: 'updates',
                  floating: true,
                  icon: Icons.system_update_outlined,
                  title: tr('Check for Updates'),
                  subtitle: tr('Download and install the latest release'),
                  page: (_) => const CheckUpdatesScreen()),
            // Discord suggestion, 2026-12-04: "a change log page within
            // settings". Same rule: App Store builds don't read GitHub.
            if (!appStoreBuild)
              SettingsLink(
                  id: 'release_notes',
                  icon: Icons.article_outlined,
                  title: tr('Release notes'),
                  subtitle: tr('What changed in each version'),
                  page: (_) => const ReleaseNotesScreen()),
          ]),
          if (PlayOnTv.canReceive) _playOnTv(),
          // A phone: Vesper Remote drives VesperTV on a TV on the Wi-Fi.
          if (VesperRemoteScreen.available)
            SettingsSection(title: 'Vesper Remote', [
              SettingsLink(
                  id: 'vesper_remote',
                  icon: Icons.settings_remote_outlined,
                  title: 'Vesper Remote',
                  subtitle: tr('Drive VesperTV on your TV from this phone'),
                  page: (_) => const VesperRemoteScreen()),
            ]),
          // A TV box: a QR code for the remote's page on a phone, no app
          // needed (Vesper Remote on the web).
          if (WebRemoteQrScreen.available)
            SettingsSection(title: 'Vesper Remote', [
              SettingsLink(
                  id: 'vesper_remote_web',
                  floating: true,
                  icon: Icons.settings_remote_outlined,
                  title: 'Vesper Remote',
                  subtitle: tr(
                      'Your phone as the remote: scan a code, no app needed'),
                  page: (_) => const WebRemoteQrScreen()),
            ]),
          if (_prefs.isTelevision) _remote(),
        ],
      );

  /// Play on TV (2026-12-07): phones send what to play to this TV / computer
  /// while VesperTV is open here (services/play_on_tv/).
  SettingsSection _playOnTv() {
    final play = PlayOnTv.instance;
    final allowed = play.allowed;
    return SettingsSection(title: tr('Play on TV'), [
      SettingsToggle(
          id: 'play_on_tv',
          icon: Icons.cast,
          title: tr('Play on TV'),
          subtitle: tr('Phones can send what to play here'),
          help: Platform.isWindows
              ? '${tr('A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.')} '
                  '${tr('Windows may ask the first time: allow VesperTV on private networks.')}'
              : tr(
                  'A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.'),
          value: play.enabled,
          onChanged: (v) async {
            await play.setEnabled(v);
            refresh();
          }),
      if (allowed.isNotEmpty)
        SettingsAction(
            id: 'play_on_tv_forget',
            icon: Icons.phonelink_erase,
            title: tr('Forget allowed phones'),
            subtitle: tr('Each phone asks again next time'),
            value: '${allowed.length}',
            run: (c) async {
              await play.forgetAllowed();
              refresh();
            }),
    ]);
  }

  /// A TV box's remote (owner, 2026-11-11: a remote is a device): its spare
  /// buttons and the full-screen player's arrows ([RemoteButtons]).
  SettingsSection _remote() {
    final buttons = RemoteButtons.instance;
    final count = buttons.bindings.length;
    return SettingsSection(title: tr('Remote'), [
      // Apple TV: how eagerly a swipe on the Siri Remote moves the selection
      // (AppleTvRemote; this device only).
      if (isAppleTv)
        SettingsChoice(
            id: 'apple_tv_touch',
            icon: Icons.touch_app_outlined,
            title: tr('Touch surface'),
            help: tr(
                'How lightly a swipe on the Siri Remote moves the selection. This device only.'),
            options: [
              SettingsOption(AppleTvRemote.low, tr('Less sensitive')),
              SettingsOption(AppleTvRemote.normal, tr('Normal'),
                  subtitle: tr('Default')),
              SettingsOption(AppleTvRemote.high, tr('Very sensitive')),
            ],
            selected: AppleTvRemote.levelOf(_storage.getAppleTvTouch()),
            onPick: (v) async {
              AppleTvRemote.apply(v);
              await _storage.setAppleTvTouch(v);
              refresh();
            }),
      // Apple TV: the Siri Remote has no spare buttons to learn (Menu, TV
      // and Siri belong to the system); its player arrows below work.
      if (!isAppleTv)
        SettingsLink(
            id: 'remote_buttons',
            floating: true,
            icon: Icons.settings_remote_outlined,
            title: tr('Remote buttons'),
            subtitle: tr('Give spare buttons a job'),
            help: tr(
                'Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.'),
            value: count == 0 ? null : '$count',
            page: (_) => const RemoteButtonsScreen()),
      for (final arrow in PlayerArrow.values) ...[
        SettingsChoice(
            id: 'player_arrow_${arrow.name}',
            icon: switch (arrow) {
              PlayerArrow.left => Icons.arrow_back,
              PlayerArrow.right => Icons.arrow_forward,
              PlayerArrow.up => Icons.arrow_upward,
              PlayerArrow.down => Icons.arrow_downward,
            },
            title: tr(switch (arrow) {
              PlayerArrow.left => 'Left in the player',
              PlayerArrow.right => 'Right in the player',
              PlayerArrow.up => 'Up in the player',
              PlayerArrow.down => 'Down in the player',
            }),
            help: tr(
                'In the full-screen player on a live channel, with nothing on screen.'),
            options: [
              for (final (id, _) in PlayerArrow.actions)
                if (PlayerArrow.offered(id))
                  SettingsOption(id, playerArrowLabel(id),
                      subtitle:
                          id == arrow.defaultAction ? tr('Default') : null),
            ],
            selected: buttons.arrowAction(arrow),
            onPick: (v) => _saveViewer(() => buttons.setArrow(arrow, v))),
        // Owner, 2026-11-21: Left = guide, hold Left = side drawer.
        SettingsChoice(
            id: 'player_arrow_${arrow.holdKey}',
            icon: Icons.touch_app_outlined,
            title: tr(switch (arrow) {
              PlayerArrow.left => 'Hold Left in the player',
              PlayerArrow.right => 'Hold Right in the player',
              PlayerArrow.up => 'Hold Up in the player',
              PlayerArrow.down => 'Hold Down in the player',
            }),
            help: tr(
                'Held about half a second. With one set, the normal press waits until you let go.'),
            options: [
              SettingsOption(arrow.defaultHoldAction,
                  playerArrowLabel(arrow.defaultHoldAction),
                  subtitle: tr('Default')),
              for (final (id, _) in PlayerArrow.actions)
                if (id != arrow.defaultHoldAction && PlayerArrow.offered(id))
                  SettingsOption(id, playerArrowLabel(id)),
            ],
            selected: buttons.arrowHold(arrow),
            onPick: (v) => _saveViewer(() => buttons.setArrowHold(arrow, v))),
      ],
      if (buttons.isCustomised)
        SettingsAction(
            id: 'remote_reset',
            icon: Icons.restart_alt,
            title: tr('Reset remote buttons'),
            subtitle: tr('Forget every button and put the arrows back'),
            run: (c) async {
              final ok = await showDialog<bool>(
                context: c,
                builder: (dialogContext) => AlertDialog(
                  title: Text(tr('Reset remote buttons')),
                  content: Text(tr(
                      "Forget every button you set and put the player's arrows back as they were?")),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: Text(tr('Reset')),
                    ),
                    TextButton(
                      autofocus: true,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(tr('Cancel')),
                    ),
                  ],
                ),
              );
              if (ok == true) await _saveViewer(buttons.reset);
            }),
    ]);
  }

  // -------------------------------------------------------------------- help

  SettingsCategory _help() => SettingsCategory(
        id: 'help',
        icon: Icons.help_outline,
        title: tr('Help'),
        description: tr('Tips, support and how to reach us.'),
        sections: [
          SettingsSection([
            // App Store builds on iPhone / iPad / Apple TV: what this Apple
            // Account has, and the page to subscribe / restore / manage.
            if (AppPurchase.required)
              SettingsLink(
                  id: 'subscription',
                  icon: Icons.workspace_premium_outlined,
                  title: tr('VesperTV subscription'),
                  subtitle:
                      statusText(context, AppPurchase.instance.entitlement),
                  page: (_) => const PaywallScreen()),
            // App Store rules: a TV-box remote guide naming other platforms.
            if (!appStoreBuild)
              SettingsLink(
                  id: 'remote_tips',
                  floating: true,
                  icon: Icons.settings_remote_outlined,
                  title: tr('Remote tips'),
                  subtitle: tr('Every hold menu and shortcut, on your phone'),
                  page: (_) => const RemoteTipsScreen()),
            // B2B: only the panel's own community link (none = no row).
            if (!appStoreBuild &&
                (!B2BPanel.instance.configured ||
                    B2BPanel.instance.link('community') != null))
              SettingsLink(
                  id: 'discord',
                  floating: true,
                  icon: Icons.forum_outlined,
                  title: B2BPanel.instance.configured
                      ? 'Community'
                      : tr('Discord'),
                  subtitle: B2BPanel.instance.configured
                      ? 'Join us for news and help'
                      : tr('Direct support through Discord'),
                  page: (_) => const CommunityScreen()),
            SettingsLink(
                id: 'send_log',
                floating: true,
                icon: Icons.bug_report_outlined,
                title: tr('Send log'),
                subtitle: B2BPanel.instance.configured
                    ? 'Send the app\'s log to your service'
                    : tr('Send the app\'s log to the developer'),
                page: (_) => const SendLogScreen()),
            // Owner, 2026-12-09: a family member helps from their own box or
            // phone (dev-notes/remote-assist.md). Presses can only be
            // injected on Android for now. One row, 2026-12-10 (owner, 1260:
            // "one setting with a drop down"): Get help (this device shows
            // a code) or Help someone (the helper's side, every platform).
            // Where this device can't be helped, only Help someone exists
            // and the row opens it directly.
            if (AssistHost.supported)
              SettingsChoice(
                  id: 'remote_assist',
                  icon: Icons.support_agent,
                  title: tr('Remote assistance'),
                  subtitle:
                      tr('Get help, or help someone from your phone or TV'),
                  help: tr(
                      'Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.').replaceAll('pair.vespertv.app', kPairRelayHost),
                  options: [
                    SettingsOption('get_help', tr('Get help'),
                        subtitle: tr(
                            'Shows a code for someone you trust to type in')),
                    SettingsOption('help_someone', tr('Help someone'),
                        subtitle: tr(
                            'See their VesperTV and press its buttons for them')),
                  ],
                  // A menu to open things from: nothing is "the current one".
                  selected: '',
                  onPick: (value) {
                    final getHelp = value == 'get_help';
                    openSettingsPage<void>(
                        context,
                        (_) => getHelp
                            ? const RemoteAssistScreen()
                            : const AssistHelperScreen(),
                        floating: getHelp);
                  })
            else
              SettingsLink(
                  id: 'remote_assist',
                  icon: Icons.support_agent,
                  title: tr('Remote assistance'),
                  subtitle:
                      tr('See their VesperTV and press its buttons for them'),
                  // Searching "Help someone" finds the row.
                  keywords: tr('Help someone'),
                  help: tr(
                      'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.'),
                  page: (_) => const AssistHelperScreen()),
            // Owner, 2026-11-30: how much internet the app is getting.
            SettingsLink(
                id: 'speed_test',
                floating: true,
                icon: Icons.speed,
                title: tr('Speed test'),
                subtitle: tr('How fast your internet and your provider are'),
                help: tr(
                    'Tests this device\'s internet, then your provider on one of your live channels. Whatever is playing stops during the test.'),
                page: (_) => const SpeedTestScreen()),
            // App Store rules: donations only through Apple's in-app
            // purchase, never a link out.
            // B2B: the panel's own support link (none = no row).
            if (!appStoreBuild &&
                (!B2BPanel.instance.configured ||
                    B2BPanel.instance.link('support') != null))
              SettingsLink(
                  id: 'support',
                  floating: true,
                  icon: B2BPanel.instance.configured
                      ? Icons.support_agent
                      : Icons.favorite_outline,
                  title: B2BPanel.instance.configured
                      ? 'Contact us'
                      : tr('Support VesperTV'),
                  subtitle: B2BPanel.instance.configured
                      ? 'Help with your service'
                      : tr('How you can help'),
                  help: B2BPanel.instance.configured
                      ? 'Scan the code to reach us.'
                      : tr(
                          'VesperTV is free, with no ads. See how you can help keep it running.'),
                  page: (_) => const SupportScreen()),
            // Owner, 2026-12-11: the first-setup walkthrough, again from
            // its first page (dev-notes/walkthrough.md).
            SettingsAction(
                id: 'setup_walkthrough',
                icon: Icons.assistant_navigation,
                title: tr('Setup walkthrough'),
                subtitle:
                    tr('Playlist, groups, the look and more, step by step'),
                run: WalkthroughScreen.rerunFrom),
            // Owner, 2026-12-18: this device back to a fresh install
            // (services/app_reset.dart). Never on a kids profile; the page
            // asks the household PIN and refuses during Remote assistance.
            if (!(context.watch<ViewerProfileService?>()?.isActiveRestricted ??
                false))
              SettingsAction(
                  id: 'reset_app',
                  icon: Icons.restart_alt,
                  title: tr('Reset VesperTV'),
                  subtitle:
                      tr('Erase this device and start like a fresh install'),
                  help: tr(
                      'Your backups and your other devices on the sync stay.'),
                  run: openAppReset),
          ]),
        ],
      );

  // ---------------------------------------------------------------- advanced

  SettingsCategory _advanced(AppPreferences prefs) => SettingsCategory(
        id: 'advanced',
        icon: Icons.build_outlined,
        title: tr('Advanced'),
        description: tr(
            'Fixes for some devices and extra tools. Most people never need these.'),
        advanced: true,
        sections: [
          SettingsSection(title: tr('Device fixes'), [
            // r/VesperTV, 2026-12-10 (Hisense U8QG Google TV): the TV's keyboard
            // came up but never got the remote. Android TV boxes, Fire TV too
            // (chosen by hand there: no offer, see TvTextFieldGate). Apple TV
            // too since 2026-12-11 (owner: "I find the apple keyboard to be so
            // bad").
            if ((Platform.isAndroid && prefs.isTelevision) || isAppleTv)
              SettingsChoice(
                  id: 'tv_keyboard',
                  icon: Icons.keyboard_outlined,
                  title: tr('On-screen keyboard'),
                  help: isAppleTv
                      ? tr(
                          "The keyboard that comes up when you click a text field. Apple's full-screen keyboard is the default. VesperTV's keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone's keyboard notification. This device only.")
                      : tr(
                          "The keyboard that comes up when you press OK on a text field. VesperTV's keyboard: for a TV whose own keyboard doesn't move with the remote. This device only."),
                  options: [
                    SettingsOption('tv', tr('TV keyboard'),
                        subtitle: tr('Default')),
                    SettingsOption('vesper', tr("VesperTV's keyboard"),
                        // Fire TV gives apps no speech recognizer (its
                        // remote's microphone is Alexa's): no microphone key.
                        subtitle: isAppleTv
                            ? tr(
                                'Letters, numbers and symbols; no voice typing')
                            : DeviceDefaults.fingerprint.manufacturer
                                        .toLowerCase() ==
                                    'amazon'
                                ? tr(
                                    "Letters, numbers and symbols. Fire TV gives apps no voice typing: for the remote's microphone, keep the TV keyboard")
                                : tr(
                                    'Letters, numbers, symbols, and a microphone key where the box can type by voice')),
                  ],
                  selected: prefs.tvKeyboard ? 'vesper' : 'tv',
                  onPick: (v) {
                    prefs.setTvKeyboard(v == 'vesper');
                    refresh();
                  }),
            if (!usesMediaKit)
              SettingsToggle(
                  id: 'hide_video_behind_pages',
                  icon: Icons.picture_in_picture_alt,
                  title: tr('Hide the picture behind other pages'),
                  subtitle:
                      prefs.isAutomaticOn(DeviceDefaults.hideVideoOnSports)
                          ? tr('Automatic: on for this device.')
                          : null,
                  help: tr(
                      'A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device\'s software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.',
                      {'tab': AppConstants.sportsTabName}),
                  value: prefs.hideVideoOnSports,
                  onChanged: prefs.setHideVideoOnSports),
            if (Platform.isAndroid)
              SettingsToggle(
                  id: 'native_video_surface',
                  icon: Icons.layers_outlined,
                  title: tr('Native video surface (beta)'),
                  help: [
                    tr('Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.'),
                    // Live state, so testers can see it's really on
                    // (English: diagnostic text).
                    if (nativeStatus != null) 'Status: $nativeStatus',
                  ].join(' '),
                  value: prefs.nativeVideoSurface,
                  onChanged: (v) {
                    prefs.setNativeVideoSurface(v);
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
                        content: Text(tr(
                            'Close the app completely and open it again to apply this change.'))));
                  }),
            // The half-drawn frames on the Homatics (black lower part, a
            // jagged edge) while a channel plays in the guide or on Home:
            // the menus' own layer was blended by the graphics chip
            // (dumpsys: CLIENT composition) on top of drawing them.
            if (Platform.isAndroid && prefs.nativeVideoSurface)
              SettingsToggle(
                  id: 'ui_texture',
                  icon: Icons.texture,
                  title: tr('Draw the menus inside the app window'),
                  help: tr(
                      'On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.'),
                  value: _storage.getUiTexture(),
                  onChanged: (v) => _save(() async {
                        await _storage.setUiTexture(v);
                        if (!context.mounted) return;
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
                            content: Text(tr(
                                'Close the app completely and open it again to apply this change.'))));
                      })),
            if (isDesktop)
              SettingsToggle(
                  id: 'software_video',
                  icon: Icons.memory,
                  title: tr('Software video'),
                  help: tr(
                      'Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.'),
                  value: _storage.getDesktopSoftwareVideo(),
                  onChanged: (v) => _save(() async {
                        await _storage.setDesktopSoftwareVideo(v);
                        desktopSoftwareVideo = v;
                      })),
          ]),
          SettingsSection(title: tr('Info and tips'), [
            // Windows: a player bar button / the I key opens it
            // (DesktopDataPoolCard, mpv's numbers).
            SettingsToggle(
                id: 'data_pool',
                icon: Icons.analytics_outlined,
                title: tr('Data pool display'),
                subtitle: usesMediaKit
                    ? tr('Stream details from a button in the player bar')
                    : tr('Stream details when you press OK while watching'),
                help: usesMediaKit
                    ? tr(
                        'Adds a Data pool button to the player bar (or press I) that opens a card with the stream\'s details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.')
                    : tr(
                        'Press OK while a channel, movie or episode plays to open a card with the stream\'s details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.'),
                value: prefs.dataPool,
                onChanged: prefs.setDataPool),
            // Every Multiview shows the tip (DesktopMultiviewScreen too).
            SettingsToggle(
                id: 'multiview_tip',
                icon: Icons.grid_view,
                title: tr('Show the Multiview tip'),
                help: tr(
                    'The connections reminder shown when opening Multiview.'),
                value: !_storage.getMultiviewHideTips(),
                onChanged: (v) =>
                    _save(() => _storage.setMultiviewHideTips(!v))),
            if (!usesMediaKit)
              SettingsChoice(
                  id: 'multiview_frame_saver',
                  icon: Icons.speed,
                  title: tr('Multiview frame saver'),
                  help: tr(
                      'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.'),
                  options: [
                    SettingsOption('auto', tr('Auto')),
                    SettingsOption('always', tr('Always')),
                    SettingsOption('off', tr('Off')),
                  ],
                  selected: _storage.getMultiviewFrameSaver(),
                  onPick: (v) =>
                      _save(() => _storage.setMultiviewFrameSaver(v))),
            SettingsToggle(
                id: 'resume_pill',
                icon: Icons.touch_app_outlined,
                title: tr('Show the "Hold > to resume" reminder'),
                help: usesMediaKit
                    ? tr(
                        'The pill at the bottom while a channel plays in the background. Off: hidden.')
                    : tr(
                        'The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.'),
                value: _storage.getShowResumePill(),
                onChanged: (v) => _save(() async {
                      LiveResumeHint.pillEnabled.value = v;
                      await _storage.setShowResumePill(v);
                    })),
            // Only while the reminder is on (owner, 2026-12-11: "make it
            // smaller and add the option to move it. Middle bottom.
            // Bottom right").
            if (_storage.getShowResumePill())
              SettingsChoice(
                  id: 'resume_pill_place',
                  icon: Icons.open_with,
                  title: tr('Reminder position'),
                  help: tr('Where the resume reminder sits on the screen.'),
                  options: [
                    SettingsOption('middle', tr('Bottom middle')),
                    SettingsOption('right', tr('Bottom right')),
                    SettingsOption('left', tr('Bottom left')),
                  ],
                  selected: _storage.getResumePillPlace(),
                  onPick: (v) => _save(() async {
                        LiveResumeHint.pillPlace.value = v;
                        await _storage.setResumePillPlace(v);
                      })),
          ]),
          // Numbers kept on screen while a stream plays, like a game's
          // performance overlay (widgets/data_pool_overlay.dart).
          SettingsSection(title: tr('Data pool overlay'), [
            SettingsToggle(
                id: 'data_overlay',
                icon: Icons.speed,
                title: tr('Data pool overlay'),
                subtitle: tr('Download speed and stream numbers in a corner'),
                help: [
                  tr('Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.'),
                  tr('While it is on, the player has a Hide overlay / Show overlay button.'),
                ].join(' '),
                value: prefs.dataOverlay,
                onChanged: prefs.setDataOverlay),
            // The same lines on every Multiview screen (AMD, Discord
            // suggestion, 2026-12-06); also Multiview's Stream info button.
            SettingsToggle(
                id: 'data_overlay_multiview',
                icon: Icons.grid_view,
                title: tr('Stream info in Multiview'),
                help: tr(
                    "Every Multiview screen shows the lines ticked below for its own stream. Multiview's top bar and each screen's OK menu have a Stream info button that turns it on and off."),
                value: prefs.dataOverlayMultiview,
                onChanged: prefs.setDataOverlayMultiview),
            // The stream dashboard on a phone (owner, 2026-12-19): Android.
            if (StreamDashboard.supported)
              SettingsAction(
                  id: 'stream_dashboard',
                  icon: Icons.query_stats,
                  title: tr('Stream dashboard on your phone'),
                  subtitle: tr('Live charts of the stream playing here'),
                  help: tr(
                      'A QR code for a phone on the same Wi-Fi: live charts of the stream playing on this TV (download speed against what it needs, buffer, freezes, reconnects, source switches), the last 5, 15 or 60 minutes. The player\'s Stream info shows the same code.'),
                  run: showStreamDashboardDialog),
            if (prefs.dataOverlay || prefs.dataOverlayMultiview) ...[
              SettingsChoice(
                  id: 'data_overlay_corner',
                  icon: Icons.picture_in_picture_alt_outlined,
                  title: tr('Overlay corner'),
                  options: [
                    SettingsOption(DataOverlayOptions.topLeft, tr('Top left')),
                    SettingsOption(
                        DataOverlayOptions.topRight, tr('Top right')),
                    SettingsOption(
                        DataOverlayOptions.bottomLeft, tr('Bottom left')),
                    SettingsOption(
                        DataOverlayOptions.bottomRight, tr('Bottom right')),
                  ],
                  selected: prefs.dataOverlayCorner,
                  onPick: prefs.setDataOverlayCorner),
              SettingsChoice(
                  id: 'data_overlay_transparency',
                  icon: Icons.opacity,
                  title: tr('Overlay transparency'),
                  help: tr(
                      'How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.'),
                  options: [
                    for (final t in DataOverlayOptions.transparencies)
                      SettingsOption('$t', '$t %'),
                  ],
                  selected: '${prefs.dataOverlayTransparency}',
                  onPick: (v) => prefs.setDataOverlayTransparency(int.parse(v)),
                  onStep: (step) {
                    const all = DataOverlayOptions.transparencies;
                    final i = all.indexOf(prefs.dataOverlayTransparency);
                    prefs.setDataOverlayTransparency(
                        all[(i + step).clamp(0, all.length - 1)]);
                  }),
              SettingsChoice(
                  id: 'data_overlay_size',
                  icon: Icons.format_size,
                  title: tr('Overlay size'),
                  help: tr(
                      'How big the overlay\'s text is: 100 % is the usual size.'),
                  options: [
                    for (final s in DataOverlayOptions.sizes)
                      SettingsOption('$s', '$s %'),
                  ],
                  selected: '${prefs.dataOverlaySize}',
                  onPick: (v) => prefs.setDataOverlaySize(int.parse(v)),
                  onStep: (step) {
                    const all = DataOverlayOptions.sizes;
                    final i = all.indexOf(prefs.dataOverlaySize);
                    prefs.setDataOverlaySize(
                        all[(i + step).clamp(0, all.length - 1)]);
                  }),
              for (final (id, icon, title, subtitle) in [
                (
                  DataOverlayOptions.download,
                  Icons.download_outlined,
                  tr('Download speed'),
                  tr('How fast the provider sends it (last 5 s)'),
                ),
                (
                  DataOverlayOptions.need,
                  Icons.ssid_chart,
                  tr('Bitrate'),
                  tr('The bitrate the stream plays at'),
                ),
                (
                  DataOverlayOptions.data,
                  Icons.data_usage,
                  tr('Data used'),
                  tr('Downloaded since the stream started'),
                ),
                (
                  DataOverlayOptions.buffer,
                  Icons.hourglass_bottom,
                  tr('Buffered'),
                  tr('Seconds of video ready ahead'),
                ),
                // GitHub #32: both players count them.
                (
                  DataOverlayOptions.rebuffers,
                  Icons.hourglass_empty,
                  tr('Rebuffers'),
                  tr('Times the picture stopped to buffer on this channel, and for how long'),
                ),
                (
                  DataOverlayOptions.video,
                  Icons.high_quality_outlined,
                  tr('Video'),
                  tr('Resolution, frame rate and codec'),
                ),
                (
                  DataOverlayOptions.audio,
                  Icons.surround_sound_outlined,
                  tr('Audio'),
                  tr('Codec and channels'),
                ),
                (
                  DataOverlayOptions.dropped,
                  Icons.broken_image_outlined,
                  tr('Dropped frames'),
                  tr('Frames the device could not show in time'),
                ),
                // Android's player counts them; mpv doesn't say.
                if (!usesMediaKit)
                  (
                    DataOverlayOptions.reconnects,
                    Icons.sync_problem,
                    tr('Reconnects'),
                    tr('Dropped connections the player opened again'),
                  ),
              ])
                SettingsToggle(
                    id: 'data_overlay_$id',
                    icon: icon,
                    title: title,
                    subtitle: subtitle,
                    help: tr('A line of the Data pool overlay.'),
                    value: prefs.dataOverlayItems.contains(id),
                    onChanged: (v) => prefs.setDataOverlayItem(id, v)),
            ],
          ]),
          SettingsSection(title: tr('Keys and services'), [
            SettingsLink(
                id: 'tmdb',
                floating: true,
                icon: Icons.movie_filter_outlined,
                title: tr('TMDB (Release Dates)'),
                subtitle: tr('Optional key for sorting by real release date'),
                page: (_) => const TmdbSettingsScreen()),
            // App Store rules: no debrid keys (add-ons keep their own).
            if (!appStoreBuild)
              SettingsLink(
                  id: 'debrid',
                  floating: true,
                  icon: Icons.cloud_done_outlined,
                  title: tr('Debrid accounts'),
                  subtitle: tr(
                      'Only for the "Ready" tag. Add content in Media Hub sources'),
                  page: (_) => const DebridSettingsScreen()),
            SettingsLink(
                id: 'custom_posters',
                floating: true,
                icon: Icons.image_outlined,
                title: tr('Custom posters'),
                subtitle: tr('Media Hub posters from a poster service'),
                page: (_) => const ArchivePostersScreen()),
          ]),
          SettingsSection(title: tr('History'), [
            SettingsAction(
                id: 'clear_channel_history',
                icon: Icons.manage_search,
                title: tr('Clear search & channel history'),
                subtitle: tr('Recent searches and the live channel History'),
                run: _clearSearchAndChannelHistory),
            SettingsAction(
                id: 'clear_watch_history',
                icon: Icons.movie_outlined,
                title: tr('Clear Movies & TV Shows history'),
                subtitle: tr('Continue Watching and saved progress'),
                run: _clearMoviesAndShowsHistory),
          ]),
        ],
      );

  // ----------------------------------------------------------------- helpers

  Future<void> _save(Future<void> Function() write) async {
    await write();
    refresh();
  }

  /// A per-viewer setting: dropped if the viewer changed under the open
  /// Settings (the old pages kept the same guard).
  Future<void> _saveViewer(Future<void> Function() write) async {
    if (_storage.viewerGeneration != _viewer) return;
    await write();
    refresh();
  }

  /// Cancel is focused by default so a stray Select can't wipe anything.
  static Future<bool> _confirm(
      BuildContext context, String title, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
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
      ),
    );
    return ok == true;
  }

  static Future<void> _clearSearchAndChannelHistory(
      BuildContext context) async {
    if (!await _confirm(context, tr('Clear search & channel history?'),
        tr('Removes your recent searches and the History list of live channels.'))) {
      return;
    }
    if (!context.mounted) return;
    final playback = context.read<PlaybackService>();
    await context.read<AppPreferences>().storage.clearRecentSearches();
    await playback.clearRecentlyPlayed(live: true);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Search and channel history cleared.'))));
  }

  static Future<void> _clearMoviesAndShowsHistory(BuildContext context) async {
    if (!await _confirm(context, tr('Clear Movies & TV Shows history?'),
        tr('Removes Continue Watching and the saved progress of every movie and episode.'))) {
      return;
    }
    if (!context.mounted) return;
    await context.read<PlaybackService>().clearRecentlyPlayed(live: false);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Movies & TV Shows history cleared.'))));
  }
}
