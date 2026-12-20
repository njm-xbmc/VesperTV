// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

/// One page of the first-setup walkthrough (owner, 2026-12-11: "An actual
/// start up walkthrough"). Every team member's steps implement this; the
/// list and its order live in walkthrough_steps.dart.
///
/// The walkthrough's shared contract (every step implements it).
abstract class WalkthroughStep {
  const WalkthroughStep();

  /// Stable id, saved so a restart resumes here. Never rename.
  String get id;

  /// The section it belongs to: 'start', 'playlist', 'groups', 'guide',
  /// 'look', 'profile', 'home', 'sports', 'hub', 'music', 'devices',
  /// 'finish'. "Skip this part" skips
  /// every following step of the same section.
  String get section;

  /// False = left out on this device / in this state (platform gates, App
  /// Store builds, a choice made in an earlier step).
  bool available(BuildContext context, WalkthroughAnswers answers) => true;

  /// The page. Use [WalkthroughCard] for explainer / question pages; use
  /// [WalkthroughHost.openScreen] to send the viewer into an existing
  /// screen with a coach line on top.
  Widget build(BuildContext context, WalkthroughHost host);
}

/// What the walkthrough runs on: steps call these, never Navigator.pop the
/// walkthrough themselves.
abstract class WalkthroughHost {
  /// This step is done: the next available step.
  void next();

  /// The previous step (Back on a card page does this too).
  void back();

  /// Skip the rest of this step's section.
  void skipSection();

  /// End the walkthrough now (the viewer lands on the app as usual).
  void finish();

  /// Go to page [id], or the first one shown after it (setup through a
  /// phone: the remote takes over on the step the phone was on).
  void jumpTo(String id);

  /// Answers earlier steps saved (shared between sections).
  WalkthroughAnswers get answers;

  /// Push an existing screen with [coach] shown over it (a short line at
  /// the top that never takes focus: the D-pad stays on the screen).
  /// Completes when the viewer leaves that screen.
  Future<T?> openScreen<T>(Route<T> route, {required String coach});
}

/// Choices made in the walkthrough that later steps read. Kept with the
/// walkthrough's progress (device-only).
class WalkthroughAnswers {
  WalkthroughAnswers([Map<String, Object?>? values]) : _values = {...?values};

  final Map<String, Object?> _values;

  Object? operator [](String key) => _values[key];
  void operator []=(String key, Object? value) => _values[key] = value;
  Map<String, Object?> toJson() => Map.of(_values);

  /// Keys used across sections (add new ones here, in claude/walkthrough).
  /// 'setupProfile': bool, the viewer chose to set up a profile / home.
  /// 'startSection': String?, Open on's pick ('home', 'tv', 'sports', ...).
  static const setupProfile = 'setupProfile';
  static const startSection = 'startSection';
}

/// One button on a [WalkthroughCard].
class WalkthroughAction {
  const WalkthroughAction(this.label, this.onTap, {this.primary = false});
  final String label;
  final VoidCallback onTap;
  final bool primary;
}

/// The page look is `WalkthroughCard` (walkthrough_card.dart, owned by
/// claude/walkthrough):
///   WalkthroughCard({required String title, required String body,
///       Widget? picture, Widget? child,
///       required List<WalkthroughAction> actions})
/// `child` = extra content between the body and the buttons (a choice list,
/// a picker). A step branch keeps a plain stand-in at the same path with
/// the same constructor; the merge takes claude/walkthrough's.
