import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/profile_keys.dart';
import 'package:nox_iptv/utils/constants.dart';

/// Profile-first sync, step 2: every setting saved per viewer profile is on
/// lib/services/profile_keys.dart's lists, so Main's bare keys can be told
/// apart from the household's and the device's. These tests read the source:
/// a new `_vk(...)` setting that isn't on the lists fails here.
void main() {
  final consts = <String, String>{
    for (final m in RegExp(r"static const String (\w+)\s*=\s*'([^']*)'")
        .allMatches(File('lib/utils/constants.dart').readAsStringSync()))
      m.group(1)!: m.group(2)!,
  };
  final storage = File('lib/services/storage_service.dart').readAsStringSync();
  final localConsts = <String, String>{
    for (final m
        in RegExp(r"static const (?:String )?(_?\w+)\s*=\s*'([^']*)'")
            .allMatches(storage))
      m.group(1)!: m.group(2)!,
  };

  /// The first argument of every call to [fn] in [text].
  List<String> firstArgs(String text, String fn) {
    final out = <String>[];
    for (final m in RegExp('\\b$fn\\(').allMatches(text)) {
      var depth = 0, j = m.end;
      while (j < text.length) {
        final c = text[j];
        if ('([{'.contains(c)) {
          depth++;
        } else if (')]}'.contains(c)) {
          if (depth == 0) break;
          depth--;
        } else if (c == ',' && depth == 0) {
          break;
        }
        j++;
      }
      out.add(text.substring(m.end, j).trim());
    }
    return out;
  }

  /// A key base an argument stands for: (exact, value), (prefix, value) or
  /// null when it is a variable (a helper passing its own argument on).
  (bool, String)? resolve(String expr) {
    final constant = RegExp(r'^AppConstants\.(\w+)$').firstMatch(expr);
    if (constant != null) return (true, consts[constant.group(1)!]!);
    final literal = RegExp(r"^'([^'$]*)'$").firstMatch(expr);
    if (literal != null) return (true, literal.group(1)!);
    if (localConsts.containsKey(expr)) return (true, localConsts[expr]!);
    final family =
        RegExp(r"^'\$\{AppConstants\.(\w+)\}(_?)\$").firstMatch(expr);
    if (family != null) {
      return (false, consts[family.group(1)!]! + family.group(2)!);
    }
    final named = RegExp(r"^'([^'$]+)\$").firstMatch(expr);
    if (named != null) return (false, named.group(1)!);
    return null;
  }

  bool covered((bool, String) base) => base.$1
      ? isProfileKeyBase(base.$2)
      : profileKeyPrefixes.contains(base.$2) ||
          profileKeyPrefixes.any(base.$2.startsWith);

  test('every _vk / _vkp setting is on the lists', () {
    final missing = <String>[];
    final variables = <String>[];
    for (final fn in ['_vk', '_vkp']) {
      for (final arg in firstArgs(storage, fn)) {
        // Media Hub's sections: their names are checked below.
        if (arg == "'vesper_archive_\$section'") continue;
        final base = resolve(arg);
        if (base == null) {
          variables.add(arg);
          continue;
        }
        final asBase = fn == '_vkp' && base.$1 ? (false, '${base.$2}_') : base;
        if (!covered(asBase)) missing.add('$fn($arg) = ${asBase.$2}');
      }
    }
    expect(missing, isEmpty,
        reason: 'add these to lib/services/profile_keys.dart');
    // The helpers that pass their own argument on to _vk; a new one needs
    // its callers checked here (below) before it joins this list.
    expect(
        variables.toSet(),
        {
          'String base', // _vk's own declaration
          'base', // sportsViewerKey, the tab migration
          'key', // copyMainToViewer + the helpers below
          "'\$prefix\$id'", // archive identities: position / duration
          "'\${AppConstants.keyLastPositionPrefix}frac:\${_progressId(channelId)}'",
          "'\${allowed ? AppConstants.keyShownGroups : AppConstants.keyHiddenGroups}_\$playlistId'",
          "'\${base}_\$playlistId'", // _vkp's own body
        },
        reason: 'a new helper passes a key to _vk: check its callers');
  });

  test("the helpers' settings are on the lists", () {
    final missing = <String>[];
    for (final fn in [
      '_intMap',
      '_playerMenuPercent',
      '_guideString',
      '_guideBool'
    ]) {
      for (final arg in firstArgs(storage, fn)) {
        if (arg.startsWith('String ')) continue; // the declaration
        final base = resolve(arg);
        if (base == null || !covered(base)) missing.add('$fn($arg)');
      }
    }
    expect(missing, isEmpty);
  });

  test("Media Hub's option sections are on the lists", () {
    final missing = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      final ownConsts = <String, String>{
        for (final m in RegExp(r"static const (\w+)\s*=\s*'([^']*)'")
            .allMatches(text))
          m.group(1)!: m.group(2)!,
      };
      for (final fn in ['getArchiveOptionsJson', 'setArchiveOptionsJson']) {
        for (final arg in firstArgs(text, fn)) {
          if (arg.startsWith('String ')) continue;
          final literal = RegExp(r"^'([^'$]*)'$").firstMatch(arg)?.group(1) ??
              ownConsts[arg];
          if (literal == null) {
            missing.add('${file.path}: $fn($arg) (not a fixed name)');
          } else if (!profileKeyNames.contains('vesper_archive_$literal')) {
            missing.add('vesper_archive_$literal');
          }
        }
      }
    }
    expect(missing, isEmpty);
  });

  group('owner of a key', () {
    const s = AppConstants.viewerKeySuffix;
    test('Main: the bare form of a profile setting', () {
      expect(profileKeyOwner(AppConstants.keyFrostTheme), 'main');
      expect(profileKeyOwner('${AppConstants.keyHiddenGroups}_p1'), 'main');
      expect(profileKeyOwner('${AppConstants.keyLastPositionPrefix}x'), 'main');
    });
    test('another profile: the id after the suffix', () {
      expect(profileKeyOwner('${AppConstants.keyFrostTheme}${s}kid'), 'kid');
      expect(
          profileKeyOwner('${AppConstants.keyHiddenGroups}_p1${s}ab12'), 'ab12');
    });
    test("household and device settings belong to nobody", () {
      expect(profileKeyOwner(AppConstants.keyPlaylists), isNull);
      expect(profileKeyOwner(AppConstants.keyViewerProfiles), isNull);
      expect(profileKeyOwner('${AppConstants.keyPlaylists}${s}kid'), isNull,
          reason: 'a suffix on a key that is not a profile setting');
    });
    test('canonical and local forms round-trip', () {
      const local = '${AppConstants.keyHiddenGroups}_p1${s}ab12';
      final canonical = canonicalProfileKey(local);
      expect(canonical, '${AppConstants.keyHiddenGroups}_p1');
      expect(localProfileKey(canonical, 'ab12'), local);
      expect(localProfileKey(canonical, 'main'), canonical);
    });
  });
}
