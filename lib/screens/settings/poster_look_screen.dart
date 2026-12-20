// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/app_preferences.dart';
import '../../services/playlist_manager.dart';
import '../../utils/desktop_platform.dart';
import '../../utils/poster_look.dart';
import '../../widgets/glass_menu.dart';
import '../../widgets/mode_button.dart';
import '../../widgets/poster_card.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/tv_dialog_option.dart';

/// Settings > Appearance > Look > Posters > Make it your own (owner,
/// 2026-12-12: "customize their poster sizes and shape ... they have a card
/// display to the left where users can see the actual changes before
/// applying it").
///
/// Left: a flat window onto a slice of the real browse screen at TRUE size
/// (a row title and two rows of real [PosterCard]s with the viewer's own
/// art, the first one drawn focused), clipped at its edge. Right: the
/// controls, each a stepped row (Left / Right one step; Up / Down always
/// leave it, the 1.0.58 transparency slider trapped the remote). Moving a
/// control changes only the preview (a draft); Apply puts it on every row
/// and grid, for this profile. Back with a draft not applied asks Apply /
/// Discard.
class PosterLookScreen extends StatefulWidget {
  const PosterLookScreen({super.key});

  @override
  State<PosterLookScreen> createState() => _PosterLookScreenState();
}

/// The page's draft: the look and the shape (Posters: Vertical / Wide).
@immutable
class _Draft {
  const _Draft(this.look, this.wide);
  final PosterLook look;
  final bool wide;

  _Draft withLook(PosterLook look) => _Draft(look, wide);

  @override
  bool operator ==(Object other) =>
      other is _Draft && other.look == look && other.wide == wide;

  @override
  int get hashCode => Object.hash(look, wide);
}

/// One preview card's picture and title (the viewer's own titles; empty
/// when nothing is loaded yet).
class _Sample {
  const _Sample(this.title, this.poster, this.backdrop);
  final String title;
  final String? poster;
  final String? backdrop;
}

class _PosterLookScreenState extends State<PosterLookScreen> {
  late final ValueNotifier<_Draft> _draft;
  late _Draft _applied;

  /// Which control has the remote (the preview's measure line shows for
  /// size and spacing).
  final _focusedControl = ValueNotifier<String?>(null);
  bool _asking = false;

  late final List<_Sample> _movies;
  late final List<_Sample> _shows;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<AppPreferences>();
    _applied = _Draft(prefs.posterLook, prefs.wideCards);
    _draft = ValueNotifier(_applied)..addListener(_draftMoved);
    // A few titles already loaded, read once (never a catalog query here).
    final playlist = context.read<PlaylistManager?>();
    List<_Sample> pick(Iterable<_Sample> all) => [
          for (final s in all)
            if (s.poster != null && s.poster!.isNotEmpty) s
        ].take(_perRow).toList();
    List<_Sample> movies = const [];
    List<_Sample> shows = const [];
    try {
      movies = pick((playlist?.allCachedVod ?? const [])
          .take(400)
          .map((c) => _Sample(c.name, c.posterUrl, c.backdropUrl)));
      shows = pick((playlist?.allCachedSeries ?? const [])
          .take(400)
          .map((s) => _Sample(s.name, s.coverUrl, s.backdropUrl)));
    } catch (_) {
      // A playlist still loading: placeholders.
    }
    _movies = movies.isNotEmpty ? movies : _placeholders(0);
    _shows = shows.isNotEmpty
        ? shows
        : (movies.length > 4 ? movies.reversed.toList() : _placeholders(1));
  }

  /// Cards drawn per preview row (more than fit at the smallest size; the
  /// rest is clipped).
  static const _perRow = 12;

  static List<_Sample> _placeholders(int row) => [
        for (var i = 1; i <= _perRow; i++)
          _Sample(tr('Title {n}', {'n': '${row * _perRow + i}'}), null, null),
      ];

  @override
  void dispose() {
    _draft.dispose();
    _focusedControl.dispose();
    super.dispose();
  }

  bool get _dirty => _draft.value != _applied;

  /// The page itself rebuilds only when the draft starts or stops differing
  /// from what is applied (Back's question); a step rebuilds the preview and
  /// the controls alone.
  bool _wasDirty = false;
  void _draftMoved() {
    if (_dirty != _wasDirty && mounted) setState(() => _wasDirty = _dirty);
  }

  void _set(_Draft d) => _draft.value = d;

  void _apply() {
    final prefs = context.read<AppPreferences>();
    final d = _draft.value;
    if (d.look != prefs.posterLook) prefs.setPosterLook(d.look);
    if (d.wide != prefs.wideCards) prefs.setWideCards(d.wide);
    setState(() {
      _applied = d;
      _wasDirty = false;
    });
  }

  Future<void> _askOnBack() async {
    if (_asking) return;
    _asking = true;
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        title: Text(tr('Apply your changes?')),
        children: [
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop('apply'),
            child: Text(tr('Apply')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('discard'),
            child: Text(tr('Discard')),
          ),
        ],
      ),
    );
    _asking = false;
    if (!mounted || choice == null) return;
    if (choice == 'apply') {
      _apply();
    } else {
      _draft.value = _applied;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final stacked = size.width < 700 || size.height > size.width;
    final controls = _Controls(
      draft: _draft,
      focusedControl: _focusedControl,
      onChanged: _set,
      onReset: () => _set(const _Draft(PosterLook.standard, false)),
      onApply: _apply,
    );
    final preview = _Preview(
      draft: _draft,
      focusedControl: _focusedControl,
      movies: _movies,
      shows: _shows,
      oneRow: stacked,
    );
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askOnBack();
      },
      child: SettingsScaffold(
        title: tr('Make it your own…'),
        wide: true,
        onBack: () => Navigator.of(context).maybePop(),
        body: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  preview,
                  Expanded(child: controls),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 6, child: preview),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: controls),
                ],
              ),
      ),
    );
  }
}

/// The browse rows' card metrics for a draft, as the TV home draws them
/// (`_browsePosterWidth` etc.: computers 1.26x, Wide 1.1x and 16:9, and
/// [PosterLook.phoneWideRowFit] on a portrait phone: [phoneRows]).
class _Metrics {
  _Metrics(_Draft d, {bool phoneRows = false})
      : look = d.look,
        wide = d.wide {
    final f = isDesktop ? 1.26 : 1.0;
    final fit = wide && phoneRows ? PosterLook.phoneWideRowFit : 1.0;
    final s = wide ? PosterLook.wideStyleScale * f * fit : f;
    posterHeight = look.posterHeight * s;
    width = wide ? look.wideStyleWidth * f * fit : look.width * f;
    titleHeight = look.titleHeight * s;
  }

  final PosterLook look;
  final bool wide;
  late final double width;
  late final double posterHeight;
  late final double titleHeight;

  /// TV home: 9 px above and below the cards for the focus zoom.
  static const focusPad = 9.0;
  double get rowHeight => posterHeight + titleHeight + 2 * focusPad;
  double get slot => width + look.gap;

  /// The space under a row, as the TV home's rows.
  double get rowGap => (10 + look.extraGap).clamp(2.0, 40.0);
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.draft,
    required this.focusedControl,
    required this.movies,
    required this.shows,
    required this.oneRow,
  });

  final ValueNotifier<_Draft> draft;
  final ValueNotifier<String?> focusedControl;
  final List<_Sample> movies;
  final List<_Sample> shows;
  final bool oneRow;

  @override
  Widget build(BuildContext context) {
    // The preview alone rebuilds on a step; never focusable.
    return ExcludeFocus(
      child: RepaintBoundary(
        child: ValueListenableBuilder<_Draft>(
          valueListenable: draft,
          builder: (context, d, _) {
            // A portrait phone, as the TV home's `_compact`.
            final screen = MediaQuery.sizeOf(context);
            final m = _Metrics(d,
                phoneRows: screen.width < 600 && screen.height > screen.width);
            Widget row(String title, List<_Sample> items, bool focusFirst) =>
                Padding(
                  padding: EdgeInsets.only(bottom: m.rowGap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 40,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(title,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: m.rowHeight,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            maxWidth: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: _Metrics.focusPad),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < items.length; i++)
                                    PosterCard(
                                      key: ValueKey('preview-$title-$i'),
                                      look: d.look,
                                      showFocused: focusFirst && i == 0,
                                      title: items[i].title,
                                      imageUrl: items[i].poster,
                                      wideStyle: d.wide,
                                      backdropUrl:
                                          d.wide ? items[i].backdrop : null,
                                      cardWidth: m.width,
                                      cardPosterHeight: m.posterHeight,
                                      onTap: () {},
                                      onFocusGained: () {},
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
            return ClipRect(
              child: LayoutBuilder(builder: (context, box) {
                final perRow =
                    ((box.maxWidth - 12) / m.slot).floor().clamp(1, 99);
                final rows = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row(tr('Movies'), movies, true),
                    if (!oneRow) row(tr('TV Shows'), shows, false),
                  ],
                );
                // True size: what doesn't fit is cut at the preview's edge
                // (the biggest cards show fewer, as the rows will).
                final clipped = SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: rows,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: oneRow ? MainAxisSize.min : MainAxisSize.max,
                  children: [
                    if (oneRow) clipped else Expanded(child: clipped),
                    ValueListenableBuilder<String?>(
                      valueListenable: focusedControl,
                      builder: (_, control, __) => SizedBox(
                        height: 20,
                        child: const {'size', 'width', 'height', 'spacing'}
                                .contains(control)
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  tr(
                                      '{count} per row · {gap} px between cards',
                                      {
                                        'count': '$perRow',
                                        'gap': '${d.look.gap.round()}',
                                      }),
                                  style: const TextStyle(
                                      color: Colors.white38, fontSize: 12),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.draft,
    required this.focusedControl,
    required this.onChanged,
    required this.onReset,
    required this.onApply,
  });

  final ValueNotifier<_Draft> draft;
  final ValueNotifier<String?> focusedControl;
  final ValueChanged<_Draft> onChanged;
  final VoidCallback onReset;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_Draft>(
      valueListenable: draft,
      builder: (context, d, _) {
        final look = d.look;
        void setLook(PosterLook l) => onChanged(d.withLook(l));
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 8, 8, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(
                tr('Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.'),
                style: const TextStyle(color: Colors.white60, fontSize: 13),
              ),
            ),
            _StepRow(
              id: 'shape',
              title: tr('Posters'),
              value: d.wide ? tr('Wide (16:9)') : tr('Vertical'),
              step: d.wide ? 1 : 0,
              count: 2,
              autofocus: true,
              focusedControl: focusedControl,
              onStep: (s) => onChanged(_Draft(look, s == 1)),
            ),
            _StepRow(
              id: 'size',
              title: tr('Card size'),
              value: tr(
                  '{percent}%', {'percent': '${(look.scale * 100).round()}'}),
              step:
                  look.sizeStep.clamp(0, PosterLook.screenMaxSizeStep).toInt(),
              // Only the sizes whose rows fit this screen.
              count: PosterLook.screenMaxSizeStep + 1,
              focusedControl: focusedControl,
              onStep: (s) => setLook(look.copyWith(sizeStep: s)),
            ),
            // On top of the size (owner, 2026-12-12: "add width or height on
            // top of the %"): the poster only, never the title.
            _StepRow(
              id: 'width',
              title: tr('Card width'),
              value: _shapeText(look.widthPercent),
              step: look.widthStep,
              count: PosterLook.shapeSteps.length,
              focusedControl: focusedControl,
              onStep: (s) => setLook(look.copyWith(widthStep: s)),
            ),
            _StepRow(
              id: 'height',
              title: tr('Card height'),
              value: _shapeText(look.heightPercent),
              step: look.heightStep,
              count: PosterLook.shapeSteps.length,
              focusedControl: focusedControl,
              onStep: (s) => setLook(look.copyWith(heightStep: s)),
            ),
            _StepRow(
              id: 'corners',
              title: tr('Rounded corners'),
              value: look.radius == 0
                  ? tr('Square')
                  : tr('{n} px', {'n': '${look.radius.round()}'}),
              step: look.cornerStep,
              count: PosterLook.cornerSteps.length,
              focusedControl: focusedControl,
              onStep: (s) => setLook(look.copyWith(cornerStep: s)),
            ),
            _StepRow(
              id: 'spacing',
              title: tr('Card spacing'),
              value: tr('{n} px', {'n': '${look.gap.round()}'}),
              step: look.spacingStep,
              count: PosterLook.spacingSteps.length,
              focusedControl: focusedControl,
              onStep: (s) => setLook(look.copyWith(spacingStep: s)),
            ),
            _SwitchRow(
              id: 'titles',
              title: tr('Show titles'),
              value: look.showTitles,
              focusedControl: focusedControl,
              onChanged: (v) => setLook(look.copyWith(showTitles: v)),
            ),
            const SizedBox(height: 12),
            ModeButton(
              key: const ValueKey('poster-look-reset'),
              icon: Icons.restart_alt,
              label: tr('Reset to default'),
              selected: false,
              onTap: onReset,
            ),
            const SizedBox(height: 8),
            ModeButton(
              key: const ValueKey('poster-look-apply'),
              icon: Icons.check,
              label: tr('Apply'),
              selected: false,
              onTap: onApply,
            ),
          ],
        );
      },
    );
  }
}

/// A width / height change: "Normal", or "+10%" / "-15%".
String _shapeText(int percent) => percent == 0
    ? tr('Normal')
    : tr('{percent}%', {'percent': percent > 0 ? '+$percent' : '$percent'});

/// The focus look of the page's rows: the gold outline of Settings' rows.
BoxDecoration _rowDecoration(BuildContext context, bool focused) =>
    BoxDecoration(
      color: focused
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.03),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
          color:
              focused ? Theme.of(context).colorScheme.primary : Colors.white12,
          width: focused ? 2 : 1),
    );

/// A stepped control: title + value, a row of segments (filled up to the
/// step). Left / Right move one step (held: repeats); Up / Down are never
/// taken, so the remote always leaves it. Touch / mouse: tap or drag along
/// the segments.
class _StepRow extends StatefulWidget {
  const _StepRow({
    required this.id,
    required this.title,
    required this.value,
    required this.step,
    required this.count,
    required this.onStep,
    required this.focusedControl,
    this.autofocus = false,
  });

  final String id;
  final String title;
  final String value;
  final int step;
  final int count;
  final ValueChanged<int> onStep;
  final ValueNotifier<String?> focusedControl;
  final bool autofocus;

  @override
  State<_StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<_StepRow> {
  bool _focused = false;

  void _go(int step) {
    final s = step.clamp(0, widget.count - 1);
    if (s != widget.step) widget.onStep(s);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _go(widget.step - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _go(widget.step + 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _fromX(double x, double width) {
    if (width <= 0) return;
    _go(((x / width) * widget.count).floor());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Focus(
        key: ValueKey('poster-look-${widget.id}'),
        autofocus: widget.autofocus,
        onKeyEvent: _onKey,
        onFocusChange: (f) {
          setState(() => _focused = f);
          if (f) {
            widget.focusedControl.value = widget.id;
          } else if (widget.focusedControl.value == widget.id) {
            widget.focusedControl.value = null;
          }
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: _rowDecoration(context, _focused),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(widget.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  if (_focused && widget.step > 0)
                    Icon(Icons.chevron_left, size: 18, color: scheme.primary),
                  Text(widget.value,
                      style: TextStyle(
                          fontSize: 14,
                          color: _focused ? scheme.primary : Colors.white70)),
                  if (_focused && widget.step < widget.count - 1)
                    Icon(Icons.chevron_right, size: 18, color: scheme.primary),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, box) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (e) => _fromX(e.localPosition.dx, box.maxWidth),
                  onHorizontalDragUpdate: (e) =>
                      _fromX(e.localPosition.dx, box.maxWidth),
                  child: SizedBox(
                    height: 14,
                    child: Row(
                      children: [
                        for (var i = 0; i < widget.count; i++)
                          Expanded(
                            child: Container(
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: i <= widget.step
                                    ? (_focused
                                        ? scheme.primary
                                        : scheme.primary.withValues(alpha: 0.6))
                                    : Colors.white24,
                                borderRadius: BorderRadius.circular(3),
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
        ),
      ),
    );
  }
}

/// An on / off row: OK (or a tap) flips it; Left / Right too.
class _SwitchRow extends StatefulWidget {
  const _SwitchRow({
    required this.id,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.focusedControl,
  });

  final String id;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final ValueNotifier<String?> focusedControl;

  @override
  State<_SwitchRow> createState() => _SwitchRowState();
}

class _SwitchRowState extends State<_SwitchRow> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.gameButtonA ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      widget.onChanged(!widget.value);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Focus(
        key: ValueKey('poster-look-${widget.id}'),
        onKeyEvent: _onKey,
        onFocusChange: (f) {
          setState(() => _focused = f);
          if (f) {
            widget.focusedControl.value = widget.id;
          } else if (widget.focusedControl.value == widget.id) {
            widget.focusedControl.value = null;
          }
        },
        child: GestureDetector(
          onTap: () => widget.onChanged(!widget.value),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
            decoration: _rowDecoration(context, _focused),
            child: Row(
              children: [
                Expanded(
                  child: Text(widget.title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                ExcludeFocus(
                  child: Switch(
                    value: widget.value,
                    onChanged: widget.onChanged,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
