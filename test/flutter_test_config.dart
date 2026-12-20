import 'dart:async';
import 'dart:io';

import 'package:nox_iptv/screens/settings/settings_menu_screen.dart';
import 'package:nox_iptv/services/guide_games.dart';
import 'package:nox_iptv/services/music/ytm_client.dart';
import 'package:nox_iptv/services/recording_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/widgets/wide_card_art.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Runs before every test file (Flutter's per-directory test config).
///
/// The suite was written on Windows hosts. Some packages pick their backend
/// from the *host* OS: flutter_cache_manager keeps its image index in sqflite
/// on Android/iOS/macOS but in a JSON file elsewhere. On a macOS host the
/// sqflite factory is not initialized in tests, so any widget showing a
/// network image threw `databaseFactory not initialized`. Give macOS the FFI
/// factory so it behaves like the Windows host the tests were tuned on.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Downloads run on Windows (DesktopRecorder) and Android, so a Windows
  // host would show Download buttons the screens' tests never had; the
  // downloader has its own tests.
  RecordingService.debugDownloadsSupported = false;
  // Empty settings = a new install's look (Dark / Gold, OLED black, no
  // column lines); the old tests expect the old defaults
  // (new_install_look_test has the new ones).
  StorageService.debugDecideNewLook = false;
  // Settings rows show without opening their section (the folds have their
  // own test: settings_folds_test.dart).
  debugFoldSettingsSections = false;
  // A Media Hub card widens once its backdrop has loaded; the test HTTP
  // client loads nothing, so every picture counts as loaded at once
  // (archive_wide_card_test.dart has the waiting cases).
  WideCardArt.debugLoad = (_) async => true;
  // A widget test's clock never lets an isolate answer: V-Musik's big
  // answers are read in place (ytm_client_isolate_test.dart has the isolate).
  YtmClient.isolateBytes = 1 << 30;
  // A guide programme's game (the game posters) is never looked up over the
  // network in widget tests: none found. game_poster_lookup_test.dart runs
  // the real matcher; the poster tests set the game themselves.
  GuideGames.debugFind = (_, __, ___) async => null;
  GuideGames.settle = Duration.zero;
  if (Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await testMain();
}
