// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/refined_finish.dart';
import '../l10n/l10n.dart';
import '../services/vesper_remote/remote_protocol.dart';
import '../utils/constants.dart';
import 'phone_pill_bar.dart';

/// Vesper Remote's look (owner, 2026-12-15: "the same new style as our new
/// frost theme with pills we already use. Something appealing"): dark
/// glass panels with a light rim, the app's pills ([PhonePillShell]) for
/// the key rows, the accent for what's lit. No live blur anywhere (CLAUDE.md
/// §10 (13)): every panel is a gradient and a rim, so the press ripples and
/// the card's crossfade cost almost nothing.
class RemoteGlass extends StatelessWidget {
  const RemoteGlass({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = EdgeInsets.zero,
    this.lit = false,
    this.solid = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;

  /// Nearly opaque: a panel over the page (the text box, the sheets), whose
  /// text must not mix with what's under it. No live blur there: the pad's
  /// ripple and the now-on card move under it.
  final bool solid;

  /// The accent's rim and a little of its light (a selected tile).
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (final (base, light) in solid
                ? const [(Color(0xF5262A32), 0.16), (Color(0xFA0D0F13), 0.07)]
                : const [(Color(0x9E2B3039), 0.28), (Color(0xB80D0F13), 0.12)])
              lit
                  ? Color.alphaBlend(accent.withValues(alpha: light), base)
                  : base,
          ],
        ),
        border: Border.all(
            color: lit
                ? accent.withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.13),
            width: lit ? 1.4 : 1),
        boxShadow: GlassBlur.shadows([
          if (lit)
            BoxShadow(color: accent.withValues(alpha: 0.30), blurRadius: 18),
          const BoxShadow(color: Color(0x66000000), blurRadius: 14),
        ]),
      ),
      child: child,
    );
  }
}

/// Fires the instant a finger lands (the TV never waits for a lift), with a
/// haptic and a quick press-in; [onUp] when it lifts or slides away.
class RemotePress extends StatefulWidget {
  const RemotePress({
    super.key,
    required this.child,
    required this.onDown,
    this.onUp,
    this.semanticLabel,
    this.heavy = false,
  });

  final Widget child;
  final VoidCallback onDown;
  final VoidCallback? onUp;
  final String? semanticLabel;

  /// A firmer haptic (OK, Play / Pause).
  final bool heavy;

  @override
  State<RemotePress> createState() => _RemotePressState();
}

class _RemotePressState extends State<RemotePress> {
  bool _down = false;

  void _press() {
    if (_down) return;
    widget.heavy
        ? HapticFeedback.lightImpact()
        : HapticFeedback.selectionClick();
    widget.onDown();
    setState(() => _down = true);
  }

  void _release() {
    if (!_down) return;
    widget.onUp?.call();
    setState(() => _down = false);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.semanticLabel,
        onTap: () {
          widget.onDown();
          widget.onUp?.call();
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) => _press(),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: AnimatedScale(
            scale: _down ? 0.90 : 1,
            duration: Duration(milliseconds: _down ? 60 : 160),
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: _down ? 0.75 : 1,
              duration: const Duration(milliseconds: 90),
              child: widget.child,
            ),
          ),
        ),
      );
}

/// One button of a key pill: an icon over a short label.
class RemotePillKey extends StatelessWidget {
  const RemotePillKey({
    super.key,
    required this.icon,
    required this.label,
    required this.onDown,
    this.onUp,
    this.lit = false,
    this.big = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onDown;
  final VoidCallback? onUp;
  final bool lit, big;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: RemotePress(
        onDown: onDown,
        onUp: onUp,
        heavy: big,
        semanticLabel: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: big ? 46 : 36,
                height: big ? 46 : 36,
                decoration: big
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.22),
                        border: Border.all(
                            color: accent.withValues(alpha: 0.7), width: 1.2),
                      )
                    : null,
                child: Icon(icon,
                    size: big ? 28 : 24,
                    color: lit ? accent : Colors.white.withValues(alpha: 0.88)),
              ),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      style: TextStyle(
                          fontSize: 10.5,
                          color: lit ? accent : Colors.white60,
                          fontWeight: FontWeight.w500)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of [RemotePillKey]s in the app's pill.
class RemoteKeyPill extends StatelessWidget {
  const RemoteKeyPill({super.key, required this.keys});
  final List<Widget> keys;

  @override
  Widget build(BuildContext context) => PhonePillShell(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(children: keys),
        ),
      );
}

/// The slim volume row: a mute key at the left end, Volume - , the level
/// line in the middle, Volume +; about half the other pills' height. A
/// held - / + repeats ([onRelease] ends it).
class RemoteVolumePill extends StatelessWidget {
  const RemoteVolumePill({
    super.key,
    required this.line,
    required this.muted,
    required this.onMute,
    required this.onDown,
    required this.onUp,
    required this.onRelease,
  });

  static const double height = 48;

  final String line;
  final bool muted;
  final VoidCallback onMute, onDown, onUp, onRelease;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    Widget key(IconData icon, String label, VoidCallback down,
            {VoidCallback? up, bool lit = false}) =>
        RemotePress(
          onDown: down,
          onUp: up,
          semanticLabel: label,
          child: SizedBox(
            width: 48,
            height: 44,
            child: Icon(icon,
                size: 22,
                color: lit ? accent : Colors.white.withValues(alpha: 0.88)),
          ),
        );
    return PhonePillShell(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(children: [
            key(muted ? Icons.volume_off_rounded : Icons.volume_mute_rounded,
                muted ? tr('Sound on') : tr('Mute'), onMute,
                lit: muted),
            key(Icons.volume_down_rounded, tr('Volume down'), onDown,
                up: onRelease),
            Expanded(
              child: Text(line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      color: muted ? accent : Colors.white70,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ),
            key(Icons.volume_up_rounded, tr('Volume up'), onUp,
                up: onRelease),
          ]),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ now on

/// "On the TV now": the channel's logo, the programme and its progress (a
/// file: its place), crossfading when it changes.
class RemoteNowCard extends StatelessWidget {
  const RemoteNowCard({
    super.key,
    required this.now,
    required this.age,
    required this.tvName,
    required this.status,
    this.onTap,
  });

  final RemoteNow? now;

  /// A tap on a playing channel / movie / episode (owner, box 1312: the TV
  /// goes full screen on it). Not offered for nothing playing or V-Musik.
  final VoidCallback? onTap;

  /// [now] is something the TV's player shows full screen.
  static bool canFullScreen(RemoteNow? now) =>
      now != null &&
      (now.kind == 'live' || now.kind == 'catchup' || now.kind == 'movie');

  /// How old [now] is: a playing file's place moves on from it.
  final Stopwatch age;
  final String tvName;

  /// A line under the TV's name ("Connecting…", "Reconnecting…").
  final String? status;

  @override
  Widget build(BuildContext context) {
    final now = this.now;
    final tap = canFullScreen(now) ? onTap : null;
    final card = _card(context, now, tappable: tap != null);
    if (tap == null) return card;
    return Semantics(
      button: true,
      hint: tr('Full screen on the TV'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          tap();
        },
        child: card,
      ),
    );
  }

  Widget _card(BuildContext context, RemoteNow? now, {required bool tappable}) {
    return RemoteGlass(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
                .animate(a),
            child: child,
          ),
        ),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, if (current != null) current],
        ),
        child: KeyedSubtree(
          key: ValueKey(now?.identity ?? 'none:${status ?? ''}'),
          child: now == null
              ? _empty(context)
              : _playing(context, now, tappable: tappable),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) => Row(children: [
        _logoBox(context, null, Icons.tv),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tvName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(status ?? tr('Nothing is playing on the TV'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.white60)),
            ],
          ),
        ),
      ]);

  Widget _playing(BuildContext context, RemoteNow now,
      {required bool tappable}) {
    final accent = Theme.of(context).colorScheme.primary;
    final live = now.kind == 'live' || now.kind == 'catchup';
    return Row(children: [
      _logoBox(
          context,
          now.logo,
          switch (now.kind) {
            'music' => Icons.graphic_eq,
            'movie' => Icons.movie_outlined,
            _ => Icons.live_tv,
          }),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              if (live)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: now.kind == 'catchup'
                        ? const Color(0xFF4FC3F7)
                        : const Color(0xFFE53935),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(now.kind == 'catchup' ? tr('Catch-up') : 'LIVE',
                      style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              if (now.paused)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child:
                      Icon(Icons.pause_circle_filled, size: 15, color: accent),
                ),
              Expanded(
                child: Text(now.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ]),
            if (now.subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(now.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
            const SizedBox(height: 8),
            _RemoteProgress(now: now, age: age),
            if (status case final status?) ...[
              const SizedBox(height: 4),
              Text(status, style: TextStyle(fontSize: 11.5, color: accent)),
            ],
          ],
        ),
      ),
      if (tappable)
        const Padding(
          padding: EdgeInsets.only(left: 8),
          child: Icon(Icons.fullscreen, size: 22, color: Colors.white54),
        ),
    ]);
  }

  Widget _logoBox(BuildContext context, String? url, IconData icon) {
    final fallback = Icon(icon, color: Colors.white54, size: 28);
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.black.withValues(alpha: 0.35),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(6),
      child: url == null || url.isEmpty
          ? fallback
          : Image.network(url,
              fit: BoxFit.contain,
              cacheWidth: 160,
              errorBuilder: (_, __, ___) => fallback),
    );
  }
}

/// The thin progress line: a live programme's part gone by, a file's place
/// (moving on from the TV's last word while it plays). Its own second
/// ticker: nothing else on the page rebuilds for it.
class _RemoteProgress extends StatefulWidget {
  const _RemoteProgress({required this.now, required this.age});
  final RemoteNow now;
  final Stopwatch age;

  @override
  State<_RemoteProgress> createState() => _RemoteProgressState();
}

class _RemoteProgressState extends State<_RemoteProgress> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  static String _clock(int ms) {
    final m = (ms ~/ 60000);
    final h = m ~/ 60;
    final mm = (m % 60).toString().padLeft(2, '0');
    final ss = ((ms ~/ 1000) % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now;
    final accent = Theme.of(context).colorScheme.primary;
    double? fraction;
    String? left, right;
    if (now.startMs > 0 && now.endMs > now.startMs) {
      final t = DateTime.now().millisecondsSinceEpoch;
      fraction = (t - now.startMs) / (now.endMs - now.startMs);
      String hm(int ms) {
        final d = DateTime.fromMillisecondsSinceEpoch(ms);
        return '${d.hour.toString().padLeft(2, '0')}:'
            '${d.minute.toString().padLeft(2, '0')}';
      }

      left = hm(now.startMs);
      right = hm(now.endMs);
    } else if (now.durationMs > 0) {
      final pos =
          now.positionMs + (now.paused ? 0 : widget.age.elapsedMilliseconds);
      final at = pos.clamp(0, now.durationMs);
      fraction = at / now.durationMs;
      left = _clock(at);
      right = '-${_clock(now.durationMs - at)}';
    }
    if (fraction == null) return const SizedBox(height: 3);
    return Row(children: [
      Text(left!,
          style: const TextStyle(fontSize: 10.5, color: Colors.white54)),
      const SizedBox(width: 8),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 3,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation(accent),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(right!,
          style: const TextStyle(fontSize: 10.5, color: Colors.white54)),
    ]);
  }
}

// --------------------------------------------------------------- sections

/// A main tab as a tile: tap = the TV opens it, the tile pulses.
class RemoteSectionTile extends StatefulWidget {
  const RemoteSectionTile({
    super.key,
    required this.tab,
    required this.lit,
    required this.onTap,
    this.onLongPress,
  });

  final RemoteTab tab;
  final bool lit;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// The Settings tile, after the TV's tabs (owner, box 1312): always
  /// there, never in the tab order; opens the TV's Settings.
  static const settings = RemoteTab(RemoteActions.settings, 'Settings');

  /// The tiles for the TV's pill [tabs]: them, then Settings.
  static List<RemoteTab> tilesFor(List<RemoteTab> tabs) => [
        for (final t in tabs)
          if (t.id != settings.id) t,
        settings,
      ];

  static IconData iconOf(String id) => switch (id) {
        'Home' => Icons.home_outlined,
        'settings' => Icons.settings_outlined,
        'search' => Icons.search,
        'multiview' => Icons.grid_view,
        'sports' => Icons.sports_hockey,
        'TV' => Icons.live_tv,
        'ondemand' => Icons.video_library_outlined,
        'hub' => Icons.local_movies_outlined,
        'music' => Icons.graphic_eq,
        'news' => Icons.newspaper,
        'recordings' => Icons.fiber_smart_record_outlined,
        _ => Icons.apps,
      };

  /// The phone's own words for the TV's tab (each side translates it).
  static String labelOf(RemoteTab tab) => switch (tab.id) {
        'sports' => AppConstants.sportsTabName,
        'music' => 'V-Musik',
        // A TV before this build sent the id as its name.
        'news' => tr('News'),
        _ => tab.label.isEmpty ? tab.id : tr(tab.label),
      };

  @override
  State<RemoteSectionTile> createState() => _RemoteSectionTileState();
}

class _RemoteSectionTileState extends State<RemoteSectionTile>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _tap() {
    HapticFeedback.lightImpact();
    _pulse.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final label = RemoteSectionTile.labelOf(widget.tab);
    return Semantics(
      button: true,
      selected: widget.lit,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        onLongPress: widget.onLongPress,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final t = _pulse.value;
            // In and back out: a quick bump.
            final bump = t == 0 ? 0.0 : math.sin(t * math.pi);
            return Transform.scale(scale: 1 + 0.07 * bump, child: child);
          },
          child: RemoteGlass(
            radius: 18,
            lit: widget.lit,
            // Compact (owner on 1337): nine sections are two rows of five.
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(RemoteSectionTile.iconOf(widget.tab.id),
                    size: 22,
                    color: widget.lit
                        ? accent
                        : Colors.white.withValues(alpha: 0.9)),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              widget.lit ? FontWeight.w700 : FontWeight.w500,
                          color: widget.lit ? Colors.white : Colors.white70)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ D-pad

/// Where a finger lands on the pad.
enum RemotePadZone { up, down, left, right, ok }

/// The D-pad: a glass ring with four arrows and OK in the middle. A finger
/// landing sends the key down at once (haptic + a ripple from where it
/// landed), lifting sends it up: holding is holding (the TV makes its own
/// repeats, so hold OK opens hold menus).
class RemoteDpad extends StatefulWidget {
  const RemoteDpad({
    super.key,
    required this.size,
    required this.onDown,
    required this.onUp,
  });

  final double size;
  final void Function(RemotePadZone zone) onDown;
  final void Function(RemotePadZone zone) onUp;

  /// The zone at [p] in a pad of [size] (its centre at size / 2).
  static RemotePadZone? zoneAt(Offset p, double size) {
    final c = Offset(size / 2, size / 2);
    final v = p - c;
    final r = v.distance;
    if (r > size / 2) return null;
    if (r < size * 0.21) return RemotePadZone.ok;
    final a = math.atan2(v.dy, v.dx); // 0 = right, pi/2 = down
    if (a >= -math.pi / 4 && a < math.pi / 4) return RemotePadZone.right;
    if (a >= math.pi / 4 && a < 3 * math.pi / 4) return RemotePadZone.down;
    if (a >= -3 * math.pi / 4 && a < -math.pi / 4) return RemotePadZone.up;
    return RemotePadZone.left;
  }

  @override
  State<RemoteDpad> createState() => _RemoteDpadState();
}

class _RemoteDpadState extends State<RemoteDpad>
    with SingleTickerProviderStateMixin {
  late final _ripple = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420));

  /// Pointer -> the zone it pressed (one key per finger).
  final _pressed = <int, RemotePadZone>{};
  Offset _rippleAt = Offset.zero;

  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent e) {
    final zone = RemoteDpad.zoneAt(e.localPosition, widget.size);
    if (zone == null || _pressed.containsValue(zone)) return;
    zone == RemotePadZone.ok
        ? HapticFeedback.lightImpact()
        : HapticFeedback.selectionClick();
    widget.onDown(zone);
    setState(() => _pressed[e.pointer] = zone);
    _rippleAt = e.localPosition;
    _ripple.forward(from: 0);
  }

  void _up(PointerEvent e) {
    final zone = _pressed.remove(e.pointer);
    if (zone == null) return;
    widget.onUp(zone);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final s = widget.size;
    final lit = _pressed.values.toSet();
    Widget arrow(RemotePadZone z, IconData icon, Alignment at) => Align(
          alignment: at,
          child: Padding(
            padding: EdgeInsets.all(s * 0.07),
            child: AnimatedScale(
              scale: lit.contains(z) ? 0.86 : 1,
              duration: const Duration(milliseconds: 90),
              child: Icon(icon,
                  size: s * 0.15,
                  color: lit.contains(z)
                      ? accent
                      : Colors.white.withValues(alpha: 0.85)),
            ),
          ),
        );
    return Semantics(
      label: tr('Arrows and OK'),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: SizedBox(
          width: s,
          height: s,
          child: Stack(children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _PadPainter(
                      ripple: _ripple,
                      at: () => _rippleAt,
                      lit: lit,
                      accent: accent),
                ),
              ),
            ),
            arrow(RemotePadZone.up, Icons.keyboard_arrow_up_rounded,
                Alignment.topCenter),
            arrow(RemotePadZone.down, Icons.keyboard_arrow_down_rounded,
                Alignment.bottomCenter),
            arrow(RemotePadZone.left, Icons.keyboard_arrow_left_rounded,
                Alignment.centerLeft),
            arrow(RemotePadZone.right, Icons.keyboard_arrow_right_rounded,
                Alignment.centerRight),
            Center(
              child: AnimatedScale(
                scale: lit.contains(RemotePadZone.ok) ? 0.92 : 1,
                duration: const Duration(milliseconds: 90),
                child: Text('OK',
                    style: TextStyle(
                        fontSize: s * 0.075,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: lit.contains(RemotePadZone.ok)
                            ? accent
                            : Colors.white)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _PadPainter extends CustomPainter {
  _PadPainter(
      {required this.ripple,
      required this.at,
      required this.lit,
      required this.accent})
      : super(repaint: ripple);

  final Animation<double> ripple;
  final Offset Function() at;
  final Set<RemotePadZone> lit;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = Rect.fromCircle(center: c, radius: r);
    // The ring's glass.
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xA62B3039), Color(0xC40D0F13)],
          ).createShader(ring));
    canvas.drawCircle(
        c,
        r - 0.7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x8CFFFFFF), Color(0x1AFFFFFF), Color(0x33FFFFFF)],
          ).createShader(ring));
    // A pressed arrow's quarter, lit.
    for (final z in lit) {
      if (z == RemotePadZone.ok) continue;
      final start = switch (z) {
        RemotePadZone.right => -math.pi / 4,
        RemotePadZone.down => math.pi / 4,
        RemotePadZone.left => 3 * math.pi / 4,
        _ => -3 * math.pi / 4,
      };
      canvas.drawArc(
          ring.deflate(1.5),
          start,
          math.pi / 2,
          true,
          Paint()
            ..shader = RadialGradient(colors: [
              accent.withValues(alpha: 0.0),
              accent.withValues(alpha: 0.30),
            ], stops: const [
              0.4,
              1
            ]).createShader(ring));
    }
    // OK's own disc.
    final ok = r * 0.42;
    final okRect = Rect.fromCircle(center: c, radius: ok);
    canvas.drawCircle(
        c,
        ok,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: lit.contains(RemotePadZone.ok)
                ? [
                    accent.withValues(alpha: 0.55),
                    accent.withValues(alpha: 0.25)
                  ]
                : const [Color(0xFF3A404B), Color(0xFF1A1D23)],
          ).createShader(okRect));
    canvas.drawCircle(
        c,
        ok,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = lit.contains(RemotePadZone.ok)
              ? accent
              : Colors.white.withValues(alpha: 0.22));
    // The press ripple: a ring of light from where the finger landed.
    final t = ripple.value;
    if (t > 0 && t < 1) {
      canvas.save();
      canvas.clipPath(Path()..addOval(ring));
      canvas.drawCircle(
          at(),
          r * (0.15 + 1.1 * Curves.easeOutCubic.transform(t)),
          Paint()
            ..color = accent.withValues(alpha: 0.32 * (1 - t))
            ..style = PaintingStyle.fill);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PadPainter old) =>
      old.lit.length != lit.length ||
      !old.lit.containsAll(lit) ||
      old.accent != accent;
}

// ------------------------------------------------------------------- type

/// Phase 2: the TV's focused text field, typed on the phone (its keyboard,
/// its mic). It slides up when a field takes focus on the TV and down when
/// focus leaves it; every change goes to the TV whole and live.
class RemoteTextBox extends StatefulWidget {
  const RemoteTextBox({
    super.key,
    required this.field,
    required this.onChanged,
    required this.onSubmit,
    required this.onClose,
  });

  final RemoteField field;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClose;

  @override
  State<RemoteTextBox> createState() => _RemoteTextBoxState();
}

class _RemoteTextBoxState extends State<RemoteTextBox> {
  late final _controller = TextEditingController(text: widget.field.value)
    ..selection = TextSelection.collapsed(offset: widget.field.value.length);
  final _focus = FocusNode();
  bool _show = false;

  @override
  void initState() {
    super.initState();
    // The phone's keyboard comes up with the box.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _actionLabel => switch (widget.field.action) {
        'search' => tr('Search'),
        'next' => tr('Next'),
        'go' => tr('Go'),
        'send' => tr('Send'),
        _ => tr('Done'),
      };

  TextInputType get _type => switch (widget.field.kind) {
        'number' => TextInputType.number,
        'url' => TextInputType.url,
        'email' => TextInputType.emailAddress,
        _ => TextInputType.text,
      };

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final secret = widget.field.secret;
    final label =
        widget.field.label.isEmpty ? tr('Type for the TV') : widget.field.label;
    return RemoteGlass(
      radius: 24,
      lit: true,
      solid: true,
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(Icons.keyboard_alt_outlined, size: 18, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(tr('Typing on the TV'),
                  style: TextStyle(
                      fontSize: 12.5,
                      color: accent,
                      fontWeight: FontWeight.w600)),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: tr('Close'),
              icon: const Icon(Icons.keyboard_hide_outlined,
                  color: Colors.white70, size: 22),
              onPressed: widget.onClose,
            ),
          ]),
          Row(children: [
            Expanded(
              // A phone's own field (no TvTextFieldGate: a phone is not a
              // TV box): tv-text-field-gate: exempt — the phone's keyboard
              // is the point of this box.
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                obscureText: secret && !_show,
                keyboardType: _type,
                autocorrect: !secret,
                enableSuggestions: !secret,
                textInputAction: TextInputAction.send,
                style: const TextStyle(fontSize: 17),
                decoration: InputDecoration(
                  hintText: label,
                  isDense: true,
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.35),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                  suffixIcon: secret
                      ? IconButton(
                          icon: Icon(
                              _show ? Icons.visibility_off : Icons.visibility,
                              size: 20),
                          onPressed: () => setState(() => _show = !_show))
                      : null,
                ),
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmit,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
              onPressed: () => widget.onSubmit(_controller.text),
              child: Text(_actionLabel),
            ),
          ]),
        ],
      ),
    );
  }
}
