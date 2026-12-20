// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/sports.dart';
import '../services/epg_service.dart';
import '../services/guide_games.dart';
import '../services/playlist_manager.dart';
import '../services/programme_art.dart';
import '../services/storage_service.dart';
import '../utils/image_urls.dart';
import '../utils/refined_finish.dart' show GlassBlur;
import '../utils/time_format.dart';
import 'hd_network_image.dart';
import 'programme_art_view.dart';
import 'sports_widgets.dart' show SportsLogo;
import 'team_match_card.dart';

/// A game drawn as a poster for a guide programme (.r.o.m.a.n., Discord:
/// "Posters for Sporting Events in the TV Guide", like Teamarr's; owner:
/// we draw it ourselves). Sports Trak's colour card ([TeamMatchBackground],
/// [TeamCardFace]): both teams' colours, their logos and codes, the start
/// time or the score (none with Hide scores), the league's logo on top and
/// "Chicago Bulls vs Utah Jazz" under it. A game the feed has no colours
/// for gets the card's charcoal pair ([TeamCardColors.plain]); an event
/// without opponents (UFC, golf, F1) shows the league's logo, its title
/// and time, never made-up teams.
///
/// Frame cost (CLAUDE.md section 10): its own layer; the colours are the
/// card's baked picture, nothing animates.
class GamePoster extends StatelessWidget {
  const GamePoster({super.key, required this.game, this.hideScores});

  final SportsGame game;

  /// Null: Sports Trak's Hide scores setting.
  final bool? hideScores;

  /// "7:00 PM", the score, or the game's status (Hide scores).
  static String middleOf(SportsGame game, bool hideScores) =>
      game.state == GameState.pre
          ? TimeFormat.hm.format(game.start.toLocal())
          : hideScores || game.first.score == null
              ? game.statusText
              : '${game.first.score} – ${game.second.score}';

  static String? subOf(SportsGame game, bool hideScores) =>
      game.state == GameState.pre || hideScores || game.first.score == null
          ? null
          : game.statusText;

  /// "Chicago Bulls vs Utah Jazz" (the feed's own order and joiner).
  static String matchupOf(SportsGame game) => game.isEventOnly
      ? game.title
      : '${game.first.name} ${game.joiner} ${game.second.name}';

  static const _soft = [Shadow(color: Color(0xCC000000), blurRadius: 6)];

  @override
  Widget build(BuildContext context) {
    final hide = hideScores ??
        context.read<StorageService?>()?.getSportsHideScores() ??
        false;
    return RepaintBoundary(
      child: ClipRect(
        child: LayoutBuilder(builder: (context, box) {
          final h = box.maxHeight.isFinite ? box.maxHeight : 160.0;
          final w = box.maxWidth.isFinite ? box.maxWidth : h * 16 / 9;
          final event = game.isEventOnly || game.league.kind != SportsKind.team;
          final colors = event
              ? TeamCardColors.plain
              : TeamCardColors.of(game) ?? TeamCardColors.plain;
          final small = (h * 0.085).clamp(10.0, 16.0);
          final live = game.state == GameState.live;
          final top = Row(mainAxisSize: MainAxisSize.min, children: [
            SportsLogo(url: game.league.logoUrl, size: h * 0.13),
            SizedBox(width: h * 0.03),
            Flexible(
              child: Text(game.league.shortName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: small,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: const Color(0xD9FFFFFF),
                      shadows: GlassBlur.shadows(_soft))),
            ),
            if (live) ...[
              SizedBox(width: h * 0.04),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(3)),
                child: Text(tr('LIVE'),
                    style: TextStyle(
                        fontSize: small * 0.85,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: Colors.white)),
              ),
            ],
          ]);
          final Widget face = event
              ? Column(mainAxisSize: MainAxisSize.min, children: [
                  SportsLogo(url: game.league.logoUrl, size: h * 0.3),
                  SizedBox(height: h * 0.04),
                  Text(middleOf(game, hide),
                      maxLines: 1,
                      style: TextStyle(
                          fontSize: (h * 0.13).clamp(13.0, 26.0),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: GlassBlur.shadows(_soft))),
                ])
              : TeamCardFace(
                  game: game,
                  colors: colors,
                  middle: middleOf(game, hide),
                  sub: subOf(game, hide),
                  logoSize: h * 0.36,
                  codeSize: (h * 0.07).clamp(9.0, 14.0),
                  middleSize: (h * 0.15).clamp(14.0, 30.0),
                );
          return Stack(fit: StackFit.expand, children: [
            TeamMatchBackground(colors: colors, game: event ? null : game),
            Padding(
              padding:
                  EdgeInsets.fromLTRB(w * 0.04, h * 0.06, w * 0.04, h * 0.05),
              child: Column(children: [
                top,
                Expanded(child: Center(child: face)),
                Text(matchupOf(game),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: small * 1.05,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        shadows: GlassBlur.shadows(_soft))),
              ]),
            ),
          ]);
        }),
      ),
    );
  }
}

/// What fills a programme's picture: the guide's own picture (its
/// `<icon>` / `<image>`), else the game Sports Trak knows it shows, else
/// TMDB's picture (owner, 2026-12-16: "1 first, and we fill those who
/// don't have them").
class ProgrammePicture {
  const ProgrammePicture.image(String this.imageUrl)
      : game = null,
        tmdb = null;
  const ProgrammePicture.game(SportsGame this.game)
      : imageUrl = null,
        tmdb = null;
  const ProgrammePicture.tmdb(ProgrammeArtImage this.tmdb)
      : imageUrl = null,
        game = null;

  final String? imageUrl;
  final SportsGame? game;
  final ProgrammeArtImage? tmdb;
}

/// Builds with [channel]'s programme ([start] - [stop], [title]) picture
/// in that order ([ProgrammePicture]), or null: the place's own look. The
/// guide's picture is one database lookup; the game is asked of
/// [GuideGames] (no network of its own, after a pause); TMDB is
/// [ProgrammeArtBuilder] as before. A guide picture that fails to load
/// ([failed]) gives way to the next.
class ProgrammePictureBuilder extends StatefulWidget {
  const ProgrammePictureBuilder({
    super.key,
    required this.channel,
    required this.start,
    required this.stop,
    required this.title,
    required this.builder,
    this.logo = false,
    this.tmdb = true,
  });

  final Channel? channel;

  /// False: TMDB's picture isn't asked (the guide's details card: the
  /// guide's picture or the game only).
  final bool tmdb;
  final DateTime? start, stop;
  final String? title;
  final bool logo;
  final Widget Function(BuildContext context, ProgrammePicture? picture)
      builder;

  /// Guide pictures that didn't load this run: never shown again.
  static final Set<String> _failed = {};
  static final ValueNotifier<int> _failures = ValueNotifier(0);

  static void failed(String url) {
    if (!_failed.add(url)) return;
    // After this frame: the places showing it rebuild with the next one.
    WidgetsBinding.instance.addPostFrameCallback((_) => _failures.value++);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @visibleForTesting
  static void debugReset() => _failed.clear();

  @override
  State<ProgrammePictureBuilder> createState() =>
      _ProgrammePictureBuilderState();
}

class _ProgrammePictureBuilderState extends State<ProgrammePictureBuilder> {
  String? _askedKey;
  String? _image;
  bool _imageKnown = false;

  void _askImage() {
    final channel = widget.channel;
    final start = widget.start;
    final key = channel == null || start == null
        ? null
        : '${channel.epgId}|${start.millisecondsSinceEpoch}';
    if (key == _askedKey) return;
    _askedKey = key;
    _image = null;
    _imageKnown = key == null;
    if (key == null) return;
    final epg = context.read<EpgService?>();
    if (epg == null) {
      _imageKnown = true;
      return;
    }
    unawaited(epg.programmeImage(channel!.epgId, start!).then((url) {
      if (!mounted || _askedKey != key) return;
      setState(() {
        _image = url;
        _imageKnown = true;
      });
    }, onError: (Object _) {
      if (!mounted || _askedKey != key) return;
      setState(() => _imageKnown = true);
    }));
  }

  @override
  Widget build(BuildContext context) {
    _askImage();
    return ValueListenableBuilder<int>(
        valueListenable: ProgrammePictureBuilder._failures,
        builder: (context, _, __) => _pick(context));
  }

  Widget _pick(BuildContext context) {
    final image = _image;
    if (image != null && !ProgrammePictureBuilder._failed.contains(image)) {
      return widget.builder(context, ProgrammePicture.image(image));
    }
    if (!_imageKnown) return widget.builder(context, null);
    return ListenableBuilder(
      listenable: GuideGames.instance,
      builder: (context, _) {
        final (game, waiting) = _game(context);
        if (game != null) {
          return widget.builder(context, ProgrammePicture.game(game));
        }
        // Not known yet whether it is a game: no TMDB picture meanwhile (a
        // game's guide title, "NBA Basketball", has one: the league logo).
        if (waiting || !widget.tmdb) return widget.builder(context, null);
        return ProgrammeArtBuilder(
          title: widget.title,
          logo: widget.logo,
          builder: (context, art) => widget.builder(
              context, art == null ? null : ProgrammePicture.tmdb(art)),
        );
      },
    );
  }

  /// The game known for the programme, and whether its lookup is still to
  /// come (only when one can run).
  (SportsGame?, bool) _game(BuildContext context) {
    final channel = widget.channel;
    final start = widget.start;
    final stop = widget.stop;
    final storage = context.read<StorageService?>();
    if (channel == null || start == null || stop == null || storage == null) {
      return (null, false);
    }
    // Sports Trak off: no games anywhere (as Home, Multiview, the launcher).
    if (storage.getSportsOff()) return (null, false);
    final games = GuideGames.instance;
    final playlist = context.read<PlaylistManager?>();
    final epg = context.read<EpgService?>();
    final canLook = playlist != null && epg != null && channel.isLive;
    if (canLook) {
      games.want(channel, start, stop,
          storage: storage, playlist: playlist, epg: epg);
    }
    final game = games.peek(channel.id, start);
    return (
      game,
      game == null && canLook && !games.answered(channel.id, start)
    );
  }
}

/// A guide picture in a slot: shown whole ([BoxFit.contain], Teamarr's
/// posters are 16:9 / 2:1 cards) over the same picture covering the slot,
/// dimmed (no blur: weak boxes), decoded at the slot's size. A picture
/// that fails is never asked again: [ProgrammePictureBuilder] then builds
/// with the next one ([fallback] meanwhile).
class ProgrammeImageFill extends StatelessWidget {
  const ProgrammeImageFill(
      {super.key, required this.url, required this.fallback});

  final String url;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return RepaintBoundary(
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth.isFinite ? box.maxWidth : 480.0;
        final px = (w * dpr).round();
        return Stack(fit: StackFit.expand, children: [
          const ColoredBox(color: Colors.black),
          HdNetworkImage(
            url: url,
            kind: ImageKind.backdrop,
            decodeWidth: (px / 4).round().clamp(64, 480),
            fadeInDuration: const Duration(milliseconds: 200),
            errorWidget: (_) => const SizedBox.shrink(),
          ),
          // The dim over the covering copy (a plain fill, no layer).
          const ColoredBox(color: Color(0xA6000000)),
          HdNetworkImage(
            key: ValueKey(url),
            url: url,
            kind: ImageKind.backdrop,
            decodeWidth: px,
            fit: BoxFit.contain,
            fadeInDuration: const Duration(milliseconds: 200),
            onFailed: () => ProgrammePictureBuilder.failed(url),
            errorWidget: (_) => fallback,
          ),
        ]);
      }),
    );
  }
}
