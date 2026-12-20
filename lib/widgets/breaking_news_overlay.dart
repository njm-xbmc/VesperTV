// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../screens/news/news_story_screen.dart';
import '../services/news/news_match.dart';
import '../services/held_key_swallow.dart';
import '../services/news/news_service.dart';
import '../services/storage_service.dart';
import 'game_reminder_overlay.dart';
import 'goals_alert_overlay.dart';

/// Breaking news (Settings > News, off by default, per viewer; owner
/// 2026-12-15): while the app is open, the viewer's outlets' top feeds are
/// read every 10 minutes; a story 3+ of them carry at the top within 30
/// minutes ([findBreaking]) shows once, top-left like the goal alert, under
/// the game reminders and goal alerts. Focus never moves to it: while it is
/// on screen, Play / Pause (the remote's own key, or a learned one through
/// [takePlayPause]) opens it instead of pausing, anywhere in the app, the
/// full-screen player included (owner, 2026-12-15: "Play pause is a good idea
/// and limit Dpad navigation glitches"); a tap / click too. The News tab
/// keeps it on top with a BREAKING tag for an hour ([NewsService.pinBreaking]).
/// Never on a Kids profile.
class BreakingNewsOverlay extends StatefulWidget {
  const BreakingNewsOverlay(
      {super.key, required this.storage, required this.navigatorKey});

  final StorageService storage;
  final GlobalKey<NavigatorState> navigatorKey;

  static const every = Duration(minutes: 10);
  static const shownFor = Duration(seconds: 15);

  static _BreakingNewsOverlayState? _live;

  /// A learned Play / Pause (RemoteButtonActions): opens the pop-up when one
  /// shows. True = taken.
  static bool takePlayPause() => _live?._takePlayPause() ?? false;

  /// Tests: show [story] at once.
  @visibleForTesting
  static void debugShow(BreakingStory story) => _live?._show(story);

  @override
  State<BreakingNewsOverlay> createState() => _BreakingNewsOverlayState();
}

class _BreakingNewsOverlayState extends State<BreakingNewsOverlay>
    with WidgetsBindingObserver {
  Timer? _poll;
  Timer? _hide;
  BreakingStory? _shown;
  bool _active = true;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BreakingNewsOverlay._live = this;
    // First look a minute after launch (the launch's own work first).
    _poll = Timer(const Duration(minutes: 1), _tick);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (!_active) _dismiss();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _hide?.cancel();
    _listenKeys(false);
    if (BreakingNewsOverlay._live == this) BreakingNewsOverlay._live = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool _listening = false;

  /// Play / Pause is taken before the focus tree only while the pop-up shows.
  void _listenKeys(bool on) {
    if (on == _listening) return;
    _listening = on;
    on
        ? FocusManager.instance.addEarlyKeyEventHandler(_onKey)
        : FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
  }

  static final _playKeys = {
    LogicalKeyboardKey.mediaPlayPause,
    LogicalKeyboardKey.mediaPlay,
    LogicalKeyboardKey.mediaPause,
  };

  KeyEventResult _onKey(KeyEvent event) {
    if (!_playKeys.contains(event.logicalKey) || _shown == null) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      // The rest of the press (repeats, the release) goes nowhere.
      HeldKeySwallow.restOfPress(event.logicalKey);
      _open();
    }
    return KeyEventResult.handled;
  }

  bool _takePlayPause() {
    if (_shown == null || !_active) return false;
    _open();
    return true;
  }

  void _show(BreakingStory story) {
    NewsService.instance?.pinBreaking(story.lead);
    setState(() => _shown = story);
    _listenKeys(true);
    _hide?.cancel();
    _hide = Timer(BreakingNewsOverlay.shownFor, _dismiss);
  }

  void _dismiss() {
    _hide?.cancel();
    _listenKeys(false);
    if (mounted && _shown != null) setState(() => _shown = null);
  }

  Future<void> _tick() async {
    _poll = Timer(BreakingNewsOverlay.every, _tick);
    final news = NewsService.instance;
    if (news == null || !_active || _checking) return;
    if (widget.storage.activeViewerRestricted || !news.prefs.breaking) return;
    _checking = true;
    try {
      await news.loadBank();
      final tops = await news.tops();
      final found = findBreaking(tops, now: DateTime.now().toUtc());
      if (found.isEmpty || !mounted) return;
      final seen = [...widget.storage.getNewsBreakingSeen()];
      final fresh = found.firstWhere((b) => !seen.contains(b.fingerprint),
          orElse: () => found.first);
      if (seen.contains(fresh.fingerprint)) return;
      seen.add(fresh.fingerprint);
      await widget.storage.setNewsBreakingSeen(
          seen.length > 100 ? seen.sublist(seen.length - 100) : seen);
      debugPrint('News: breaking, ${fresh.outlets} outlets');
      if (!mounted) return;
      _show(fresh);
    } finally {
      _checking = false;
    }
  }

  void _open() {
    final shown = _shown;
    final news = NewsService.instance;
    if (shown == null || news == null) return;
    _dismiss();
    widget.navigatorKey.currentState?.push(MaterialPageRoute<void>(
        builder: (_) => NewsStoryScreen(story: shown.lead, service: news)));
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown == null || !_active) return const SizedBox.shrink();
    final accent = Theme.of(context).colorScheme.primary;
    final outlets = [
      for (final s in shown.stories)
        NewsService.instance?.outletById(s.outletId)?.name ?? s.outletId
    ].take(3).join(', ');
    return ExcludeFocus(
      child: SafeArea(
        child: ValueListenableBuilder<double>(
          valueListenable: GameReminderOverlay.occupiedHeight,
          builder: (context, reminders, _) => ValueListenableBuilder<double>(
            valueListenable: GoalsAlertOverlay.occupiedHeight,
            builder: (context, goals, _) => Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding:
                    EdgeInsets.fromLTRB(20, 20 + reminders + goals, 20, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Semantics(
                    liveRegion: true,
                    child: Material(
                      key: const ValueKey('breaking-news'),
                      color: const Color(0xFA15171C),
                      elevation: 12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: accent.withValues(alpha: 0.55)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        canRequestFocus: false,
                        onTap: _open,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFD32F2F),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Text(tr('BREAKING'),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(outlets,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                ),
                              ]),
                              const SizedBox(height: 8),
                              Text(shown.lead.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25)),
                              const SizedBox(height: 4),
                              Row(children: [
                                Icon(Icons.play_arrow, size: 15, color: accent),
                                Icon(Icons.pause, size: 15, color: accent),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                      tr(
                                          'Play/Pause: read it or watch it live'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: accent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ]),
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
        ),
      ),
    );
  }
}
