// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/music/music_now_playing.dart';
import 'package:nox_iptv/screens/music/music_widgets.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/music/music_engine.dart' show MusicRepeat;
import 'package:nox_iptv/services/music/music_library.dart';
import 'package:nox_iptv/services/music/music_look.dart';
import 'package:nox_iptv/services/music/music_models.dart';
import 'package:nox_iptv/services/music/music_player.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// V-Musik's Now playing, owner 2026-12-12 (photos of an iPhone and the
/// Homatics): "When art backdrop is selected the album / square thing should
/// be gone just like the TV. Also on TV we could tidy up the player options.
/// Make it cleaner instead of a bulky thing taking half the screen".
void main() {
  late StorageService storage;
  late AppPreferences prefs;

  const songs = [
    MusicTrack(
        videoId: 'v1',
        title: 'Blinding Lights',
        artists: [MusicArtistRef('The Weeknd')],
        thumbnail: 'https://lh3.googleusercontent.com/cover=w544-h544-l90-rj'),
    MusicTrack(
        videoId: 'v2',
        title: 'Starboy',
        artists: [MusicArtistRef('The Weeknd')],
        thumbnail: 'https://lh3.googleusercontent.com/cover2=w544-h544-l90-rj'),
  ];

  Future<void> setUpApp({bool tv = true, bool art = true}) async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    MusicLibrary.instance = MusicLibrary(storage);
    MusicPlayer.storageHook = storage;
    MusicLook.instance = MusicLook();
    if (art) MusicLook.instance.setBackdrop(MusicBackdrop.art);
    await storage.setMusicQueue(jsonEncode({
      'songs': [for (final s in songs) s.toJson()],
      'index': 0,
      'positionMs': 0,
    }));
    MusicPlayer.instance.restore();
    MusicPlayer.instance.playWhenReady = true;
    MusicPlayer.instance.shuffle = false;
    MusicPlayer.instance.repeat = MusicRepeat.off;
    prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = tv;
  }

  tearDown(() {
    MusicLibrary.instance = null;
    MusicPlayer.storageHook = null;
    MusicPlayer.instance.debugReset();
    MusicLook.instance = MusicLook();
  });

  Future<void> show(WidgetTester tester, Size size,
      {EdgeInsets margins = EdgeInsets.zero}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(
        left: margins.left,
        top: margins.top,
        right: margins.right,
        bottom: margins.bottom);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider.value(
        value: prefs, child: const MaterialApp(home: MusicNowPlaying())));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Finder button(String label) => find.bySemanticsLabel(label);
  Rect rectOf(WidgetTester tester, Finder f) => tester.getRect(f.first);
  final band = find.byKey(const ValueKey('music-band'));

  bool focusedIn(Finder f) {
    final node = FocusManager.instance.primaryFocus;
    final ctx = node?.context;
    if (ctx == null) return false;
    return find
        .descendant(of: f, matching: find.byWidget(ctx.widget))
        .evaluate()
        .isNotEmpty;
  }

  String? focusLabel() => FocusManager.instance.primaryFocus?.debugLabel;

  /// The band's parts that fade, by one of their buttons.
  double opacityOf(WidgetTester tester, Finder inside) => tester
      .widget<AnimatedOpacity>(find
          .ancestor(of: inside, matching: find.byType(AnimatedOpacity))
          .first)
      .opacity;

  group('TV: one compact band along the bottom', () {
    for (final (name, size, margins) in [
      ('960x540 (a 1080p box)', const Size(960, 540), EdgeInsets.zero),
      ('1280x720', const Size(1280, 720), EdgeInsets.zero),
      ('1920x1080', const Size(1920, 1080), EdgeInsets.zero),
      (
        'Apple TV margins',
        const Size(960, 540),
        const EdgeInsets.symmetric(horizontal: 40, vertical: 30)
      ),
    ]) {
      testWidgets('$name: a third of the height at most, everything in it',
          (tester) async {
        await setUpApp();
        await show(tester, size, margins: margins);
        expect(tester.takeException(), isNull);
        final b = rectOf(tester, band);
        expect(b.height, lessThanOrEqualTo(size.height / 3 + 0.5));
        expect(b.bottom, lessThanOrEqualTo(size.height - margins.bottom));
        for (final label in [
          'Like',
          'Add to playlist…',
          'Start radio',
          'Shuffle',
          'Previous',
          'Pause',
          'Next',
          'Repeat',
          'Now playing',
          'Lyrics',
          'Up next',
          'Sound',
          'Info',
        ]) {
          final r = rectOf(tester, button(label));
          expect(b.inflate(1).contains(r.center), isTrue, reason: label);
          expect(r.right, lessThanOrEqualTo(size.width - margins.right + 1),
              reason: label);
        }
        // Title large, plain text (no pill box), left-aligned in the band.
        final title = rectOf(tester, find.text('Blinding Lights'));
        expect(title.left, lessThan(size.width / 4));
        expect(find.text('The Weeknd'), findsOneWidget);
        // No square cover over the art.
        expect(find.byType(MusicArt), findsNothing);
        // The transport in the middle, the panels at the right end.
        final play = rectOf(tester, button('Pause'));
        expect((play.center.dx - size.width / 2).abs(), lessThan(40));
        expect(rectOf(tester, button('Info')).left, greaterThan(play.right));

        // Each panel opens above the band, the band stays.
        for (final panel in ['Lyrics', 'Up next', 'Sound', 'Info']) {
          await tester.tap(button(panel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: panel);
          expect(rectOf(tester, band).height,
              lessThanOrEqualTo(size.height / 3 + 0.5));
          await tester.tap(button(panel));
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('the cover\'s colours: the cover shows above the band',
        (tester) async {
      await setUpApp(art: false);
      await show(tester, const Size(960, 540));
      expect(tester.takeException(), isNull);
      final cover = rectOf(tester, find.byType(MusicArt));
      expect(cover.bottom, lessThanOrEqualTo(rectOf(tester, band).top + 1));
    });
  });

  group('TV: the band fades when the remote rests', () {
    testWidgets(
        '8 s idle: only the title and a thin line; a key wakes it '
        'and does nothing else', (tester) async {
      await setUpApp();
      await show(tester, const Size(960, 540));
      expect(focusedIn(button('Pause')), isTrue);
      expect(opacityOf(tester, button('Pause')), 1);
      expect(
          opacityOf(tester, find.byKey(const ValueKey('music-progress-line'))),
          0);

      await tester.pump(MusicNowPlayingBand.idleAfter);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, button('Pause')), 0);
      expect(opacityOf(tester, button('Lyrics')), 0);
      expect(opacityOf(tester, button('Like')), 0);
      expect(
          opacityOf(tester, find.byKey(const ValueKey('music-progress-line'))),
          1);
      // The title and artist stay.
      expect(
          find.ancestor(
              of: find.byKey(const ValueKey('music-band-title')),
              matching: find.byType(AnimatedOpacity)),
          findsNothing);

      // Right while idle: the band comes back, the remote stays on Pause.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, button('Pause')), 1);
      expect(focusedIn(button('Pause')), isTrue,
          reason: 'the waking press does nothing else');
      // The next press moves.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(focusedIn(button('Next')), isTrue);
    });

    testWidgets('presses keep it up; a panel open never fades', (tester) async {
      await setUpApp();
      await show(tester, const Size(960, 540));
      await tester.pump(const Duration(seconds: 6));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(opacityOf(tester, button('Pause')), 1,
          reason: 'a press 6 s ago: 8 s from it');

      await tester.tap(button('Lyrics'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(opacityOf(tester, button('Pause')), 1);
    });

    testWidgets('phones never fade', (tester) async {
      await setUpApp(tv: false);
      await show(tester, const Size(390, 844));
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('music-progress-line')), findsNothing);
      expect(find.byKey(const ValueKey('music-band')), findsNothing);
    });
  });

  testWidgets('TV remote: song buttons, the bar, the transport, the panels',
      (tester) async {
    await setUpApp();
    await show(tester, const Size(960, 540));
    expect(focusedIn(button('Pause')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(focusLabel(), 'music-seek');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(
        focusedIn(button('Like')) ||
            focusedIn(button('Add to playlist…')) ||
            focusedIn(button('Start radio')),
        isTrue,
        reason: 'the song\'s buttons above the bar');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focusLabel(), 'music-seek');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    // Back on the transport row: Right walks to the panels.
    for (var i = 0; i < 8 && !focusedIn(button('Now playing')); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
    }
    expect(focusedIn(button('Now playing')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(focusedIn(button('Lyrics')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('phones, album art: no square cover', () {
    // Owner on APK 1279: "You fixed the backdrop but brought the old player
    // style": the phone's style stays, only the square goes.
    testWidgets(
        'portrait: the overlay floats where the cover was, tap shows / '
        'hides it, the bottom unchanged', (tester) async {
      await setUpApp(tv: false);
      await show(tester, const Size(390, 844));
      expect(tester.takeException(), isNull);
      expect(find.byType(MusicArt), findsNothing);
      final square =
          rectOf(tester, find.byKey(const ValueKey('music-art-page')));
      expect(square.width, greaterThan(300));
      expect(square.width, square.height);
      // The transport is in the overlay over that square, once.
      for (final label in ['Shuffle', 'Previous', 'Pause', 'Next', 'Repeat']) {
        expect(button(label), findsOneWidget, reason: label);
        final r = rectOf(tester, button(label));
        expect(square.inflate(1).contains(r.center), isTrue, reason: label);
      }
      final title = rectOf(tester, find.text('Blinding Lights'));
      expect(title.top, greaterThan(square.bottom),
          reason: 'the bottom: the song pill, the bar, the panel pill');
      // The overlay's dim and its timing, as on the cover.
      double overlay() => tester
          .widget<AnimatedOpacity>(find
              .ancestor(
                  of: button('Pause'), matching: find.byType(AnimatedOpacity))
              .first)
          .opacity;
      expect(overlay(), 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(overlay(), 0, reason: 'hidden 4 s after opening while playing');
      await tester.tapAt(square.center);
      await tester.pumpAndSettle();
      expect(overlay(), 1, reason: 'a tap where the cover was shows it');
      await tester.tapAt(square.center + const Offset(0, 120));
      await tester.pumpAndSettle();
      expect(overlay(), 0, reason: 'a tap off the buttons hides it');
    });

    testWidgets('no dark box behind the floating controls (art backdrop)',
        (tester) async {
      await setUpApp(tv: false);
      await show(tester, const Size(390, 844));
      final square =
          rectOf(tester, find.byKey(const ValueKey('music-art-page')));
      final boxes = find.descendant(
          of: find.byType(Scaffold),
          matching: find.byWidgetPredicate((w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color != null &&
              (w.decoration as BoxDecoration).borderRadius ==
                  BorderRadius.circular(18)));
      for (final e in boxes.evaluate()) {
        final r = (e.renderObject as RenderBox).localToGlobal(Offset.zero) &
            (e.renderObject as RenderBox).size;
        expect(r.size.width > 300 && r.overlaps(square.deflate(4)), isFalse,
            reason: 'a scrim the size of the cover sits over the art');
      }
    });

    testWidgets('other backdrops keep the cover and its overlay',
        (tester) async {
      await setUpApp(tv: false, art: false);
      await show(tester, const Size(390, 844));
      expect(find.byType(MusicArt), findsOneWidget);
      expect(
          find.byWidgetPredicate((w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color ==
                  Colors.black.withValues(alpha: 0.42)),
          findsOneWidget,
          reason: 'the cover keeps its scrim');
    });

    for (final size in [const Size(360, 640), const Size(844, 390)]) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()}: fits',
          (tester) async {
        await setUpApp(tv: false);
        await show(tester, size);
        expect(tester.takeException(), isNull);
        expect(find.byType(MusicArt), findsNothing);
        final play = rectOf(tester, button('Pause'));
        expect(play.bottom, lessThanOrEqualTo(size.height));
        for (final panel in ['Lyrics', 'Up next', 'Sound', 'Info']) {
          await tester.tap(button(panel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: panel);
          await tester.tap(button(panel));
          await tester.pumpAndSettle();
        }
      });
    }
  });
}
