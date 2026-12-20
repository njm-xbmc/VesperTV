import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/playlist_manager.dart';

/// Owner's Homatics, LOG-FZA7RM: the hourly event-channel refresh swapped
/// three 28-41k channel lists in a row while Sportsnet 4K played (main
/// thread ~4 s each, 25 freezes); two were off for his profile.
void main() {
  bool? wanted(
          {bool shown = true,
          bool hasEvents = true,
          bool playing = false,
          bool veryOld = false}) =>
      PlaylistManager.eventRefreshWanted(
          shown: shown,
          hasEvents: hasEvents,
          playing: playing,
          veryOld: veryOld);

  test('a playlist the profile in use does not see is skipped', () {
    expect(wanted(shown: false), isNull);
    expect(wanted(shown: false, playing: true, veryOld: true), isNull);
  });

  test('no event channels: skipped', () {
    expect(wanted(hasEvents: false), isNull);
  });

  test('something plays: it waits, unless the list is 4 h old', () {
    expect(wanted(playing: true), isFalse);
    expect(wanted(playing: true, veryOld: true), isTrue);
  });

  test('nothing plays: refreshed', () {
    expect(wanted(), isTrue);
  });
}
