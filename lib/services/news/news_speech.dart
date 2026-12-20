// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../vesper_ai/voice_input.dart';

/// News "Read it" (Kal-el23, Discord; owner 2026-12-16): a story read aloud
/// by the device's own text-to-speech (VoiceInput: Android's TextToSpeech,
/// AVSpeechSynthesizer on iPhone / Apple TV). One story at a time; it stops
/// on Stop, on leaving the page (or a page / player opening over it,
/// [NewsReadButton]), when the app leaves the screen and on a new Read it.
///
/// Android's TextToSpeech refuses text over getMaxSpeechInputLength (~4000
/// characters): the text goes as parts cut at sentence ends ([split]), queued
/// natively; Apple takes it whole. Send log `NewsSpeech:` lines, never the
/// story's words.
class NewsSpeech {
  NewsSpeech._();

  static final instance = NewsSpeech._();

  /// Under Android's limit (4000 on every engine seen), with room.
  static const maxPart = 3500;

  /// The key of the story being read now, or null.
  final ValueNotifier<String?> reading = ValueNotifier(null);

  int _id = 0;
  AppLifecycleListener? _lifecycle;

  /// Where the device can read aloud.
  static bool get available => VoiceInput.speaks;

  /// [text] in parts of at most [max] characters, cut after a sentence end
  /// (., !, ?, …, a line break), else a word, else hard; trimmed, never empty.
  @visibleForTesting
  static List<String> split(String text, {int max = maxPart}) {
    final parts = <String>[];
    var rest = text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    while (rest.isNotEmpty) {
      if (rest.length <= max) {
        parts.add(rest);
        break;
      }
      final window = rest.substring(0, max);
      var cut = -1;
      for (final m in RegExp(r'[.!?…]["»”’)\]]*\s|\n').allMatches(window)) {
        cut = m.end;
      }
      if (cut < max ~/ 3) {
        final space = window.lastIndexOf(' ');
        cut = space > max ~/ 3 ? space + 1 : max;
      }
      final part = rest.substring(0, cut).trim();
      if (part.isNotEmpty) parts.add(part);
      rest = rest.substring(cut).trim();
    }
    return parts;
  }

  /// The voice's language: the story's outlet's ([outletLang]), else its
  /// country's ([countryLang]); the app's own locale when it's that language
  /// ("fr" -> the app's "fr-CA"), else that two-letter code; nothing known =
  /// the app's ([VoiceInput.language]).
  static String languageFor(String? outletLang, String? countryLang) {
    final app = VoiceInput.language;
    String? pick(String? l) =>
        l == null || l.trim().isEmpty ? null : l.trim().toLowerCase();
    final lang = pick(outletLang) ?? pick(countryLang);
    if (lang == null) return app;
    final two = lang.split(RegExp('[-_]')).first;
    return app.toLowerCase().startsWith(two) ? app : lang;
  }

  /// Reads [text] aloud for story [key] (a running one stops first).
  Future<void> start(String key, String text, {required String lang}) async {
    if (!available) return;
    if (reading.value != null) await stop('a new Read it');
    final parts = split(text);
    if (parts.isEmpty) return;
    final id = ++_id;
    _attach();
    reading.value = key;
    debugPrint('NewsSpeech: start chars=${text.length} lang=$lang '
        'parts=${parts.length}');
    final ok = await VoiceInput.instance.speakNews(parts, lang: lang, id: id);
    if (!ok && _id == id) {
      reading.value = null;
      debugPrint('NewsSpeech: stopped (the device refused)');
    }
  }

  /// Stops what is being read ([why] for the Send log).
  Future<void> stop(String why) async {
    if (reading.value == null) return;
    _id++;
    reading.value = null;
    debugPrint('NewsSpeech: stopped ($why)');
    await VoiceInput.instance.stopSpeaking();
  }

  void _attach() {
    if (_lifecycle != null) return;
    VoiceInput.instance.onSpeech = _onSpeech;
    _lifecycle =
        AppLifecycleListener(onHide: () => unawaited(stop('app left')));
  }

  /// Native: `finished news <id>` / `cancelled news <id>`.
  void _onSpeech(Object? event) {
    final m = RegExp(r'^(finished|cancelled) news (\d+)')
        .firstMatch('${event ?? ''}');
    if (m == null || int.parse(m[2]!) != _id || reading.value == null) return;
    reading.value = null;
    debugPrint(m[1] == 'finished'
        ? 'NewsSpeech: done'
        : 'NewsSpeech: stopped (cut by the device)');
  }

  @visibleForTesting
  void debugSpeech(Object? event) => _onSpeech(event);

  @visibleForTesting
  int get debugId => _id;
}
