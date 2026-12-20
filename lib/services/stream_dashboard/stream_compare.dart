// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:math';

import '../../utils/channel_name_matching.dart';

/// The dashboard's Compare tab (owner, 2026-12-19: "when switching sources
/// (same channel different sources) keeping some data from the previous one
/// on a separate tab to compare them"). Per player: the last [maxChannels]
/// channels, each with up to [maxSources] sources played on it in this
/// dashboard session, in memory only.
///
/// One channel = the same name once quality tags are left out
/// ([channelCopyKey]); a region tag on one side only still matches
/// (`UK: BBC News FHD` and `BBC News HD`), two different region tags don't
/// (`US: ESPN` / `CA: ESPN` air different things).
class StreamCompare {
  StreamCompare({this.maxChannels = 3, this.maxSources = 10});

  final int maxChannels;
  final int maxSources;

  /// Newest last.
  final List<CompareChannel> _channels = [];

  List<CompareChannel> get channels => List.unmodifiable(_channels);

  /// The source a second belongs to: found or added (and its channel moved
  /// to the end, the oldest channel dropped past [maxChannels]).
  SourceSummary sourceFor({
    required String channelName,
    required String sourceKey,
    required String label,
    String? playlist,
    String? group,
    String? picked,
    required int atMs,
  }) {
    final key = CopyKey.of(channelName);
    var ch = _channels.where((c) => c.key.matches(key)).lastOrNull;
    if (ch == null) {
      ch = CompareChannel._(key, channelName);
      _channels.add(ch);
      while (_channels.length > maxChannels) {
        _channels.removeAt(0);
      }
    } else if (!identical(_channels.last, ch)) {
      _channels
        ..remove(ch)
        ..add(ch);
    }
    ch.name = channelName;
    var s = ch._sources[sourceKey];
    if (s == null) {
      s = SourceSummary._(label, playlist, atMs, ++ch._played);
      ch._sources[sourceKey] = s;
      if (ch._sources.length > maxSources) {
        // The one heard from longest ago goes (never the new one).
        final oldest = ch._sources.entries
            .where((e) => e.key != sourceKey)
            .reduce((a, b) => a.value.lastMs <= b.value.lastMs ? a : b);
        ch._sources.remove(oldest.key);
      }
    }
    s.label = label;
    if (group != null && group.trim().isNotEmpty) s.group = group.trim();
    if (picked != null) s.picked = picked;
    return s;
  }

  void clear() => _channels.clear();

  /// For the page: newest channel first, sources by average bitrate.
  List<Map<String, Object?>> toJson({SourceSummary? playing}) => [
        for (final c in _channels.reversed)
          {
            'channel': c.name,
            'sources': [
              for (final s in c.sourcesByBitrate)
                s.toJson(identical(s, playing))
            ],
          }
      ];
}

class CompareChannel {
  CompareChannel._(this.key, this.name);
  final CopyKey key;
  String name;
  final Map<String, SourceSummary> _sources = {};

  /// Sources added so far (each one's "copy n", in the order played).
  int _played = 0;

  List<SourceSummary> get sources => _sources.values.toList();

  /// Highest average bitrate first; a source without one yet last.
  List<SourceSummary> get sourcesByBitrate => sources
    ..sort((a, b) => (b.bitrateAvg ?? -1).compareTo(a.bitrateAvg ?? -1));
}

/// [StreamCompare]'s "same channel": [channelCopyKey] split into its region
/// tag and its words.
class CopyKey {
  const CopyKey(this.tag, this.words);
  final String tag;
  final String words;

  static CopyKey of(String name) {
    final k = channelCopyKey(name);
    final bar = k.indexOf('|');
    if (bar < 0) return CopyKey('', name.trim().toLowerCase());
    return CopyKey(k.substring(0, bar), k.substring(bar + 1));
  }

  bool matches(CopyKey o) =>
      words == o.words && (tag == o.tag || tag.isEmpty || o.tag.isEmpty);
}

/// One source's numbers while it played (only the seconds it played).
class SourceSummary {
  SourceSummary._(this.label, this.playlist, this.firstMs, this.copy)
      : lastMs = firstMs;

  /// What tells two copies of one name apart: the copy's group, its row in
  /// Stream sources when it was picked there ("Source 2 · FHD"), else its
  /// place in the order played ([copy]).
  String? group;
  String? picked;
  final int copy;

  /// The copy's name (+ the server's source name): never an address.
  String label;
  final String? playlist;
  final int firstMs;
  int lastMs;
  int playedMs = 0;

  double _brSum = 0;
  int _brCount = 0;
  double? bitrateMin, bitrateMax;
  double? get bitrateAvg => _brCount == 0 ? null : _brSum / _brCount;

  double _bppSum = 0;
  int _bppCount = 0;
  double? get bitsPerPixel => _bppCount == 0 ? null : _bppSum / _bppCount;

  double _deliveredBits = 0;
  double _neededBits = 0;

  /// All it downloaded / all its bitrate asked for, over the seconds both
  /// were known (not an average of bursty seconds).
  double? get delivery =>
      _neededBits <= 0 ? null : _deliveredBits / _neededBits;

  Map<String, Object?>? picture;
  String? audio;

  int rebuffers = 0, rebufferMs = 0, reconnects = 0, dropped = 0;
  int longestWaitMs = 0;
  int _waitRun = 0;

  /// One second of this source. Counters are the amounts since the second
  /// before (the player's own counters keep going over a server switch).
  void add({
    required int atMs,
    required int sinceMs,
    double? bitrate,
    double? download,
    double? bitsPerPixel,
    required int bytes,
    int rebuffersBy = 0,
    int rebufferMsBy = 0,
    int reconnectsBy = 0,
    int droppedBy = 0,
    Map<String, Object?>? picture,
    String? audio,
  }) {
    lastMs = atMs;
    // A gap (the dashboard was closed, the app in the background) isn't
    // playing time.
    final step = sinceMs <= 0 ? 1000 : min(sinceMs, 5000);
    playedMs += step;
    if (bitrate != null && bitrate > 0) {
      _brSum += bitrate;
      _brCount++;
      bitrateMin = bitrateMin == null ? bitrate : min(bitrateMin!, bitrate);
      bitrateMax = bitrateMax == null ? bitrate : max(bitrateMax!, bitrate);
      if (download != null) {
        _deliveredBits += download;
        _neededBits += bitrate;
      }
    }
    if (bitsPerPixel != null && bitsPerPixel > 0) {
      _bppSum += bitsPerPixel;
      _bppCount++;
    }
    if (bytes == 0) {
      _waitRun += step;
      longestWaitMs = max(longestWaitMs, _waitRun);
    } else {
      _waitRun = 0;
    }
    rebuffers += max(0, rebuffersBy);
    rebufferMs += max(0, rebufferMsBy);
    reconnects += max(0, reconnectsBy);
    dropped += max(0, droppedBy);
    if (picture != null && picture['size'] != null) this.picture = picture;
    if (audio != null) this.audio = audio;
  }

  Map<String, Object?> toJson(bool playing) => {
        'label': label,
        if (group != null) 'group': group,
        if (picked != null) 'picked': picked,
        'copy': copy,
        if (playlist != null) 'playlist': playlist,
        'playing': playing,
        'first': firstMs,
        'last': lastMs,
        'playedMs': playedMs,
        if (bitrateAvg != null) 'brAvg': bitrateAvg!.round(),
        if (bitrateMin != null) 'brMin': bitrateMin!.round(),
        if (bitrateMax != null) 'brMax': bitrateMax!.round(),
        if (bitsPerPixel != null)
          'bp': double.parse(bitsPerPixel!.toStringAsFixed(4)),
        if (delivery != null)
          'delivery': double.parse(delivery!.toStringAsFixed(3)),
        if (picture != null)
          'picture': {
            for (final k in const ['size', 'fps', 'codec', 'hdr'])
              if (picture![k] != null) k: picture![k],
          },
        if (audio != null) 'audio': audio,
        'rebuffers': rebuffers,
        'rebufferMs': rebufferMs,
        'reconnects': reconnects,
        'waitMs': longestWaitMs,
        'dropped': dropped,
      };
}
