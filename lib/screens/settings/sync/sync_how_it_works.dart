// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/l10n.dart';
import '../../../services/cloud_sync.dart' show kSyncMaxDevices;
import '../../../utils/tv_theme.dart';
import '../../../widgets/mode_button.dart';
import '../../../widgets/settings_scaffold.dart';

/// Settings > Sync > How sync works (owner, 2026-12-18: the Sync settings
/// weren't plain enough for someone who never synced): five slides, each a
/// picture drawn here (device icons and arrows, no image files), a title and
/// a sentence or two. Left / Right or a swipe between them, OK = Next, Back
/// closes, the last one's button says Done.
Future<void> openSyncHowItWorks(BuildContext context) =>
    Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SyncHowItWorksScreen()));

class SyncHowItWorksScreen extends StatefulWidget {
  const SyncHowItWorksScreen({super.key});

  @override
  State<SyncHowItWorksScreen> createState() => _SyncHowItWorksScreenState();
}

class _Slide {
  const _Slide(this.picture, this.title, this.text);
  final Widget picture;
  final String title;
  final String text;
}

class _SyncHowItWorksScreenState extends State<SyncHowItWorksScreen> {
  final _pages = PageController();
  final _button = FocusNode(debugLabel: 'Sync how it works: Next');
  int _at = 0;

  @override
  void dispose() {
    _pages.dispose();
    _button.dispose();
    super.dispose();
  }

  List<_Slide> get _slides => [
        _Slide(
            const _Devices([Icons.tv, Icons.smartphone, Icons.computer],
                arrows: true),
            tr('One setup on every device'),
            tr('Your playlists, favourites and where you stopped watching are the same on each of your devices.')),
        _Slide(const _Pair(), tr('Adding a device'),
            tr('On a device that already syncs, choose Add a device. On the new one, choose I have a code, then type it or scan it.')),
        _Slide(const _KeepsOwn(), tr('A device can keep parts to itself'),
            tr('For example, a phone can keep its own look and still get your playlists and favourites.')),
        _Slide(const _Profiles(), tr('Profiles'),
            tr('A profile syncs with the household, gets its own sync, or is shared with another home.')),
        _Slide(
            const _Locked(),
            tr('Private'),
            tr('Everything is locked on your devices before it leaves, and the server only keeps it locked. No account. It is kept on VesperTV\'s server (up to {max} devices) or on your own Tuliprox or Dispatcharr.',
                {'max': kSyncMaxDevices})),
      ];

  void _go(int page, int count) {
    if (page < 0 || page >= count || page == _at) return;
    _pages.jumpToPage(page);
  }

  void _next(int count) {
    if (_at >= count - 1) {
      Navigator.of(context).maybePop();
    } else {
      _go(_at + 1, count);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    final last = _at == slides.length - 1;
    final accent = Theme.of(context).colorScheme.primary;
    return withTvThemeIfNeeded(
      context,
      (context) => SettingsScaffold(
        title: tr('How sync works'),
        body: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, event) {
            if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
              return KeyEventResult.ignored;
            }
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.arrowRight) {
              _go(_at + 1, slides.length);
              return KeyEventResult.handled;
            }
            if (key == LogicalKeyboardKey.arrowLeft) {
              _go(_at - 1, slides.length);
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _at = i),
                  children: [
                    for (final (i, s) in slides.indexed)
                      _SlideView(key: ValueKey('sync-how-slide-$i'), slide: s),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    Container(
                      key: ValueKey('sync-how-dot-$i'),
                      width: i == _at ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i == _at ? accent : Colors.white30,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: Center(
                  child: ModeButton(
                    key: const ValueKey('sync-how-next'),
                    focusNode: _button,
                    autofocus: true,
                    icon: last ? Icons.check : Icons.arrow_forward,
                    label: last ? tr('Done') : tr('Next'),
                    selected: false,
                    onTap: () => _next(slides.length),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({super.key, required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight - 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 96, child: Center(child: slide.picture)),
              const SizedBox(height: 20),
              Text(slide.title,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(slide.text,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- the pictures

Widget _icon(BuildContext context, IconData icon,
        {double size = 52, Color? color}) =>
    Icon(icon, size: size, color: color ?? Colors.white);

Widget _arrow(BuildContext context, {IconData icon = Icons.sync_alt}) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Icon(icon, size: 30, color: Theme.of(context).colorScheme.primary),
    );

/// Devices side by side, arrows between them.
class _Devices extends StatelessWidget {
  const _Devices(this.icons, {this.arrows = false});
  final List<IconData> icons;
  final bool arrows;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, icon) in icons.indexed) ...[
            if (i > 0 && arrows) _arrow(context),
            if (i > 0 && !arrows) const SizedBox(width: 20),
            _icon(context, icon),
          ],
        ],
      );
}

/// A TV showing a code, an arrow, a phone typing it.
class _Pair extends StatelessWidget {
  const _Pair();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(alignment: Alignment.center, children: [
            _icon(context, Icons.tv, size: 64),
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Icon(Icons.qr_code_2, size: 26, color: Colors.white70),
            ),
          ]),
          _arrow(context, icon: Icons.arrow_forward),
          _icon(context, Icons.smartphone),
        ],
      );
}

/// Two devices synced, the phone with its own look.
class _KeepsOwn extends StatelessWidget {
  const _KeepsOwn();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _icon(context, Icons.tv),
          _arrow(context),
          Stack(clipBehavior: Clip.none, children: [
            _icon(context, Icons.smartphone),
            Positioned(
              right: -14,
              top: -6,
              child: Icon(Icons.palette_outlined,
                  size: 24, color: Theme.of(context).colorScheme.primary),
            ),
          ]),
        ],
      );
}

/// The household, one person apart, one from another home.
class _Profiles extends StatelessWidget {
  const _Profiles();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _icon(context, Icons.groups_outlined),
          const SizedBox(width: 24),
          _icon(context, Icons.person_outline),
          const SizedBox(width: 24),
          _icon(context, Icons.home_outlined),
        ],
      );
}

/// A device, a lock, the server.
class _Locked extends StatelessWidget {
  const _Locked();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _icon(context, Icons.tv),
          _arrow(context, icon: Icons.arrow_forward),
          _icon(context, Icons.lock_outline,
              color: Theme.of(context).colorScheme.primary),
          _arrow(context, icon: Icons.arrow_forward),
          _icon(context, Icons.cloud_outlined),
        ],
      );
}
