part of 'vesper_tools.dart';

// `my_groups` with tab movies / series: the viewer's own Movies / TV Shows
// groups (owner, 2026-12-18: "go through the whole VOD and series group and
// then create new groups based on their streaming app ... I'd prefer keeping
// it for the AI MCP connector. It's smarter."). The AI decides what goes
// where; VesperTV gives it the titles (titles, categories), the facts
// (streaming: TMDB's watch providers, from JustWatch) and, for a whole
// section, a job that runs in the app (sort_by_service). Titles are copied
// in: they stay in their categories. See vesper_help topic "vod_groups".

/// 'vod' / 'series' for my_groups' tab, or null (live TV).
String? _vodKindOf(String tab) => switch (tab.toLowerCase()) {
      'movies' || 'movie' || 'vod' || 'films' => 'vod',
      'series' || 'shows' || 'tv_shows' || 'tv shows' => 'series',
      _ => null,
    };

String _tabWord(String kind) => kind == 'series' ? 'series' : 'movies';

/// The categories named by [names] (exact, then in other case), from the
/// categories the viewer sees ([playlistName] narrows to one playlist).
List<M3uGroup> _vodCategoriesNamed(
    VesperToolbox box, String kind, List<String> names, String playlistName) {
  var all = box.playlist.visibleCatalogCategories(kind);
  if (playlistName.isNotEmpty) {
    final s = _editorSessions(box, playlistName, allowAll: false).single;
    all = [
      for (final g in all)
        if (g.playlistId == s.profile.id) g
    ];
  }
  final out = <M3uGroup>[];
  final missing = <String>[];
  for (final name in names) {
    final exact = [
      for (final g in all)
        if (g.title == name) g
    ];
    final found = exact.isNotEmpty
        ? exact
        : [
            for (final g in all)
              if (TitleSearch.fold(g.title) == TitleSearch.fold(name)) g
          ];
    if (found.isEmpty) {
      missing.add(name);
    } else {
      for (final g in found) {
        if (!out.contains(g)) out.add(g);
      }
    }
  }
  if (missing.isNotEmpty) {
    throw VesperToolError('No ${_tabWord(kind)} category named '
        '${missing.map((m) => '"$m"').join(', ')} (action categories lists '
        'them).');
  }
  return out;
}

/// [refs] as catalog ids of [kind] (titles refs "v…" / "w…", or search's
/// "m…" / "s…"), and the refs that aren't one.
(List<String>, List<String>) _vodIdsOf(
    VesperToolbox box, String kind, Object? refs,
    {int max = 500}) {
  if (refs is! List || refs.isEmpty) {
    throw VesperToolError('Give refs: titles from action titles or search.');
  }
  if (refs.length > max) {
    throw VesperToolError('At most $max refs a call: send the rest in '
        'another call.');
  }
  final ids = <String>[];
  final unknown = <String>[];
  for (final r in refs) {
    final id = box.titleIdOf(kind, '$r');
    if (id == null) {
      unknown.add('$r');
    } else if (!ids.contains(id)) {
      ids.add(id);
    }
  }
  return (ids, unknown);
}

String _titleOf(Object o) => switch (o) {
      Channel c => cleanDisplayTitle(c.name),
      XtreamSeries s => cleanDisplayTitle(s.name),
      _ => '$o',
    };

/// One title in short for an AI.
Map<String, Object?> _brief(VesperToolbox box, String kind, CatalogBrief b,
        {String? category}) =>
    {
      'ref': box.titleRef(kind, b.id),
      'title': cleanDisplayTitle(b.name),
      if ((b.year ?? TmdbEnrichmentService.yearInName(b.name)) case final y?)
        'year': y,
      if (b.tmdbId != null) 'tmdb': b.tmdbId,
      if (category != null) 'category': category,
    };

/// The services of an AI's `services` (null = every one): a list of names,
/// "Name=Group" or {"Name": "Group"}.
Map<String, String>? _servicesArg(Object? raw) {
  if (raw == null) return null;
  if (raw is String) {
    if (raw.trim().isEmpty || raw.trim().toLowerCase() == 'all') return null;
    raw = raw.split(',');
  }
  final out = <String, String>{};
  if (raw is Map) {
    raw.forEach((k, v) {
      final name = '$k'.trim();
      final group = '${v ?? ''}'.trim();
      if (name.isNotEmpty) out[name] = group.isEmpty ? name : group;
    });
  } else if (raw is List) {
    for (final e in raw) {
      final text = '$e'.trim();
      if (text.isEmpty) continue;
      if (text.toLowerCase() == 'all') return null;
      final at = text.indexOf('=');
      final name = at < 0 ? text : text.substring(0, at).trim();
      final group = at < 0 ? name : text.substring(at + 1).trim();
      if (name.isNotEmpty) out[name] = group.isEmpty ? name : group;
    }
  }
  return out.isEmpty ? null : out;
}

Future<Map<String, Object?>> _runVodGroups(VesperToolbox box,
    Map<String, Object?> args, VesperCaller caller, String kind) async {
  final action = _str(args, 'action');
  final playlist = box.playlist;
  await playlist.ensureVodGroupsRead();
  final tab = _tabWord(kind);
  final name = _str(args, 'group');
  VodGroup ownGroup() {
    if (name.isEmpty) throw VesperToolError('Which group? Give group.');
    return playlist.vodGroupNamed(kind, name) ??
        (throw VesperToolError('"$name" is not one of the viewer\'s own '
            '$tab groups (list shows them).'));
  }

  const writes = {
    'create',
    'add',
    'remove',
    'rename',
    'delete',
    'order',
    'move',
    'sort_by_service',
    'job_stop',
    'hide_categories',
    'show_categories',
  };
  if (writes.contains(action) && box.restrictedViewer) {
    throw VesperToolError('This profile cannot change groups.');
  }

  switch (action) {
    case 'list':
      if (name.isNotEmpty) {
        final g = ownGroup();
        final page = _int(args, 'page', 1, min: 1, max: 100000);
        final per = _int(args, 'per_page', 200, min: 1, max: 500);
        final ids = g.ids(kind).skip((page - 1) * per).take(per).toList();
        final items = await playlist.resolveCatalogTitles(kind, ids);
        return {
          'group': g.title,
          'titles_in_group': g.count,
          'page': page,
          if (page * per < g.count) 'next_page': page + 1,
          'titles': [
            for (final o in items)
              {
                'ref': box.titleRef(
                    kind,
                    switch (o) {
                      Channel c => c.id,
                      XtreamSeries s => s.id,
                      _ => '',
                    }),
                'title': _titleOf(o),
              }
          ],
          if (items.length < ids.length)
            'gone_from_provider': ids.length - items.length,
        };
      }
      final groups = playlist.vodGroupsOf(kind);
      final job = box.sortJob;
      return {
        'tab': tab,
        'groups': [
          for (final g in groups)
            {
              'name': g.title,
              'titles': g.count,
              if (g.auto == 's') 'sorted_service': g.service,
              if (g.auto == 'o') 'sorted': 'other services',
              if (g.auto == 'l') 'sorted': 'not on a streaming service',
            }
        ],
        if (playlist.vodCategoriesHidden(kind))
          'provider_categories_hidden': true,
        if (job != null && job.running) 'sort_running': true,
        if (groups.isEmpty)
          'note': 'No own $tab groups yet: create, add or sort_by_service '
              'makes them.',
      };
    case 'categories':
      final cats = playlist.visibleCatalogCategories(kind);
      final counts = {
        for (final c in await playlist.catalogDatabase.categoryTitleCounts(
            series: kind == 'series',
            playlistIds: {for (final g in cats) g.playlistId}.toList()))
          VodGroupList.categoryRef(c.playlistId, c.category): c
      };
      final many = {for (final g in cats) g.playlistId}.length > 1;
      var total = 0, tmdb = 0;
      final list = <Map<String, Object?>>[];
      for (final g in cats) {
        final c = counts[VodGroupList.categoryRef(g.playlistId, g.title)];
        if (c == null) continue;
        total += c.total;
        tmdb += c.withTmdb;
        if (list.length < 600) {
          list.add({
            'name': g.title,
            if (many) 'playlist': box._playlistName(g.playlistId),
            'titles': c.total,
            'with_tmdb_id': c.withTmdb,
          });
        }
      }
      return {
        'tab': tab,
        'titles': total,
        'with_tmdb_id': tmdb,
        'categories': list,
        if (list.length < cats.length)
          'note': 'Only the first 600 categories are listed.',
      };
    case 'titles':
      final page = _int(args, 'page', 1, min: 1, max: 1000000);
      final per = _int(args, 'per_page', 200, min: 1, max: 500);
      final category = _str(args, 'category');
      final cats = category.isEmpty
          ? playlist.visibleCatalogCategories(kind)
          : _vodCategoriesNamed(box, kind, [category], _str(args, 'playlist'));
      final counts = {
        for (final c in await playlist.catalogDatabase.categoryTitleCounts(
            series: kind == 'series',
            playlistIds: {for (final g in cats) g.playlistId}.toList()))
          VodGroupList.categoryRef(c.playlistId, c.category): c.total
      };
      final total = cats.fold<int>(
          0,
          (n, g) =>
              n +
              (counts[VodGroupList.categoryRef(g.playlistId, g.title)] ?? 0));
      var skip = (page - 1) * per;
      final out = <Map<String, Object?>>[];
      for (final g in cats) {
        if (out.length >= per) break;
        final n = counts[VodGroupList.categoryRef(g.playlistId, g.title)] ?? 0;
        if (skip >= n) {
          skip -= n;
          continue;
        }
        final rows = await playlist.catalogDatabase.categoryBriefs(
            series: kind == 'series',
            playlistId: g.playlistId,
            category: g.title,
            offset: skip,
            limit: per - out.length);
        skip = 0;
        for (final b in rows) {
          out.add(_brief(box, kind, b,
              category: category.isEmpty ? g.title : null));
        }
      }
      return {
        'tab': tab,
        if (category.isNotEmpty) 'category': category,
        'total': total,
        'page': page,
        'pages': (total / per).ceil(),
        if (page * per < total) 'next_page': page + 1,
        'titles': out,
      };
    case 'create':
      if (name.isEmpty) throw VesperToolError('Give the group a name.');
      if (playlist.vodGroupNamed(kind, name) != null) {
        return {'group': name, 'note': 'That group is already there.'};
      }
      return {'created': await playlist.createVodGroup(kind, name)};
    case 'add':
      if (name.isEmpty) throw VesperToolError('Which group? Give group.');
      final (ids, unknown) = _vodIdsOf(box, kind, args['refs']);
      if (ids.isEmpty) {
        throw VesperToolError('None of these refs is a $tab title (refs from '
            'titles or search).');
      }
      await _confirmRemote(
          box,
          caller,
          'An AI app wants to add {count} titles to your group {group}.',
          {'count': ids.length, 'group': name});
      final done = await playlist.addToVodGroup(kind, name, ids);
      return {
        'group': done.title,
        'added': done.added,
        if (ids.length - done.added - done.full > 0)
          'already_there': ids.length - done.added - done.full,
        if (done.full > 0) 'not_added_groups_full': done.full,
        'titles_in_group': playlist.vodGroupNamed(kind, done.title)?.count,
        if (unknown.isNotEmpty) 'unknown_refs': unknown,
      };
    case 'remove':
      final g = ownGroup();
      final (ids, unknown) = _vodIdsOf(box, kind, args['refs']);
      await _confirmRemote(
          box,
          caller,
          'An AI app wants to remove {count} titles from your group {group}.',
          {'count': ids.length, 'group': g.title});
      final removed = await playlist.removeFromVodGroup(kind, g.title, ids);
      return {
        'group': g.title,
        'removed': removed,
        'titles_in_group': g.count,
        'note': 'They stay in their categories.',
        if (unknown.isNotEmpty) 'unknown_refs': unknown,
      };
    case 'rename':
      final g = ownGroup();
      final to = _str(args, 'name');
      if (to.isEmpty) throw VesperToolError('Give name (the new one).');
      await _confirmRemote(
          box,
          caller,
          'An AI app wants to rename your group {group} to {name}.',
          {'group': g.title, 'name': to});
      final from = g.title;
      final done = await playlist.renameVodGroup(kind, from, to);
      if (done == null) {
        throw VesperToolError('"$to" is already the name of a group.');
      }
      return {'renamed': from, 'to': done};
    case 'delete':
      final g = ownGroup();
      await _confirmRemote(box, caller,
          'An AI app wants to delete your group {group}.', {'group': g.title});
      await playlist.deleteVodGroup(kind, g.title);
      return {
        'deleted': g.title,
        'note': 'Its titles stay in their categories.',
      };
    case 'order':
      final g = ownGroup();
      final (ids, unknown) =
          _vodIdsOf(box, kind, args['refs'], max: VodGroup.maxOrder);
      await playlist.orderVodGroup(kind, g.title, ids);
      final first = await playlist.resolveCatalogTitles(
          kind, g.ids(kind).take(20).toList());
      return {
        'group': g.title,
        'first': [
          for (final (i, o) in first.indexed) '${i + 1}. ${_titleOf(o)}'
        ],
        if (unknown.isNotEmpty) 'unknown_refs': unknown,
      };
    case 'move':
      final g = ownGroup();
      final to = _str(args, 'to');
      if (to.isEmpty) throw VesperToolError('Give to.');
      final groups = playlist.vodGroupsOf(kind);
      final from = groups.indexOf(g);
      final index = _moveTarget(
          to, from, groups.length, _int(args, 'steps', 1, min: 1, max: 10000));
      final placed = await playlist.moveVodGroup(kind, g.title, index - from);
      return {
        'group': g.title,
        'position': (placed ?? from) + 1,
        'of': groups.length,
      };
    case 'streaming':
      return _streamingFacts(box, args, kind);
    case 'sort_by_service':
      return _sortByService(box, args, caller, kind);
    case 'job_status':
      final job = box.sortJob;
      if (job == null) return {'state': 'none', 'note': 'Not on this device.'};
      return job.status();
    case 'job_stop':
      final job = box.sortJob;
      final stopped = job != null && await job.stop();
      return stopped
          ? {
              'stopped': true,
              'note': 'The groups keep what was added. Run sort_by_service '
                  'again to carry on (titles done come from the cache).',
              ...await job.status(),
            }
          : {'stopped': false, 'note': 'No sort is running.'};
    case 'hide_categories':
      await _confirmRemote(
          box,
          caller,
          "An AI app wants to hide the provider's categories in {tab}.",
          {'tab': kind == 'series' ? tr('TV Shows') : tr('Movies')});
      await playlist.setVodCategoriesHidden(kind, true);
      return {
        'hidden': true,
        'note': '${kind == 'series' ? 'TV Shows' : 'Movies'} shows the own '
            'groups (with Favourites, History...) instead of the provider\'s '
            'categories. Search, Favourites and Continue Watching still find '
            'every title. show_categories brings them back.',
      };
    case 'show_categories':
      await playlist.setVodCategoriesHidden(kind, null);
      return {'shown': true};
  }
  throw VesperToolError('Unknown my_groups action $action for tab $tab.');
}

/// `streaming`: where up to 100 titles stream in the viewer's country.
Future<Map<String, Object?>> _streamingFacts(
    VesperToolbox box, Map<String, Object?> args, String kind) async {
  final providers = box.watchProviders;
  if (providers == null || !providers.hasKey) {
    return {
      'no_tmdb_key': true,
      'note': 'VesperTV asks TMDB with the viewer\'s own TMDB key and none is '
          'set (Settings > TMDB key). Judge where these titles stream from '
          'your own knowledge, or ask the viewer to add a TMDB key.',
    };
  }
  final (ids, unknown) = _vodIdsOf(box, kind, args['refs'], max: 100);
  final country = _str(args, 'country').length == 2
      ? _str(args, 'country').toUpperCase()
      : WatchProviders.country();
  final offers = {
    for (final o
        in (args['offers'] is List ? args['offers'] as List : const []))
      '$o'.toLowerCase()
  };
  final titles = await box.playlist.resolveCatalogTitles(kind, ids);
  int? tmdbOf(Object o) => int.tryParse(switch (o) {
        Channel c => c.tmdbId ?? '',
        XtreamSeries s => s.tmdbId ?? '',
        _ => '',
      }
          .trim());
  // No TMDB id from the provider: found by name + year (WatchProviders
  // .searchMany, cached 30 days; never written into the catalog).
  final named = <Object, WatchTitle>{
    for (final o in titles)
      if ((tmdbOf(o) ?? 0) <= 0) o: WatchProviders.titleOf(_titleOf(o), null)
  };
  final search =
      named.isEmpty ? null : await providers.searchMany(kind, named.values);
  int? idOf(Object o) => switch (tmdbOf(o)) {
        final t? when t > 0 => t,
        _ => search?.ids[named[o]?.key],
      };
  final wanted = {
    for (final o in titles)
      if (idOf(o) case final t?) t
  };
  final found = await providers.lookupMany(kind, wanted, country);
  List<String> names(List<int> list, {bool brands = false}) => {
        for (final id in list)
          brands
              ? StreamingBrands.brand(providers.nameOf(id))
              : providers.nameOf(id)
      }.toList();
  final gone = ids.length - titles.length;
  return {
    'country': country,
    'titles': [
      for (final o in titles)
        {
          'ref': box.titleRef(
              kind,
              switch (o) {
                Channel c => c.id,
                XtreamSeries s => s.id,
                _ => '',
              }),
          'title': _titleOf(o),
          ...switch (idOf(o)) {
            null when search?.failed.contains(named[o]?.key) ?? false => {
                'no_answer': true
              },
            null => {'no_tmdb_id': true, 'not_found_on_tmdb': true},
            final t when found.failed.contains(t) => {'no_answer': true},
            final t => () {
                final w = found.offers[t] ?? WatchOffers.none;
                return {
                  if (named.containsKey(o)) 'matched_by_name': true,
                  'subscription': names(w.flatrate, brands: true),
                  if (offers.contains('free') && w.free.isNotEmpty)
                    'free': names(w.free),
                  if (offers.contains('rent') && w.rent.isNotEmpty)
                    'rent': names(w.rent),
                  if (offers.contains('buy') && w.buy.isNotEmpty)
                    'buy': names(w.buy),
                };
              }(),
          },
        }
    ],
    if (gone > 0) 'gone_from_provider': gone,
    if (unknown.isNotEmpty) 'unknown_refs': unknown,
    'source': 'TMDB watch providers (data by JustWatch)',
  };
}

/// `sort_by_service`: the estimate first, the job on confirm.
Future<Map<String, Object?>> _sortByService(VesperToolbox box,
    Map<String, Object?> args, VesperCaller caller, String kind) async {
  final job = box.sortJob;
  final providers = box.watchProviders;
  if (job == null || providers == null) {
    throw VesperToolError('The streaming-service sort is not available here.');
  }
  if (!providers.hasKey) {
    throw VesperToolError('The sort asks TMDB with the viewer\'s own TMDB key '
        'and none is set (Settings > TMDB key). Ask the viewer to add one, or '
        'sort with titles + your own knowledge.');
  }
  if (job.running) {
    return {
      'error': 'A sort is already running on this TV (one at a time).',
      ...await job.status(),
    };
  }
  final category = _str(args, 'category');
  final named = [
    if (category.isNotEmpty) category,
    for (final c
        in (args['categories'] is List ? args['categories'] as List : const []))
      if ('$c'.trim().isNotEmpty) '$c'.trim(),
  ];
  final whole = named.isEmpty;
  final cats = whole
      ? box.playlist.visibleCatalogCategories(kind)
      : _vodCategoriesNamed(box, kind, named, _str(args, 'playlist'));
  if (cats.isEmpty) {
    throw VesperToolError('No ${_tabWord(kind)} categories to sort.');
  }
  final services = _servicesArg(args['services']);
  final request = SortRequest(
    kind: kind,
    categories: [
      for (final g in cats) (playlistId: g.playlistId, category: g.title)
    ],
    whole: whole,
    services: services,
    minTitles: _int(args, 'min_titles', 10, min: 1, max: 100000),
    leftovers: _bool(args, 'leftovers'),
    hideCategories: _bool(args, 'hide_categories') ?? false,
    includeFree: _bool(args, 'include_free') ?? false,
    country: _str(args, 'country').length == 2
        ? _str(args, 'country').toUpperCase()
        : WatchProviders.country(),
  );
  final plan = await job.plan(request);
  if (plan.total == 0) {
    throw VesperToolError('Those categories have no titles here.');
  }
  final estimate = StreamingSortJob.describe(plan.estimate);
  final summary = {
    'tab': _tabWord(kind),
    'scope': whole ? 'the whole section' : [for (final g in cats) g.title],
    'titles': plan.total,
    'with_tmdb_id': plan.withTmdb,
    'without_tmdb_id': plan.total - plan.withTmdb,
    'tmdb_lookups': plan.lookups,
    'estimate': estimate,
    if (!plan.exact) 'estimate_basis': 'a sample of the titles',
    'services': services ??
        'every subscription service found (fewer than '
            '${request.minTitles} titles: "Other services")',
    if (request.leftovers)
      'leftovers': 'titles on no service or not found on TMDB (by id, or by '
          'name + year when the provider gives no id) go into '
          '"Not on a streaming service"',
    'country': request.country,
    if (request.hideCategories)
      'hide_categories': 'at the end the provider\'s categories are hidden '
          '(show_categories brings them back)',
  };
  if (_bool(args, 'confirm') != true) {
    return {
      'preview': true,
      ...summary,
      'say_first': 'Tell the viewer: "This may take several minutes or hours '
          'depending on your list size" (here $estimate, while VesperTV is '
          'open) and start only when they agree: the same call with confirm '
          'true. Ask before using hide_categories.',
    };
  }
  await _confirmRemote(
      box,
      caller,
      'An AI app wants to sort {count} titles into groups by streaming '
      'service.',
      {'count': plan.total});
  await job.start(plan);
  return {
    'started': true,
    ...summary,
    'next': 'It runs in the app while VesperTV is open (a pill on the TV '
        'shows it). job_status says how far it is; job_stop stops it (the '
        'groups keep what was added).',
  };
}
