import 'dart:io';

import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/xtream_category.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Counts the own Movies / TV Shows groups' saves (the sort saves in
/// batches, never per title).
class CountingStorage extends StorageService {
  int vodGroupSaves = 0;
  @override
  Future<void> setMyVodGroups(String json, {String? viewerId}) {
    vodGroupSaves++;
    return super.setMyVodGroups(json, viewerId: viewerId);
  }
}

/// An Xtream playlist "Home" (id p) in a real catalog database: Movies
/// Action (films 1-6; 6 has no TMDB id), Kids (7, 8), XXX Night (9);
/// TV Shows Drama (shows 1-3).
class VodFixture {
  late Directory temp;
  late CountingStorage storage;
  late CatalogDatabase catalog;
  late PlaylistManager manager;

  static Channel movie(int n, String group, {int? tmdb}) => Channel(
        id: 'p::xt_vod_$n',
        rawId: 'xt_vod_$n',
        playlistId: 'p',
        name: 'Film $n (20${10 + n})',
        group: group,
        url: 'http://x/movie/u/p/$n.mkv',
        onDemand: true,
        tmdbId: tmdb?.toString(),
      );

  static XtreamSeries show(int n, {int? tmdb}) => XtreamSeries(
        seriesId: n,
        playlistId: 'p',
        name: 'Show $n',
        categoryId: 'Drama',
        tmdbId: tmdb?.toString(),
      );

  static Future<VodFixture> create() async {
    SharedPreferences.setMockInitialValues({});
    final f = VodFixture();
    f.temp = await Directory.systemTemp.createTemp('vesper_vodgroups_');
    f.storage = CountingStorage();
    await f.storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    f.catalog = CatalogDatabase(databasePath: '${f.temp.path}/catalog.db');
    f.manager = PlaylistManager(f.storage, f.catalog);
    await f.manager.addPlaylist(PlaylistProfile(
        id: 'p',
        name: 'Home',
        mode: 'xtream',
        sortOrder: 0,
        createdAt: DateTime(2026)));
    final s = f.manager.editorSession('p')!;
    s.vodCategories = [
      XtreamCategory(id: '1', name: 'Action'),
      XtreamCategory(id: '2', name: 'Kids'),
      XtreamCategory(id: '3', name: 'XXX Night'),
    ];
    s.seriesCategories = [XtreamCategory(id: '4', name: 'Drama')];
    await f.catalog.upsertVodCategory('p', 'Action', [
      for (var n = 1; n <= 6; n++)
        movie(n, 'Action', tmdb: n <= 5 ? 100 + n : null)
    ]);
    await f.catalog.upsertVodCategory('p', 'Kids', [
      movie(7, 'Kids', tmdb: 107),
      movie(8, 'Kids', tmdb: 108),
    ]);
    await f.catalog.upsertVodCategory(
        'p', 'XXX Night', [movie(9, 'XXX Night', tmdb: 109)]);
    await f.catalog.upsertSeriesCategory('p', 'Drama', [
      for (var n = 1; n <= 3; n++) show(n, tmdb: 200 + n),
    ]);
    return f;
  }

  Future<void> dispose() async {
    manager.dispose();
    await catalog.close();
    await temp.delete(recursive: true);
  }
}
