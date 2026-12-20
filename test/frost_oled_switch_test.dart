// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Frost and OLED black never show together: OLED black hid Frost (owner,
// 2026-12-15: Frost on, nothing changed). Frost on turns OLED black off and
// Frost off puts it back when it was on.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(StorageService, AppPreferences)> _prefs(
    Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final storage = StorageService();
  await storage.init();
  final prefs = AppPreferences(storage);
  await prefs.init();
  return (storage, prefs);
}

void main() {
  test('Frost on turns OLED black off, Frost off puts it back', () async {
    final (storage, prefs) = await _prefs({AppConstants.keyOledBlack: true});
    expect(prefs.oledBlack, isTrue);

    prefs.setFrostTheme(true);
    expect(prefs.frostTheme, isTrue);
    expect(prefs.oledBlack, isFalse);
    expect(storage.getOledBlack(), isFalse);

    prefs.setFrostTheme(false);
    expect(prefs.oledBlack, isTrue);
    expect(storage.getOledBlack(), isTrue);
    expect(storage.getOledBeforeFrost(), isFalse);
  });

  test('Frost off leaves OLED black off when it was off before', () async {
    final (storage, prefs) = await _prefs({});
    prefs.setFrostTheme(true);
    prefs.setFrostTheme(false);
    expect(prefs.oledBlack, isFalse);
    expect(storage.getOledBlack(), isFalse);
  });

  test('OLED black on while Frost is on turns Frost off', () async {
    final (storage, prefs) = await _prefs({});
    prefs.setFrostTheme(true);
    prefs.setOledBlack(true);
    expect(prefs.frostTheme, isFalse);
    expect(storage.getFrostTheme(), isFalse);
    expect(prefs.oledBlack, isTrue);
  });

  test('a later OLED choice wins over the memory', () async {
    final (storage, prefs) = await _prefs({AppConstants.keyOledBlack: true});
    prefs.setFrostTheme(true); // OLED off, remembered
    prefs.setOledBlack(false); // the viewer says off again: forget it
    prefs.setFrostTheme(false);
    expect(prefs.oledBlack, isFalse);
    expect(storage.getOledBeforeFrost(), isFalse);
  });
}
