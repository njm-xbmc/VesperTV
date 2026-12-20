part of 'vesper_tools.dart';

// `settings`: the TV's own settings for an AI (a chosen list it can read
// and change), clearing histories, and updating the guide now. Left out on
// purpose: Ask on the TV first, AI keys and apps, the PIN, profiles,
// playlists and the video troubleshooting switches. An AI app must never be
// able to turn its own confirmations off.

/// One setting the AI can read and change: a switch, or [choices], or a
/// number from [min] to [max].
class _AiSetting {
  const _AiSetting(
    this.key,
    this.section,
    this.label,
    this.about, {
    required this.read,
    required this.write,
    this.choices,
    this.min,
    this.max,
    this.unit = '',
    this.androidOnly = false,
    this.appleTv = false,
    this.phoneOnly = false,
    this.nextStart = false,
    this.shown,
    this.parse,
    this.kind,
    this.extra,
  });

  /// The `type` list / get give, when not one of the usual ones.
  final String? kind;

  /// More for list / get ([_contentTimeExtra]: each playlist's last update).
  final Map<String, Object?> Function(VesperToolbox box)? extra;

  final String key;
  final String section;

  /// Its title in Settings (English; translated in the TV's confirm).
  final String label;

  /// For the model: what it does.
  final String about;

  /// The values allowed, with their names in Settings.
  final List<(String, String)>? choices;
  final int? min;
  final int? max;
  final String unit;

  final bool androidOnly;

  /// An [androidOnly] setting Apple TV has too (its TV home or its player's
  /// Swift side does it; computers don't).
  final bool appleTv;

  /// Phones only (Android phone, iPhone: [FrostedTabBar.device]): never
  /// offered on a TV box, an Apple TV or a computer.
  final bool phoneOnly;

  /// Read once at launch: a change applies at the next app start.
  final bool nextStart;

  /// How the TV's confirm names [value], when the choice names alone
  /// can't (they take a number).
  final String Function(Object value)? shown;
  final Object Function(VesperToolbox box) read;
  final Future<void> Function(VesperToolbox box, Object value) write;

  /// A structured value (the tab layout): [raw] cleaned up into what
  /// [read] gives, so the two compare.
  final Object Function(Object? raw)? parse;

  bool get isSwitch => choices == null && min == null && parse == null;
}

_AiSetting _switch(
        String key,
        String section,
        String label,
        String about,
        bool Function(VesperToolbox box) read,
        FutureOr<void> Function(VesperToolbox box, bool on) write,
        {bool androidOnly = false,
        bool appleTv = false,
        bool phoneOnly = false,
        bool nextStart = false}) =>
    _AiSetting(key, section, label, about,
        read: read,
        write: (box, value) async => write(box, value as bool),
        androidOnly: androidOnly,
        appleTv: appleTv,
        phoneOnly: phoneOnly,
        nextStart: nextStart);

/// The poster look's step nearest [value] (an AI may ask for 95 %).
int _nearestStep(List<num> steps, int value) {
  var best = 0;
  for (var i = 1; i < steps.length; i++) {
    if ((steps[i] - value).abs() < (steps[best] - value).abs()) best = i;
  }
  return best;
}

/// Live buffer choices: (key, ms, name in Settings).
const _liveBuffers = [
  ('off', 0, 'Off'),
  ('gradual', -1, 'Gradual (starts fast, builds up)'),
  ('1.5s', 1500, 'Small (1.5 seconds)'),
  ('4s', 4000, '4 seconds'),
  ('8s', 8000, '8 seconds'),
  ('12s', 12000, '12 seconds'),
];

/// Colour themes: (key, palette id). The key is the name without accents.
const _themes = [
  ('platinum', 'minimal'),
  ('rose', 'red_blue'),
  ('neon_purple', 'purple_magenta'),
  ('neon_green', 'neon_green'),
  ('aqua', 'aqua'),
  ('red', 'red'),
  ('blue', 'blue'),
  ('graphite', 'graphite'),
  ('dark_gold', 'dark_gold'),
];

final List<_AiSetting> _aiSettings = [
  // ---- playback
  _switch(
      'skip_intro',
      'playback',
      'Skip intro',
      'Skip intro / recap / credits buttons on episodes.',
      (b) => b.storage.getSkipSegments(),
      (b, on) => b.storage.setSkipSegments(on)),
  _AiSetting('up_next', 'playback', 'Up Next',
      'When the next episode starts by itself.',
      choices: const [
        ('early', '30 seconds before the end'),
        ('end', 'When the episode ends'),
        ('off', 'Never'),
      ],
      read: (b) => b.storage.getUpNextMode(),
      write: (b, v) => b.storage.setUpNextMode(v as String)),
  _AiSetting(
      'live_buffer',
      'playback',
      'Live buffer',
      'Live video stored before playing: hides short server dropouts, but '
          'channels start later and play that much behind live.',
      choices: [
        for (final (key, ms, name) in _liveBuffers)
          if (ms >= 0 || !usesMediaKitTarget) (key, name)
      ],
      read: (b) => _liveBuffers
          .firstWhere((c) => c.$2 == b.storage.getLiveBufferMs(),
              orElse: () => _liveBuffers.first)
          .$1,
      write: (b, v) async {
        final ms = _liveBuffers.firstWhere((c) => c.$1 == v).$2;
        await b.storage.setLiveBufferMs(ms);
        await VodBuffering.setLiveBufferDefault(ms);
      }),
  _AiSetting('audio_delay', 'playback', 'Audio delay',
      'Audio sync: positive plays the sound later, negative sooner.',
      min: -5000,
      max: 5000,
      unit: ' ms',
      read: (b) => b.prefs.audioDelayMs,
      write: (b, v) async => b.prefs.setAudioDelayMs(v as int)),
  _switch(
      'audio_passthrough',
      'playback',
      'Surround passthrough (Dolby Atmos)',
      'Sends Dolby / DTS audio to the soundbar or receiver undecoded; the '
          'app volume no longer applies.',
      (b) => b.prefs.audioPassthrough,
      (b, on) => b.prefs.setAudioPassthrough(on)),
  _AiSetting(
      'subtitle_size', 'playback', 'Subtitle size', 'Subtitle text size.',
      choices: const [
        ('extra_small', 'Extra small'),
        ('small', 'Small'),
        ('normal', 'Normal'),
        ('large', 'Large'),
        ('extra_large', 'Extra large'),
      ],
      read: (b) => _subtitleSizeKey(b.prefs.subtitleScale),
      write: (b, v) async => b.prefs.setSubtitleScale(_subtitleScales[v]!)),
  _AiSetting(
      'subtitle_background',
      'playback',
      'Subtitle background',
      'Behind subtitles and captions: box (the black box), faded (a lighter '
          'box), outline (no box, edged letters), shadow (no box).',
      choices: [for (final c in SubtitleStyle.backgrounds) c],
      read: (b) => b.prefs.subtitleStyle.background,
      write: (b, v) async => b.prefs.setSubtitleBackground('$v')),
  _AiSetting('subtitle_colour', 'playback', 'Subtitle colour',
      'The colour of subtitles and captions.',
      choices: [for (final c in SubtitleStyle.colours) c],
      read: (b) => b.prefs.subtitleStyle.colour,
      write: (b, v) async => b.prefs.setSubtitleColour('$v')),
  _AiSetting('subtitle_font', 'playback', 'Subtitle font',
      'The font of subtitles and captions.',
      choices: [
        for (final (id, name) in SubtitleStyle.fonts)
          (id.isEmpty ? 'default' : id, name),
      ],
      read: (b) => b.prefs.subtitleStyle.font.isEmpty
          ? 'default'
          : b.prefs.subtitleStyle.font,
      write: (b, v) async =>
          b.prefs.setSubtitleFont(v == 'default' ? '' : '$v')),
  _AiSetting(
      'audio_language',
      'playback',
      'Preferred audio language',
      'Audio track picked first on movies and episodes (default = the '
          'source\'s own).',
      choices: [
        ('default', 'Source default'),
        for (final code in trackLanguages) (code, languageName(code)),
      ],
      read: (b) {
        final code = b.storage.getPreferredAudioLanguage();
        return code.isEmpty ? 'default' : code;
      },
      write: (b, v) =>
          b.storage.setPreferredAudioLanguage(v == 'default' ? '' : '$v')),
  _AiSetting('subtitle_language', 'playback', 'Preferred subtitle language',
      'Subtitles turned on by themselves in that language (off = none).',
      choices: [
        ('off', 'Off'),
        for (final code in trackLanguages) (code, languageName(code)),
      ],
      read: (b) => b.storage.getPreferredSubtitleLanguage(),
      write: (b, v) => b.storage.setPreferredSubtitleLanguage('$v')),
  _switch(
      'match_frame_rate',
      'playback',
      'Match frame rate',
      'Switches the TV to the video\'s frame rate.',
      (b) => b.prefs.matchFrameRate,
      (b, on) => b.prefs.setMatchFrameRate(on),
      androidOnly: true,
      appleTv: true),
  _switch(
      'match_50_60_only',
      'playback',
      'Only switch between 50 and 60 Hz',
      'With match_frame_rate: never 24 Hz.',
      (b) => b.prefs.match5060Only,
      (b, on) => b.prefs.setMatch5060Only(on),
      androidOnly: true,
      appleTv: true),
  _switch(
      'match_resolution',
      'playback',
      'Match resolution',
      'Switches the TV to the video\'s resolution.',
      (b) => b.prefs.matchResolution,
      (b, on) => b.prefs.setMatchResolution(on),
      androidOnly: true),
  _switch(
      'data_pool',
      'playback',
      'Data pool',
      'OK on a playing channel also shows the stream details card.',
      (b) => b.prefs.dataPool,
      (b, on) => b.prefs.setDataPool(on)),
  _switch(
      'fill_screen',
      'playback',
      'Fill screen',
      'The picture fills the screen (no black bars, edges cropped).',
      (b) => b.prefs.videoFill,
      (b, on) => b.prefs.setVideoFill(on)),
  _switch(
      'automatic_trailers',
      'playback',
      'Automatic trailers',
      'Movie and show pages play their trailer behind the details.',
      (b) => b.prefs.autoTrailers,
      (b, on) => b.prefs.setAutoTrailers(on)),
  _switch(
      'card_trailers',
      'playback',
      'Trailers on Media Hub cards',
      "Media Hub's focused card plays the title's trailer, with sound: rows, collections' pages, and Expand collection with Posters on Wide.",
      (b) => b.prefs.cardTrailers,
      (b, on) => b.prefs.setCardTrailers(on)),
  // Media Hub playback (per viewer): which stream a title starts with
  // (hubBestStream / archive_playback). Preferred source is left out: its
  // choices are the viewer's sources.
  _switch(
      'media_hub_largest_file',
      'playback',
      'Automatically play the largest file',
      'Media Hub: a title starts with its largest file among the streams '
          'with the preferred audio language (alone or among others). '
          'Resume keeps the stream picked before.',
      (b) => b.storage.getArchiveAutoLargest(),
      (b, on) => b.storage.setArchiveAutoLargest(on)),
  _switch(
      'media_hub_auto_play',
      'playback',
      'Auto-play preferred stream',
      'Media Hub: a title starts with the best stream (language, preferred '
          'source, highest quality within the limits) without asking; '
          'media_hub_largest_file wins when on. Both off = the TV lists the '
          'streams.',
      (b) => _hubPlayback(b).autoPlay,
      (b, on) => _setHubPlayback(b, autoPlay: on)),
  _AiSetting(
      'media_hub_language',
      'playback',
      'Media Hub audio language',
      'Media Hub: only streams whose label has this language (alone or '
          'among others; untagged counts as English); any = audio_language '
          'only ranks them.',
      choices: [
        ('any', 'Any language'),
        for (final code in const ['en', 'fr', 'es', 'de', 'it', 'pt'])
          (code, languageName(code)),
      ],
      read: (b) {
        final code = _hubPlayback(b).language;
        return code.isEmpty ? 'any' : code;
      },
      write: (b, v) => _setHubPlayback(b, language: v == 'any' ? '' : '$v')),
  _AiSetting('media_hub_max_quality', 'playback', 'Maximum quality',
      'Media Hub: streams above this are skipped when starting a title.',
      choices: const [
        ('any', 'Any quality'),
        ('720p', '720p'),
        ('1080p', '1080p'),
        ('4k', '4K'),
      ],
      read: (b) => switch (_hubPlayback(b).maxHeight) {
            720 => '720p',
            1080 => '1080p',
            2160 => '4k',
            _ => 'any',
          },
      write: (b, v) => _setHubPlayback(b,
          maxHeight: switch (v) {
            '720p' => 720,
            '1080p' => 1080,
            '4k' => 2160,
            _ => 0,
          })),
  _switch(
      'media_hub_prefer_sdr',
      'playback',
      'Prefer SDR',
      'Media Hub: HDR / Dolby Vision streams are skipped when starting a '
          'title.',
      (b) => _hubPlayback(b).avoidHdr,
      (b, on) => _setHubPlayback(b, avoidHdr: on)),
  // Vesper Home (KC900/vesper-home#9): a vespertv://title link (per
  // viewer, TitleLinkOpens). Title links reach Android only.
  _AiSetting(
      'title_link_opens',
      'playback',
      'Titles opened from other apps',
      'Where a movie or show another app opens (a vespertv://title link, '
          'e.g. the Vesper Home launcher) goes when both Media Hub and the '
          'playlists have it: ask on the TV each time, Media Hub\'s page or '
          'the playlist\'s page. A title only one of them has opens there.',
      choices: const [
        ('ask', 'Ask each time'),
        ('hub', 'Media Hub'),
        ('playlists', 'My playlists'),
      ],
      read: (b) => TitleLinkOpens.of(b.storage.getTitleLinkOpens()).name,
      write: (b, v) => b.storage.setTitleLinkOpens('$v'),
      androidOnly: true),
  _switch(
      'keep_live_on_pages',
      'playback',
      'Keep playing on Home and Sports Trak',
      'On (default) = a live channel playing in the guide goes on playing '
          'on Home (in its mini player) and in Sports Trak; off = it stops '
          'there and plays again back in the guide.',
      (b) => b.prefs.keepLiveOnPages,
      (b, on) => b.prefs.setKeepLiveOnPages(on)),
  _switch(
      'panel_keep_open',
      'playback',
      'Keep the side panel open',
      'Left in the full-screen live player opens the side panel (Last '
          'channels, My Teams, Live now); on = it stays open after a pick '
          '(Back closes it).',
      (b) => b.prefs.panelKeepOpen,
      (b, on) => b.prefs.setPanelKeepOpen(on)),
  _switch(
      'panel_zap_on_move',
      'playback',
      'Switch channels while moving in the side panel',
      'The channel changes when the side panel\'s highlight stops on it, '
          'without OK (the panel stays open).',
      (b) => b.prefs.panelZapOnMove,
      (b, on) => b.prefs.setPanelZapOnMove(on)),
  _AiSetting(
      'dispatcharr_sources',
      'playback',
      'Sources in the player',
      'Dispatcharr channels (Settings > Dispatcharr): which streams the '
          "player's Sources lists. first = the channel, the streams "
          "Dispatcharr merged into it, then VesperTV's own matches (quality "
          'copies, fallbacks, other playlists); only = the channel and '
          "Dispatcharr's streams; vesper = VesperTV's matches only.",
      choices: const [
        ('first', "Dispatcharr's first"),
        ('only', "Only Dispatcharr's"),
        ('vesper', "Only VesperTV's"),
      ],
      read: (b) => Dispatcharr.instance.sources.name,
      write: (b, v) => Dispatcharr.instance
          .setSources(DispatcharrSources.parse(v as String))),
  _switch(
      'catchup_keep_playing',
      'playback',
      'Keep playing after the programme',
      'Off = catch-up pauses when the programme picked ends; on = it keeps '
          'going like the channel did.',
      (b) => b.storage.getCatchupKeepPlaying(),
      (b, on) => b.storage.setCatchupKeepPlaying(on)),
  // ---- startup
  _AiSetting('open_on', 'startup', 'Open on',
      'The part of the app it opens on after the splash.',
      choices: [
        for (final (key, name) in AppPreferences.startSections)
          if (key != 'music' || AppPreferences.musicOpens) (key, name)
      ],
      read: (b) => b.prefs.startSection,
      write: (b, v) async => b.prefs.setStartSection('$v'),
      nextStart: true),
  _switch(
      'resume_full_screen',
      'startup',
      'Resume last channel in full screen',
      'At start, the last live channel plays full screen (turns '
          'resume_in_guide off).',
      (b) => b.storage.getResumeLastChannelAtStartup(), (b, on) async {
    await b.storage.setResumeLastChannelAtStartup(on);
    if (on) await b.storage.setResumeLastChannelInGuide(false);
  }, nextStart: true),
  _switch(
      'resume_in_guide',
      'startup',
      'Resume last channel with the guide open',
      'At start, the last live channel plays in the guide preview (turns '
          'resume_full_screen off).',
      (b) =>
          !b.storage.getResumeLastChannelAtStartup() &&
          b.storage.getResumeLastChannelInGuide(), (b, on) async {
    await b.storage.setResumeLastChannelInGuide(on);
    if (on) await b.storage.setResumeLastChannelAtStartup(false);
  }, nextStart: true),
  _switch(
      'fast_startup',
      'startup',
      'Fast startup',
      'Opens without waiting for Movies and TV Shows to load.',
      (b) => b.prefs.fastStartup,
      (b, on) => b.prefs.setFastStartup(on),
      nextStart: true),
  _switch(
      'ask_before_exit',
      'startup',
      'Ask before exiting',
      'Back on the first screen asks "Exit VesperTV?" before leaving.',
      (b) => b.prefs.askBeforeExit,
      (b, on) => b.prefs.setAskBeforeExit(on),
      androidOnly: true),
  _switch(
      'update_in_background',
      'startup',
      'Update in the background',
      'When a content update is due, opens on Live TV at once and updates '
          'Movies and TV Shows behind it.',
      (b) => b.prefs.backgroundSync,
      (b, on) => b.prefs.setBackgroundSync(on),
      nextStart: true),
  _switch(
      'update_while_closed',
      'startup',
      'Update while VesperTV is closed',
      'The guide and playlists update on their usual schedule with the app '
          'closed.',
      (b) => b.prefs.contentUpdates,
      (b, on) => b.prefs.setContentUpdates(on),
      androidOnly: true),
  // Critical (Discord): "update my content at 04:30 every morning".
  _AiSetting(
      'content_update_time',
      'startup',
      'Update content at a set time',
      'Every playlist and the guide update at this time each day, on every '
          'device of the sync (each a few minutes apart), even with the app '
          'closed. "HH:mm" (24 h) or "off". Android only.',
      androidOnly: true,
      kind: 'time',
      parse: (raw) {
        try {
          return ContentUpdateTime.normalize(raw) ?? 'off';
        } on FormatException {
          throw VesperToolError('content_update_time is a time like "04:30" '
              'or "off".');
        }
      },
      shown: (v) => v == 'off'
          ? tr('No set time')
          : ContentUpdateTime.label('$v'),
      read: (b) => b.storage.getContentUpdateTime() ?? 'off',
      write: (b, v) async {
        await b.storage.setContentUpdateTime(v == 'off' ? null : '$v');
        await ContentUpdates.schedule(b.storage);
      },
      extra: _contentTimeExtra),
  _switch(
      'launch_with_profiles',
      'startup',
      'Launch with profiles selector',
      'Who\'s watching? at every start.',
      (b) => b.prefs.launchWithProfiles,
      (b, on) => b.prefs.setLaunchWithProfiles(on),
      nextStart: true),
  // ---- look
  _AiSetting('language', 'look', 'Language', 'The app\'s language.',
      choices: const [
        ('auto', 'Automatic'),
        ('en', 'English'),
        ('fr', 'Français'),
        ('es', 'Español'),
        ('it', 'Italiano'),
        ('el', 'Ελληνικά'),
        ('de', 'Deutsch'),
        ('pl', 'Polski'),
        ('uk', 'Українська'),
        ('pt', 'Português (Portugal)'),
      ],
      read: (b) => b.prefs.language,
      write: (b, v) => b.prefs.setLanguage('$v')),
  _AiSetting('theme', 'look', 'Theme', 'The colour theme.',
      choices: [
        for (final (key, id) in _themes)
          (
            key,
            AppConstants.cyberpunkPalettes
                .firstWhere((p) => p.id == id,
                    orElse: () => AppConstants.cyberpunkPalettes.first)
                .label
          )
      ],
      read: (b) => _themes
          .firstWhere((t) => t.$2 == b.prefs.palette.id,
              orElse: () => _themes.first)
          .$1,
      write: (b, v) async {
        final id = _themes.firstWhere((t) => t.$1 == v).$2;
        b.prefs.setPalette(
            AppConstants.cyberpunkPalettes.firstWhere((p) => p.id == id));
      }),
  // Owner, 2026-11-25: the colour by voice / AI app, like Settings.
  _AiSetting(
      'column_lines',
      'look',
      'Column lines',
      'The colour of the lines between the TV home\'s columns and in the '
          'guide (this profile); none = transparent, no lines.',
      choices: [
        ('default', 'Default'),
        ('accent', 'Theme color'),
        ('white', 'White'),
        for (final c in GroupColor.presets) (c.id, c.name),
        ('none', 'Transparent'),
      ],
      read: (b) =>
          b.prefs.columnLines.isEmpty ? 'default' : b.prefs.columnLines,
      write: (b, v) async =>
          b.prefs.setColumnLines(v == 'default' ? '' : '$v')),
  // Owner, 2026-12-09.
  _switch(
      'oled_black',
      'look',
      'OLED black',
      'The TV home on a pure black background, no boxes behind the rows '
          '(tabs, groups, channels) until the remote is on one (this '
          'profile).',
      (b) => b.prefs.oledBlack,
      (b, on) => b.prefs.setOledBlack(on)),
  // Owner, 2026-12-14 (utils/frost_look.dart).
  _switch(
      'frost_theme',
      'look',
      'Frost theme',
      'Frosted glass panels on the TV home and Home over a soft glow in '
          'the theme colours, or over the Home wallpaper; with Refined '
          'finish the focused items are glass bubbles. Not with OLED black '
          '(this profile).',
      (b) => b.prefs.frostTheme,
      (b, on) => b.prefs.setFrostTheme(on)),
  // Owner, 2026-12-18 (utils/deep_blue.dart).
  _switch(
      'deep_blue',
      'look',
      'Deep blue',
      'The original look (not Frost) with the black made a deep night-sky '
          'blue, golden stars and now and then a shooting star, on the TV '
          'home, Home and Settings. Turns Frost and OLED black off; off puts '
          'back the one it turned off (this profile).',
      (b) => b.prefs.deepBlue,
      (b, on) => b.prefs.setDeepBlue(on)),
  // Owner, 2026-12-11: the guide's writing, like Settings.
  _AiSetting(
      'guide_text_color',
      'look',
      'Guide text',
      'The colour of the programme titles and channel names in the '
          'Timeline guide (this profile); theme = the theme\'s colour.',
      choices: [
        ('default', 'Default'),
        ('theme', 'Theme match'),
        for (final c in GroupColor.presets) (c.id, c.name),
      ],
      read: (b) => switch (b.prefs.guideTextColor) {
            '' => 'default',
            'accent' => 'theme',
            final v => v,
          },
      write: (b, v) async => b.prefs.setGuideTextColor(switch ('$v') {
            'default' => '',
            'theme' => 'accent',
            final v => v,
          })),
  // Owner, 2026-12-11: the NOW PLAYING tag apart from the guide's text.
  _AiSetting(
      'now_playing_tag_color',
      'look',
      'Now playing tag',
      'The colour of the Timeline guide\'s Now playing tag on the channel '
          'playing (this profile); theme = the theme\'s colour (default).',
      choices: [
        ('theme', 'Theme match'),
        ('white', 'White'),
        for (final c in GroupColor.presets) (c.id, c.name),
      ],
      read: (b) => b.prefs.nowPlayingTagColor.isEmpty
          ? 'theme'
          : b.prefs.nowPlayingTagColor,
      write: (b, v) async =>
          b.prefs.setNowPlayingTagColor(v == 'theme' ? '' : '$v')),
  // Owner, 2026-12-03: phones only (FrostedTabBar).
  _switch(
      'frosted_tab_bar',
      'look',
      'Frosted tab bar',
      'Phones: the tab bars at the bottom of the screen (main tabs, Media '
          'Hub) as see-through frosted glass, the page scrolling on under '
          'them, blurred (this profile).',
      (b) => b.prefs.frostedTabBar,
      (b, on) => b.prefs.setFrostedTabBar(on),
      phoneOnly: true),
  // Owner, 2026-12-08: a "less flashy" look (FocusLook).
  _AiSetting(
      'focus_style',
      'look',
      'Focus style',
      'How the selected item shows (this profile): standard = the accent '
          'ring and glow; quiet = a slight lift, a thin off-white outline and '
          'a light tint, no glow, no Refined finish.',
      choices: const [('standard', 'Standard'), ('quiet', 'Quiet')],
      read: (b) => b.prefs.quietFocus ? 'quiet' : 'standard',
      write: (b, v) async => b.prefs.setQuietFocus(v == 'quiet')),
  _switch(
      'refined_finish',
      'look',
      'Refined finish',
      'Glass look with reflections and soft depth.',
      (b) => b.prefs.refinedFinish,
      (b, on) => b.prefs.setRefinedFinish(on)),
  _switch(
      'minimalist',
      'look',
      'Minimalist',
      'A plain IPTV player in one switch: the classic compact Timeline '
          'guide, groups that fold away, no Refined finish, and no Home, '
          'profiles, Sports Trak or Media Hub; opens on TV. Off puts every '
          'one of those back as it was. Each can still be changed by itself.',
      (b) => b.prefs.minimalist,
      (b, on) => b.prefs.setMinimalist(on)),
  _switch('show_clock', 'look', 'Show clock', 'The clock on screen.',
      (b) => b.prefs.showClock, (b, on) => b.prefs.setShowClock(on)),
  _switch(
      'player_clock',
      'look',
      'Clock in full screen',
      'A small clock in the full-screen player\'s top-right corner.',
      (b) => b.prefs.playerClock,
      (b, on) => b.prefs.setPlayerClock(on)),
  _switch('clock_24h', 'look', '24-hour clock', 'Times as 24-hour.',
      (b) => b.prefs.use24h, (b, on) => b.prefs.setUse24h(on)),
  // ---- guide
  _AiSetting('guide_layout', 'guide', 'Guide',
      'Live = one channel\'s now / next at a time; Timeline = a schedule grid.',
      choices: const [('live', 'Live'), ('timeline', 'Timeline')],
      read: (b) => b.prefs.guideViewMode,
      write: (b, v) async => b.prefs.setGuideViewMode('$v')),
  _switch(
      'guide_full_video',
      'guide',
      'Full-screen video behind the guide',
      'The channel plays full screen behind a see-through guide.',
      (b) => b.prefs.guideFullVideo,
      (b, on) => b.prefs.setGuideFullVideo(on)),
  _AiSetting('guide_transparency', 'guide', 'Guide transparency',
      'With guide_full_video: 0 is solid, 100 is clear.',
      min: 0,
      max: 100,
      unit: '%',
      read: (b) => b.prefs.guideTransparency,
      write: (b, v) async => b.prefs.setGuideTransparency(v as int)),
  _switch(
      'guide_compact',
      'guide',
      'Compact guide',
      'Shorter Timeline rows: more channels fit.',
      (b) => b.prefs.guideCompact,
      (b, on) => b.prefs.setGuideCompact(on)),
  _switch(
      'guide_expand',
      'guide',
      'Expand',
      'With guide_full_video: the Timeline fills the screen.',
      (b) => b.prefs.guideExpanded,
      (b, on) => b.prefs.setGuideExpanded(on)),
  _switch(
      'guide_row_details',
      'guide',
      'Programme details in the guide',
      'With guide_full_video: resting 1 s on a programme opens its '
          'description under the row.',
      (b) => b.prefs.guideRowDetails,
      (b, on) => b.prefs.setGuideRowDetails(on)),
  _switch(
      'guide_channel_numbers',
      'guide',
      'Channel numbers',
      'A number before each channel in the guide channel list.',
      (b) => b.prefs.guideChannelNumbers,
      (b, on) => b.prefs.setGuideChannelNumbers(on)),
  _switch(
      'provider_channel_numbers',
      'guide',
      "Your provider's channel numbers",
      'The numbers the provider or server (Tuliprox, Dispatcharr) gives its '
          "channels, shown in the guide; the remote's number keys then "
          'change channel. Off by default.',
      (b) => b.prefs.providerChannelNumbers,
      (b, on) => b.prefs.setProviderChannelNumbers(on)),
  _switch(
      'guide_logos_only',
      'guide',
      'Logos only',
      'The guide shows channel logos without their names, bigger, the '
          "Timeline's channel column narrowed to them; a channel without a "
          'logo keeps its name. Off by default.',
      (b) => b.prefs.guideLogosOnly,
      (b, on) => b.prefs.setGuideLogosOnly(on)),
  _switch(
      'guide_two_line_names',
      'guide',
      'Long channel names on two lines',
      'Channel names that don\'t fit wrap onto a second line in the guide.',
      (b) => b.prefs.guideTwoLineNames,
      (b, on) => b.prefs.setGuideTwoLineNames(on)),
  _AiSetting(
      'guide_name_width',
      'guide',
      'Channel name width',
      "How wide the Timeline's channel column is: wide = 1.3x, wider = 1.6x, "
          'so long channel names fit; the programmes get less room.',
      choices: const [
        ('normal', 'Normal'),
        ('wide', 'Wide'),
        ('wider', 'Wider'),
      ],
      read: (b) => b.prefs.guideNameWidth,
      write: (b, v) async => b.prefs.setGuideNameWidth('$v')),
  _switch(
      'keep_groups_open',
      'guide',
      'Keep groups open',
      'The TV tab\'s groups column stays open beside the channels after a '
          'pick.',
      (b) => b.prefs.keepGroupsOpen,
      (b, on) => b.prefs.setKeepGroupsOpen(on)),
  _switch(
      'groups_follow_focus',
      'guide',
      'Show channels while moving through groups',
      'Remote / keyboard: the group the highlight rests on shows its '
          'channels without OK.',
      (b) => b.prefs.groupsFollowFocus,
      (b, on) => b.prefs.setGroupsFollowFocus(on)),
  _switch(
      'preview_badges',
      'guide',
      'Quality on the preview',
      'HD / FHD / 4K and the frame rate in a corner of the guide\'s preview.',
      (b) => b.prefs.previewBadges,
      (b, on) => b.prefs.setPreviewBadges(on)),
  // ---- tabs
  _AiSetting(
      'ui_size',
      'tabs',
      'Interface size',
      'Compact = smaller tabs, groups and channel rows (more fit on screen); '
          'Large = bigger text and rows, easier to read.',
      choices: const [
        ('compact', 'Compact'),
        ('normal', 'Normal'),
        ('large', 'Large'),
      ],
      read: (b) => b.prefs.uiSize,
      write: (b, v) async => b.prefs.setUiSize('$v')),
  _switch(
      'compact_ui',
      'tabs',
      'Compact UI',
      'Same as ui_size compact (off = normal).',
      (b) => b.prefs.compactUi,
      (b, on) => b.prefs.setCompactUi(on)),
  _switch(
      'hide_home',
      'tabs',
      'Hide Home',
      'Removes the Home tab (Home stays when it is the only page left).',
      (b) => b.prefs.hideHome,
      (b, on) => b.prefs.setHideHome(on)),
  _switch('hide_live_tv', 'tabs', 'Hide Live TV', 'Hides the TV tab.',
      (b) => b.prefs.hideLiveTv, (b, on) => b.prefs.setHideLiveTv(on)),
  _switch('hide_movies', 'tabs', 'Hide Movies', 'Hides the Movies tab.',
      (b) => b.prefs.hideMovies, (b, on) => b.prefs.setHideMovies(on)),
  _switch('hide_tv_shows', 'tabs', 'Hide TV Shows', 'Hides the TV Shows tab.',
      (b) => b.prefs.hideShows, (b, on) => b.prefs.setHideShows(on)),
  _switch(
      'favourites_tab',
      'tabs',
      'Favourites tab',
      'A tab after TV Shows with a row of favourite movies and one of '
          'favourite shows (this profile). Off by default.',
      (b) => b.prefs.showFavouritesTab,
      (b, on) => b.prefs.setShowFavouritesTab(on)),
  // Owner, 2026-12-08: the main tabs' order and which live in More.
  _AiSetting(
      'tab_order',
      'tabs',
      'Tab order',
      'The main tabs of the top pill (Main tabs = pill; this profile): '
          '{"tabs": [...], "more": [...]}. tabs = the pill in order, more = '
          'the ones moved into More menu. Ids: Home, search, multiview, '
          'sports, TV, ondemand, hub, music, recordings. More, Settings, '
          'Update Content, Vesper AI and Exit always stay in More. Keep at '
          'least 2 in tabs. The left tabs column has its own order: '
          'column_tab_order.',
      read: (b) => b.prefs.tabLayoutJson,
      parse: (raw) {
        // Anything else would read as the default layout and replace the
        // viewer's own.
        Object? value = raw;
        if (value is String) {
          try {
            value = jsonDecode(value);
          } on FormatException {
            value = null;
          }
        }
        if (value is! Map ||
            (value['tabs'] is! List && value['more'] is! List)) {
          throw VesperToolError('tab_order is {"tabs": [ids], "more": [ids]}.');
        }
        final (tabs, more) = AppPreferences.parseTabLayout(value);
        if (tabs.length < 2) {
          throw VesperToolError('tab_order needs at least 2 tabs in "tabs".');
        }
        return jsonEncode({'tabs': tabs, 'more': more});
      },
      shown: (v) => '$v',
      write: (b, v) async {
        final (tabs, more) = AppPreferences.parseTabLayout(v);
        b.prefs.setTabLayout(tabs, more);
      }),
  // Owner, 2026-12-10: the left tabs column's own order (1.0.75's column).
  _AiSetting(
      'column_tab_order',
      'tabs',
      'Tab order (left column)',
      'The rows of the left tabs column in order (Main tabs = column; this '
          'profile): a list of ids: Home, search, multiview, sports, TV, '
          'Movies, TV Shows, Favourites tab, hub, music, recordings (missing '
          'ones go at the end). Vesper, Update Content, Settings and Exit '
          'stay at the bottom. The top pill has its own order: tab_order.',
      read: (b) => jsonEncode(b.prefs.columnTabOrder),
      parse: (raw) {
        Object? value = raw;
        if (value is String) {
          try {
            value = jsonDecode(value);
          } on FormatException {
            value = null;
          }
        }
        if (value is! List) {
          throw VesperToolError('column_tab_order is a list of ids.');
        }
        return jsonEncode(AppPreferences.parseColumnTabOrder(value));
      },
      shown: (v) => '$v',
      write: (b, v) async =>
          b.prefs.setColumnTabOrder(AppPreferences.parseColumnTabOrder(v))),
  // Owner, 2026-12-08: the On Demand tab (Movies / Series).
  _AiSetting(
      'on_demand_default',
      'tabs',
      'On Demand opens on',
      'What OK on the On Demand tab opens (this profile): Movies, Series '
          '(TV Shows) or the Favourites tab when it is on.',
      choices: const [
        ('movies', 'Movies'),
        ('series', 'Series'),
        ('favourites', 'Favourites'),
      ],
      read: (b) => AppPreferences.onDemandIdOf(
          b.prefs.onDemandOpens ?? b.prefs.onDemandDefault),
      write: (b, v) async => b.prefs.setOnDemandDefault(switch ('$v') {
            'series' => 'TV Shows',
            'favourites' => AppPreferences.favouritesTab,
            _ => 'Movies',
          })),
  _switch(
      'hide_whats_new',
      'tabs',
      "Hide What's New",
      "Movies and TV Shows open on All, without the What's New carousel.",
      (b) => b.prefs.hideWhatsNew,
      (b, on) => b.prefs.setHideWhatsNew(on)),
  _switch(
      'hide_sports_trak',
      'tabs',
      'Hide Sports Trak',
      'Hides Sports Trak (and turns Sports Mode off).',
      (b) => b.prefs.hideSportsTrak,
      (b, on) => b.prefs.setHideSportsTrak(on)),
  _switch('hide_media_hub', 'tabs', 'Hide Media Hub', 'Hides the Media Hub.',
      (b) => b.prefs.hideArchive, (b, on) => b.prefs.setHideArchive(on)),
  _switch('hide_music', 'tabs', 'Hide V-Musik', 'Hides V-Musik (music).',
      (b) => b.prefs.hideMusic, (b, on) => b.prefs.setHideMusic(on)),
  _switch(
      'hide_recordings',
      'tabs',
      'Hide Recordings',
      'Hides the Recordings tab.',
      (b) => b.prefs.hideRecordings,
      (b, on) => b.prefs.setHideRecordings(on),
      androidOnly: true),
  _switch(
      'hide_multiview',
      'tabs',
      'Hide Multiview',
      'Hides Multiview and the player\'s Open in Multiview.',
      (b) => b.prefs.hideMultiview,
      (b, on) => b.prefs.setHideMultiview(on)),
  _switch(
      'hide_history_group',
      'tabs',
      'Hide History group',
      'Hides the TV tab\'s History group (this profile).',
      (b) => b.prefs.hideHistoryGroup,
      (b, on) => b.prefs.setHideHistoryGroup(on)),
  _switch(
      'hide_browse_history',
      'tabs',
      'Hide History in Movies and TV Shows',
      'Hides the History group of Movies and TV Shows (the titles watched, '
          'this profile).',
      (b) => b.prefs.hideBrowseHistory,
      (b, on) => b.prefs.setHideBrowseHistory(on)),
  _switch(
      'hide_catch_up_group',
      'tabs',
      'Hide Catch-up group',
      'Hides the TV tab\'s Catch-up group.',
      (b) => b.prefs.hideCatchupGroup,
      (b, on) => b.prefs.setHideCatchupGroup(on),
      androidOnly: true,
      appleTv: true),
  _switch(
      'recently_added_group',
      'tabs',
      'Recently added channels',
      'A TV tab group with the channels added in the last 14 days.',
      (b) => b.prefs.recentChannelsGroup,
      (b, on) => b.prefs.setRecentChannelsGroup(on)),
  _switch(
      'hide_home_profiles',
      'tabs',
      'Hide profiles',
      'Hides the profile cards on Home.',
      (b) => b.prefs.hideProfiles,
      (b, on) => b.prefs.setHideProfiles(on)),
  _switch(
      'home_mini_player',
      'tabs',
      'Mini player on Home',
      'The live channel highlighted on Home plays in a small player at the top right.',
      (b) => b.prefs.homeMiniPlayer,
      (b, on) => b.prefs.setHomeMiniPlayer(on)),
  _AiSetting(
      'home_continue_rows',
      'tabs',
      'Continue Watching',
      "one = the playlists' and the Media Hub's titles in one Continue "
          'Watching row (default); apart = two rows, each moved or hidden on '
          'its own.',
      choices: const [
        ('one', 'One row'),
        ('apart', 'Playlists and Media Hub apart'),
      ],
      read: (b) => b.prefs.homeContinueApart ? 'apart' : 'one',
      write: (b, v) async => b.prefs.setHomeContinueApart('$v' == 'apart')),
  _switch(
      'show_group_counts',
      'tabs',
      'Show group counts',
      'How many channels / titles each group holds, beside its name.',
      (b) => b.prefs.showGroupCounts,
      (b, on) => b.prefs.setShowGroupCounts(on)),
  _switch(
      'mix_favourite_playlists',
      'tabs',
      'Mix playlists in Favourites',
      'Favourites of every playlist together, A-Z.',
      (b) => b.prefs.mixFavoritePlaylists,
      (b, on) => b.prefs.setMixFavoritePlaylists(on)),
  _switch(
      'mix_group_playlists',
      'tabs',
      'Mix playlists in groups',
      'The TV tab\'s live groups from every playlist in one list ordered freely, instead of one block per playlist (this profile).',
      (b) => b.prefs.mixGroupPlaylists,
      (b, on) => b.prefs.setMixGroupPlaylists(on)),
  _switch(
      'open_groups_expanded',
      'tabs',
      'Open groups as expanded catalog',
      'Movies / TV Shows groups open as a full poster grid.',
      (b) => b.prefs.expandedBrowse,
      (b, on) => b.prefs.setExpandedBrowse(on)),
  _switch(
      'wide_cards',
      'tabs',
      'Wide (16:9)',
      'Movies / TV Shows rows as bigger 16:9 backdrop cards; off = Vertical '
          'posters (this profile).',
      (b) => b.prefs.wideCards,
      (b, on) => b.prefs.setWideCards(on)),
  _AiSetting('poster_size', 'look', 'Card size',
      'Size of the movie / show cards in every row and grid, in percent of '
          'the usual size, 70 to 150 in steps of 10 (this profile).',
      min: 70,
      max: 150,
      unit: '%',
      read: (b) => b.prefs.posterLook.sizePercent,
      write: (b, v) async => b.prefs.setPosterLook(b.prefs.posterLook
          .copyWith(sizeStep: _nearestStep(PosterLook.sizeSteps, v as int)))),
  _AiSetting('poster_corners', 'look', 'Rounded corners',
      'Corner radius of the movie / show cards in pixels, 0 (square) to 24; '
          '10 is the usual (this profile).',
      min: 0,
      max: 24,
      unit: ' px',
      read: (b) => b.prefs.posterLook.radius.round(),
      write: (b, v) async => b.prefs.setPosterLook(b.prefs.posterLook.copyWith(
          cornerStep: _nearestStep(PosterLook.cornerSteps, v as int)))),
  _AiSetting('poster_width', 'look', 'Card width',
      'Card width on top of the card size, in percent: -30 (slimmer) to 30 '
          '(wider) in steps of 5, 0 = the shape as it is (this profile).',
      min: -30,
      max: 30,
      unit: '%',
      read: (b) => b.prefs.posterLook.widthPercent,
      write: (b, v) async => b.prefs.setPosterLook(b.prefs.posterLook.copyWith(
          widthStep: _nearestStep(PosterLook.shapeSteps, v as int)))),
  _AiSetting('poster_height', 'look', 'Card height',
      'Card height on top of the card size, in percent: -30 (shorter) to 30 '
          '(taller) in steps of 5, 0 = the shape as it is; the title row '
          'keeps its size (this profile).',
      min: -30,
      max: 30,
      unit: '%',
      read: (b) => b.prefs.posterLook.heightPercent,
      write: (b, v) async => b.prefs.setPosterLook(b.prefs.posterLook.copyWith(
          heightStep: _nearestStep(PosterLook.shapeSteps, v as int)))),
  _AiSetting('poster_spacing', 'look', 'Card spacing',
      'Space between the movie / show cards in pixels, 4 to 36; 12 is the '
          'usual (this profile).',
      min: 4,
      max: 36,
      unit: ' px',
      read: (b) => b.prefs.posterLook.gap.round(),
      write: (b, v) async => b.prefs.setPosterLook(b.prefs.posterLook.copyWith(
          spacingStep: _nearestStep(PosterLook.spacingSteps, v as int)))),
  _switch(
      'poster_titles',
      'look',
      'Show titles',
      'The title under each movie / show card (this profile).',
      (b) => b.prefs.posterLook.showTitles,
      (b, on) =>
          b.prefs.setPosterLook(b.prefs.posterLook.copyWith(showTitles: on))),
  _switch(
      'hide_background_video',
      'tabs',
      'Hide the live picture behind other pages',
      'Sports Trak, Settings and Search hide the playing channel\'s picture '
          '(the sound keeps going).',
      (b) => b.prefs.hideVideoOnSports,
      (b, on) => b.prefs.setHideVideoOnSports(on),
      androidOnly: true),
  _switch(
      'vesper_shortcut',
      'tabs',
      'Vesper shortcut',
      'The Vesper row in the menu.',
      (b) => b.prefs.vesperShortcut,
      (b, on) => b.prefs.setVesperShortcut(on)),
  // ---- Sports Trak
  _switch(
      'sports_mode',
      'sports',
      'Sports Mode',
      'The sports-first home (beta).',
      (b) => b.prefs.sportsMode,
      (b, on) => b.prefs.setSportsMode(on)),
  _switch(
      'hide_scores',
      'sports',
      'Hide scores',
      'Hides every score (no spoilers).',
      (b) => b.prefs.sportsHideScores,
      (b, on) => b.prefs.setSportsHideScores(on)),
  _switch(
      'goals_alert',
      'sports',
      'Goals alert',
      'Score popups for My Teams on any screen.',
      (b) => b.prefs.goalsAlert,
      (b, on) => b.prefs.setGoalsAlert(on)),
  _AiSetting(
      'goal_alert_delay',
      'sports',
      'Goals alert delay',
      'Waits before showing a goal, so the popup doesn\'t come before the '
          'stream shows it (HLS streams often run 20 to 30 s behind).',
      choices: const [
        ('0', 'No delay'),
        ('15', '15 seconds'),
        ('30', '30 seconds'),
        ('60', '60 seconds'),
      ],
      read: (b) => '${b.storage.getGoalAlertDelay()}',
      write: (b, v) => b.storage.setGoalAlertDelay(int.parse('$v')),
      shown: (v) => v == '0' ? tr('No delay') : tr('{n} seconds', {'n': '$v'})),
  _switch(
      'redzone_button',
      'sports',
      'NFL RedZone button',
      'The RedZone button beside Standings, shown when a playlist has an NFL '
          'RedZone channel.',
      (b) => !b.storage.getSportsHideRedZone(),
      (b, on) => b.storage.setSportsHideRedZone(!on)),
  _switch(
      'transparent_popups',
      'sports',
      'Transparent popups',
      'Goal alerts and reminders without their background.',
      (b) => b.prefs.transparentPopups,
      (b, on) => b.prefs.setTransparentPopups(on)),
  _switch(
      'betting_odds',
      'sports',
      'Betting odds',
      'Betting lines on game cards (display only).',
      (b) => b.storage.getSportsShowOdds(),
      (b, on) => b.storage.setSportsShowOdds(on)),
  _switch(
      'hide_empty_leagues',
      'sports',
      'Hide leagues with no games',
      'Only leagues with games on the selected day.',
      (b) => b.storage.getSportsHideEmptyLeagues(),
      (b, on) => b.storage.setSportsHideEmptyLeagues(on)),
  _switch(
      'sports_open_favourite',
      'sports',
      'Open on my favourite league',
      'Off: Sports Trak opens on All leagues (the favourite keeps its star).',
      (b) => b.storage.getSportsOpenFavourite(),
      (b, on) => b.storage.setSportsOpenFavourite(on)),
  _AiSetting('sports_layout', 'sports', 'Games layout',
      'Cards, or a TV guide-style list of the day\'s games.',
      choices: const [('cards', 'Cards'), ('guide', 'Guide')],
      read: (b) => b.storage.getSportsLayout(),
      write: (b, v) => b.storage.setSportsLayout('$v')),
  _AiSetting(
      'game_card_size', 'sports', 'Game card size', 'Size of the game cards.',
      choices: const [
        ('large', 'Large'),
        ('medium', 'Medium'),
        ('small', 'Small'),
      ],
      read: (b) => b.storage.getSportsCardSize(),
      write: (b, v) => b.storage.setSportsCardSize('$v')),
];

const _subtitleScales = {
  'extra_small': 0.6,
  'small': 0.8,
  'normal': 1.0,
  'large': 1.25,
  'extra_large': 1.5,
};

ArchivePlaybackPreferences _hubPlayback(VesperToolbox b) =>
    ArchivePlaybackPreferences.read(b.storage);

/// Saves the viewer's Media Hub playback choices with one of them changed.
Future<void> _setHubPlayback(VesperToolbox b,
    {bool? autoPlay, String? language, int? maxHeight, bool? avoidHdr}) {
  final p = _hubPlayback(b);
  return ArchivePlaybackPreferences(
          autoPlay: autoPlay ?? p.autoPlay,
          language: language ?? p.language,
          maxHeight: maxHeight ?? p.maxHeight,
          sourceKey: p.sourceKey,
          avoidHdr: avoidHdr ?? p.avoidHdr)
      .save(b.storage);
}

String _subtitleSizeKey(double scale) => _subtitleScales.entries
    .reduce(
        (a, b) => (a.value - scale).abs() <= (b.value - scale).abs() ? a : b)
    .key;

/// The settings this device has (Android-only ones left out on a computer).
List<_AiSetting> get _visibleSettings => [
      for (final s in _aiSettings)
        if ((!s.androidOnly ||
                !usesMediaKitTarget ||
                (s.appleTv && isAppleTv)) &&
            (!s.phoneOnly ||
                FrostedTabBar.device(
                    television: DeviceTypeService.television)) &&
            !(appStoreBuild && s.key == 'betting_odds'))
          s
    ];

_AiSetting _settingFor(String key) {
  final k = key.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
  for (final s in _visibleSettings) {
    if (s.key == k) return s;
  }
  for (final s in _aiSettings) {
    if (s.key == k && s.androidOnly) {
      throw VesperToolError('$k is Android only: this device doesn\'t have '
          'it.');
    }
  }
  throw VesperToolError('Unknown setting "$key". Call action list for the '
      'keys.');
}

/// [raw] as [s] stores it: a bool, a choice key or a number in range.
Object _settingValue(_AiSetting s, Object? raw) {
  if (s.parse case final parse?) return parse(raw);
  if (s.isSwitch) {
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final t = '$raw'.trim().toLowerCase();
    if (const ['true', 'on', 'yes', '1', 'enabled'].contains(t)) return true;
    if (const ['false', 'off', 'no', '0', 'disabled'].contains(t)) {
      return false;
    }
    throw VesperToolError('${s.key} is a switch: give true or false.');
  }
  if (s.choices case final choices?) {
    final t = '$raw'.trim().toLowerCase();
    final folded = TitleSearch.fold('$raw');
    for (final (key, name) in choices) {
      if (key == t || TitleSearch.fold(name) == folded) return key;
    }
    throw VesperToolError('${s.key} takes one of: '
        '${choices.map((c) => c.$1).join(', ')}.');
  }
  final n = raw is num
      ? raw.round()
      : num.tryParse('$raw'.replaceAll(RegExp(r'[^0-9.\-]'), ''))?.round();
  if (n == null) {
    throw VesperToolError('${s.key} takes a number from ${s.min} to '
        '${s.max}.');
  }
  return n.clamp(s.min!, s.max!);
}

/// [value] as the TV says it in the confirm.
String _shownSetting(_AiSetting s, Object value) {
  if (s.shown case final shown?) return shown(value);
  if (s.isSwitch) return tr(value == true ? 'turn on' : 'turn off');
  if (s.choices case final choices?) {
    return tr(choices.firstWhere((c) => c.$1 == value).$2);
  }
  return '$value${s.unit}';
}

Map<String, Object?> _describeSetting(VesperToolbox box, _AiSetting s) => {
      'key': s.key,
      'name': s.label,
      'value': s.read(box),
      if (s.isSwitch) 'type': 'switch',
      if (s.parse != null) 'type': s.kind ?? 'layout',
      if (s.choices case final choices?) ...{
        'type': 'choice',
        'choices': [for (final c in choices) c.$1],
      },
      if (s.min != null) ...{
        'type': 'number',
        'min': s.min,
        'max': s.max,
        if (s.unit.isNotEmpty) 'unit': s.unit.trim(),
      },
      'about': s.about,
      if (s.nextStart) 'applies': 'at the next app start',
      ...?s.extra?.call(box),
    };

/// Each playlist's last full update, for content_update_time and
/// update_content (ISO times; "never").
List<Map<String, Object?>> _playlistUpdates(VesperToolbox box) => [
      for (final p in box.storage.getPlaylists())
        if (p.enabled)
          {
            'playlist': p.name,
            'last_updated':
                box.storage.getLastFullSyncAt(p.id)?.toIso8601String() ??
                    'never',
            'updates_on_schedule':
                p.isXtream || ContentDue.updatesOnSchedule(p),
          }
    ];

Map<String, Object?> _contentTimeExtra(VesperToolbox box) => {
      'last_updated': _playlistUpdates(box),
      'guide_last_updated':
          box.storage.getEpgLastUpdated()?.toIso8601String() ?? 'never',
    };

/// update_content: Update Content now for every enabled playlist + the
/// guide, behind the app (no TV question, like update_guide).
Map<String, Object?> _updateContentNow(VesperToolbox box) {
  final playlists = _playlistUpdates(box);
  if (box.restrictedViewer) {
    return {
      'ran': 'refused',
      'note': 'This is a kids profile: it cannot update content.',
      'playlists': playlists,
    };
  }
  if (box.playlist.fullSyncRunning) {
    return {
      'ran': 'already_running',
      'note': 'A content update is already running.',
      'playlists': playlists,
    };
  }
  if (!box.epg.isLoading) {
    unawaited(box.epg.refreshAll().catchError(
        (Object e) => debugPrint('Vesper: update_content guide failed: $e')));
  }
  unawaited(box.playlist
      .runDueCatalogSync(all: true)
      .then((r) =>
          debugPrint('Vesper: update_content synced ${r.$1} of ${r.$2}'))
      .catchError(
          (Object e) => debugPrint('Vesper: update_content failed: $e')));
  return {
    'ran': 'started',
    'note': 'Every playlist and the guide update in the background; a big '
        'catalog can take several minutes. Ask again later for the new '
        'last_updated times.',
    'playlists': playlists,
  };
}

/// What `clear` can empty, for the model.
const _clearTargets = {
  'searches_and_channels':
      'recent searches and the live channel History (Recent channels)',
  'movies_and_shows':
      'Continue Watching and the saved progress of every movie and episode',
  'media_hub': 'Media Hub Recently watched',
  'watch_list': 'every title on the watch list',
  'all_history':
      'searches_and_channels, movies_and_shows and media_hub together (not '
          'the watch list)',
};

/// The same, as the TV names them in the confirm.
const _clearNames = {
  'searches_and_channels': 'Clear search & channel history',
  'movies_and_shows': 'Clear Movies & TV Shows history',
  'media_hub': 'Clear Media Hub history',
};

/// Every English text the TV's confirm can show for this tool (public for
/// the translations test). Language names and Sports Trak are names: left
/// out.
Set<String> get vesperSettingTexts => {
      'turn on',
      'turn off',
      for (final s in _aiSettings) ...[
        s.label,
        if (!const [
          'language',
          'audio_language',
          'subtitle_language',
          'media_hub_language',
          'media_hub_max_quality',
          'goal_alert_delay',
        ].contains(s.key))
          for (final (_, name) in s.choices ?? const <(String, String)>[])
            if (name != AppConstants.sportsTabName) name,
      ],
      'Source default',
      'Any language',
      'Any quality',
      'No delay',
      '{n} seconds',
      ..._clearNames.values,
    };

const _settingSections = [
  'playback',
  'startup',
  'look',
  'guide',
  'tabs',
  'sports',
];

Future<Map<String, Object?>> _setSettings(
    VesperToolbox box, Map<String, Object?> args, VesperCaller caller) async {
  final asked = <(_AiSetting, Object)>[];
  final changes = args['changes'];
  if (changes is List) {
    for (final c in changes) {
      if (c is! Map) continue;
      final s = _settingFor('${c['key'] ?? ''}');
      asked.add((s, _settingValue(s, c['value'])));
    }
  }
  final key = _str(args, 'key');
  if (key.isNotEmpty) {
    final s = _settingFor(key);
    asked.add((s, _settingValue(s, args['value'])));
  }
  if (asked.isEmpty) throw VesperToolError('Give key and value, or changes.');
  final todo = [
    for (final (s, v) in asked)
      if (s.read(box) != v) (s, v)
  ];
  final same = [
    for (final (s, v) in asked)
      if (s.read(box) == v) s.key
  ];
  if (todo.isEmpty) {
    return {'changed': const [], 'note': 'Already set that way.'};
  }
  if (box.restrictedViewer) {
    throw VesperToolError('This profile cannot change settings.');
  }
  await _confirmRemote(
      box, caller, 'An AI app wants to change settings: {what}.', {
    'what': [
      for (final (s, v) in todo) '${tr(s.label)}: ${_shownSetting(s, v)}'
    ].join(', ')
  });
  for (final (s, v) in todo) {
    await s.write(box, v);
  }
  final later = [
    for (final (s, _) in todo)
      if (s.nextStart) s.key
  ];
  return {
    'changed': [
      for (final (s, v) in todo) {'key': s.key, 'value': v}
    ],
    if (same.isNotEmpty) 'already_set': same,
    if (later.isNotEmpty)
      'note': '${later.join(', ')}: applies at the next app start.',
  };
}

Future<Map<String, Object?>> _clearHistory(
    VesperToolbox box, String what, VesperCaller caller) async {
  if (!_clearTargets.containsKey(what)) {
    throw VesperToolError('clear takes what: '
        '${_clearTargets.keys.join(', ')}.');
  }
  if (box.restrictedViewer) {
    throw VesperToolError('This profile cannot clear history.');
  }
  if (what == 'watch_list') {
    await _confirmRemote(
        box, caller, 'An AI app wants to clear your watch list.', const {});
    return {
      'cleared': ['watch_list'],
      'titles': await WatchList.instance.clear(box.storage),
    };
  }
  final parts = [
    if (what == 'all_history') ...[
      'searches_and_channels',
      'movies_and_shows',
      if (box.clearHubHistory != null) 'media_hub',
    ] else
      what,
  ];
  if (parts.contains('media_hub') && box.clearHubHistory == null) {
    throw VesperToolError('There is no Media Hub on this TV.');
  }
  await _confirmRemote(box, caller, 'An AI app wants to: {what}.', {
    'what': [for (final p in parts) tr(_clearNames[p]!)].join(', '),
  });
  final out = <String, Object?>{'cleared': parts};
  for (final p in parts) {
    switch (p) {
      case 'searches_and_channels':
        await box.storage.clearRecentSearches();
        await box.playback.clearRecentlyPlayed(live: true);
      case 'movies_and_shows':
        await box.playback.clearRecentlyPlayed(live: false);
      case 'media_hub':
        out['media_hub_titles'] = await box.clearHubHistory!();
    }
  }
  return out;
}

final _settingsTool = VesperTool(
  name: 'settings',
  description: 'The TV\'s VesperTV settings: list them (keys, current '
      'values, choices), get one, or set one or several (playback, startup, '
      'look and language, guide, tabs, Sports Trak). Also clear histories '
      '(recent searches and channels, Continue Watching and saved progress, '
      'Media Hub Recently watched, the watch list), update_guide (reload '
      'the TV guide now) and update_content (Update Content now: every '
      'playlist and the guide; answers each playlist\'s last update). Daily '
      'updates at a set time: key content_update_time. Call list first: only '
      'its keys can be set. Profiles, '
      'the PIN, playlists and the AI settings themselves are not here.',
  schema: {
    'type': 'object',
    'properties': {
      'action': {
        'type': 'string',
        'enum': [
          'list',
          'get',
          'set',
          'clear',
          'update_guide',
          'update_content'
        ],
      },
      'section': {
        'type': 'string',
        'enum': _settingSections,
        'description': 'For list: only that part.',
      },
      'key': {
        'type': 'string',
        'description': 'For get / set: a key from list.',
      },
      'value': {
        'type': 'string',
        'description': 'For set: "true" / "false" for a switch, one of its '
            'choices, a number, or a time ("04:30" / "off").',
      },
      'changes': {
        'type': 'array',
        'description': 'For set, several at once: [{"key": ..., "value": '
            '...}]. The TV asks once for all of them.',
        'items': {
          'type': 'object',
          'properties': {
            'key': {'type': 'string'},
            'value': {'type': 'string'},
          },
          'required': ['key', 'value'],
        },
      },
      'what': {
        'type': 'string',
        'enum': _clearTargets.keys.toList(),
        'description': 'For clear.',
      },
    },
    'required': ['action'],
  },
  run: (box, args, caller) async {
    switch (_str(args, 'action')) {
      case 'list':
        final section = _str(args, 'section');
        return {
          'settings': [
            for (final s in _visibleSettings)
              if (section.isEmpty || s.section == section)
                {'section': s.section, ..._describeSetting(box, s)}
          ],
          if (section.isEmpty) 'clear': _clearTargets,
          if (box.restrictedViewer)
            'note': 'This is a kids profile: settings can be read, not '
                'changed.',
        };
      case 'get':
        final key = _str(args, 'key');
        if (key.isEmpty) throw VesperToolError('Which setting? Give key.');
        return _describeSetting(box, _settingFor(key));
      case 'set':
        return _setSettings(box, args, caller);
      case 'clear':
        return _clearHistory(box, _str(args, 'what'), caller);
      case 'update_guide':
        if (box.epg.isLoading) {
          return {'updating': true, 'note': 'The guide is already updating.'};
        }
        unawaited(box.epg.refreshAll());
        return {
          'updating': true,
          'note': 'The guide reloads in the background; a big guide can take '
              'a few minutes.',
        };
      case 'update_content':
        return _updateContentNow(box);
    }
    throw VesperToolError(
        'action is list, get, set, clear, update_guide or update_content.');
  },
);
