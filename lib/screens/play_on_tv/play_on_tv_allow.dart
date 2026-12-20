// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../widgets/tv_dialog_option.dart';

/// "Allow <phone> to play on this TV?": true = Allow, false = Don't allow,
/// null = no answer (Back, [timeout], the app leaving the screen, or the page
/// taken away, as Who's watching? does with the whole app). Nothing is
/// remembered for null. It always completes: a page disposed without being
/// popped never completes `showDialog`'s own future.
///
/// [remote]: a Vesper Remote asks ("Allow <phone> to control VesperTV on
/// this TV?"); the answer is the same permission (one allowed list).
Future<bool?> showPlayOnTvAllow(BuildContext context, String phone,
    {Duration timeout = const Duration(minutes: 1), bool remote = false}) {
  final answer = Completer<bool?>();
  void done(bool? value) {
    if (!answer.isCompleted) answer.complete(value);
  }

  unawaited(showDialog<bool>(
    context: context,
    builder: (_) => _AllowDialog(
        phone: phone, timeout: timeout, remote: remote, onAnswer: done),
  ).then(done));
  return answer.future;
}

class _AllowDialog extends StatefulWidget {
  const _AllowDialog(
      {required this.phone,
      required this.timeout,
      required this.onAnswer,
      this.remote = false});

  final String phone;
  final bool remote;
  final Duration timeout;
  final void Function(bool? answer) onAnswer;

  @override
  State<_AllowDialog> createState() => _AllowDialogState();
}

class _AllowDialogState extends State<_AllowDialog>
    with WidgetsBindingObserver {
  Timer? _timer;
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer(widget.timeout, _close);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _close();
    }
  }

  /// Takes this question down without an answer: its own page only, never
  /// whatever happens to be on top.
  void _close() {
    widget.onAnswer(null);
    final route = _route;
    if (mounted && route != null && route.isActive) {
      route.navigator?.removeRoute(route);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    widget.onAnswer(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return AlertDialog(
      backgroundColor: Colors.black.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.6)),
      ),
      title: Row(children: [
        Icon(widget.remote ? Icons.settings_remote_outlined : Icons.cast,
            color: accent),
        const SizedBox(width: 10),
        Flexible(
            child: Text(widget.remote ? 'Vesper Remote' : tr('Play on TV'))),
      ]),
      content: Text(widget.remote
          ? tr('Allow {phone} to control VesperTV on this TV?',
              {'phone': widget.phone})
          : tr('Allow {phone} to play on this TV?', {'phone': widget.phone})),
      actions: [
        TvDialogOption(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(tr("Don't allow")),
        ),
        TvDialogOption(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(tr('Allow')),
        ),
      ],
    );
  }
}
