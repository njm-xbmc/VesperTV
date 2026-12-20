// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:media_kit/media_kit.dart';

import '../../models/channel.dart';

/// The mpv full screen (DesktopPlayerScreen) as Vesper Remote's TV side sees
/// it on Apple TV and computers: what plays there, for the phone's now-on
/// card, mute and Recall. Registered with RemoteButtons as its player beside
/// RemotePlayerTarget.
abstract interface class RemoteMpvScreen {
  /// The channel / movie / episode playing (the live channel during its
  /// catch-up).
  Channel get remoteChannel;

  /// Its player (mpv or AetherEngine's, both behind media_kit's Player).
  Player get remotePlayer;

  bool get remoteInCatchup;

  /// The options row's Recall: the recent channels picker.
  void remoteRecall();
}
