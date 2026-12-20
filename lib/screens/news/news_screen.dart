// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/news/news_bank.dart';
import '../../services/news/news_service.dart';
import '../../services/news/news_story.dart';
import '../../utils/desktop_platform.dart';
import '../../utils/focus_look.dart';
import '../../utils/tv_theme.dart';
import '../../utils/refined_finish.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/top_notice_overlay.dart';
import '../settings/settings_menu_screen.dart';
import 'news_story_screen.dart';

/// The topic chips' labels.
String newsTopicLabel(String id) => switch (id) {
      'top' => tr('Top stories'),
      'world' => tr('World'),
      'national' => tr('National'),
      'politics' => tr('Politics'),
      'economy' => tr('Economy'),
      'tech' => tr('Tech'),
      'science' => tr('Science'),
      'health' => tr('Health'),
      'climate' => tr('Climate'),
      'sports' => tr('Sports'),
      'entertainment' => tr('Entertainment'),
      'gaming' => tr('Gaming'),
      _ => id,
    };

/// "12 min ago", "3 h ago", or the date.
String newsAge(DateTime? at, {DateTime? now}) {
  if (at == null) return '';
  final d = (now ?? DateTime.now()).difference(at);
  if (d.inMinutes < 1) return tr('just now');
  if (d.inMinutes < 60) return tr('{n} min ago', {'n': d.inMinutes});
  if (d.inHours < 24) return tr('{n} h ago', {'n': d.inHours});
  final l = at.toLocal();
  return '${l.year}-${l.month.toString().padLeft(2, '0')}-'
      '${l.day.toString().padLeft(2, '0')}';
}

/// The News tab (Settings > Appearance > Tabs > News, owner 2026-12-15):
/// outlet chips, topic chips, the stories on the left, the one the remote is
/// on big on the right. OK = the story page (summary, a code to read it on
/// the phone, Watch live); hold OK = hide its outlet. Up / Down walk the
/// rows (header, outlets, topics, stories), Left / Right a chip row. One
/// focus node per row: the stories list is lazy and never asks an unbuilt
/// card for focus (CLAUDE.md §10).
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, required this.service});

  final NewsService service;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  static const rowExtent = 84.0;

  NewsService get _news => widget.service;

  final _header = FocusNode(debugLabel: 'news-header');
  final _regionRow = FocusNode(debugLabel: 'news-regions');
  final _outletRow = FocusNode(debugLabel: 'news-outlets');
  final _topicRow = FocusNode(debugLabel: 'news-topics');
  final _list = FocusNode(debugLabel: 'news-list');
  final _listScroll = ScrollController();
  final _regionScroll = ScrollController();
  final _outletScroll = ScrollController();
  final _topicScroll = ScrollController();

  int _headerIndex = 0; // 0 Refresh, 1 Settings
  int _region = 0; // 0 = All (only with 2+ picked regions)
  int _outlet = 0; // 0 = All
  int _topic = 0;
  int _story = 0;
  Timer? _refresh;
  Timer? _holdTimer;
  bool _held = false;

  @override
  void initState() {
    super.initState();
    _news.addListener(_changed);
    for (final n in [_header, _regionRow, _outletRow, _topicRow, _list]) {
      n.addListener(_changed);
    }
    unawaited(_news.loadBank().then((_) => _load()));
    // Every 15 minutes while the tab is shown (never in the background:
    // the page is gone then).
    _refresh = Timer.periodic(
        const Duration(minutes: 15), (_) => unawaited(_load(force: true)));
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _holdTimer?.cancel();
    _news.removeListener(_changed);
    for (final n in [_header, _regionRow, _outletRow, _topicRow, _list]) {
      n.dispose();
    }
    _listScroll.dispose();
    _regionScroll.dispose();
    _outletScroll.dispose();
    _topicScroll.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// The place chips ("All · Canada · United States · Québec"): only with 2+
  /// countries and regions picked in all.
  List<({String key, String name})> get _regions => _news.chips();

  String? get _regionKey {
    final r = _regions;
    return _region == 0 || _region > r.length ? null : r[_region - 1].key;
  }

  /// The outlet chips: the picked region's outlets, or every one.
  List<NewsOutlet> get _outlets => _news.outletsOf(_regionKey);
  List<String> get _topics => _news.prefs.shownTopics;

  String? get _outletId => _outlet == 0 || _outlet > _outlets.length
      ? null
      : _outlets[_outlet - 1].id;

  String get _topicId =>
      _topics.isEmpty ? 'top' : _topics[_topic.clamp(0, _topics.length - 1)];

  /// The chips' stories; on All + Top stories the Breaking news of the
  /// last hour first ([NewsService.pinned]).
  List<NewsStory> get _stories {
    final loaded = _news.stories(_outletId, _topicId, region: _regionKey) ??
        const <NewsStory>[];
    if (_outletId != null || _regionKey != null || _topicId != 'top') {
      return loaded;
    }
    final pinned = _news.pinned();
    if (pinned.isEmpty) return loaded;
    final keys = {for (final p in pinned) p.key};
    return [...pinned, ...loaded.where((s) => !keys.contains(s.key))];
  }

  Future<void> _load({bool force = false}) async {
    await _news.load(_outletId, _topicId, force: force, region: _regionKey);
    if (!mounted) return;
    if (_story >= _stories.length) _story = 0;
    setState(() {});
  }

  void _pickChip() {
    _story = 0;
    if (_listScroll.hasClients) _listScroll.jumpTo(0);
    unawaited(_load());
  }

  void _openStory(NewsStory story) {
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => NewsStoryScreen(story: story, service: _news)));
  }

  Future<void> _hideOutletOf(NewsStory story) async {
    final outlet = _news.outletById(story.outletId);
    if (outlet == null) return;
    await _news.hideOutlet(outlet.id);
    if (!mounted) return;
    TopNotice.show(tr('{outlet} hidden. Settings > News brings it back.',
        {'outlet': outlet.name}));
    _outlet = 0;
    _pickChip();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const SettingsCategoryScreen(categoryId: 'news')));
    if (!mounted) return;
    _outlet = 0;
    _topic = 0;
    _pickChip();
  }

  void _revealStory() {
    if (!_listScroll.hasClients) return;
    final pos = _listScroll.position;
    final top = _story * rowExtent;
    final bottom = top + rowExtent;
    if (top < pos.pixels) {
      _listScroll.jumpTo(top);
    } else if (bottom > pos.pixels + pos.viewportDimension) {
      _listScroll.jumpTo(
          (bottom - pos.viewportDimension).clamp(0, pos.maxScrollExtent));
    }
  }

  /// Chip keys per row, so a row can find where its focused chip sits.
  final Map<ScrollController, List<GlobalKey>> _chipKeys = {};

  /// Keeps the focused chip whole inside the row, [chipMargin] from its edges
  /// (the first chip rests at the row's start, the last at its end). Jumps.
  static const chipMargin = 48.0;

  void _revealChip(ScrollController c, int index, int count) {
    if (!c.hasClients || count == 0) return;
    final pos = c.position;
    if (index <= 0) {
      c.jumpTo(0);
      return;
    }
    if (index >= count - 1) {
      c.jumpTo(pos.maxScrollExtent);
      return;
    }
    final keys = _chipKeys[c];
    final chip = keys != null && index < keys.length
        ? keys[index].currentContext?.findRenderObject()
        : null;
    final viewport = c.position.context.notificationContext?.findRenderObject();
    if (chip is! RenderBox || viewport is! RenderBox || !chip.attached) return;
    final left = chip.localToGlobal(Offset.zero, ancestor: viewport).dx;
    final right = left + chip.size.width;
    final width = viewport.size.width;
    double? target;
    if (left < chipMargin) {
      target = pos.pixels + left - chipMargin;
    } else if (right > width - chipMargin) {
      target = pos.pixels + right - (width - chipMargin);
    }
    if (target != null) c.jumpTo(target.clamp(0.0, pos.maxScrollExtent));
  }

  // ---- keys -------------------------------------------------------------

  KeyEventResult _rowKey(FocusNode node, KeyEvent event, int count,
      int Function() get, void Function(int) set, VoidCallback onOk,
      {FocusNode? up, FocusNode? down}) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (get() > 0) setState(() => set(get() - 1));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (get() < count - 1) setState(() => set(get() + 1));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      up?.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      down?.requestFocus();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent && _isOk(key)) {
      onOk();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  static bool _isOk(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.select ||
      key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter ||
      key == LogicalKeyboardKey.gameButtonA;

  KeyEventResult _listKey(FocusNode node, KeyEvent event) {
    final stories = _stories;
    final key = event.logicalKey;
    if (_isOk(key)) {
      // OK = the story; held = hide its outlet (key repeat / 600 ms).
      if (stories.isEmpty) return KeyEventResult.handled;
      if (event is KeyDownEvent) {
        _held = false;
        _holdTimer?.cancel();
        _holdTimer = Timer(const Duration(milliseconds: 650), () {
          _held = true;
          final s = _stories;
          if (_story < s.length) unawaited(_hideOutletOf(s[_story]));
        });
      } else if (event is KeyUpEvent) {
        _holdTimer?.cancel();
        if (!_held && _story < stories.length) _openStory(stories[_story]);
        _held = false;
      }
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_story == 0) {
        _topicRow.requestFocus();
      } else {
        setState(() => _story--);
        _revealStory();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_story < stories.length - 1) {
        setState(() => _story++);
        _revealStory();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Side margin: inside the screen with room for a TV's overscan.
  static double _pageMargin(BuildContext context) => _narrow(context)
      ? 12
      : (MediaQuery.sizeOf(context).width * 0.04).clamp(24.0, 64.0);

  /// A phone held upright (or a folded Fold's outer screen): one column,
  /// the list alone (a tap opens the story), the header's buttons as icons.
  /// The TV's list + preview squeezed every title to a word (GitHub #58,
  /// Samsung Fold 7 folded).
  static bool _narrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  @override
  Widget build(BuildContext context) {
    return withTvThemeIfNeeded(context, (context) {
      final accent = Theme.of(context).colorScheme.primary;
      final outlets = _outlets;
      final topics = _topics;
      final stories = _stories;
      final loading = _news.loading(_outletId, _topicId, region: _regionKey) &&
          _news.stories(_outletId, _topicId, region: _regionKey) == null;
      final regions = _regions;
      final place = [
        for (final p in _news.pickedRegions()) p.region.name,
        for (final c in _news.countries) c.name,
      ].join(', ');
      final firstRow = regions.isEmpty ? _outletRow : _regionRow;
      final current =
          stories.isEmpty ? null : stories[_story.clamp(0, stories.length - 1)];
      final narrow = _narrow(context);
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(fit: StackFit.expand, children: [
          const SettingsBackdrop(),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  _pageMargin(context), 12, _pageMargin(context), 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    if (needsBackArrow)
                      IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back)),
                    const Icon(Icons.newspaper, size: 26),
                    const SizedBox(width: 10),
                    Text(tr('News'),
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: narrow
                          ? const SizedBox()
                          : Text(place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white60)),
                    ),
                    Focus(
                      focusNode: _header,
                      onKeyEvent: (n, e) => _rowKey(
                          n, e, 2, () => _headerIndex, (i) => _headerIndex = i,
                          () {
                        if (_headerIndex == 0) {
                          unawaited(_load(force: true));
                        } else {
                          unawaited(_openSettings());
                        }
                      }, down: firstRow),
                      child: Row(children: [
                        _Chip(
                          label: tr('Refresh'),
                          iconOnly: narrow,
                          icon: Icons.refresh,
                          focused: _header.hasFocus && _headerIndex == 0,
                          selected: false,
                          onTap: () => unawaited(_load(force: true)),
                        ),
                        const SizedBox(width: 8),
                        _Chip(
                          label: tr('Settings'),
                          iconOnly: narrow,
                          icon: Icons.settings_outlined,
                          focused: _header.hasFocus && _headerIndex == 1,
                          selected: false,
                          onTap: () => unawaited(_openSettings()),
                        ),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  if (regions.isNotEmpty) ...[
                    _chipRow(
                      node: _regionRow,
                      controller: _regionScroll,
                      labels: [
                        tr('All'),
                        for (final r in regions) r.name,
                      ],
                      index: _region,
                      up: _header,
                      down: _outletRow,
                      onMove: (i) {
                        _region = i;
                        _outlet = 0;
                        _pickChip();
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                  _chipRow(
                    node: _outletRow,
                    controller: _outletScroll,
                    labels: [
                      tr('All'),
                      for (final o in outlets) o.name,
                    ],
                    index: _outlet,
                    autofocus: true,
                    up: firstRow == _outletRow ? _header : _regionRow,
                    down: _topicRow,
                    onMove: (i) {
                      _outlet = i;
                      _pickChip();
                    },
                  ),
                  const SizedBox(height: 8),
                  _chipRow(
                    node: _topicRow,
                    controller: _topicScroll,
                    labels: [for (final t in topics) newsTopicLabel(t)],
                    index: _topic,
                    up: _outletRow,
                    down: _list,
                    onMove: (i) {
                      _topic = i;
                      _pickChip();
                    },
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Focus(
                            focusNode: _list,
                            onKeyEvent: _listKey,
                            child: loading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : stories.isEmpty
                                    ? Center(
                                        child: Text(
                                            tr('No stories here right now.'),
                                            style: const TextStyle(
                                                color: Colors.white60)))
                                    : ListView.builder(
                                        controller: _listScroll,
                                        itemExtent: rowExtent,
                                        itemCount: stories.length,
                                        itemBuilder: (_, i) => _StoryRow(
                                          story: stories[i],
                                          breaking: _news.isPinned(stories[i]),
                                          region: _news.regionNameOf(
                                              stories[i].outletId),
                                          outlet: _news
                                                  .outletById(
                                                      stories[i].outletId)
                                                  ?.name ??
                                              '',
                                          focused:
                                              _list.hasFocus && i == _story,
                                          selected: i == _story,
                                          accent: accent,
                                          onTap: () {
                                            if (_story == i || narrow) {
                                              setState(() => _story = i);
                                              _openStory(stories[i]);
                                            } else {
                                              setState(() => _story = i);
                                            }
                                          },
                                          onLongPress: () => unawaited(
                                              _hideOutletOf(stories[i])),
                                        ),
                                      ),
                          ),
                        ),
                        if (!narrow) const SizedBox(width: 18),
                        if (!narrow)
                          Expanded(
                            flex: 7,
                            child: current == null
                                ? const SizedBox()
                                : _StoryPreview(
                                    story: current,
                                    region:
                                        _news.regionNameOf(current.outletId),
                                    outlet: _news
                                            .outletById(current.outletId)
                                            ?.name ??
                                        '',
                                  ),
                          ),
                      ],
                    ),
                  ),
                  if (!narrow) const SizedBox(height: 6),
                  if (!narrow)
                    Text(tr('OK: read the story · Hold OK: hide this outlet · Outlets and region: Settings > News'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
          ),
        ]),
      );
    });
  }

  Widget _chipRow({
    required FocusNode node,
    required ScrollController controller,
    required List<String> labels,
    required int index,
    required FocusNode up,
    required FocusNode down,
    required ValueChanged<int> onMove,
    bool autofocus = false,
  }) {
    final focused = node.hasFocus;
    final keys = _chipKeys.putIfAbsent(controller, () => []);
    while (keys.length < labels.length) {
      keys.add(GlobalKey());
    }
    return SizedBox(
      height: 40,
      child: Focus(
        focusNode: node,
        autofocus: autofocus,
        onKeyEvent: (n, e) {
          final before = index;
          final result = _rowKey(n, e, labels.length, () => index, (i) {
            if (i != before) onMove(i);
          }, () => down.requestFocus(), up: up, down: down);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _revealChip(
                controller,
                node == _outletRow
                    ? _outlet
                    : node == _regionRow
                        ? _region
                        : _topic,
                labels.length);
          });
          return result;
        },
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Row(children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Center(
                key: keys[i],
                child: _Chip(
                  label: labels[i],
                  focused: focused && i == index,
                  selected: i == index,
                  onTap: () {
                    node.requestFocus();
                    if (i != index) onMove(i);
                  },
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.focused,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconOnly = false,
  });

  final String label;
  final IconData? icon;

  /// Just the icon (a narrow phone's header), the label as its tooltip.
  final bool iconOnly;
  final bool focused;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final quiet = FocusLook.of(context);
    final text =
        focused ? FocusLook.focusedText(context, scheme.primary) : Colors.white;
    if (iconOnly && icon != null) {
      return Tooltip(
        message: label,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.all(8),
            decoration: _newsFocusDecoration(scheme, quiet,
                radius: 18, focused: focused, selected: selected),
            child: Icon(icon, size: 20, color: text),
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: _newsFocusDecoration(scheme, quiet,
            radius: 18, focused: focused, selected: selected),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: text),
            const SizedBox(width: 6),
          ],
          Text(label,
              style: TextStyle(
                  color: text,
                  fontWeight: selected || focused
                      ? FontWeight.w600
                      : FontWeight.normal)),
        ]),
      ),
    );
  }
}

/// The app's focus look ([ModeButton]): focused = a dark sheen with the
/// accent outline and a soft glow (Quiet: tint + off-white outline), the
/// picked one = an accent outline. Never a flood of the accent colour: the
/// owner's photo of the News chips (box 1327) next to Read it.
BoxDecoration _newsFocusDecoration(ColorScheme scheme, bool quiet,
    {required double radius,
    required bool focused,
    required bool selected,
    Color rest = const Color(0x14FFFFFF),
    Color restBorder = Colors.white24}) {
  final r = BorderRadius.circular(radius);
  if (quiet) {
    return BoxDecoration(
      borderRadius: r,
      color: focused ? FocusLook.tint : rest,
      border: Border.all(
          color: focused
              ? FocusLook.outline
              : selected
                  ? Colors.white70
                  : restBorder,
          width: focused ? FocusLook.outlineWidth : 1),
    );
  }
  return BoxDecoration(
    borderRadius: r,
    color: focused ? null : rest,
    gradient: focused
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
    border: Border.all(
        color: focused || selected ? scheme.primary : restBorder,
        width: focused ? 2 : (selected ? 1.5 : 1)),
    boxShadow: GlassBlur.shadows(focused
        ? [
            BoxShadow(
                color: scheme.primary.withValues(alpha: 0.45), blurRadius: 14)
          ]
        : const []),
  );
}

class _StoryRow extends StatelessWidget {
  const _StoryRow({
    required this.story,
    required this.outlet,
    this.region,
    required this.focused,
    required this.selected,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
    this.breaking = false,
  });

  final NewsStory story;
  final bool breaking;
  final String outlet;

  /// The picked region the story's outlet is from (2+ regions).
  final String? region;
  final bool focused;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(8),
        decoration: _newsFocusDecoration(
            Theme.of(context).colorScheme, FocusLook.of(context),
            radius: 12,
            focused: focused,
            selected: false,
            rest: selected
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.04),
            restBorder: Colors.transparent),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 96,
              height: 64,
              child: story.imageUrl == null
                  ? const ColoredBox(
                      color: Color(0x22FFFFFF),
                      child: Icon(Icons.newspaper, color: Colors.white38))
                  : Image.network(story.imageUrl!,
                      fit: BoxFit.cover,
                      // Decoded at its box size (CLAUDE.md §10 (6)).
                      cacheWidth: (96 * dpr).round(),
                      errorBuilder: (_, __, ___) => const ColoredBox(
                          color: Color(0x22FFFFFF),
                          child: Icon(Icons.newspaper, color: Colors.white38))),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text.rich(
                    TextSpan(children: [
                      if (breaking)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            key: const ValueKey('news-breaking-tag'),
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                                color: const Color(0xFFD32F2F),
                                borderRadius: BorderRadius.circular(4)),
                            child: Text(tr('BREAKING'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800)),
                          ),
                        ),
                      TextSpan(text: story.title),
                    ]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.2)),
                const SizedBox(height: 3),
                Text(
                    [outlet, region ?? '', newsAge(story.published)]
                        .where((s) => s.isNotEmpty)
                        .join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.white60)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _StoryPreview extends StatelessWidget {
  const _StoryPreview({required this.story, required this.outlet, this.region});

  final NewsStory story;
  final String outlet;
  final String? region;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      final imageHeight =
          (box.maxWidth * 9 / 16).clamp(0.0, box.maxHeight * 0.55);
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (story.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: box.maxWidth,
                  height: imageHeight,
                  child: Image.network(story.imageUrl!,
                      key: ValueKey(story.imageUrl),
                      fit: BoxFit.cover,
                      cacheWidth: (box.maxWidth * dpr).round(),
                      errorBuilder: (_, __, ___) => const SizedBox()),
                ),
              ),
            const SizedBox(height: 12),
            Text(story.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, height: 1.2)),
            const SizedBox(height: 6),
            Text(
                [outlet, region ?? '', newsAge(story.published)]
                    .where((s) => s.isNotEmpty)
                    .join(' · '),
                style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 10),
            if (story.summary.isNotEmpty)
              Text(story.summary,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.35)),
          ],
        ),
      );
    });
  }
}

/// Opens the News tab (TV home's tabs column / pill / phone ☰).
Future<void> openNews(BuildContext context) async {
  final service = NewsService.instance;
  if (service == null) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'news'),
      builder: (_) => ChangeNotifierProvider.value(
          value: service, child: NewsScreen(service: service))));
}
