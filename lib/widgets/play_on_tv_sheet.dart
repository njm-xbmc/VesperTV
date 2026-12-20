// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/play_on_tv/play_on_tv.dart';
import 'tv_dialog_option.dart';

/// The "Play on TV" row of a hold menu on a phone (null elsewhere, or when
/// [item] can't be sent): pops [result], the caller opens
/// [showPlayOnTvSheet].
Widget? playOnTvOption<T>(
        BuildContext menuContext, PlayOnTvItem? item, T result) =>
    item == null || !PlayOnTv.canSend
        ? null
        : TvDialogOption(
            onPressed: () => Navigator.of(menuContext).pop(result),
            child: Text(tr('Play on TV')),
          );

/// Phones: picks a TV (the Wi-Fi's and the sync's, [PlayOnTv.sender]) and
/// sends [item] there; [positionMs] = where a movie / episode is now (the
/// TV goes on from there), or [positionNow] for what keeps playing while the
/// TV is picked (asked when sending). Returns the TV's answer (null = closed without
/// sending); the result also shows as a snackbar.
Future<PlayOnTvAnswer?> showPlayOnTvSheet(
    BuildContext context, PlayOnTvItem item,
    {int? positionMs, int? Function()? positionNow}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final sent = await showModalBottomSheet<({PlayOnTvAnswer answer, String tv})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PlayOnTvSheet(
        item: item, positionMs: positionMs, positionNow: positionNow),
  );
  if (sent == null) return null;
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        content: Text(playOnTvResultText(sent.answer.result, sent.tv)),
        duration: const Duration(seconds: 3)));
  return sent.answer;
}

/// What the phone says about the TV's answer.
String playOnTvResultText(PlayOnTvResult result, String tv) {
  final args = {'tv': tv};
  return switch (result) {
    PlayOnTvResult.playing => tr('Playing on {tv}', args),
    PlayOnTvResult.pin => tr('{tv} asks for the PIN', args),
    PlayOnTvResult.missing => tr("{tv} doesn't have this", args),
    PlayOnTvResult.refused => tr('{tv} said no', args),
    PlayOnTvResult.offline => tr("VesperTV isn't open on {tv}", args),
    PlayOnTvResult.unreachable => tr("Couldn't reach {tv}", args),
    PlayOnTvResult.nomusic => tr("{tv} can't play music", args),
    PlayOnTvResult.update => tr('Update VesperTV on this TV'),
    PlayOnTvResult.notready =>
      tr('Pick a profile on the TV first, then try again.'),
    PlayOnTvResult.otherprofile =>
      tr('Switch {tv} to your profile first, then try again.', args),
    PlayOnTvResult.busy ||
    PlayOnTvResult.failed =>
      tr("Couldn't play on {tv}", args),
  };
}

class _PlayOnTvSheet extends StatefulWidget {
  const _PlayOnTvSheet({required this.item, this.positionMs, this.positionNow});
  final PlayOnTvItem item;
  final int? positionMs;
  final int? Function()? positionNow;

  @override
  State<_PlayOnTvSheet> createState() => _PlayOnTvSheetState();
}

class _PlayOnTvSheetState extends State<_PlayOnTvSheet> {
  List<PlayOnTvTv> _tvs = const [];
  bool _looking = true;
  String? _sending;
  bool _asking = false;

  /// A TV tapped that needs a newer VesperTV for this.
  String? _tooOld;

  @override
  void initState() {
    super.initState();
    unawaited(_look());
  }

  Future<void> _look() async {
    await PlayOnTv.instance.ensureName();
    final found = await PlayOnTv.instance.sender.targets(onUpdate: (tvs) {
      if (mounted) setState(() => _tvs = tvs);
    });
    if (!mounted) return;
    setState(() {
      _tvs = found;
      _looking = false;
    });
  }

  /// Music picked, and this TV is open but can't play it: never sent.
  bool _cant(PlayOnTvTv tv) =>
      widget.item.kind == PlayOnTvKind.music && tv.reachable && !tv.playsMusic;

  Future<void> _send(PlayOnTvTv tv) async {
    if (_sending != null) return;
    if (_cant(tv)) {
      setState(() => _tooOld = tv.features == null ? tv.key : null);
      return;
    }
    setState(() {
      _sending = tv.key;
      _asking = false;
    });
    final answer = await PlayOnTv.instance.sender.send(tv, widget.item,
        positionMs: widget.positionNow?.call() ?? widget.positionMs,
        asking: () {
      if (mounted) setState(() => _asking = true);
    });
    if (!mounted) return;
    Navigator.of(context).pop((answer: answer, tv: tv.name));
  }

  String _status(PlayOnTvTv tv) => _cant(tv)
      ? tr("Can't play music")
      : tv.onWifi
          ? tr('Same Wi-Fi')
          : tv.relayOnline
              ? tr('Through Sync')
              : tr('Not open now');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sendingTv = _tvs.where((t) => t.key == _sending).firstOrNull;
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        decoration: BoxDecoration(
          color: const Color(0xF2101010),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Icon(Icons.cast, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('Play on TV'),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      Text(widget.item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.white60)),
                    ],
                  ),
                ),
                if (_looking)
                  const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)),
              ]),
            ),
            const SizedBox(height: 8),
            if (_tvs.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                child: Text(
                    _looking
                        ? tr('Looking for TVs…')
                        : tr(
                            'No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.'),
                    style: const TextStyle(color: Colors.white70)),
              ),
            for (final tv in _tvs)
              ListTile(
                enabled: _sending == null,
                leading: Icon(tv.kind == 'computer' ? Icons.computer : Icons.tv,
                    color: tv.reachable && !_cant(tv)
                        ? scheme.primary
                        : Colors.white38),
                title:
                    Text(tv.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                    _tooOld == tv.key
                        ? tr('Update VesperTV on this TV')
                        : _status(tv),
                    style: TextStyle(
                        color: _tooOld == tv.key
                            ? scheme.primary
                            : tv.reachable && !_cant(tv)
                                ? Colors.white70
                                : Colors.white38)),
                trailing: _sending == tv.key
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : null,
                onTap: () => unawaited(_send(tv)),
              ),
            if (_asking && sendingTv != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                    tr('Press OK on {tv} to allow this phone',
                        {'tv': sendingTv.name}),
                    style: TextStyle(color: scheme.primary)),
              ),
          ],
        ),
      ),
    );
  }
}
