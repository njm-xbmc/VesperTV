// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/screens/music/music_personalize_screen.dart';
import 'package:nox_iptv/screens/settings/archive_sources_screen.dart';
import 'package:nox_iptv/screens/walkthrough/steps/devices_steps.dart';
import 'package:nox_iptv/screens/walkthrough/steps/guide_steps.dart';
import 'package:nox_iptv/screens/walkthrough/steps/hub_steps.dart';
import 'package:nox_iptv/screens/walkthrough/steps/music_steps.dart';
import 'package:nox_iptv/screens/walkthrough/walkthrough_card.dart';
import 'package:nox_iptv/screens/walkthrough/walkthrough_step.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/auto_start.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/app_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The setup walkthrough's Media Hub, V-Musik, TV guide and devices pages
/// (plan sections 8, 9, 11, 14), on a fake [WalkthroughHost].
class _Host implements WalkthroughHost {
  final calls = <String>[];

  /// (route name, coach) of every screen opened.
  final opened = <(String?, String)>[];
  final routes = <Route<Object?>>[];
  Completer<void>? _leave;

  /// The viewer leaves the screen the step opened.
  void leave() => _leave?.complete();

  @override
  final answers = WalkthroughAnswers();

  @override
  void next() => calls.add('next');
  @override
  void back() => calls.add('back');
  @override
  void skipSection() => calls.add('skip');
  @override
  void finish() => calls.add('finish');
  @override
  void jumpTo(String id) => calls.add('jumpTo $id');

  @override
  Future<T?> openScreen<T>(Route<T> route, {required String coach}) async {
    opened.add((route.settings.name, coach));
    routes.add(route);
    final leave = _leave = Completer<void>();
    await leave.future;
    return null;
  }
}

class WalkthroughTestPlaylists extends PlaylistManager {
  WalkthroughTestPlaylists(StorageService storage)
      : super(storage, CatalogDatabase());

  /// Playlist id -> its live channels' raw ids.
  Map<String, List<String>> live = {
    'a': ['a1', 'a2', 'a3'],
    'b': ['b1', 'b2'],
  };

  @override
  List<PlaylistProfile> get profiles => [
        for (final (i, id) in live.keys.indexed)
          PlaylistProfile(
              id: id,
              name: 'List $id',
              mode: 'm3u',
              m3uUrl: 'http://x/$id.m3u',
              epgUrl: '',
              sortOrder: i,
              createdAt: DateTime(2026)),
      ];

  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      [
        for (final raw in live[playlistId] ?? const <String>[])
          Channel(
              id: '$playlistId::$raw',
              rawId: raw,
              playlistId: playlistId!,
              name: raw,
              group: 'G',
              url: 'http://x/$raw.ts'),
      ];

  @override
  Future<void> ensureLiveChannelsLoaded() async {}
}

class WalkthroughTestEpg extends EpgService {
  WalkthroughTestEpg(super.storage);

  Set<String> filled = {'a1', 'a2', 'a3'};
  int? autoMinutes;

  @override
  bool hasPrograms(String channelId) => filled.contains(channelId);

  @override
  void startAutoRefresh(
          int minutes, List<EpgSource> Function() sourcesProvider) =>
      autoMinutes = minutes;
}

late StorageService storage;
late AppPreferences prefs;
late WalkthroughTestPlaylists playlists;
late WalkthroughTestEpg epg;

Future<void> _services() async {
  SharedPreferences.setMockInitialValues({});
  storage = StorageService();
  await storage.init();
  prefs = AppPreferences(storage);
  await prefs.init();
  playlists = WalkthroughTestPlaylists(storage);
  epg = WalkthroughTestEpg(storage);
}

/// [step]'s page at [size] (logical pixels).
Future<_Host> _pump(WidgetTester tester, WalkthroughStep step,
    {Size size = const Size(960, 540)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final host = _Host();
  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider.value(value: storage),
      ChangeNotifierProvider.value(value: prefs),
      ChangeNotifierProvider<PlaylistManager>.value(value: playlists),
      ChangeNotifierProvider<EpgService>.value(value: epg),
    ],
    child: MaterialApp(
        home: Builder(builder: (context) => step.build(context, host))),
  ));
  await tester.pump();
  return host;
}

/// [step.available] with the test's providers.
Future<bool> _available(WidgetTester tester, WalkthroughStep step) async {
  late bool shown;
  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider.value(value: storage),
      ChangeNotifierProvider.value(value: prefs),
      ChangeNotifierProvider<PlaylistManager>.value(value: playlists),
      ChangeNotifierProvider<EpgService>.value(value: epg),
    ],
    child: Builder(builder: (context) {
      shown = step.available(context, WalkthroughAnswers());
      return const SizedBox();
    }),
  ));
  return shown;
}

const _sizes = [Size(960, 540), Size(360, 640)];

/// Taps the button labelled [label], scrolled into view first (the card
/// scrolls on a small screen).
Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).first);
  await tester.tap(find.text(label).first);
  await tester.pump();
}

void main() {
  setUp(_services);
  tearDown(() {
    debugAppStoreBuild = null;
    MusicStep.debugSupported = null;
    GuideUpdatesStep.debugClosedUpdates = null;
    DevicesSyncStep.debugHandheld = null;
    DevicesRemoteStep.debugTvBox = null;
    DevicesAppleRemoteStep.debugAppleTv = null;
    AutoStart.debugSupported = null;
    AppPreferences.musicOnly = false;
  });

  group('hub', () {
    for (final size in _sizes) {
      testWidgets('intro fits ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        debugAppStoreBuild = false;
        final host = await _pump(tester, const HubIntroStep(), size: size);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Jellyfin, Emby, Plex or Silo'),
            findsOneWidget);
        expect(find.textContaining('Import from Stremio'), findsOneWidget);
        expect(find.textContaining('Trakt or Simkl'), findsOneWidget);
        await _tap(tester, 'Add sources');
        await _tap(tester, 'Skip Media Hub');
        expect(host.calls, ['next', 'skip']);
      });
    }

    testWidgets('an App Store build: servers and lists, no add-ons',
        (tester) async {
      debugAppStoreBuild = true;
      await _pump(tester, const HubIntroStep());
      expect(find.textContaining('Jellyfin'), findsWidgets);
      expect(find.textContaining('Trakt or Simkl'), findsOneWidget);
      expect(find.textContaining('Stremio'), findsNothing);
      expect(find.textContaining('manifest.json'), findsNothing);
    });

    testWidgets('left out while the Media Hub tab is hidden', (tester) async {
      expect(await _available(tester, const HubIntroStep()), isTrue);
      expect(await _available(tester, const HubSourcesStep()), isTrue);
      prefs.setHideArchive(true);
      expect(await _available(tester, const HubIntroStep()), isFalse);
      expect(await _available(tester, const HubSourcesStep()), isFalse);
    });

    for (final size in _sizes) {
      testWidgets(
          'sources: opens the page on Add a source, then goes on '
          '(${size.width.toInt()})', (tester) async {
        final host = await _pump(tester, const HubSourcesStep(), size: size);
        expect(tester.takeException(), isNull);
        expect(host.opened, [
          ('walkthrough-hub-sources', 'Add a source, then press Back to go on.')
        ]);
        final screen = (host.routes.single as MaterialPageRoute<void>)
            .builder(tester.element(find.byType(WalkthroughCard)));
        expect(screen, isA<ArchiveSourcesScreen>());
        expect((screen as ArchiveSourcesScreen).startOnAdd, isTrue);
        expect(host.calls, isEmpty);
        host.leave();
        await tester.pump();
        expect(host.calls, ['next']);
        // The card under it: Skip, or open the page again.
        await _tap(tester, 'Skip Media Hub');
        expect(host.calls.last, 'skip');
      });
    }
  });

  group('music', () {
    testWidgets('only where V-Musik is and its tab shows', (tester) async {
      MusicStep.debugSupported = false;
      expect(await _available(tester, const MusicStep()), isFalse);
      MusicStep.debugSupported = true;
      expect(await _available(tester, const MusicStep()), isTrue);
      prefs.setHideMusic(true);
      expect(await _available(tester, const MusicStep()), isFalse);
    });

    // Owner, 2026-12-12: Android names the YouTube Music account; the
    // no-YouTube rule is for Apple builds (App Store ones never list the
    // step), so computers keep the plain words.
    for (final android in [true, false]) {
    for (final size in _sizes) {
      testWidgets(
          'sign in / Spotify / skip (${size.width.toInt()}, '
          '${android ? 'Android' : 'computer'})', (tester) async {
        if (!android) debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        try {
        expect(MusicStep.namesAccount, android);
        final host = await _pump(tester, const MusicStep(), size: size);
        expect(tester.takeException(), isNull);
        final signIn = android ? 'Connect YouTube Music' : 'Sign in';
        if (android) {
          expect(find.textContaining('Connect your YouTube Music account'),
              findsOneWidget);
          expect(find.text('Sign in'), findsNothing);
        } else {
          expect(find.textContaining('YouTube'), findsNothing);
        }
        expect(find.text('Next'), findsNothing);

        await _tap(tester, signIn);
        await tester.pump();
        expect(host.opened.last.$1, 'music-settings-account');
        host.leave();
        await tester.pump();
        // Back from sign-in: Next leads, Skip is gone.
        expect(find.text('Next'), findsOneWidget);
        expect(find.text('Skip V-Musik'), findsNothing);

        await _tap(tester, 'Import from Spotify');
        await tester.pump();
        expect(host.opened.last.$1, 'music-spotify');
        host.leave();
        await tester.pump();

        // Personalize: V-Musik settings' own page (genres, countries,
        // artists) for a listener with no account and nothing to import.
        await _tap(tester, 'Personalize');
        await tester.pump();
        expect(host.opened.last.$1, 'music-personalize');
        expect(
            (host.routes.last as MaterialPageRoute<void>)
                .builder(tester.element(find.byType(WalkthroughCard))),
            isA<MusicPersonalizeScreen>());
        host.leave();
        await tester.pump();
        await _tap(tester, 'Next');
        expect(host.calls, ['next']);
        } finally {
          // Reset inside the body: Flutter checks it before tear-downs run.
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }
    }

    testWidgets('skip', (tester) async {
      final host = await _pump(tester, const MusicStep());
      await _tap(tester, 'Skip V-Musik');
      expect(host.calls, ['skip']);
    });
  });

  group('guide', () {
    test('coverage counts every shown playlist, the thinnest named', () {
      final c = GuideCoverage.of(playlists, epg);
      expect((c.withGuide, c.channels, c.thinnest), (3, 5, 'b'));
      expect(c.share, closeTo(0.6, 0.001));
    });

    for (final size in _sizes) {
      testWidgets('intro: how full it is (${size.width.toInt()})',
          (tester) async {
        final host = await _pump(tester, const GuideIntroStep(), size: size);
        expect(tester.takeException(), isNull);
        expect(find.text('3 of 5 channels have a guide.'), findsOneWidget);
        await _tap(tester, 'Next');
        await _tap(tester, 'Skip TV guide');
        expect(host.calls, ['next', 'skip']);
      });
    }

    testWidgets('intro while the guide loads', (tester) async {
      epg.isLoading = true;
      await _pump(tester, const GuideIntroStep());
      expect(find.text('Loading guide…'), findsOneWidget);
    });

    testWidgets('free guides offered under 70 %, not while loading',
        (tester) async {
      expect(await _available(tester, const GuideFreeStep()), isTrue);
      epg.filled = {'a1', 'a2', 'a3', 'b1'};
      expect(await _available(tester, const GuideFreeStep()), isFalse);
      epg.filled = {};
      epg.isLoading = true;
      expect(await _available(tester, const GuideFreeStep()), isFalse);
      epg.isLoading = false;
      AppPreferences.musicOnly = true;
      expect(await _available(tester, const GuideFreeStep()), isFalse);
      expect(await _available(tester, const GuideIntroStep()), isFalse);
    });

    for (final size in _sizes) {
      testWidgets(
          'free guides open on the thinnest playlist '
          '(${size.width.toInt()})', (tester) async {
        final host = await _pump(tester, const GuideFreeStep(), size: size);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Only 60 %'), findsOneWidget);
        await _tap(tester, 'Add free guides');
        await tester.pump();
        expect(host.opened.single.$1, 'walkthrough-free-guides');
        host.leave();
        await tester.pump();
        expect(host.calls, ['next']);
      });
    }

    for (final size in _sizes) {
      testWidgets(
          'updates: the interval and closed-app updates are saved '
          '(${size.width.toInt()})', (tester) async {
        GuideUpdatesStep.debugClosedUpdates = true;
        final host = await _pump(tester, const GuideUpdatesStep(), size: size);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('guide-every-180')));
        await tester.pump();
        expect(storage.getRefreshInterval(), 180);
        expect(epg.autoMinutes, 180);
        final was = prefs.contentUpdates;
        await tester
            .ensureVisible(find.byKey(const ValueKey('guide-closed-updates')));
        await tester.tap(find.byKey(const ValueKey('guide-closed-updates')));
        await tester.pump();
        expect(prefs.contentUpdates, !was);
        await _tap(tester, 'Next');
        expect(host.calls, ['next']);
      });
    }

    testWidgets('no closed-app updates off Android', (tester) async {
      GuideUpdatesStep.debugClosedUpdates = false;
      await _pump(tester, const GuideUpdatesStep());
      expect(find.byKey(const ValueKey('guide-closed-updates')), findsNothing);
    });
  });

  group('devices', () {
    for (final size in _sizes) {
      testWidgets('sync, Play on TV on a phone (${size.width.toInt()})',
          (tester) async {
        DevicesSyncStep.debugHandheld = size.width < 600;
        final host = await _pump(tester, const DevicesSyncStep(), size: size);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('devices-play-on-tv')),
            size.width < 600 ? findsOneWidget : findsNothing);
        await _tap(tester, 'Set up Sync');
        await tester.pump();
        expect(host.opened.single.$1, 'walkthrough-sync');
        host.leave();
        await tester.pump();
        expect(host.calls, ['next']);
        await _tap(tester, 'Skip devices');
        expect(host.calls.last, 'skip');
      });
    }

    testWidgets('remote page only on an Android TV box', (tester) async {
      DevicesRemoteStep.debugTvBox = false;
      expect(await _available(tester, const DevicesRemoteStep()), isFalse);
      DevicesRemoteStep.debugTvBox = true;
      expect(await _available(tester, const DevicesRemoteStep()), isTrue);
    });

    for (final size in _sizes) {
      testWidgets(
          'remote: tips, buttons, Open by itself saved '
          '(${size.width.toInt()})', (tester) async {
        AutoStart.debugSupported = true;
        // The box's side of Open by itself answers nothing here.
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('vespertv/auto_start'), (_) async => null);
        addTearDown(() => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(
                const MethodChannel('vespertv/auto_start'), null));
        await prefs.setAutoStart(AutoStart.boot);
        final host = await _pump(tester, const DevicesRemoteStep(), size: size);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('remote-auto-off')));
        await tester.pump();
        expect(prefs.autoStart, AutoStart.off);

        await _tap(tester, 'Remote tips');
        await tester.pump();
        expect(host.opened.last.$1, 'walkthrough-remote-tips');
        host.leave();
        await tester.pump();
        await _tap(tester, 'Remote buttons');
        await tester.pump();
        expect(host.opened.last.$1, 'walkthrough-remote-buttons');
        host.leave();
        await tester.pump();
        expect(host.calls, isEmpty, reason: 'they come back to this page');
        await _tap(tester, 'Skip devices');
        expect(host.calls, ['skip']);
      });
    }

    testWidgets('Apple TV remote page only on an Apple TV', (tester) async {
      DevicesAppleRemoteStep.debugAppleTv = false;
      expect(await _available(tester, const DevicesAppleRemoteStep()), isFalse);
      DevicesAppleRemoteStep.debugAppleTv = true;
      expect(await _available(tester, const DevicesAppleRemoteStep()), isTrue);
    });

    for (final size in _sizes) {
      testWidgets(
          'Apple TV touch surface saved as Settings does '
          '(${size.width.toInt()})', (tester) async {
        final host =
            await _pump(tester, const DevicesAppleRemoteStep(), size: size);
        expect(tester.takeException(), isNull);
        // Normal by default, each option with its line.
        expect(
            tester
                .widget<ChoiceChip>(
                    find.byKey(const ValueKey('apple-touch-normal')))
                .selected,
            isTrue);
        expect(find.text('The lightest touch moves the selection.'),
            findsOneWidget);
        await tester
            .ensureVisible(find.byKey(const ValueKey('apple-touch-low')));
        await tester.tap(find.byKey(const ValueKey('apple-touch-low')));
        await tester.pump();
        expect(storage.getAppleTvTouch(), 'low');
        expect(
            tester
                .widget<ChoiceChip>(
                    find.byKey(const ValueKey('apple-touch-low')))
                .selected,
            isTrue);
        await _tap(tester, 'Next');
        await _tap(tester, 'Skip devices');
        expect(host.calls, ['next', 'skip']);
      });
    }
  });
}
