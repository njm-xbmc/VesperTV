import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../b2b/source_priority.dart';
import '../l10n/l10n.dart';
import '../services/archive_service.dart';
import '../services/archive_stream_session.dart';
import '../services/archive_playback_sources.dart';
import '../services/archive_stream_size.dart';
import '../services/storage_service.dart';
import 'archive_playback_settings.dart';
import 'stream_badge_row.dart';
import 'tv_menu_tile.dart';

/// Why nothing is listed when every source sent only links this device
/// leaves out ([ArchiveStreamSession.onlyLeftOut]); null otherwise.
String? onlySkippedMessage(ArchiveStreamSession? session) =>
    session?.onlyLeftOut?.message();

class ArchiveStreamPicker extends StatefulWidget {
  const ArchiveStreamPicker(
      {super.key,
      required this.options,
      this.session,
      this.autoSelect,
      this.notice});
  final List<ArchiveStreamOption> options;

  /// A line under the title, set while the list is open (resume couldn't
  /// find the stream picked last time).
  final ValueListenable<String?>? notice;
  final ArchiveStreamSession? session;
  final Future<ArchiveStreamOption?> Function(List<ArchiveStreamOption>)?
      autoSelect;
  @override
  State<ArchiveStreamPicker> createState() => _ArchiveStreamPickerState();
}

class _ArchiveStreamPickerState extends State<ArchiveStreamPicker> {
  final Map<String, FocusNode> _nodes = {};
  final List<ArchiveStreamOption> _visible = [];
  String? _source;
  bool _interacted = false, _checked = false;

  /// Search again was pressed and its answers aren't all in: the button
  /// stays (and keeps the remote) until they are.
  bool _searching = false;
  final _searchNode = FocusNode(debugLabel: 'archive-search-again');
  late final int _viewer;
  String identity(ArchiveStreamOption o) =>
      '${o.source.key}|${o.stream.identity}';
  @override
  void initState() {
    super.initState();
    _viewer = context.read<StorageService>().viewerGeneration;
    widget.session?.addListener(_changed);
    _merge();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAuto());
  }

  bool get current =>
      context.read<StorageService>().viewerGeneration == _viewer;
  void _merge() {
    final incoming = widget.session?.options ?? widget.options;
    final ids = incoming.map(identity).toSet();
    _visible.removeWhere((o) => !ids.contains(identity(o)));
    final known = _visible.map(identity).toSet();
    _visible.addAll(incoming.where((o) => known.add(identity(o))));
  }

  void _changed() {
    if (!mounted) return;
    final wasEmpty = _visible.isEmpty;
    setState(() {
      _merge();
      if (widget.session?.loading != true) _searching = false;
    });
    if (widget.session?.active == false) {
      if (ModalRoute.of(context)?.isCurrent == true) Navigator.pop(context);
      return;
    }
    // The first streams came: when the remote was on Search again (gone
    // now) or on nothing, the first one takes it. A remote moved elsewhere
    // (a source chip) stays there.
    if (wasEmpty && _visible.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final focused = FocusManager.instance.primaryFocus;
        if (focused != null &&
            focused is! FocusScopeNode &&
            focused != _searchNode) {
          return;
        }
        final first = _visible
            .where((o) => _source == null || o.source.key == _source)
            .firstOrNull;
        if (first != null) _nodes[identity(first)]?.requestFocus();
      });
    }
    unawaited(_checkAuto());
  }

  void _searchAgain() {
    final session = widget.session;
    if (session == null || !session.searchAgain()) return;
    setState(() => _searching = true);
  }

  Future<void> _checkAuto() async {
    if (_checked ||
        !mounted ||
        !current ||
        _interacted ||
        widget.autoSelect == null ||
        (widget.session != null && !widget.session!.complete)) {
      return;
    }
    _checked = true;
    final chosen = await widget.autoSelect!(List.of(_visible));
    if (mounted && current && !_interacted && chosen != null) {
      Navigator.pop(context, chosen);
    }
  }

  @override
  void dispose() {
    widget.session?.removeListener(_changed);
    for (final node in _nodes.values) {
      node.dispose();
    }
    _searchNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final options = _visible
        .where((o) => _source == null || o.source.key == _source)
        .toList();
    return SafeArea(
        child: Listener(
            onPointerDown: (_) => _interacted = true,
            child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (_, event) {
                  _interacted = true;
                  return KeyEventResult.ignored;
                },
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                          child: Row(children: [
                            Expanded(
                                child: Text(tr('Choose a stream'),
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700))),
                            IconButton(
                                tooltip: tr('Playback preferences'),
                                icon: const Icon(Icons.tune),
                                onPressed: () async {
                                  _interacted = true;
                                  await showArchivePlaybackSettings(context);
                                }),
                          ])),
                      if (widget.notice case final notice?)
                        ValueListenableBuilder<String?>(
                            valueListenable: notice,
                            builder: (_, text, __) => text == null
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(20, 0, 20, 6),
                                    child: Text(text,
                                        style: const TextStyle(
                                            fontSize: 15,
                                            color: Color(0xFFFFC107))))),
                      if (session?.loading == true)
                        const LinearProgressIndicator(minHeight: 2),
                      if (session != null)
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: SizedBox(
                                height: 42,
                                child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: [
                                      Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8),
                                          child: ChoiceChip(
                                              label: Text(tr('All')),
                                              selected: _source == null,
                                              onSelected: (_) {
                                                _interacted = true;
                                                setState(() => _source = null);
                                              })),
                                      for (final e in session.statuses.entries)
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(right: 8),
                                            child: ChoiceChip(
                                                selected: _source == e.key,
                                                label: Text(
                                                    '${session.names[e.key]} · ${switch (e.value) {
                                                  ArchiveSourceStatus.loading =>
                                                    tr('Loading'),
                                                  ArchiveSourceStatus.ready =>
                                                    tr('Ready'),
                                                  ArchiveSourceStatus.empty =>
                                                    session.leftOut[e.key]
                                                            ?.chip() ??
                                                        tr('No streams'),
                                                  ArchiveSourceStatus.failed =>
                                                    tr('Retry'),
                                                }}'),
                                                onSelected: (_) {
                                                  _interacted = true;
                                                  // Failed or nothing found:
                                                  // ask it again (showing its
                                                  // empty list helped nobody).
                                                  if (e.value ==
                                                          ArchiveSourceStatus
                                                              .failed ||
                                                      e.value ==
                                                          ArchiveSourceStatus
                                                              .empty) {
                                                    unawaited(session
                                                        .retrySource
                                                        ?.call(e.key));
                                                  } else {
                                                    setState(
                                                        () => _source = e.key);
                                                  }
                                                })),
                                    ]))),
                      Flexible(
                          child: options.isEmpty
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              32, 24, 32, 16),
                                          child: Text(session?.loading == true
                                              ? tr('Looking for streams…')
                                              : onlySkippedMessage(session) ??
                                                  tr('No playable stream for this title.'))),
                                      // Search again: focused, so OK is all
                                      // it takes with a remote.
                                      if (_searching ||
                                          session?.canSearchAgain == true)
                                        Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                8, 0, 8, 16),
                                            child: TvMenuTile(
                                                key: const ValueKey(
                                                    'archive-search-again'),
                                                focusNode: _searchNode,
                                                autofocus: true,
                                                icon: Icons.refresh,
                                                title: tr('Search again'),
                                                subtitle: tr(
                                                    'Slow add-ons often answer the second time.'),
                                                onTap: _searchAgain)),
                                    ])
                              : ListView.builder(
                                  shrinkWrap: true,
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 0, 8, 16),
                                  itemCount: options.length,
                                  itemBuilder: (_, i) {
                                    final o = options[i];
                                    final id = identity(o);
                                    final size = archiveStreamBytes(o);
                                    final details = [
                                      o.source.name,
                                      // B2B: the panel's points for it
                                      if (SourcePriority.instance.showPoints)
                                        SourcePriority.instance.pointsLabel(o),
                                      if (size > 0)
                                        '${(size / 1000000000).toStringAsFixed(1)} GB',
                                      if (o.stream.subtitles.isNotEmpty)
                                        '${o.stream.subtitles.length} ${tr('subtitles')}'
                                    ];
                                    return TvMenuTile(
                                        key: ValueKey(id),
                                        focusNode: _nodes.putIfAbsent(
                                            id,
                                            () => FocusNode(
                                                debugLabel: 'archive-stream')),
                                        autofocus: i == 0 && !_interacted,
                                        icon: Icons.play_circle_outline,
                                        title: archiveStreamLabel(
                                            o.stream.name ??
                                                o.stream.title ??
                                                tr('Stream {n}', {'n': i + 1})),
                                        titleMaxLines: 2,
                                        badges: StreamBadgeRow(option: o),
                                        subtitle: [
                                          details.join(' · '),
                                          if (o.stream.title != null &&
                                              o.stream.name != null)
                                            archiveStreamLabel(o.stream.title!)
                                        ].join('\n'),
                                        onTap: () {
                                          _interacted = true;
                                          if (current) {
                                            Navigator.pop(context, o);
                                          }
                                        });
                                  })),
                    ]))));
  }
}
