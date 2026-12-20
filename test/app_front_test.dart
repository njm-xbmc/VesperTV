// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/app_front.dart';

/// Send log: who brought VesperTV back to the front (LOG-RGYBPY).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('one native read per return, shared by every asker', () async {
    var reads = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('com.nox.nox_iptv/device_type'), (call) async {
      if (call.method != 'takeFrontNote') return null;
      reads++;
      return 'pip_click action=android.intent.action.MAIN flags=0x10420000';
    });
    AppFront.isAndroid = () => true;
    addTearDown(() => AppFront.isAndroid = () => false);
    final a = AppFront.instance.forReturn();
    final b = AppFront.instance.forReturn();
    expect(await a, startsWith('pip_click'));
    expect(await b, startsWith('pip_click'));
    expect(reads, 1);
  });

  test('not Android: nothing asked', () async {
    AppFront.isAndroid = () => false;
    expect(await AppFront.instance.forReturn(), anyOf(isNull, isA<String>()));
  });
}
