import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../l10n/l10n.dart';
import '../../services/external_player.dart';
import '../../services/recording_service.dart';
import '../../utils/reveal_on_screen.dart';
import '../../utils/title_search.dart';
import '../../utils/typing_pause.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/glass_menu.dart';
import '../../widgets/native_video_hole.dart';
import '../../widgets/roll_down_menu.dart';
import '../../widgets/setting_row.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/tv_menu_tile.dart';
import '../../widgets/tv_text_field_gate.dart';
import 'settings_catalog.dart';
import '../../widgets/tv_canvas.dart';

/// Settings (rebuilt 2026-11-10, owner: "if I'm brand new to this app and I
/// open the settings I get discouraged"): two glass panels over the
/// wallpaper. Left, the categories ([SettingsCatalog]); right, the focused
/// category's rows, with switches and choices changed right there (no page
/// for one switch) and the focused row's full explanation under the list.
/// Right / OK goes into the rows, Left / Back returns to the categories. A
/// portrait phone gets the categories as a list, each opening its own page.
///
/// Up/Down inside each column is plain Flutter default traversal on
/// purpose — every custom Up/Down interception tried on these screens
/// (`DpadVerticalNav`, `ExplicitFocusOrder`...) was unreliable on real
/// hardware, while plain top-to-bottom lists always worked. Each column is
/// its own [FocusScope] so Up/Down never crosses over; only Left/Right
/// between the two are explicit ([CallbackShortcuts], CLAUDE.md §10).
class SettingsMenuScreen extends StatefulWidget {
  const SettingsMenuScreen({super.key});

  @override
  State<SettingsMenuScreen> createState() => _SettingsMenuScreenState();
}

class _SettingsMenuScreenState extends State<SettingsMenuScreen>
    with _RecordingVolumes {
  final _railScope = FocusScopeNode(debugLabel: 'settings-rail');
  final _paneScope = FocusScopeNode(debugLabel: 'settings-pane');
  final List<FocusNode> _railNodes = [];
  final _firstEntryNode = FocusNode(debugLabel: 'settings-first-entry');
  final _help = ValueNotifier<String?>(null);
  final _searchNode = FocusNode(debugLabel: 'settings-search');
  final _query = TextEditingController();
  late final _shown = TypingPause(_query, _refresh);

  /// The rail's entries: 0 = Search, then the categories.
  int _selected = 1;
  bool _inPane = false;
  String? _nativeStatus;

  @override
  void initState() {
    super.initState();
    _paneScope.addListener(_onPaneFocus);
    _shown.listen();
    if (Platform.isAndroid) {
      NativeVideoSurface.statusLine().then((s) {
        if (mounted) setState(() => _nativeStatus = s);
      }, onError: (_) {});
    }
  }

  /// The category the remote stopped on: its page is built after a short
  /// rest, so moving through the categories doesn't build every page on
  /// the way (a whole-screen rebuild per step, frames up to 350 ms on the
  /// Homatics, 2026-11-13). Right / OK use it at once.
  Timer? _selectTimer;
  int? _pending;

  /// The category under the remote: the rail's gold frame follows it at
  /// once (owner, 2026-11-13: it stayed on the last one until the page
  /// came, like a late focus); the page ([_selected]) after the rest.
  final _railAt = ValueNotifier<int>(1);

  void _selectSoon(int i) {
    _railAt.value = i;
    _pending = i;
    _selectTimer?.cancel();
    _selectTimer = Timer(const Duration(milliseconds: 120), _applySelection);
  }

  /// Shows the [_pending] category; false = it was already shown.
  bool _applySelection() {
    _selectTimer?.cancel();
    _selectTimer = null;
    final i = _pending;
    _pending = null;
    if (i == null || !mounted || i == _selected) return false;
    setState(() => _selected = i);
    return true;
  }

  void _onPaneFocus() {
    if (_paneScope.hasFocus != _inPane) {
      setState(() => _inPane = _paneScope.hasFocus);
      if (!_inPane) _help.value = null;
    }
  }

  @override
  void dispose() {
    _paneScope.removeListener(_onPaneFocus);
    _selectTimer?.cancel();
    _railAt.dispose();
    _railScope.dispose();
    _paneScope.dispose();
    _firstEntryNode.dispose();
    _help.dispose();
    _searchNode.dispose();
    _shown.dispose();
    _query.dispose();
    for (final n in _railNodes) {
      n.dispose();
    }
    super.dispose();
  }

  FocusNode _railNode(int i) {
    while (_railNodes.length <= i) {
      _railNodes.add(FocusNode(debugLabel: 'settings-category'));
    }
    return _railNodes[i];
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _enterPane() {
    // A category still waiting for its page: build it, then go in.
    if (_applySelection()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _enterPane();
      });
      return;
    }
    _selected == 0
        ? _searchNode.requestFocus()
        : _firstEntryNode.requestFocus();
  }

  void _backToRail() => _railNode(_selected).requestFocus();

  /// Left goes back to the categories, except inside the search text (a
  /// keyboard's Left moves the cursor there until its start).
  KeyEventResult _paneKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent ||
        event.logicalKey != LogicalKeyboardKey.arrowLeft) {
      return KeyEventResult.ignored;
    }
    if (_searchNode.hasPrimaryFocus && _query.selection.baseOffset > 0) {
      return KeyEventResult.ignored;
    }
    _backToRail();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return withTvThemeIfNeeded(context, (context) {
      final categories = SettingsCatalog(context,
              refresh: _refresh, nativeStatus: _nativeStatus, volumes: _volumes)
          .build();
      if (_selected > categories.length) {
        _selected = 1;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _railAt.value = 1;
        });
      }
      final narrow = MediaQuery.sizeOf(context).width < 700;
      return PopScope(
        canPop: narrow || !_inPane,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _backToRail();
        },
        child: SettingsScaffold(
          title: tr('Settings'),
          panel: false,
          body: narrow
              ? ListView(children: [
                  SettingRow(
                    icon: Icons.search,
                    title: tr('Search settings'),
                    trailing: const SettingValue(),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const SettingsSearchScreen())),
                  ),
                  for (final c in categories)
                    SettingRow(
                      icon: c.icon,
                      title: c.title,
                      subtitle: c.description,
                      trailing: const SettingValue(),
                      // A category that is a page opens it at once.
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => c.page != null
                              ? c.page!(context)
                              : SettingsCategoryScreen(categoryId: c.id))),
                    ),
                  const SettingsFooter(),
                ])
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                          width: SettingsScaffold.compact ? 250 : 290,
                          child: GlassPanel(child: _buildRail(categories))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: GlassPanel(
                              child: _selected == 0
                                  ? _buildSearchPane(categories)
                                  : _buildPane(categories[_selected - 1]))),
                    ],
                  ),
                ),
        ),
      );
    });
  }

  Widget _buildRail(List<SettingsCategory> categories) {
    return FocusScope(
      node: _railScope,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): _enterPane,
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _railEntry(0, Icons.search, tr('Search settings')),
              const Divider(
                  height: 13, indent: 10, endIndent: 10, color: Colors.white12),
              for (var i = 0; i < categories.length; i++) ...[
                if (categories[i].advanced)
                  const Divider(
                      height: 13,
                      indent: 10,
                      endIndent: 10,
                      color: Colors.white12),
                _railEntry(i + 1, categories[i].icon, categories[i].title),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Focus follows the selector: the pane shows whichever entry is focused
  /// (wrapper not itself a focus target, CLAUDE.md §10).
  Widget _railEntry(int i, IconData icon, String title) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (f) {
          if (f) _selectSoon(i);
        },
        child: ValueListenableBuilder<int>(
          valueListenable: _railAt,
          builder: (context, at, _) => SettingRow(
            focusNode: _railNode(i),
            // Opens on the first category; Search is one Up away.
            autofocus: i == 1,
            icon: icon,
            title: title,
            selected: i == at,
            trailing: i == at
                ? Icon(Icons.chevron_right,
                    size: 20, color: Theme.of(context).colorScheme.primary)
                : null,
            onTap: () {
              _pending = i;
              _enterPane();
            },
          ),
        ),
      );

  Widget _buildSearchPane(List<SettingsCategory> categories) {
    return FocusScope(
      node: _paneScope,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _paneKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsPaneHeader(category: _searchCategory()),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: SettingsSearchField(
                  controller: _query, focusNode: _searchNode, pause: _shown),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: settingsSearchResults(categories, _shown.text,
                      refresh: _refresh, help: _help),
                ),
              ),
            ),
            SettingsHelpStrip(help: _help),
          ],
        ),
      ),
    );
  }

  Widget _buildPane(SettingsCategory c) {
    // A category that is a page (Sync): the page itself, Left at its left
    // edge back to the categories (_paneKey), its explanations in the help
    // line.
    if (c.page case final page?) {
      return FocusScope(
        node: _paneScope,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _paneKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                  child: KeyedSubtree(
                      key: ValueKey('settings-page-${c.id}'),
                      child: page(context, entry: _firstEntryNode, help: _help))),
              SettingsHelpStrip(help: _help),
            ],
          ),
        ),
      );
    }
    final first = c.items.where((i) => i is! SettingsCustom).firstOrNull;
    return FocusScope(
      node: _paneScope,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _paneKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsPaneHeader(category: c),
            // Outside the list: text can't take focus, so a version line
            // under the last row was never seen (owner, 1260).
            if (c.id == 'help') const SettingsVersionLine(),
            // Non-lazy on purpose: every row has a context, so the remote
            // reaches the last one (a lazy list once left Media Hub's Add
            // field unbuilt and unreachable, CLAUDE.md §13).
            Expanded(
              // The remote reaching the last row brings the notes under it
              // (credits) into view: text can't take focus.
              child: RevealListEnd(
                maxHidden: 0.9,
                child: SingleChildScrollView(
                  key: ValueKey(c.id),
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...settingsSectionWidgets(c,
                          refresh: _refresh,
                          help: _help,
                          firstNode: first == null ? null : _firstEntryNode,
                          first: first),
                      if (c.id == 'help')
                        const SettingsFooter(showVersion: false),
                    ],
                  ),
                ),
              ),
            ),
            SettingsHelpStrip(help: _help),
          ],
        ),
      ),
    );
  }
}

/// The section of each category that is open (owner, 2026-11-29: "a sub
/// group has a drop down. Make it easier for users to navigate and see
/// more. In appearance if I want to tweak my live tv I need to scroll
/// through all the tabs toggles"): one per category, kept while the app
/// runs; none = every section folded.
final _openSections = <String, String>{};

/// Tests: every category back to its folded sections.
@visibleForTesting
void resetSettingsFolds() => _openSections.clear();

/// Tests written before the folds look for a row as soon as its page opens:
/// test/flutter_test_config.dart turns folding off for them, and
/// test/settings_folds_test.dart back on.
@visibleForTesting
bool debugFoldSettingsSections = true;

/// Whether [category]'s titled sections fold: two or more of them (one
/// section alone stays open, with its title as before).
bool settingsSectionsFold(SettingsCategory category) =>
    debugFoldSettingsSections &&
    category.sections
            .where((s) => s.title != null && !s.highlight && s.items.isNotEmpty)
            .length >=
        2;

/// The rows of [category], under their section titles. [help] follows the
/// focused row's explanation; [firstNode] goes on the first row on screen
/// (the one Right from the categories lands on: [first], or the first
/// section's header when it's folded).
///
/// With two or more titled sections, each is a header that opens like a
/// drop-down ([settingsSectionsFold]); one is open at a time. Untitled
/// sections and the Start here card always show their rows.
List<Widget> settingsSectionWidgets(SettingsCategory category,
    {required VoidCallback refresh,
    ValueNotifier<String?>? help,
    FocusNode? firstNode,
    SettingsItem? first}) {
  final folds = settingsSectionsFold(category);
  final open = _openSections[category.id];
  var entryGiven = false;
  FocusNode? entryFor(Object row) {
    if (entryGiven || firstNode == null) return null;
    final isEntry = row is SettingsItem ? identical(row, first) : true;
    if (!isEntry) return null;
    entryGiven = true;
    return firstNode;
  }

  Widget tile(SettingsItem item) => SettingsItemTile(
        key: ValueKey('setting-${item.id}'),
        item: item,
        refresh: refresh,
        help: help,
        focusNode: entryFor(item),
      );

  return [
    for (final section in category.sections)
      if (section.items.isNotEmpty)
        if (section.highlight)
          SettingsHighlightCard(
            title: section.title,
            children: [for (final item in section.items) tile(item)],
          )
        else if (folds && section.title != null) ...[
          SettingsFoldHeader(
            key: ValueKey('fold-${category.id}-${section.title}'),
            title: section.title!,
            items: section.items,
            open: open == section.title,
            help: help,
            focusNode: entryFor(section),
            onTap: () {
              if (open == section.title) {
                _openSections.remove(category.id);
              } else {
                _openSections[category.id] = section.title!;
              }
              refresh();
            },
          ),
          if (open == section.title)
            for (final item in section.items) tile(item),
        ] else ...[
          if (section.title != null) SettingsSectionTitle(section.title!),
          for (final item in section.items) tile(item),
        ],
  ];
}

/// A folding section's header ([settingsSectionWidgets]): its title, the
/// names of what's inside while folded, a chevron. OK / a tap opens it (and
/// folds the one that was open); OK again folds it.
class SettingsFoldHeader extends StatelessWidget {
  const SettingsFoldHeader({
    super.key,
    required this.title,
    required this.items,
    required this.open,
    required this.onTap,
    this.help,
    this.focusNode,
  });

  final String title;
  final List<SettingsItem> items;
  final bool open;
  final VoidCallback onTap;
  final ValueNotifier<String?>? help;
  final FocusNode? focusNode;

  String get _names => [
        for (final item in items)
          if (item.title.isNotEmpty) item.title
      ].join(' · ');

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Semantics(
          expanded: open,
          child: SettingRow(
            focusNode: focusNode,
            icon: open ? Icons.expand_less : Icons.expand_more,
            title: title,
            // Folded: what's inside, so a setting is found without opening
            // every section.
            subtitle: open ? null : _names,
            selected: open,
            trailing: Text('${items.length}',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w600)),
            onFocusChange: (f) {
              if (f) help?.value = _names;
            },
            onTap: onTap,
          ),
        ),
      );
}

/// The Settings search category's header.
SettingsCategory _searchCategory() => SettingsCategory(
    id: 'search',
    icon: Icons.search,
    title: tr('Search settings'),
    description: tr(
        'Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.'),
    sections: const []);

/// Where recordings / downloads can go, for the Recordings rows (empty
/// where there are none, and in tests).
Future<List<RecordingVolume>> loadRecordingVolumes() async {
  if (!RecordingService.networkFolderSupported) return const [];
  try {
    await RecordingService.instance.init();
    // Apple TV / iPhone: the network folder only (its login is loaded).
    if (!RecordingService.downloadsSupported) return const [];
    return await RecordingService.instance.volumes();
  } catch (_) {
    return const [];
  }
}

/// The Settings screens' copy of [loadRecordingVolumes], loaded again when
/// the network folder is set up, changed or removed while Settings stays
/// open (AMD, 2026-11-29: a folder just set up was missing from "Save
/// recordings and downloads to", which offered and ticked This device even
/// after Save and use it, until Settings was opened again).
mixin _RecordingVolumes<T extends StatefulWidget> on State<T> {
  List<RecordingVolume> _volumes = const [];
  bool _volumesLoading = false;

  /// The network folder the list was loaded with (null = none).
  String? _volumesNetwork;

  static String? get _networkNow => RecordingService.networkFolderSupported
      ? RecordingService.instance.settings.network?.base
      : null;

  @override
  void initState() {
    super.initState();
    _loadVolumes();
    if (RecordingService.networkFolderSupported) {
      RecordingService.instance.addListener(_onRecordingSettings);
    }
    // Playback > Player app lists the player apps installed now (one
    // installed since the last visit shows up).
    if (Platform.isAndroid) {
      ExternalPlayer.instance.loadApps().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    if (RecordingService.networkFolderSupported) {
      RecordingService.instance.removeListener(_onRecordingSettings);
    }
    super.dispose();
  }

  void _loadVolumes() {
    if (_volumesLoading) return;
    _volumesLoading = true;
    loadRecordingVolumes().then((v) {
      _volumesLoading = false;
      _volumesNetwork = _networkNow;
      if (mounted) setState(() => _volumes = v);
    });
  }

  /// The service notifies on every change (downloads too): reload only when
  /// the network folder isn't the one the list has.
  void _onRecordingSettings() {
    if (mounted && !_volumesLoading && _networkNow != _volumesNetwork) {
      _loadVolumes();
    }
  }
}

/// Every row matching [query] (title, description, help, choices, its
/// category and section; accents and case ignored), each a working row:
/// a switch flips right in the results.
List<Widget> settingsSearchResults(
    List<SettingsCategory> categories, String query,
    {required VoidCallback refresh, ValueNotifier<String?>? help}) {
  final words = TitleSearch.fold(query)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return const [];
  final rows = <Widget>[];
  var more = 0;
  for (final c in categories) {
    for (final section in c.sections) {
      for (final item in section.items) {
        if (item is SettingsCustom) continue;
        final text = TitleSearch.fold([
          item.title,
          item.subtitle ?? '',
          item.help ?? '',
          c.title,
          section.title ?? '',
          if (item is SettingsChoice) ...item.options.map((o) => o.label),
          if (item is SettingsLink) item.keywords ?? '',
        ].join(' '));
        if (!words.every(text.contains)) continue;
        if (rows.length >= settingsSearchMax) {
          more++;
          continue;
        }
        rows.add(SettingsItemTile(
          key: ValueKey('search-${item.id}'),
          item: item,
          refresh: refresh,
          help: help,
          where:
              [c.title, if (section.title != null) section.title!].join(' › '),
        ));
      }
    }
  }
  if (rows.isEmpty) {
    rows.add(Padding(
      padding: const EdgeInsets.all(16),
      child: Text(tr('No setting matches "{query}".', {'query': query.trim()}),
          style: const TextStyle(color: Colors.white70)),
    ));
  } else if (more > 0) {
    rows.add(Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
          tr('{count} more settings match: keep typing.',
              {'count': '$more'}),
          style: const TextStyle(color: Colors.white70)),
    ));
  }
  return rows;
}

/// At most this many results are built: a word's first letter matched
/// almost every setting, each a working row (a switch, a choice), all built
/// in the key press's frame (Homatics 1260: 1.36 s for the "s" of "sport",
/// while VesperTV's keyboard, drawn in the same frame, froze). Every result
/// stays reachable: the rest are one more letter away.
const settingsSearchMax = 20;

/// The search text: gated on a TV box (OK opens the keyboard,
/// CLAUDE.md §10), Down goes on to the results.
class SettingsSearchField extends StatefulWidget {
  const SettingsSearchField(
      {super.key,
      required this.controller,
      required this.focusNode,
      this.pause});

  final TextEditingController controller;
  final FocusNode focusNode;

  /// The results' text: the search key shows the results at once, then
  /// goes on to the first.
  final TypingPause? pause;

  @override
  State<SettingsSearchField> createState() => _SettingsSearchFieldState();
}

/// Rebuilds itself when the text becomes empty or not (the clear X): the
/// screen's results follow the text only after a pause.
class _SettingsSearchFieldState extends State<SettingsSearchField> {
  TextEditingController get controller => widget.controller;
  FocusNode get focusNode => widget.focusNode;
  late bool _empty = controller.text.isEmpty;

  @override
  void initState() {
    super.initState();
    controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(SettingsSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != controller) {
      old.controller.removeListener(_onText);
      controller.addListener(_onText);
      _empty = controller.text.isEmpty;
    }
  }

  @override
  void dispose() {
    controller.removeListener(_onText);
    super.dispose();
  }

  void _onText() {
    if (controller.text.isEmpty != _empty) {
      setState(() => _empty = controller.text.isEmpty);
    }
  }

  void _toResults() {
    if (focusNode.focusInDirection(TraversalDirection.down)) return;
    if (TvTextFieldGate.isEditing(focusNode)) {
      TvTextFieldGate.stopEditing(focusNode);
    } else {
      focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) => TvTextFieldGate(
        focusNode: focusNode,
        builder: (context, readOnly) => TextField(
          controller: controller,
          focusNode: focusNode,
          readOnly: readOnly,
          autocorrect: false,
          textInputAction: TextInputAction.search,
          // The search key: on to the first result (the keyboard closes as
          // the field loses focus). Not onSubmitted: by then the field had
          // given its focus back to the pane and the move started from
          // nothing, landing on the clear X (cillfog, 2026-11-26).
          onEditingComplete: () {
            final pause = widget.pause;
            if (pause != null && pause.text != controller.text) {
              // Typed within the pause: the results first.
              pause.now();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _toResults();
              });
              return;
            }
            _toResults();
          },
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: tr('Search settings'),
            suffixIcon: _empty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: tr('Clear'),
                    onPressed: controller.clear,
                  ),
          ),
        ),
      );
}

/// A phone's Settings search: the field, then working result rows.
class SettingsSearchScreen extends StatefulWidget {
  const SettingsSearchScreen({super.key});

  @override
  State<SettingsSearchScreen> createState() => _SettingsSearchScreenState();
}

class _SettingsSearchScreenState extends State<SettingsSearchScreen>
    with _RecordingVolumes {
  final _query = TextEditingController();
  final _focus = FocusNode(debugLabel: 'settings-search-phone');
  late final _shown = TypingPause(_query, _refresh);

  @override
  void initState() {
    super.initState();
    _shown.listen();
  }

  @override
  void dispose() {
    _shown.dispose();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return withTvThemeIfNeeded(context, (context) {
      final categories =
          SettingsCatalog(context, refresh: _refresh, volumes: _volumes)
              .build();
      return SettingsScaffold(
        title: tr('Search settings'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          children: [
            SettingsSearchField(
                controller: _query, focusNode: _focus, pause: _shown),
            const SizedBox(height: 8),
            ...settingsSearchResults(categories, _shown.text,
                refresh: _refresh),
          ],
        ),
      );
    });
  }
}

/// A gold-edged card around a few rows: Start here, until the first
/// playlist is added.
class SettingsHighlightCard extends StatelessWidget {
  const SettingsHighlightCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.02),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
              child: Text(title!.toUpperCase(),
                  style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                      color: accent)),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// One [SettingsItem] as a [SettingRow]: a switch flips in place, a choice
/// rolls down beside the row, a link opens its page.
class SettingsItemTile extends StatelessWidget {
  const SettingsItemTile(
      {super.key,
      required this.item,
      required this.refresh,
      this.help,
      this.focusNode,
      this.where});

  final SettingsItem item;
  final VoidCallback refresh;
  final ValueNotifier<String?>? help;
  final FocusNode? focusNode;

  /// A search result: where the row lives (category › section), shown
  /// instead of its description.
  final String? where;

  void _focus(bool f) {
    if (f) help?.value = item.help ?? item.subtitle;
  }

  /// Without a help strip (a phone's category page) the row shows its
  /// explanation itself.
  String? get _subtitle =>
      where ?? (help == null ? item.subtitle ?? item.help : item.subtitle);

  int get _subtitleLines => help == null ? 2 : 1;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    return switch (item) {
      SettingsCustom() => item.builder(context),
      SettingsToggle() => SettingRow(
          focusNode: focusNode,
          icon: item.icon,
          title: item.title,
          subtitle: _subtitle,
          subtitleMaxLines: _subtitleLines,
          toggled: item.value,
          trailing: GlassSwitch(value: item.value),
          onFocusChange: _focus,
          onTap: () {
            item.onChanged(!item.value);
            refresh();
          },
        ),
      SettingsChoice() => Builder(
          builder: (rowContext) => SettingRow(
            focusNode: focusNode,
            icon: item.icon,
            title: item.title,
            subtitle: _subtitle,
            subtitleMaxLines: _subtitleLines,
            trailing: SettingValue(
                text: item.valueLabel,
                icon: item.onStep == null
                    ? Icons.unfold_more
                    : Icons.code /* ‹ › : Left/Right change it */),
            onFocusChange: _focus,
            onLeft: item.onStep == null ? null : () => item.onStep!(-1),
            onRight: item.onStep == null ? null : () => item.onStep!(1),
            onTap: () => _pick(rowContext, item),
          ),
        ),
      SettingsLink() => SettingRow(
          focusNode: focusNode,
          icon: item.icon,
          title: item.title,
          subtitle: _subtitle,
          subtitleMaxLines: _subtitleLines,
          trailing: SettingValue(text: item.value),
          onFocusChange: _focus,
          onTap: () async {
            await openSettingsPage<void>(context, item.page,
                floating: item.floating);
            refresh();
          },
        ),
      SettingsAction() => SettingRow(
          focusNode: focusNode,
          icon: item.icon,
          title: item.title,
          subtitle: _subtitle,
          subtitleMaxLines: _subtitleLines,
          trailing: item.value == null
              ? null
              : SettingValue(text: item.value, icon: null),
          onFocusChange: _focus,
          onTap: () async {
            await item.run(context);
            refresh();
          },
        ),
    };
  }

  /// The choices roll down from the row's right end, the current one
  /// focused (it is "you are here").
  Future<void> _pick(BuildContext rowContext, SettingsChoice item) async {
    final box = rowContext.findRenderObject() as RenderBox?;
    Rect? anchor;
    const width = 320.0;
    if (box != null && box.hasSize) {
      final rect = overlayRectOf(rowContext, box);
      final left = (rect.right - width).clamp(rect.left, rect.right);
      anchor = Rect.fromLTWH(left, rect.top, width, rect.height);
    }
    final picked = await showRollDownMenu<String>(
      rowContext,
      anchor: anchor,
      title: item.title,
      centered: false,
      width: width,
      items: [
        for (final o in item.options)
          RollDownMenuItem(
            value: o.value,
            icon: Icons.circle_outlined,
            label: o.label,
            subtitle: o.subtitle,
            selected: o.value == item.selected,
            dimmed: o.dimmed ?? false,
          ),
      ],
    );
    if (picked == null || picked == item.selected) return;
    item.onPick(picked);
    refresh();
  }
}

/// A small caps title over a group of rows.
class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final compact = CompactMenus.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(14, compact ? 12 : 16, 14, 4),
      child: Text(title.toUpperCase(),
          style: TextStyle(
              fontSize: compact ? 11 : 12,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.5))),
    );
  }
}

/// The pane's top: the category's icon, name and what's inside it.
class SettingsPaneHeader extends StatelessWidget {
  const SettingsPaneHeader({super.key, required this.category});

  final SettingsCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact = CompactMenus.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, compact ? 12 : 18, 20, compact ? 4 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(category.icon, size: compact ? 26 : 34, color: scheme.primary),
          SizedBox(width: compact ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.title,
                    style: TextStyle(
                        fontSize: compact ? 18 : 22,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(category.description,
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: compact ? 12.5 : null)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Under the rows: the focused row's full explanation, so the rows
/// themselves stay one short line each.
class SettingsHelpStrip extends StatelessWidget {
  const SettingsHelpStrip({super.key, required this.help});

  final ValueListenable<String?> help;

  @override
  Widget build(BuildContext context) {
    final compact = CompactMenus.of(context);
    return ValueListenableBuilder<String?>(
      valueListenable: help,
      builder: (context, text, _) => Container(
        constraints: BoxConstraints(minHeight: compact ? 44 : 52),
        padding:
            EdgeInsets.fromLTRB(20, compact ? 8 : 10, 20, compact ? 8 : 12),
        decoration: const BoxDecoration(
          color: Color(0x2E000000),
          border: Border(top: BorderSide(color: Colors.white12)),
        ),
        child: text == null || text.isEmpty
            ? const SizedBox.shrink()
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: compact ? 16 : 18,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: compact ? 12.5 : 13.5,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.8))),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Portrait phone: one category's rows on their own page.
class SettingsCategoryScreen extends StatefulWidget {
  const SettingsCategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<SettingsCategoryScreen> createState() => _SettingsCategoryScreenState();
}

class _SettingsCategoryScreenState extends State<SettingsCategoryScreen>
    with _RecordingVolumes {
  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return withTvThemeIfNeeded(context, (context) {
      final category =
          SettingsCatalog(context, refresh: _refresh, volumes: _volumes)
              .build()
              .where((c) => c.id == widget.categoryId)
              .firstOrNull;
      if (category == null) {
        return SettingsScaffold(title: tr('Settings'), body: const SizedBox());
      }
      if (category.page case final page?) return page(context);
      return SettingsScaffold(
        title: category.title,
        // Non-lazy, like the TV pane: every row is reachable (a keyboard,
        // a remote on a small screen).
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsPaneHeader(category: category),
              if (category.id == 'help') const SettingsVersionLine(),
              // No focus to follow on a touch screen: each row shows its
              // explanation itself (two lines).
              ...settingsSectionWidgets(category, refresh: _refresh),
              if (category.id == 'help')
                const SettingsFooter(showVersion: false),
            ],
          ),
        ),
      );
    });
  }
}

/// "1.0.73 (961)": the version plus the build number, written the way
/// TestFlight lists builds. Every test build and TestFlight upload of a week
/// shares one version, so the version alone can't tell them apart (owner,
/// 2026-11-22: "Especially iOS, they're all on 0.73"). A platform that
/// reports no build number shows the version alone.
String fullVersion(PackageInfo info) {
  final build = info.buildNumber.trim();
  return build.isEmpty ? info.version : '${info.version} ($build)';
}

/// "Version 1.0.76 (1260)": reads whatever code is actually running via
/// PackageInfo (same source CheckUpdatesScreen's "Current version" line
/// uses) rather than a hand-typed constant — requested directly: "so I can
/// confirm easily the current version inside the app".
class SettingsVersionText extends StatelessWidget {
  const SettingsVersionText({super.key, required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          return Text(
            info == null
                ? tr('Version —')
                : tr('Version {version}', {'version': fullVersion(info)}),
            style: style,
          );
        },
      );
}

/// The version on a line of its own under the Help page's header, where it
/// is always in view (it sat under the last row, which the remote never
/// scrolled to: owner, 1260). Not focusable.
class SettingsVersionLine extends StatelessWidget {
  const SettingsVersionLine({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 6),
        child: SettingsVersionText(
            style: TextStyle(fontSize: 12, color: Colors.white54)),
      );
}

/// Version, bug-report address and the TMDB / Trakt / Simkl / sports
/// data credits. [showVersion] false = the Help page, which shows the
/// version at its top ([SettingsVersionLine]).
class SettingsFooter extends StatelessWidget {
  const SettingsFooter({super.key, this.showVersion = true});

  final bool showVersion;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 11, color: Colors.grey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showVersion)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: SettingsVersionText(style: small),
          )
        else
          const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(tr('Report any bugs or glitches to noxqcx@gmail.com'),
              style: small),
        ),
        // TMDB's terms ask for this wherever their data/images show —
        // posters and backdrops come from TMDB's image CDN even without a
        // key (provider links, upgraded to HD by hdImageUrl), so it lives
        // here, not only in the TMDB key screen.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            '${tr('Movie and TV artwork and data may come from TMDB (The Movie Database).')} '
            '${tr('This product uses the TMDB API but is not endorsed or certified by TMDB.')} '
            // Where titles stream (own Movies / TV Shows groups by service,
            // the AI's my_groups streaming / sort_by_service): TMDB's watch
            // providers come from JustWatch, whose terms ask for the credit.
            '${tr('Where-to-watch data by JustWatch (via TMDB), not affiliated with VesperTV.')} '
            // Credit for the watch trackers (Settings > Trakt & Simkl),
            // owner 2026-10-19.
            '${tr('Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.')} '
            // Sports Trak data credit + non-affiliation (owner, 2026-11-11):
            // ESPN's public endpoints, TheSportsDB, IntroDB.
            '${tr('Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.')}',
            style: small,
          ),
        ),
      ],
    );
  }
}
