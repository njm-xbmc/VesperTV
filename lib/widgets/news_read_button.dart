// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/news/news_speech.dart';
import '../utils/route_observer.dart';
import 'mode_button.dart';

/// News "Read it" / "Stop reading" (NewsSpeech): only where the device can
/// speak. It never takes the first focus. The page it sits on stops the
/// reading when it closes or when another page (a player, the full story)
/// opens over it: never talking over a video.
class NewsReadButton extends StatefulWidget {
  const NewsReadButton({
    super.key,
    required this.storyKey,
    required this.text,
    required this.lang,
    this.focusNode,
  });

  final FocusNode? focusNode;

  /// The story's key ([NewsStory.key]) plus what is read (story / reader).
  final String storyKey;

  /// What is read, built when pressed.
  final String Function() text;
  final String lang;

  @override
  State<NewsReadButton> createState() => _NewsReadButtonState();
}

class _NewsReadButtonState extends State<NewsReadButton> with RouteAware {
  PageRoute<void>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route && route is PageRoute<void>) {
      appRouteObserver.unsubscribe(this);
      _route = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  bool get _mine => NewsSpeech.instance.reading.value == widget.storyKey;

  @override
  void didPushNext() {
    if (_mine) unawaited(NewsSpeech.instance.stop('another page opened'));
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    if (_mine) unawaited(NewsSpeech.instance.stop('left the page'));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!NewsSpeech.available) return const SizedBox.shrink();
    return ValueListenableBuilder<String?>(
      valueListenable: NewsSpeech.instance.reading,
      builder: (context, reading, _) {
        final on = reading == widget.storyKey;
        return ModeButton(
          key: const ValueKey('news-read-aloud'),
          label: on ? tr('Stop reading') : tr('Read it'),
          icon: on ? Icons.stop_circle_outlined : Icons.record_voice_over,
          selected: on,
          focusNode: widget.focusNode,
          onTap: () => unawaited(on
              ? NewsSpeech.instance.stop('Stop pressed')
              : NewsSpeech.instance
                  .start(widget.storyKey, widget.text(), lang: widget.lang)),
        );
      },
    );
  }
}
