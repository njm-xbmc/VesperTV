// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

/// Multiview's small Up arrow at the top while the header is hidden: it says
/// the header is there, then fades away (a user's wish, 2026-12-16). The
/// screens put it in their tree only while the header is hidden, so every
/// time the header hides again it shows again.
class MultiviewHeaderCue extends StatefulWidget {
  const MultiviewHeaderCue({super.key});

  /// How long the arrow stays before it fades.
  static const shownFor = Duration(seconds: 5);

  @override
  State<MultiviewHeaderCue> createState() => _MultiviewHeaderCueState();
}

class _MultiviewHeaderCueState extends State<MultiviewHeaderCue> {
  Timer? _timer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer(MultiviewHeaderCue.shownFor, () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        // One fade, then nothing is painted (no animation left running).
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
          decoration: const BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
          child: const Icon(Icons.keyboard_arrow_up,
              color: Colors.white70, size: 20),
        ),
      );
}
