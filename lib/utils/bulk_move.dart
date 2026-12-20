// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

/// Select… > Move up / Move down / Move to top (owner, 2026-12-19): several
/// ticked rows at once, keeping their order among themselves.
enum BulkMove { up, down, top }

/// [items] with [picked] moved one place up / down (each run of picked rows
/// as a block; a run already at the end stays), or all to the top in their
/// current order.
List<T> bulkMove<T>(List<T> items, Set<T> picked, BulkMove how) {
  final out = List<T>.of(items);
  switch (how) {
    case BulkMove.top:
      return [
        for (final x in out)
          if (picked.contains(x)) x,
        for (final x in out)
          if (!picked.contains(x)) x,
      ];
    case BulkMove.up:
      for (var i = 1; i < out.length; i++) {
        if (picked.contains(out[i]) && !picked.contains(out[i - 1])) {
          final t = out[i - 1];
          out[i - 1] = out[i];
          out[i] = t;
        }
      }
    case BulkMove.down:
      for (var i = out.length - 2; i >= 0; i--) {
        if (picked.contains(out[i]) && !picked.contains(out[i + 1])) {
          final t = out[i + 1];
          out[i + 1] = out[i];
          out[i] = t;
        }
      }
  }
  return out;
}

/// [full] with the entries of [shown] (a subsequence of it) replaced, in
/// order, by [shownNow] (the same entries reordered): what isn't shown
/// (a hidden group) keeps its slot.
List<T> withShownOrder<T>(List<T> full, List<T> shown, List<T> shownNow) {
  final listed = shown.toSet();
  var next = 0;
  return [
    for (final x in full)
      if (listed.contains(x) && next < shownNow.length) shownNow[next++] else x,
  ];
}
