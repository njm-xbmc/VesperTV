// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/app_storage.dart';
import '../../services/db_maintenance.dart';
import '../../services/storage_service.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/tv_menu_tile.dart';
import '../../widgets/tv_switch_list_tile.dart';

/// Settings > Backup & devices > Storage (every platform): what each part of
/// VesperTV's storage takes, three one-off actions and three opt-in
/// switches (all off), each saying what it gains and what it changes.
/// Discord (EyePeeTeeVee, an old TCL Fire TV): "Are there any settings to
/// keep it less than 1GB"; owner: options for small devices, with their
/// effect said plainly. Measurements and rules: dev-notes/storage.md.
class StorageScreen extends StatefulWidget {
  const StorageScreen({
    super.key,
    this.measure = AppStorage.measure,
    this.clearPictures = AppStorage.clearPictures,
    this.freePlaylists = AppStorage.freeTurnedOffPlaylists,
    this.compact = AppStorage.compactNow,
    this.smallPicturesChanged = AppStorage.smallPicturesChanged,
    this.shortGuideChanged = AppStorage.shortGuideChanged,
  });

  final Future<StorageReport> Function() measure;
  final Future<void> Function() clearPictures;
  final Future<void> Function() freePlaylists;
  final Future<(int, List<CompactOutcome>)> Function({bool force}) compact;
  final Future<void> Function() smallPicturesChanged;
  final Future<void> Function() shortGuideChanged;

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  StorageReport? _report;
  String? _busy;
  String? _done;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await widget.measure();
      if (mounted) setState(() => _report = r);
    } catch (e) {
      debugPrint('StorageScreen: not measured: $e');
    }
  }

  /// "512 MB" / "1.4 GB".
  static String size(int bytes) {
    if (bytes >= 1000 * 1048576) {
      return '${(bytes / 1073741824).toStringAsFixed(1)} GB';
    }
    return '${(bytes / 1048576).round()} MB';
  }

  Future<void> _run(String working, Future<String?> Function() job) async {
    if (_busy != null) return;
    setState(() {
      _busy = working;
      _done = null;
    });
    String? done;
    try {
      done = await job();
    } catch (e) {
      debugPrint('StorageScreen: $working failed: $e');
      done = tr('Something went wrong: {p}', {'p': '$e'});
    }
    if (!mounted) return;
    setState(() {
      _busy = null;
      _done = done;
    });
    await _load();
  }

  Future<void> _clearPictures() =>
      _run(tr('Clearing posters & pictures…'), () async {
        await widget.clearPictures();
        return tr('Posters & pictures cleared.');
      });

  Future<void> _freePlaylists() async {
    final r = _report;
    if (_busy != null) return;
    if (r != null && r.idleRows == 0 && r.idleBytes == 0) {
      setState(
          () => _done = tr('No turned-off playlist keeps a catalog here.'));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('Free space from turned-off playlists?')),
        content: Text(tr(
            'The movies, shows and channel lists of playlists that are turned off (about {size}) are deleted. Turn one back on and it downloads them again at its next content update.',
            {'size': size(r?.idleBytes ?? 0)})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr('Free space')),
          ),
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(tr('Freeing space…'), () async {
      await widget.freePlaylists();
      return tr('Turned-off playlists cleared.');
    });
  }

  Future<void> _compact() => _run(tr('Compacting the databases…'), () async {
        final (saved, outcomes) = await widget.compact(force: true);
        if (outcomes.contains(CompactOutcome.lowSpace)) {
          return tr('Not enough free space to compact. Free some space first.');
        }
        if (outcomes.contains(CompactOutcome.tooBig)) {
          return tr(
              'The catalog is too big to compact safely on this device. Free space from turned-off playlists instead.');
        }
        if (saved <= 0) return tr('The databases are already compact.');
        return tr('{size} saved.', {'size': size(saved)});
      });

  @override
  Widget build(BuildContext context) {
    final storage = context.read<StorageService>();
    final r = _report;
    final busy = _busy;
    final caption = Theme.of(context).textTheme.bodySmall;
    String partLine(String label, StoragePart part) =>
        '$label: ${r == null ? '…' : size(r.of(part))}';
    final rows = <Widget>[
      if (r?.lowOnSpace ?? false)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
              tr('This device is low on space. The options below can help.'),
              style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600)),
        ),
      Text(
          r == null
              ? tr('Measuring…')
              : r.freeStorage < 0
                  ? tr('VesperTV uses {size}.', {'size': size(r.total)})
                  : tr('VesperTV uses {size}. Free on this device: {free}.',
                      {'size': size(r.total), 'free': size(r.freeStorage)}),
          style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 6),
      for (final line in [
        partLine(tr('Movies & shows catalog'), StoragePart.catalog),
        partLine(tr('TV guide'), StoragePart.guide),
        partLine(tr('Posters & pictures'), StoragePart.pictures),
        partLine(tr('Channel lists'), StoragePart.channelLists),
        if ((r?.of(StoragePart.livePause) ?? 0) > 0)
          partLine(tr('Live pause copy (while a channel plays)'),
              StoragePart.livePause),
        if ((r?.of(StoragePart.recordings) ?? 0) > 0)
          partLine(tr('Recordings & downloads'), StoragePart.recordings),
        partLine(tr('Other'), StoragePart.other),
      ])
        Text(line, style: caption),
      const SizedBox(height: 12),
      if (busy != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5)),
            const SizedBox(width: 12),
            Expanded(child: Text(busy)),
          ]),
        ),
      if (_done != null && busy == null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(_done!, style: caption),
        ),
      TvMenuTile(
        autofocus: true,
        icon: Icons.image_not_supported_outlined,
        title: tr('Clear posters & pictures'),
        subtitle: tr('{size}. They download again as they show.',
            {'size': r == null ? '…' : size(r.of(StoragePart.pictures))}),
        onTap: _clearPictures,
      ),
      TvMenuTile(
        icon: Icons.playlist_remove,
        title: tr('Free space from turned-off playlists'),
        subtitle: r == null
            ? '…'
            : r.idleRows == 0 && r.idleBytes == 0
                ? tr('No turned-off playlist keeps a catalog here.')
                : tr(
                    'About {size}. Asks first; their catalog downloads again if you turn one back on.',
                    {'size': size(r.idleBytes)}),
        onTap: _freePlaylists,
      ),
      TvMenuTile(
        icon: Icons.compress,
        title: tr('Compact the databases now'),
        subtitle: tr(
            'Rebuilds the catalog and guide files without their free space ({size} free inside them). On a big catalog it can take a minute or two.',
            {
              'size': r == null
                  ? '…'
                  : size(r.catalog.freeBytes +
                      r.guide.freeBytes +
                      r.catalog.walBytes +
                      r.guide.walBytes)
            }),
        onTap: _compact,
      ),
      const SizedBox(height: 12),
      Text(tr('For small devices (off unless you turn them on)'),
          style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      TvSwitchListTile(
        title: Text(tr('Smaller picture cache (about 60 MB)')),
        subtitle: Text(tr(
            'Saves up to {size}. Posters you haven\'t seen in a while download again when they show, so a row can show empty cards for a moment.',
            {
              'size': r == null ? '…' : size(AppStorage.smallPicturesSaves(r))
            })),
        value: storage.getStorageSmallPictures(),
        onChanged: (on) async {
          await storage.setStorageSmallPictures(on);
          setState(() {});
          await widget.smallPicturesChanged();
          await _load();
        },
      ),
      TvSwitchListTile(
        title: Text(tr('Compact automatically when idle')),
        subtitle: Text(tr(
            'Keeps the catalog and guide files small. It runs only when VesperTV isn\'t in use, and only when it takes a few seconds; a longer one is left to Compact the databases now.')),
        value: storage.getStorageAutoCompact(),
        onChanged: (on) async {
          await storage.setStorageAutoCompact(on);
          setState(() {});
        },
      ),
      TvSwitchListTile(
        title: Text(tr('Shorter TV guide')),
        subtitle: Text(storage.getStorageShortGuide()
            ? tr(
                'Catch-up channels keep only the last 2 hours of the guide. Their past programmes come back after the next guide update when you turn this off.')
            : tr(
                'Saves about {size}. Catch-up channels keep only the last 2 hours of the guide, so their past programmes show no names. For people who don\'t use catch-up.',
                {'size': r == null ? '…' : size(r.guidePastBytes)})),
        value: storage.getStorageShortGuide(),
        onChanged: (on) async {
          await storage.setStorageShortGuide(on);
          setState(() {});
          await widget.shortGuideChanged();
          await _load();
        },
      ),
    ];
    return withTvThemeIfNeeded(
        context,
        (context) => SettingsScaffold(
              title: tr('Storage'),
              // Not lazy: the remote's Down reaches every row (a lazy list
              // doesn't build the ones below the screen).
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rows),
              ),
            ));
  }
}
