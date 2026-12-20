// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../services/streaming_sort_job.dart';

/// "Sorting titles · 1,240 of 15,087" while the streaming-service sort runs
/// (`StreamingSortJob`), in the TV home's top bar; never in the player (it
/// is under the player's page). Its own listener and layer: the job updates
/// it at most once a second, nothing else rebuilds for it. No spinner (one
/// would draw every frame for hours).
class SortJobPill extends StatelessWidget {
  const SortJobPill({super.key});

  static String label(SortJobProgress p) {
    final f = NumberFormat.decimalPattern();
    return tr('Sorting titles · {n} of {total}',
        {'n': f.format(p.done), 'total': f.format(p.total)});
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ValueListenableBuilder<SortJobProgress?>(
          valueListenable: StreamingSortJob.progress,
          builder: (context, p, _) {
            if (p == null) return const SizedBox.shrink();
            final accent = Theme.of(context).colorScheme.primary;
            return IgnorePointer(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                constraints: const BoxConstraints(maxWidth: 320),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                      color: accent.withValues(alpha: p.paused ? 0.3 : 0.55)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sort_rounded,
                        size: 14, color: p.paused ? Colors.white38 : accent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label(p),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12, height: 1.2),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}
