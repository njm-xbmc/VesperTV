// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';

/// Vesper Remote on the web (owner, 2026-12-15: "no app needed"): the page
/// the TV serves on its Play on TV port ([PlayOnTvReceiver.webFile]) to the
/// phone that scanned its QR code. One file, assets/remote/remote.html (its
/// script is tested with node: test/web_remote.test.mjs), in the TV's
/// language: [strings] go in translated, the page shows English for the
/// rest.
class WebRemotePage {
  WebRemotePage._();

  /// Every English text the page shows (its `t('…')`, and the tab labels
  /// the TV sends). test/vesper_remote_web_test.dart checks the page uses
  /// no other and that each has its translations.
  static const strings = [
    'Add this page to your Home screen to keep the remote one tap away.',
    'Back',
    "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.",
    'Catch-up',
    'Connecting to {tv}…',
    'Downloads',
    'Fast forward',
    'Guide',
    'Home',
    'Info',
    'Media Hub',
    'Multiview',
    'Mute',
    'Muted',
    'Box volume',
    'Touch pad',
    'D-pad',
    'Swipe to move, tap for OK',
    'VesperTV volume',
    'News',
    'Volume down',
    'Volume up',
    'Nothing is playing on the TV',
    'On Demand',
    'Options',
    'Pick a profile on {tv} first',
    'Play / Pause',
    'Press to TV',
    'Recall',
    'Recordings',
    'Reconnecting...',
    'Rewind',
    'Round trip',
    'Scan the QR code on your TV: Settings > Backup & devices > Vesper Remote.',
    'Search',
    'Sections',
    'Send',
    'Settings',
    'Sound on',
    'This TV no longer knows this phone. Scan the QR code on the TV again.',
    'This is another TV. Scan the QR code on the TV you want to use.',
    'Turn on Play on TV on {tv}',
    'Type for the TV',
    '{tv} is asking about another phone. Try again.',
  ];

  /// Every English text the setup page shows (assets/remote/setup.html:
  /// its `t('…')` and the step names). test/phone_setup_test.dart checks
  /// the page uses no other and that each has its translations.
  static const setupStrings = [
    'A PIN for the TV (4 digits): it keeps the kids profile closed',
    'A child watches too: add a kids profile',
    'Add the playlist',
    'Add your playlist',
    'Advanced',
    'All set!',
    'Back',
    'Basic',
    'Basic or Advanced',
    "Can't reach the TV. Is VesperTV open on it? If its address changed, scan its QR code again.",
    'Checking with your provider…',
    'Colour',
    'Compact',
    'Connecting to {tv}…',
    'Done with groups',
    'EPG (XMLTV) URL (optional)',
    'Each choice shows on the TV at once.',
    'Enjoy VesperTV. Everything is in Settings on the TV.',
    'Finish',
    'Finish closes the setup on the TV. Everything stays in Settings there.',
    'Groups',
    'Hide the groups you never watch: a shorter guide, faster on small boxes. Nothing is deleted.',
    'How big should things be?',
    'How do you want to use VesperTV?',
    'It opens in a new tab. Come back to this one when you are done.',
    'Language',
    'Large',
    'Left column',
    'Look',
    'M3U playlist URL',
    'Next',
    'Normal',
    'Open on',
    'Open the groups page',
    'Password',
    'Pick a profile on {tv} first',
    'Playlist',
    'Playlist name',
    'Profile',
    'Reconnecting...',
    'Scan the QR code on the TV: its setup walkthrough > Set up through my phone.',
    'Server',
    'Skip for now',
    'The TV and this page change at once.',
    'The TV did not answer. Try again.',
    "The TV's PIN",
    'The Universal Media Player',
    "The child's name",
    'The leagues you follow: live scores and the channel for each game.',
    'The setup is closed on {tv}. Pick Set up through my phone on its first setup page to go on.',
    'This is another TV. Scan the QR code on the TV you want to use.',
    'Top pill',
    'Top pill, slides away',
    'Turn on Play on TV on {tv}',
    'Username',
    'What VesperTV shows when it starts.',
    'What the kids profile can watch is picked on the TV: Settings > Profiles.',
    'What your provider gave you: an Xtream Codes login or an M3U link. VesperTV comes with no channels.',
    'Where do you want the tabs?',
    'You already have {n} playlists.',
    "You're all set",
    'Your name',
    'Your typical basic IPTV player',
    '{tv} is asking about another phone. Try again.',
  ];

  static String? _html;
  static String? _setupHtml;
  static Uint8List? _icon;

  /// [path]'s file, or null ([PlayOnTvReceiver.webFile]).
  static Future<({List<int> bytes, ContentType type})?> file(
      String path) async {
    switch (path) {
      case '/remote' || '/remote/':
        _html ??= await rootBundle.loadString('assets/remote/remote.html');
        return (bytes: utf8.encode(pageIn(_html!, tr)), type: ContentType.html);
      case '/setup' || '/setup/':
        _html ??= await rootBundle.loadString('assets/remote/remote.html');
        _setupHtml ??= await rootBundle.loadString('assets/remote/setup.html');
        return (
          bytes:
              utf8.encode(setupPageIn(_setupHtml!, _html!, tr, L10n.setting)),
          type: ContentType.html
        );
      case '/remote/manifest.json':
        return (
          bytes: utf8.encode(manifest),
          type: ContentType('application', 'manifest+json', charset: 'utf-8')
        );
      case '/remote/icon.png':
        _icon ??= (await rootBundle.load('assets/remote/icon.png'))
            .buffer
            .asUint8List();
        return (bytes: _icon!, type: ContentType('image', 'png'));
    }
    return null;
  }

  /// [html] with [translate]'s words for [strings] in its STRINGS (only the
  /// ones that differ from English). `<` is written as `\u003c` so no text
  /// can close the script.
  @visibleForTesting
  static String pageIn(String html, String Function(String) translate) {
    final words = <String, String>{
      for (final en in strings)
        if (translate(en) case final local when local != en) en: local,
    };
    final json = jsonEncode(words).replaceAll('<', r'\u003c');
    return html.replaceFirst('/*VTV_STRINGS*/{}', json);
  }

  /// The setup page: [setup] with the web remote's crypto and TV link
  /// (remote.html between VTV_CORE_START and VTV_CORE_END: one copy of
  /// it), [translate]'s words for [setupStrings] and the TV's language
  /// [lang] (the page reloads when the TV's changes).
  @visibleForTesting
  static String setupPageIn(String setup, String remote,
      String Function(String) translate, String lang) {
    final from = remote.indexOf('// VTV_CORE_START');
    final to = remote.indexOf('// VTV_CORE_END');
    final core = from < 0 || to < from ? '' : remote.substring(from, to);
    final words = <String, String>{
      for (final en in setupStrings)
        if (translate(en) case final local when local != en) en: local,
    };
    final json = jsonEncode(words).replaceAll('<', r'\u003c');
    return setup
        .replaceFirst('/*VTV_STRINGS*/{}', json)
        .replaceFirst(
            "/*VTV_LANG*/'en'", jsonEncode(lang).replaceAll('<', r'\u003c'))
        .replaceFirst('/*VTV_CORE*/', core);
  }

  /// Add to Home Screen: no start_url, so the phone keeps the address it
  /// opened, the key after the '#' included (an iPhone's Home screen copy
  /// has its own storage: the address is how it knows the key).
  static const manifest = '{"name":"Vesper Remote","short_name":"Remote",'
      '"display":"standalone","background_color":"#0b0d10",'
      '"theme_color":"#0b0d10","icons":[{"src":"/remote/icon.png",'
      '"sizes":"192x192","type":"image/png"}]}';
}
