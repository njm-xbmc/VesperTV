// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/app_preferences.dart';
import '../../services/storage_service.dart';
import '../../utils/constants.dart';
import '../../widgets/glass_menu.dart';
import '../../widgets/hold_to_activate.dart';
import '../../widgets/tv_dialog_option.dart';
import 'walkthrough_card.dart';
import 'walkthrough_coach.dart';
import 'walkthrough_motion.dart';
import 'walkthrough_step.dart';
import 'walkthrough_steps.dart';
import 'walkthrough_store.dart';

/// The first-setup walkthrough (owner, 2026-12-11: "First time on
/// VesperTV? If they chose yes they get into the walkthrough"): one page
/// at a time from [steps], Back to the page before, "Skip this part" past a
/// section. Its place and answers are saved after every move, so a restart
/// opens it again on the same page (main.dart); ending it (Done or Leave)
/// clears them.
class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({
    super.key,
    required this.steps,
    required this.store,
    this.onFinished,
    this.onLeft,
    this.rerun = false,
  });

  /// The route's name: screens that go back "to the app" from a page the
  /// walkthrough opened stop here instead (Add Playlist's save).
  static const routeName = 'walkthrough';

  /// Pages in order; the ones not [WalkthroughStep.available] are passed by.
  final List<WalkthroughStep> steps;
  final WalkthroughStore store;

  /// After the walkthrough closed itself: main.dart opens the app on
  /// Startup > Open on.
  final VoidCallback? onFinished;

  /// After the viewer left it part-way (Leave, or Menu on the first page on
  /// Apple TV); null = [onFinished]. main.dart shows the usual welcome
  /// screen there when no playlist was added.
  final VoidCallback? onLeft;

  /// Started again from Settings > Help > Setup walkthrough (kept with the
  /// progress; steps can read it as [rerunAnswer]).
  final bool rerun;

  /// Answers key: the walkthrough was started from Settings, not a first
  /// launch.
  static const rerunAnswer = 'rerun';

  /// The walkthrough's route.
  static Route<void> route({
    required WalkthroughStore store,
    List<WalkthroughStep>? steps,
    VoidCallback? onFinished,
    VoidCallback? onLeft,
    bool rerun = false,
  }) =>
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => WalkthroughScreen(
            steps: steps ?? walkthroughSteps(),
            store: store,
            onFinished: onFinished,
            onLeft: onLeft,
            rerun: rerun),
      );

  /// Opens the walkthrough from Settings > Help > Setup walkthrough: from
  /// its first page, whatever was saved.
  static Future<void> rerunFrom(BuildContext context) async {
    final storage = context.read<StorageService>();
    final store = StorageWalkthroughStore(storage);
    await store.clear();
    if (!context.mounted) return;
    await Navigator.of(context).push(route(store: store, rerun: true));
  }

  /// A walkthrough was left part-way (the app closed): main.dart opens it
  /// again at launch.
  static bool hasProgress(StorageService storage) =>
      StorageWalkthroughStore(storage).load()?['step'] is String;

  /// What a launch does about the walkthrough: [WalkthroughLaunch.resume]
  /// when one was left part-way (no question), [WalkthroughLaunch.ask] on a
  /// fresh install ("First time on VesperTV?" then today's welcome screen),
  /// else nothing. Never asked again once a playlist is there.
  static WalkthroughLaunch launchChoice({
    required bool hasProgress,
    required bool hasPlaylists,
    required bool musicOnly,
    required bool syncLinkPending,
  }) {
    if (hasProgress) return WalkthroughLaunch.resume;
    if (musicOnly || hasPlaylists || syncLinkPending) {
      return WalkthroughLaunch.none;
    }
    return WalkthroughLaunch.ask;
  }

  /// The section's name on the progress line.
  static String sectionLabel(String section) => switch (section) {
        'start' => tr('Welcome'),
        'playlist' => tr('Playlist'),
        'groups' => tr('Groups'),
        'guide' => tr('TV guide'),
        'look' => tr('Look'),
        'profile' => tr('Profiles'),
        'home' => tr('Home'),
        'sports' => AppConstants.sportsTabName,
        'hub' => tr('Media Hub'),
        'music' => 'V-Musik',
        'devices' => tr('Devices'),
        'finish' => tr('All set'),
        _ => section,
      };

  @override
  State<WalkthroughScreen> createState() => WalkthroughScreenState();
}

/// See [WalkthroughScreen.launchChoice].
enum WalkthroughLaunch { none, ask, resume }

class WalkthroughScreenState extends State<WalkthroughScreen>
    implements WalkthroughHost {
  late WalkthroughAnswers _answers;
  final List<String> _history = [];
  String? _current;
  bool _ended = false;

  // Motion (walkthrough_motion.dart): which way the last move went, whether
  // it skipped a whole section or started another one, and where the progress
  // bar was.
  int _direction = 0;
  bool _bigMove = false;
  bool _newSection = false;
  int _serial = 0;
  double? _fraction;

  String? _sectionOf(String? id) {
    final i = _indexOf(id);
    return i < 0 ? null : widget.steps[i].section;
  }

  void _moved(String? from, String? to, int direction, {bool big = false}) {
    _direction = direction;
    _bigMove = big;
    _newSection = _sectionOf(from) != _sectionOf(to);
    _serial++;
  }

  /// The page on screen now (tests).
  String? get currentId => _current;

  @override
  WalkthroughAnswers get answers => _answers;

  @override
  void initState() {
    super.initState();
    final saved = widget.store.load();
    final answers = saved?['answers'];
    _answers = WalkthroughAnswers(
        answers is Map ? answers.cast<String, Object?>() : null);
    if (widget.rerun) _answers[WalkthroughScreen.rerunAnswer] = true;
    final step = saved?['step'];
    if (step is String) _current = step;
    final history = saved?['history'];
    if (history is List) _history.addAll(history.whereType<String>());
    final known = {for (final s in widget.steps) s.id};
    _history.removeWhere((id) => !known.contains(id));
    debugPrint(
        'Walkthrough: ${saved == null ? 'starts' : 'resumes at $_current'}'
        '${widget.rerun ? ' (from Settings)' : ''}');
  }

  int _indexOf(String? id) => widget.steps.indexWhere((s) => s.id == id);

  bool _available(int i) => widget.steps[i].available(context, _answers);

  /// The first page at or after [from] (by order) that this device shows.
  int _firstFrom(int from) {
    for (var j = from < 0 ? 0 : from; j < widget.steps.length; j++) {
      if (_available(j)) return j;
    }
    return -1;
  }

  /// The page on screen: the saved one, else the next one shown after it
  /// (a choice since made it unavailable), else the first.
  int _resolve() {
    final i = _indexOf(_current);
    final j = i < 0 ? _firstFrom(0) : (_available(i) ? i : _firstFrom(i + 1));
    final id = j < 0 ? null : widget.steps[j].id;
    if (id != _current) {
      _current = id;
      WidgetsBinding.instance.addPostFrameCallback((_) => _save());
    }
    return j;
  }

  Future<void> _save() async {
    if (_ended || _current == null) return;
    await widget.store.save({
      'step': _current,
      'history': _history,
      'answers': _answers.toJson(),
    });
  }

  int _after(int i, {required bool skipSection}) {
    final section = i < 0 ? null : widget.steps[i].section;
    for (var j = i + 1; j < widget.steps.length; j++) {
      if (skipSection && widget.steps[j].section == section) continue;
      if (_available(j)) return j;
    }
    return -1;
  }

  void _go(int j, {bool skipped = false}) {
    if (_ended || !mounted) return;
    if (j < 0) {
      finish();
      return;
    }
    final here = _current;
    if (here != null) _history.add(here);
    final to = widget.steps[j].id;
    setState(() {
      _moved(here, to, 1, big: skipped);
      _current = to;
    });
    debugPrint('Walkthrough: page ${widget.steps[j].id}');
    unawaited(_save());
  }

  @override
  void next() {
    if (!mounted) return;
    _go(_after(_indexOf(_current), skipSection: false));
  }

  @override
  void jumpTo(String id) {
    if (!mounted) return;
    final i = _indexOf(id);
    if (i < 0 || widget.steps[i].id == _current) return;
    _go(_firstFrom(i));
  }

  @override
  void skipSection() {
    if (!mounted) return;
    final i = _indexOf(_current);
    debugPrint('Walkthrough: skipped ${i < 0 ? '?' : widget.steps[i].section}');
    _go(_after(i, skipSection: true), skipped: true);
  }

  @override
  void back() {
    if (_ended || !mounted) return;
    while (_history.isNotEmpty) {
      final id = _history.removeLast();
      final i = _indexOf(id);
      if (i >= 0 && _available(i)) {
        setState(() {
          _moved(_current, id, -1);
          _current = id;
        });
        unawaited(_save());
        return;
      }
    }
    unawaited(_askLeave());
  }

  Future<void> _askLeave() async {
    final leave = await showGlassMenu<bool>(
      context: context,
      builder: (dialogContext) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(tr('Leave the walkthrough?')),
          maxWidth: 440,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Text(
                  tr('You can run it again any time: Settings > Help > Setup walkthrough.'),
                  style: const TextStyle(color: Colors.white70)),
            ),
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(tr('Stay')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(tr('Leave')),
            ),
          ],
        ),
      ),
    );
    if (leave == true && mounted) _end(left: true);
  }

  /// The system's / remote's Back. Apple TV, first page: Menu at an app's
  /// top level goes on at once (App Review: no dialog there), out of the
  /// walkthrough.
  void _systemBack() {
    if (_history.isEmpty && walkthroughAppleTv) {
      _end(left: true);
      return;
    }
    back();
  }

  @override
  void finish() => _end(left: false);

  void _end({required bool left}) {
    if (_ended) return;
    _ended = true;
    debugPrint('Walkthrough: ${left ? 'left' : 'ended'} on $_current');
    unawaited(widget.store.clear());
    if (mounted) {
      final nav = Navigator.of(context);
      final route = ModalRoute.of(context);
      if (route != null && route.isActive && nav.canPop()) {
        if (route.isCurrent) {
          nav.pop();
        } else {
          nav.removeRoute(route);
        }
      }
    }
    ((left ? widget.onLeft : null) ?? widget.onFinished)?.call();
  }

  @override
  Future<T?> openScreen<T>(Route<T> route, {required String coach}) async {
    final nav = Navigator.of(context);
    final shown = nav.push(route);
    final line = WalkthroughCoach.show(nav, route, coach);
    try {
      return await shown;
    } finally {
      line.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    // A language picked on a page: every string of the page again.
    context.select<AppPreferences?, String?>((p) => p?.language);
    final j = _resolve();
    if (j < 0) {
      // Nothing to show on this device (tests): the walkthrough ends.
      WidgetsBinding.instance.addPostFrameCallback((_) => finish());
      return const ColoredBox(color: Colors.black);
    }
    final step = widget.steps[j];
    final shown = [
      for (var i = 0; i < widget.steps.length; i++)
        if (i == j || _available(i)) i,
    ];
    // The bar fills from where the page before left it.
    final fraction = (shown.indexOf(j) + 1) / shown.length;
    final from = _fraction ?? fraction;
    _fraction = fraction;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _systemBack();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          WalkthroughSky(
              serial: _serial,
              direction: _direction,
              shooting: _newSection && _serial > 0),
          WalkthroughMotion(
            direction: _direction,
            big: _bigMove,
            child: WalkthroughProgress(
              section: WalkthroughScreen.sectionLabel(step.section),
              position: shown.indexOf(j) + 1,
              count: shown.length,
              from: from,
              child: KeyedSubtree(
                key: ValueKey('walkthrough-${step.id}'),
                child: Builder(builder: (context) => step.build(context, this)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
