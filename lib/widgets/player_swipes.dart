// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

/// The player's volume for [PlayerSwipes]: 0..1. Android phones = the
/// phone's media volume (MediaVolume), iPhone = the player's own volume.
abstract class PlayerSwipeVolume {
  Future<double?> read();
  void set(double level);
}

/// Swipes on a phone's full-screen player (owner, 2026-12-18: "a swipe up or
/// down should switch channels and a swipe left or right could raise or lower
/// volume"):
/// - up / down = the next / previous channel ([onZap] +1 / -1; live only,
///   null = none);
/// - left / right = [volume], live while the finger moves, with a bar;
/// - a swipe right starting in the left fifth of the screen = [onPanelSwipe]
///   (the side panel; not the very edge only: Android's back gesture lives
///   there), a swipe left while [panelOpen] = [onPanelClose].
///
/// Controls on top (the seek bar, the side panel's list) keep their own drags:
/// Flutter hands a drag to the deepest widget that wants it.
class PlayerSwipes extends StatefulWidget {
  const PlayerSwipes({
    super.key,
    required this.child,
    this.onZap,
    this.volume,
    this.onPanelSwipe,
    this.onPanelClose,
    this.panelOpen = false,
  });

  final Widget child;
  final ValueChanged<int>? onZap;
  final PlayerSwipeVolume? volume;
  final VoidCallback? onPanelSwipe;
  final VoidCallback? onPanelClose;
  final bool panelOpen;

  /// The share of the width, from the left, where a swipe right opens the
  /// side panel instead of changing the volume.
  static const panelZone = 0.2;

  /// A swipe up / down this long, or this fast, changes the channel.
  static const zapDistance = 60.0;
  static const zapSpeed = 600.0;

  @override
  State<PlayerSwipes> createState() => _PlayerSwipesState();
}

class _PlayerSwipesState extends State<PlayerSwipes> {
  double _dy = 0;

  /// The horizontal drag: the panel's, the volume's, or none yet.
  bool _panelDrag = false;
  bool _volumeDrag = false;
  double? _startLevel;
  double _dx = 0;

  /// The bar: the level shown, null = hidden.
  final _shown = ValueNotifier<double?>(null);
  Timer? _hide;
  int _readToken = 0;

  @override
  void dispose() {
    _hide?.cancel();
    _shown.dispose();
    super.dispose();
  }

  void _verticalEnd(DragEndDetails d) {
    final zap = widget.onZap;
    final dy = _dy;
    _dy = 0;
    if (zap == null || widget.panelOpen) return;
    final v = d.primaryVelocity ?? 0;
    final far = dy.abs() >= PlayerSwipes.zapDistance;
    final fast = v.abs() >= PlayerSwipes.zapSpeed;
    if (!far && !fast) return;
    // Up (negative) = the next channel, the one below in the list.
    final up = far ? dy < 0 : v < 0;
    zap(up ? 1 : -1);
  }

  void _horizontalStart(DragStartDetails d) {
    _dx = 0;
    _startLevel = null;
    final width = context.size?.width ?? 0;
    _panelDrag = widget.panelOpen ||
        (widget.onPanelSwipe != null &&
            d.localPosition.dx <= width * PlayerSwipes.panelZone);
    _volumeDrag = !_panelDrag && widget.volume != null;
    if (_volumeDrag) {
      final token = ++_readToken;
      unawaited(widget.volume!.read().then((level) {
        if (!mounted || token != _readToken || !_volumeDrag) return;
        _startLevel = level ?? 0.5;
        _apply();
      }));
    }
  }

  void _horizontalUpdate(DragUpdateDetails d) {
    _dx += d.primaryDelta ?? 0;
    if (_volumeDrag) _apply();
  }

  void _apply() {
    final start = _startLevel;
    final width = context.size?.width ?? 0;
    if (start == null || width <= 0) return;
    // Four fifths of the width = the whole range.
    final level = (start + _dx / (width * 0.8)).clamp(0.0, 1.0);
    if (_shown.value == level) return;
    widget.volume!.set(level);
    _hide?.cancel();
    _shown.value = level;
  }

  void _horizontalEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (_panelDrag) {
      if (widget.panelOpen) {
        if (v < -300 || _dx < -PlayerSwipes.zapDistance) {
          widget.onPanelClose?.call();
        }
      } else if (v > 300 || _dx > PlayerSwipes.zapDistance) {
        widget.onPanelSwipe?.call();
      }
    }
    if (_volumeDrag) {
      _hide?.cancel();
      _hide = Timer(const Duration(milliseconds: 900), () {
        if (mounted) _shown.value = null;
      });
    }
    _panelDrag = false;
    _volumeDrag = false;
    _dx = 0;
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.volume != null ||
        widget.onPanelSwipe != null ||
        widget.onPanelClose != null;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragUpdate:
          widget.onZap == null ? null : (d) => _dy += d.primaryDelta ?? 0,
      onVerticalDragEnd: widget.onZap == null ? null : _verticalEnd,
      onVerticalDragCancel: () => _dy = 0,
      onHorizontalDragStart: horizontal ? _horizontalStart : null,
      onHorizontalDragUpdate: horizontal ? _horizontalUpdate : null,
      onHorizontalDragEnd: horizontal ? _horizontalEnd : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: widget.child),
          Positioned(
            top: 24,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: ValueListenableBuilder<double?>(
                valueListenable: _shown,
                builder: (context, level, _) => AnimatedOpacity(
                  opacity: level == null ? 0 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: Center(
                    child: _VolumeBar(level: level ?? 0),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The volume while a swipe changes it: an icon, the bar, the percent.
class _VolumeBar extends StatelessWidget {
  const _VolumeBar({required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    final percent = (level * 100).round();
    return Container(
      key: const ValueKey('player-swipe-volume'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
            percent == 0
                ? Icons.volume_off
                : percent < 50
                    ? Icons.volume_down
                    : Icons.volume_up,
            color: Colors.white,
            size: 20),
        const SizedBox(width: 10),
        SizedBox(
          width: 140,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: level,
              minHeight: 5,
              backgroundColor: Colors.white24,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 38,
          child: Text('$percent%',
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 13)),
        ),
      ]),
    );
  }
}
