// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:xml/xml_events.dart';

import '../models/epg_program.dart';
import '../utils/constants.dart';
import 'epg_channel_info.dart';
import 'epg_database.dart';
import 'epg_service.dart' show normalizeEpgId;

/// The XMLTV guide reader of `EpgService`, on its own so it can run on a
/// background isolate ([parseXmltvInIsolate]): reading a guide is pure Dart
/// (UTF-8, XML events, dates) and on the UI isolate it held the TV's
/// frames while a guide updated (owner, 2026-11-30: ~154,000 programmes,
/// 5.5 min on the Homatics, while he browsed). The download and the
/// database writes stay with the app: chunks go in, row batches come out,
/// each batch written before the reader goes on.

/// What one guide's reading needs; sent to the reading isolate.
class XmltvParseSetup {
  XmltvParseSetup({
    this.knownChannelIds,
    this.skipChannelIds,
    required this.sourceUrl,
    required this.now,
    this.catchupDays = const {},
    required this.noTitle,
    this.yieldEvery = 500,
    this.shiftMinutes = 0,
  });

  /// Settings > TV guide (EPG) > Guide times: minutes added to every
  /// programme of this guide (a provider whose times are off).
  final int shiftMinutes;

  /// Only these (normalized) guide ids are stored; null = all.
  final Set<String>? knownChannelIds;

  /// Filled by an earlier guide of the same update: left out.
  final Set<String>? skipChannelIds;

  /// The guide's link (relative logo addresses).
  final String sourceUrl;
  final DateTime now;

  /// Normalized id -> days of past programmes kept (catch-up channels).
  final Map<String, int> catchupDays;

  /// A programme without a title (the viewer's language).
  final String noTitle;

  /// A short pause every this many XML events, so a frame can run (UI
  /// isolate); 0 = never (background isolate).
  final int yieldEvery;

  /// Oldest programme end kept for [normalizedId] (ms since epoch).
  int minStopMsFor(String normalizedId) {
    final days = catchupDays[normalizedId];
    return now
        .subtract(
            days == null ? AppConstants.epgPastRetention : Duration(days: days))
        .millisecondsSinceEpoch;
  }
}

typedef XmltvParseResult = ({
  int stored,
  Map<String, String> channelNames,
  Map<String, EpgChannelInfo> channels,
  Map<String, EpgProgram> nowPlaying,
  Set<String> filled,
  // The guide reached its closing tag (`</tv>`). A download that ends
  // early but cleanly (a provider's xmltv.php stopped mid-way) reads
  // without an error: without this the update took the missing channels
  // for dropped and deleted their programmes (owner's Homatics,
  // 2026-12-10: 1,290 of ~4,580 channels came back, TVA / Noovo / 4K empty).
  bool complete
});

/// Longest programme picture address kept (anything longer is dropped).
const _maxImageUrl = 1000;

/// A programme's picture address as stored: web links only (http / https),
/// at most [_maxImageUrl] characters; null otherwise.
String? programmeImageUrl(String raw) {
  final url = raw.trim();
  if (url.isEmpty || url.length > _maxImageUrl) return null;
  final lower = url.toLowerCase();
  if (!lower.startsWith('https://') && !lower.startsWith('http://')) {
    return null;
  }
  return url;
}

/// Parses XMLTV timestamps such as `20240101120000 +0000`.
DateTime parseXmltvTime(String raw) {
  final cleaned = raw.trim();
  final datePart = cleaned.substring(0, 14);
  final year = int.parse(datePart.substring(0, 4));
  final month = int.parse(datePart.substring(4, 6));
  final day = int.parse(datePart.substring(6, 8));
  final hour = int.parse(datePart.substring(8, 10));
  final minute = int.parse(datePart.substring(10, 12));
  final second = int.parse(datePart.substring(12, 14));

  var offsetHours = 0;
  var offsetMinutes = 0;
  if (cleaned.length > 15) {
    final offsetPart = cleaned.substring(15).trim();
    final sign = offsetPart.startsWith('-') ? -1 : 1;
    final digits = offsetPart.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length >= 4) {
      offsetHours = sign * int.parse(digits.substring(0, 2));
      offsetMinutes = sign * int.parse(digits.substring(2, 4));
    }
  }

  return DateTime.utc(year, month, day, hour, minute, second)
      .subtract(Duration(hours: offsetHours, minutes: offsetMinutes))
      .toLocal();
}

/// Parses XMLTV as a stream of events rather than building a full DOM —
/// full program guides (many channels x many days) are routinely well
/// over 100MB of XML, and loading that into one String plus a full
/// [XmlDocument] tree is exactly the kind of allocation that triggers an
/// OutOfMemoryError on a phone's capped per-app heap.
///
/// Programmes are handed to [onRows] in batches as they're parsed, never
/// accumulated — only those inside the stored window
/// ([AppConstants.epgPastRetention]/[AppConstants.epgFutureWindow]) and,
/// when [knownChannelIds] is non-null, only for channels in it (a shared
/// multi-provider source routinely covers far more channels than any
/// one playlist actually has).
Future<XmltvParseResult> parseXmltv(
  Stream<List<int>> byteStream,
  XmltvParseSetup setup, {
  required Future<void> Function(List<EpgRow> rows) onRows,
}) async {
  final knownChannelIds = setup.knownChannelIds;
  final skipChannelIds = setup.skipChannelIds;
  final sourceUrl = setup.sourceUrl;
  const batchSize = 1000;
  var pending = <EpgRow>[];
  var stored = 0;
  // Every <channel id>'s first <display-name> — never filtered by
  // [knownChannelIds]: see `EpgService._channelCatalog`'s doc comment for
  // why the *whole* feed's directory matters here, not just whatever one
  // playlist already owns.
  final channelNames = <String, String>{};
  final channels = <String, EpgChannelInfo>{};
  // Every <channel id>'s own currently-airing programme, same
  // unfiltered-by-design reasoning as [channelNames] — "Assign EPG
  // channel" needs to show what's actually on right now for each
  // *candidate* id, most of which aren't in [knownChannelIds] at all
  // (that's the whole point of searching for one). Bounded the same
  // way [channelNames] is (one entry per channel, not per programme),
  // so keeping it unfiltered costs nothing worth guarding against.
  final nowPlaying = <String, EpgProgram>{};
  // Channels this guide stored a programme for ([skipChannelIds]).
  final filled = <String>{};
  final now = setup.now;
  final minStopMs =
      now.subtract(AppConstants.epgPastRetention).millisecondsSinceEpoch;
  final catchupDays = setup.catchupDays;
  final maxStartMs =
      now.add(AppConstants.epgFutureWindow).millisecondsSinceEpoch;
  final shift = Duration(minutes: setup.shiftMinutes);

  String? channelId;
  String? startRaw;
  String? stopRaw;
  // 'title'/'desc' while inside a <programme>, or 'display-name' while
  // inside a <channel> — safe to share one flag either way since XMLTV
  // never nests one inside the other.
  String? currentTextTag;
  String? title;
  String? desc;
  // The programme's own picture ([programmeImageUrl]): an XMLTV 1.1
  // <image type="backdrop|still"> first (16:9, the slots' shape), then its
  // <icon src> (Teamarr's game posters), then any other <image> (a poster).
  String? imageWide;
  String? icon;
  String? imageOther;
  String? imageType;
  String? imageText;
  String? catalogChannelId;
  String? catalogDisplayName;
  String? catalogLogo;
  final parents = <String>[];
  // The root element ended (or was `<tv/>`) and nothing started after it:
  // the guide was read whole. By the root's own end tag, not by depth: the
  // event reader doesn't check nesting, so a stray end tag would empty
  // [parents] early.
  var complete = false;
  String? root;

  void finalizeProgramme() {
    if (channelId == null || startRaw == null || stopRaw == null) return;
    try {
      final start = parseXmltvTime(startRaw).add(shift);
      final stop = parseXmltvTime(stopRaw).add(shift);
      final cleanTitle =
          title?.trim().isNotEmpty == true ? title!.trim() : setup.noTitle;
      final cleanDesc =
          (desc?.trim().isNotEmpty ?? false) ? desc!.trim() : null;
      if (!now.isBefore(start) && now.isBefore(stop)) {
        nowPlaying[channelId] = EpgProgram(
          channelId: channelId,
          title: cleanTitle,
          description: cleanDesc,
          start: start,
          stop: stop,
        );
      }
      if (knownChannelIds != null && !knownChannelIds.contains(channelId)) {
        return;
      }
      // An earlier (higher-priority) guide already fills this channel.
      if (skipChannelIds != null && skipChannelIds.contains(channelId)) {
        return;
      }
      final startMs = start.millisecondsSinceEpoch;
      final stopMs = stop.millisecondsSinceEpoch;
      if (startMs >= maxStartMs) return;
      if (stopMs <= minStopMs &&
          (catchupDays[channelId] == null ||
              stopMs <= setup.minStopMsFor(channelId))) {
        return;
      }
      filled.add(channelId);
      pending.add((
        channelId: channelId,
        startMs: startMs,
        stopMs: stopMs,
        title: cleanTitle,
        description: cleanDesc,
        image: imageWide ?? icon ?? imageOther,
      ));
    } catch (_) {
      // Unparseable timestamp — skip this one programme, keep going.
    }
  }

  Future<void> flush() async {
    if (pending.isEmpty) return;
    final rows = pending;
    pending = <EpgRow>[];
    stored += rows.length;
    await onRows(rows);
  }

  final events = byteStream
      .transform(const Utf8Decoder(allowMalformed: true))
      .toXmlEvents()
      .normalizeEvents()
      .flatten();

  // A full-catalog EPG can be hundreds of thousands of XML events. Stream
  // delivery yields between them at the microtask level, but that's not
  // the same as yielding to the Flutter engine's frame scheduler — on
  // weak hardware, long enough runs of back-to-back microtask work can
  // still stall UI responsiveness badly enough to look frozen. Force a
  // real yield periodically so a frame always gets a chance to run.
  // On a background isolate ([parseXmltvInIsolate]) nothing waits for a
  // frame: no yields there ([XmltvParseSetup.yieldEvery] 0).
  var eventsSinceYield = 0;
  final yieldEvery = setup.yieldEvery;
  await for (final event in events) {
    if (yieldEvery > 0 && ++eventsSinceYield >= yieldEvery) {
      eventsSinceYield = 0;
      await Future<void>.delayed(Duration.zero);
    }
    if (event is XmlStartElementEvent) {
      final parent = parents.lastOrNull;
      if (root == null) {
        root = event.name;
        complete = event.isSelfClosing;
      } else {
        complete = false;
      }
      if (!event.isSelfClosing) parents.add(event.name);
      if (event.name == 'programme') {
        channelId = null;
        startRaw = null;
        stopRaw = null;
        title = null;
        desc = null;
        imageWide = null;
        icon = null;
        imageOther = null;
        currentTextTag = null;
        for (final attr in event.attributes) {
          switch (attr.name) {
            case 'channel':
              channelId = normalizeEpgId(attr.value);
            case 'start':
              startRaw = attr.value;
            case 'stop':
              stopRaw = attr.value;
          }
        }
        // A self-closing <programme/> has no title/desc children and no
        // matching end event, so it must be recorded right here.
        if (event.isSelfClosing) finalizeProgramme();
      } else if (event.name == 'channel') {
        catalogChannelId = null;
        catalogDisplayName = null;
        catalogLogo = null;
        currentTextTag = null;
        for (final attr in event.attributes) {
          if (attr.name == 'id') {
            catalogChannelId = normalizeEpgId(attr.value);
          }
        }
      } else if (event.name == 'icon' && parent == 'programme') {
        for (final attr in event.attributes) {
          if (attr.name == 'src') icon ??= programmeImageUrl(attr.value);
        }
      } else if (event.name == 'image' &&
          parent == 'programme' &&
          !event.isSelfClosing) {
        imageType = null;
        imageText = '';
        currentTextTag = 'image';
        for (final attr in event.attributes) {
          if (attr.name == 'type') imageType = attr.value.trim().toLowerCase();
        }
      } else if (event.name == 'icon' && parent == 'channel') {
        for (final attr in event.attributes) {
          if (attr.name == 'src' && catalogLogo == null) {
            catalogLogo = epgLogoUrl(attr.value, sourceUrl: sourceUrl);
          }
        }
      } else if ((event.name == 'title' ||
              event.name == 'desc' ||
              event.name == 'display-name') &&
          !event.isSelfClosing) {
        // Self-closing versions of these carry no text — leave
        // currentTextTag unset so we don't wait on an end event that
        // will never arrive for them.
        currentTextTag = event.name;
      }
    } else if (event is XmlTextEvent) {
      if (currentTextTag == 'title') {
        title = (title ?? '') + event.value;
      } else if (currentTextTag == 'desc') {
        desc = (desc ?? '') + event.value;
      } else if (currentTextTag == 'image') {
        final text = imageText;
        if (text != null && text.length < _maxImageUrl) {
          imageText = text + event.value;
        }
      } else if (currentTextTag == 'display-name' &&
          catalogDisplayName == null) {
        // First <display-name> only — a channel can list several
        // (language variants, abbreviations); the first is XMLTV's own
        // convention for "the" name.
        catalogDisplayName = event.value;
      }
    } else if (event is XmlEndElementEvent) {
      if (event.name == 'title' || event.name == 'desc') {
        currentTextTag = null;
      } else if (event.name == 'image' && currentTextTag == 'image') {
        currentTextTag = null;
        final url = programmeImageUrl(imageText ?? '');
        if (url != null) {
          if (imageType == 'backdrop' || imageType == 'still') {
            imageWide ??= url;
          } else {
            imageOther ??= url;
          }
        }
        imageText = null;
      } else if (event.name == 'display-name') {
        currentTextTag = null;
      } else if (event.name == 'programme') {
        finalizeProgramme();
      } else if (event.name == 'channel') {
        final id = catalogChannelId;
        if (id != null) {
          channels.putIfAbsent(
              id,
              () => EpgChannelInfo(
                  id,
                  catalogDisplayName?.trim().isNotEmpty == true
                      ? catalogDisplayName!.trim()
                      : id,
                  catalogLogo));
        }
        if (id != null && catalogDisplayName != null) {
          channelNames.putIfAbsent(id, () => catalogDisplayName!.trim());
        }
      }
      if (event.name == root) complete = true;
      if (parents.isNotEmpty) parents.removeLast();
    }
    if (pending.length >= batchSize) await flush();
  }
  await flush();

  return (
    stored: stored,
    channelNames: channelNames,
    channels: channels,
    nowPlaying: nowPlaying,
    filled: filled,
    complete: complete
  );
}

/// [parseXmltv] on a background isolate. [byteStream] is read here (the
/// download, its stall guard) and handed over chunk by chunk as the reader
/// asks; each batch of rows comes back to [onRows] (the database), and the
/// reader waits for it before going on, so it never runs far ahead of the
/// writes. An error on either side ends both.
Future<XmltvParseResult> parseXmltvInIsolate(
  Stream<List<int>> byteStream,
  XmltvParseSetup setup, {
  required Future<void> Function(List<EpgRow> rows) onRows,
}) async {
  final fromReader = ReceivePort('xmltv-reader');
  final input = StreamIterator(byteStream);
  Isolate? reader;
  try {
    reader = await Isolate.spawn(
        _readerMain, (fromReader.sendPort, setup.withoutYields()),
        onExit: fromReader.sendPort,
        onError: fromReader.sendPort,
        debugName: 'xmltv-reader');
    SendPort? toReader;
    await for (final message in fromReader) {
      switch (message) {
        case SendPort port:
          toReader = port;
        case 'more':
          final has = await input.moveNext();
          final chunk = has ? input.current : null;
          toReader!.send((
            'chunk',
            chunk == null
                ? null
                : TransferableTypedData.fromList(
                    [chunk is Uint8List ? chunk : Uint8List.fromList(chunk)])
          ));
        case ('rows', final List<EpgRow> rows):
          await onRows(rows);
          toReader!.send('ack');
        case ('done', final XmltvParseResult result):
          return result;
        case ('error', final String text):
          throw XmltvReadError(text);
        case [final Object? error, final Object? _]:
          throw XmltvReadError('$error');
        case null:
          throw XmltvReadError('the guide reader stopped');
      }
    }
    throw XmltvReadError('the guide reader stopped');
  } finally {
    reader?.kill(priority: Isolate.immediate);
    fromReader.close();
    unawaited(input.cancel().catchError((Object _) {}));
  }
}

/// The guide could not be read (bad XML, a reader that stopped).
class XmltvReadError implements Exception {
  XmltvReadError(this.message);
  final String message;
  @override
  String toString() => 'Guide not readable: $message';
}

extension on XmltvParseSetup {
  XmltvParseSetup withoutYields() => XmltvParseSetup(
      knownChannelIds: knownChannelIds,
      skipChannelIds: skipChannelIds,
      sourceUrl: sourceUrl,
      now: now,
      catchupDays: catchupDays,
      noTitle: noTitle,
      yieldEvery: 0,
      shiftMinutes: shiftMinutes);
}

Future<void> _readerMain((SendPort, XmltvParseSetup) start) async {
  final (out, setup) = start;
  final inbox = ReceivePort('xmltv-reader-inbox');
  out.send(inbox.sendPort);
  // The input and the writes are asked for separately: the byte reader
  // can be asking for its next chunk while a batch waits to be written.
  Completer<TransferableTypedData?>? chunkWaiter;
  Completer<void>? ackWaiter;
  inbox.listen((message) {
    switch (message) {
      case ('chunk', final TransferableTypedData? data):
        final w = chunkWaiter;
        chunkWaiter = null;
        w?.complete(data);
      case 'ack':
        final w = ackWaiter;
        ackWaiter = null;
        w?.complete();
    }
  });
  Stream<List<int>> bytes() async* {
    while (true) {
      final waiter = chunkWaiter = Completer<TransferableTypedData?>();
      out.send('more');
      final data = await waiter.future;
      if (data == null) return;
      yield data.materialize().asUint8List();
    }
  }

  try {
    final result = await parseXmltv(bytes(), setup, onRows: (rows) {
      final waiter = ackWaiter = Completer<void>();
      out.send(('rows', rows));
      return waiter.future;
    });
    out.send(('done', result));
  } catch (e) {
    out.send(('error', '$e'));
  } finally {
    inbox.close();
  }
}
