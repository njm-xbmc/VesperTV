// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Shared by the walkthrough's step tests: a WalkthroughHost that records
// what a page asked for, and a pump that puts one page on a TV-sized or a
// phone-sized screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/walkthrough/walkthrough_step.dart';

/// Records next / back / skipSection / finish and the screens a step opens.
class FakeWalkthroughHost implements WalkthroughHost {
  FakeWalkthroughHost([Map<String, Object?>? answers])
      : answers = WalkthroughAnswers(answers);

  @override
  final WalkthroughAnswers answers;

  /// 'next', 'back', 'skipSection', 'finish' in the order they came.
  final List<String> calls = [];

  /// The routes [openScreen] got and their coach lines.
  final List<Route<dynamic>> opened = [];
  final List<String> coaches = [];

  /// Set to push opened screens for real (a test that drives the screen);
  /// null = [openScreen] completes at once with null.
  NavigatorState? navigator;

  @override
  void next() => calls.add('next');

  @override
  void back() => calls.add('back');

  @override
  void skipSection() => calls.add('skipSection');

  @override
  void jumpTo(String id) => calls.add('jumpTo $id');

  @override
  void finish() => calls.add('finish');

  @override
  Future<T?> openScreen<T>(Route<T> route, {required String coach}) async {
    opened.add(route);
    coaches.add(coach);
    final nav = navigator;
    if (nav == null) return null;
    return nav.push(route);
  }
}

/// The TV canvas and a phone.
const walkthroughTvSize = Size(960, 540);
const walkthroughPhoneSize = Size(360, 640);

/// Shows [step] alone on a [size] screen. [wrap] adds the providers the
/// step reads (AppPreferences, StorageService ...) around the app.
Future<void> pumpWalkthroughStep(
  WidgetTester tester,
  WalkthroughStep step,
  WalkthroughHost host, {
  Size size = walkthroughTvSize,
  Widget Function(Widget app)? wrap,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = MaterialApp(
    theme: ThemeData.dark(useMaterial3: true),
    home: Builder(builder: (context) => step.build(context, host)),
  );
  await tester.pumpWidget(wrap == null ? app : wrap(app));
  await tester.pumpAndSettle();
}

/// Taps the card button labelled [label] (a [WalkthroughCard] action).
Future<void> tapWalkthroughAction(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}
