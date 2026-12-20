// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/l10n.dart';
import '../../models/channel.dart';
import '../../services/desktop_mini_player.dart';
import '../../services/epg_service.dart';
import '../../services/external_player.dart';
import '../../services/news/news_match.dart';
import '../../services/news/news_service.dart';
import '../../services/news/news_speech.dart';
import '../../services/news/news_story.dart';
import '../../services/playback_service.dart';
import '../../services/playlist_manager.dart';
import '../../utils/desktop_platform.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/mode_button.dart';
import '../../widgets/news_read_button.dart';
import '../../widgets/settings_scaffold.dart';
import '../desktop_player_screen.dart';
import '../player_screen.dart';
import 'news_reader_screen.dart';
import 'news_screen.dart' show newsAge;

/// A story: what the feed gives (headline, summary, picture, time), a code
/// to read the whole story on the phone (never the article in the app), and
/// Watch live: the viewer's own live channels for it ([newsChannelsFor]).
class NewsStoryScreen extends StatefulWidget {
  const NewsStoryScreen(
      {super.key, required this.story, required this.service});

  final NewsStory story;
  final NewsService service;

  /// Tests: the channels Watch live looks through.
  @visibleForTesting
  static List<Channel>? debugChannels;

  @override
  State<NewsStoryScreen> createState() => _NewsStoryScreenState();
}

class _NewsStoryScreenState extends State<NewsStoryScreen> {
  List<NewsChannelMatch>? _channels;

  @override
  void initState() {
    super.initState();
    // After the page's first frame: it shows at once.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_match()));
  }

  /// Watch live, filled in after the page shows (never in its first
  /// frame): matched in slices, kept per story ([NewsService.watchLiveFor]).
  Future<void> _match() async {
    if (!mounted) return;
    final service = widget.service;
    final story = widget.story;
    final cached = service.watchLiveFor(story);
    if (cached != null) {
      setState(() => _channels = cached);
      return;
    }
    final channels = NewsStoryScreen.debugChannels ??
        context.read<PlaylistManager?>()?.visibleChannels(category: 'tv') ??
        const <Channel>[];
    final epg = context.read<EpgService?>();
    final clock = Stopwatch()..start();
    final matches = await newsChannelsForAsync(
      story,
      channels,
      outlet: service.outletById(story.outletId),
      networks: service.allOutlets(),
      // What's on now comes from the guide already in memory (no database
      // read on this path).
      nowTitle:
          epg == null ? null : (c) => epg.getCurrentProgram(c.epgId)?.title,
    );
    debugPrint('News: Watch live, ${matches.length} channel(s) of '
        '${channels.length} in ${clock.elapsedMilliseconds} ms '
        '(${matches.map((m) => m.why).join(', ')})');
    service.keepWatchLive(story, matches);
    if (mounted) setState(() => _channels = matches);
  }

  Future<void> _watch(Channel channel) async {
    if (usesMediaKit) {
      DesktopMiniPlayer.instance.clear();
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => DesktopPlayerScreen(channel: channel)));
      return;
    }
    if (await ExternalPlayer.instance.handOff(channel)) return;
    if (!mounted) return;
    await context.read<PlaybackService>().play(channel);
    if (!mounted) return;
    unawaited(Navigator.of(context)
        .push(PlayerPageRoute(builder: (_) => PlayerScreen(channel: channel))));
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final outlet = widget.service.outletById(story.outletId)?.name ?? '';
    final channels = _channels;
    // Read it: the headline and the feed's summary, in the outlet's language.
    final read = NewsReadButton(
      storyKey: '${story.key}#story',
      text: () => [story.title, story.summary]
          .where((s) => s.trim().isNotEmpty)
          .join('. '),
      lang: NewsSpeech.languageFor(
          widget.service.outletById(story.outletId)?.lang,
          widget.service.country?.lang),
    );
    return withTvThemeIfNeeded(context, (context) {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(fit: StackFit.expand, children: [
          const SettingsBackdrop(),
          SafeArea(
            child: LayoutBuilder(builder: (context, box) {
              final wide = box.maxWidth >= 760;
              final text = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (needsBackArrow)
                    IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back)),
                  if (story.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(story.imageUrl!,
                            fit: BoxFit.cover,
                            cacheWidth:
                                ((wide ? box.maxWidth * 0.6 : box.maxWidth) *
                                        dpr)
                                    .round(),
                            errorBuilder: (_, __, ___) => const SizedBox()),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text(story.title,
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          height: 1.2)),
                  const SizedBox(height: 6),
                  Text(
                      [outlet, newsAge(story.published)]
                          .where((s) => s.isNotEmpty)
                          .join(' · '),
                      style: const TextStyle(color: Colors.white60)),
                  const SizedBox(height: 12),
                  if (story.summary.isNotEmpty)
                    Text(story.summary,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 16, height: 1.4)),
                ],
              );
              final side = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (story.link.startsWith('http')) ...[
                    // The story's own text, read here (falls back to the
                    // summary + the code when it can't).
                    ModeButton(
                      key: const ValueKey('news-read-full'),
                      label: tr('Read the full story'),
                      icon: Icons.article_outlined,
                      selected: false,
                      autofocus: true,
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => NewsReaderScreen(
                                  story: story, service: widget.service))),
                    ),
                    if (NewsSpeech.available) ...[
                      const SizedBox(height: 8),
                      read,
                    ],
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(8),
                        child: QrImageView(data: story.link, size: 150),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(tr('Scan to read the whole story on your phone'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                  ],
                  if (!story.link.startsWith('http') &&
                      NewsSpeech.available) ...[
                    read,
                    const SizedBox(height: 18),
                  ],
                  Text(tr('Watch live'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (channels == null)
                    const Center(child: CircularProgressIndicator())
                  else if (channels.isEmpty) ...[
                    Text(tr('No channel for this story in your playlists.'),
                        style: const TextStyle(color: Colors.white60)),
                    const SizedBox(height: 12),
                    // The remote needs something to stand on (§10).
                    ModeButton(
                      label: tr('Back'),
                      icon: Icons.arrow_back,
                      selected: false,
                      autofocus: !story.link.startsWith('http'),
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ] else
                    for (final (i, m) in channels.indexed) ...[
                      ModeButton(
                        key: ValueKey('news-watch-$i'),
                        label: m.channel.name,
                        icon: Icons.live_tv,
                        selected: false,
                        autofocus: i == 0 && !story.link.startsWith('http'),
                        onTap: () => unawaited(_watch(m.channel)),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              );
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: text),
                          const SizedBox(width: 28),
                          Expanded(flex: 2, child: side),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [text, const SizedBox(height: 20), side],
                      ),
              );
            }),
          ),
        ]),
      );
    });
  }
}
