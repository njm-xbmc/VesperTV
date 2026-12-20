import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/models/hub_collection.dart';
import 'package:nox_iptv/screens/archive_screen.dart';
import 'package:nox_iptv/screens/hub_folder_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:nox_iptv/widgets/row_side_clip.dart';
import 'package:nox_iptv/widgets/wide_card_art.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// LOG-Y7F953 (Fire Stick 4K, 2026-12-04, the viewer's video): after 2 s on
/// a title its card widened into an empty box, the logo popped in, then the
/// backdrop faded in; and the focused poster's top edge was cut flat by its
/// row. Now the card widens once its backdrop is in memory, and the zoom
/// draws past the row without covering the row's title.
const _source = ArchiveSource(
  manifestUrl: 'https://example.com/manifest.json',
  name: 'Kino',
  catalogs: [ArchiveCatalog(type: ArchiveType.movie, id: 'kino', name: 'Kino')],
);

ArchiveRow _row() => ArchiveRow(
        source: _source,
        catalog: const ArchiveCatalog(
            type: ArchiveType.movie, id: 'kino', name: 'Kino'),
        items: [
          for (var i = 0; i < 10; i++)
            ArchiveMeta(
                id: 'm$i',
                type: ArchiveType.movie,
                name: 'Title $i',
                backgroundUrl: 'https://img.test/back$i',
                logoUrl: i.isEven ? 'https://img.test/logo$i' : null,
                year: '2026')
        ]);

class _Hub extends ArchiveService {
  _Hub(super.storage);
  final row = _row();
  @override
  List<ArchiveSource> get enabledSources => [_source];
  @override
  List<ArchiveSource> get sources => [_source];
  @override
  Future<void> open() async {}
  @override
  List<ArchiveRow> rows(ArchiveType type, {bool includeHidden = false}) =>
      [row];
  @override
  List<ArchiveRow> folderRows(HubFolder folder) => [row];
  @override
  bool folderLoading(HubFolder folder) => false;
  @override
  List<(ArchiveSource, ArchiveCatalog)> folderCatalogs(HubFolder folder) =>
      [(_source, row.catalog)];
  @override
  Future<void> loadFolder(HubFolder folder) async {}
  @override
  bool canSearch(ArchiveType type) => false;
  @override
  bool isFavorite(ArchiveSource source, ArchiveMeta meta) => false;
  @override
  Future<void> loadMore(ArchiveRow row, {bool notify = true}) async {}
}

/// Every picture asked for, each answered when the test says.
final _asked = <String, Completer<bool>>{};

Future<_Hub> _open(WidgetTester tester, Widget page) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final storage = StorageService();
  await storage.init();
  final prefs = AppPreferences(storage);
  await prefs.init();
  prefs.isTelevision = true;
  addTearDown(prefs.dispose);
  final service = _Hub(storage);
  await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ArchiveService>.value(value: service),
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider<AppPreferences>.value(value: prefs),
      ],
      child: MaterialApp(
          navigatorObservers: [appRouteObserver],
          theme: ThemeData.dark(),
          home: page)));
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
  return service;
}

Future<void> _close(WidgetTester tester, _Hub service) async {
  await tester.pumpWidget(const SizedBox());
  service.dispose();
}

Finder get _focusedPoster => find.byWidgetPredicate(
    (w) => w is PosterCard && (w.focusNode?.hasFocus ?? false));

PosterCard _focused(WidgetTester tester) =>
    tester.widget<PosterCard>(_focusedPoster);

List<String> _wide(WidgetTester tester) => [
      for (final c in tester.widgetList<PosterCard>(find.byType(PosterCard)))
        if (c.wideWidth != null) c.title
    ];

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

/// Answers the picture [url] and lets the screen react.
Future<void> _answer(WidgetTester tester, String url, bool ok) async {
  _asked[url]!.complete(ok);
  await tester.pump();
  await tester.pump();
}

void main() {
  setUp(() {
    _asked.clear();
    // A backdrop one test fails must not be skipped by the next.
    HubBackdrops.clear();
    WideCardArt.debugLoad = (url) => (_asked[url] = Completer<bool>()).future;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => Directory.systemTemp.path);
    addTearDown(() => WideCardArt.debugLoad = (_) async => true);
  });

  group('Media Hub tab', () {
    testWidgets('the card widens once its backdrop and logo are in',
        (tester) async {
      final service = await _open(tester, const ArchiveScreen());
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester).title, 'Title 0');
      await tester.pump(const Duration(milliseconds: 299));
      expect(_asked, isEmpty, reason: 'asked 0.3 s into the rest');
      await tester.pump(const Duration(milliseconds: 1));
      expect(_asked.keys, ['https://img.test/back0', 'https://img.test/logo0']);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(_wide(tester), isEmpty, reason: '2 s, the backdrop still loads');
      await _answer(tester, 'https://img.test/back0', true);
      expect(_wide(tester), isEmpty, reason: 'the logo gets a moment');
      await _answer(tester, 'https://img.test/logo0', true);
      expect(_wide(tester), ['Title 0']);
      await _close(tester, service);
    });

    testWidgets('a backdrop that is already in widens it at 2 s',
        (tester) async {
      final service = await _open(tester, const ArchiveScreen());
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester).title, 'Title 1');
      await tester.pump(const Duration(milliseconds: 300));
      expect(_asked.keys, ['https://img.test/back1'],
          reason: 'Title 0 was only passed over; Title 1 has no logo');
      await _answer(tester, 'https://img.test/back1', true);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(_wide(tester), isEmpty);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_wide(tester), ['Title 1']);
      await _close(tester, service);
    });

    testWidgets('a logo that never comes holds the card back 1 s at most',
        (tester) async {
      final service = await _open(tester, const ArchiveScreen());
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 1900));
      await _answer(tester, 'https://img.test/back0', true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_wide(tester), isEmpty, reason: '2 s: the logo gets 1 s');
      await tester.pump(const Duration(milliseconds: 899));
      expect(_wide(tester), isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(_wide(tester), ['Title 0']);
      await _close(tester, service);
    });

    testWidgets('a backdrop that fails keeps the poster', (tester) async {
      final service = await _open(tester, const ArchiveScreen());
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 300));
      await _answer(tester, 'https://img.test/back0', false);
      await tester.pump(const Duration(seconds: 5));
      expect(_wide(tester), isEmpty);
      expect(_focused(tester).title, 'Title 0');
      await _close(tester, service);
    });

    testWidgets(
        'a picture that arrives after the remote moved on widens '
        'nothing', (tester) async {
      final service = await _open(tester, const ArchiveScreen());
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 2));
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester).title, 'Title 1');
      await _answer(tester, 'https://img.test/back0', true);
      await _answer(tester, 'https://img.test/logo0', true);
      expect(_wide(tester), isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      await _answer(tester, 'https://img.test/back1', true);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(_wide(tester), ['Title 1']);
      await _close(tester, service);
    });

    testWidgets(
        "the focused poster's zoom is not cut by its row and leaves "
        "the row's title alone", (tester) async {
      final service = await _open(tester, const ArchiveScreen());
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 300));
      expect(_wide(tester), isEmpty);
      final list = tester.widget<ListView>(find
          .ancestor(of: _focusedPoster, matching: find.byType(ListView))
          .first);
      expect(list.clipBehavior, Clip.none);
      expect(
          find.ancestor(of: _focusedPoster, matching: find.byType(RowSideClip)),
          findsOneWidget);
      // AnimatedScale 1.10 about the card's middle.
      final card = tester.getRect(_focusedPoster);
      final zoomedTop = card.center.dy - card.height / 2 * 1.10;
      final title = tester.getRect(find.text('Kino').last);
      expect(zoomedTop, greaterThanOrEqualTo(title.bottom));
      await _close(tester, service);
    });
  });

  group("a collection's page", () {
    const folder = HubFolder(id: 'kino', title: 'Kino', sources: []);

    testWidgets(
        'the card widens once its backdrop is in, a failed one '
        'stays a poster', (tester) async {
      final service = await _open(
          tester, const HubFolderScreen(folder: folder, collection: 'TV'));
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester).title, 'Title 1');
      await tester.pump(const Duration(milliseconds: 300));
      expect(_asked.keys, contains('https://img.test/back1'));
      await tester.pump(const Duration(milliseconds: 1700));
      expect(_wide(tester), isEmpty);
      await _answer(tester, 'https://img.test/back1', true);
      expect(_wide(tester), ['Title 1']);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused(tester).title, 'Title 2');
      expect(_wide(tester), isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      await _answer(tester, 'https://img.test/back2', false);
      await tester.pump(const Duration(seconds: 5));
      expect(_wide(tester), isEmpty);
      expect(
          tester
              .widget<ListView>(find
                  .ancestor(of: _focusedPoster, matching: find.byType(ListView))
                  .first)
              .clipBehavior,
          Clip.none);
      await _close(tester, service);
    });
  });
}
