import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/content_updates.dart';
import 'package:nox_iptv/services/playlists_here.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner, 2026-12-19: Jenny's playlist (an expired account) kept the phone
/// asking "Update content now?"; Jenny isn't on the phone (Profiles > Not on
/// this device). A playlist only a profile hidden here uses is not loaded,
/// updated or read for guides on this device.
void main() {
  late StorageService storage;

  ViewerProfile viewer(String id) => ViewerProfile(
      id: id,
      name: id,
      colorIndex: 1,
      isRestricted: false,
      createdAt: DateTime(2026));

  PlaylistProfile playlist(String id) => PlaylistProfile(
      id: id,
      name: id,
      mode: 'xtream',
      epgUrl: 'http://x/$id.xml',
      enabled: true,
      sortOrder: 0,
      syncFrequencyHours: 6,
      createdAt: DateTime(2026));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    await storage.setViewerProfiles(
        [ViewerProfile.main(), viewer('jenny'), viewer('kids')]);
    await storage.setPlaylists([playlist('mine'), playlist('jennys')]);
    // Main doesn't use Jenny's; Jenny and the kids profile don't use Main's.
    await storage.setPlaylistsOff({'jennys'});
    await storage.setPlaylistsOff({'mine'}, viewerId: 'jenny');
    await storage.setPlaylistsOff({'mine', 'jennys'}, viewerId: 'kids');
  });

  test('every profile here: both are used', () {
    expect(PlaylistsHere.used(storage, playlist('mine')), isTrue);
    expect(PlaylistsHere.used(storage, playlist('jennys')), isTrue);
    expect(ContentDue.playlistsDue(storage, DateTime.now()), 2);
  });

  test('Jenny not on this device: her playlist is not used here', () async {
    await storage.setProfilesHiddenHere({'jenny', 'kids'});
    expect(PlaylistsHere.used(storage, playlist('mine')), isTrue);
    expect(PlaylistsHere.used(storage, playlist('jennys')), isFalse);
    expect(ContentDue.playlistsDue(storage, DateTime.now()), 1,
        reason: 'the closed-app job leaves it alone');
    // Show here: back.
    await storage.setProfilesHiddenHere({'kids'});
    expect(PlaylistsHere.used(storage, playlist('jennys')), isTrue);
  });

  test('the profile in use always counts, even when listed as hidden',
      () async {
    await storage.setActiveViewerId('jenny');
    await storage.setProfilesHiddenHere({'jenny'});
    expect(PlaylistsHere.used(storage, playlist('jennys')), isTrue);
  });

  test('off for the household: never', () {
    expect(
        PlaylistsHere.used(storage, playlist('mine').copyWith(enabled: false)),
        isFalse);
  });
}
