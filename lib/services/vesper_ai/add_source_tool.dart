part of 'vesper_tools.dart';

// `add_source`: an AI app adds a playlist or a Media Hub source from
// credentials the viewer pasted ("add this playlist <login> and remove all
// non US and CA groups"; owner, 2026-12-17). The same steps as the TV's own
// pages: the login is tried first, saved only when it works, then the
// normal add (live lists, the guide, Movies / TV Shows a little later so the
// next call can hide groups first). Passwords and tokens never come back in
// an answer, a log line or Send log. No remove here (TV only).

/// The HTTP client sign-ins use (Silo, Plex). Tests hand in a fake one.
@visibleForTesting
http.Client Function() addSourceClient = http.Client.new;

/// How long `add` waits for the new playlist's live groups.
@visibleForTesting
Duration addSourceGroupWait = const Duration(seconds: 60);

/// When Movies / TV Shows start downloading after an add: a moment for the
/// AI's next call to hide categories first.
@visibleForTesting
Duration addSourceWarmDelay = const Duration(seconds: 90);

/// A Plex sign-in waiting for the viewer to enter its code on plex.tv/link.
({String deviceId, PlexPin pin})? _plexPending;

final _addSourceTool = VesperTool(
  name: 'add_source',
  description: 'Add a source to the TV from credentials the viewer gives: '
      'an IPTV playlist (kind xtream: server, username, password, or a '
      'pasted get.php / player_api.php link; kind m3u: url), a Jellyfin or '
      'Emby server (address, username, password), a Silo server (address, '
      'username, password; a profile with a PIN is added on the TV), Plex (a code to enter on plex.tv/link, then '
      'action status) or Media Hub add-ons (kind addons: one or more '
      'manifest links). The login is tried first and saved only when it '
      'works; a playlist answers its live groups so the next call can clean '
      'them (groups hide keep_prefixes). action list = what is already '
      'added (never a password). Pasted credentials pass through the AI app '
      'and the VesperTV relay on their way to the TV; neither stores them. '
      'Removing a source is done on the TV only. Read vesper_help topic '
      '"add_source" first.',
  schema: {
    'type': 'object',
    'properties': {
      'action': {
        'type': 'string',
        'enum': ['list', 'add', 'status'],
      },
      'kind': {
        'type': 'string',
        'enum': ['xtream', 'm3u', 'jellyfin', 'emby', 'silo', 'plex', 'addons'],
      },
      'server': {
        'type': 'string',
        'description': 'xtream: the server address ("http://host:8080").',
      },
      'username': {'type': 'string'},
      'password': {'type': 'string'},
      'url': {
        'type': 'string',
        'description': 'm3u: the playlist link; xtream: a get.php / '
            'player_api.php link holding the login.',
      },
      'address': {
        'type': 'string',
        'description': 'jellyfin / emby / silo: the server address.',
      },
      'name': {
        'type': 'string',
        'description': 'A playlist\'s name (default: the server\'s host).',
      },
      'epg_url': {
        'type': 'string',
        'description': 'A playlist\'s own guide link (optional).',
      },
      'links': {
        'type': 'array',
        'items': {'type': 'string'},
        'description': 'addons: manifest.json links (or pasted text '
            'holding them).',
      },
      'profile': {
        'type': 'string',
        'description': 'silo: the server profile to use, by name.',
      },
      'plex_server': {
        'type': 'string',
        'description': 'plex status: which server, by name, when the account '
            'has several.',
      },
    },
    'required': ['action'],
  },
  run: (box, args, caller) async {
    switch (_str(args, 'action')) {
      case 'list':
        return _listSources(box);
      case 'add':
        if (box.restrictedViewer) {
          throw VesperToolError('This profile cannot add sources.');
        }
        final kind = _str(args, 'kind');
        return switch (kind) {
          'xtream' || 'm3u' => _addPlaylist(box, args, caller, kind),
          'jellyfin' || 'emby' => _addMediaServer(box, args, caller),
          'silo' => _addSilo(box, args, caller),
          'plex' => _startPlex(box, caller),
          'addons' => _addAddons(box, args, caller),
          _ => throw VesperToolError('kind is xtream, m3u, jellyfin, emby, '
              'silo, plex or addons.'),
        };
      case 'status':
        if (box.restrictedViewer) {
          throw VesperToolError('This profile cannot add sources.');
        }
        return _plexStatus(box, args);
    }
    throw VesperToolError('action is list, add or status.');
  },
);

String _hostOf(String address) {
  final u = Uri.tryParse(address.trim());
  if (u != null && u.host.isNotEmpty) {
    return u.hasPort ? '${u.host}:${u.port}' : u.host;
  }
  return Uri.tryParse('http://${address.trim()}')?.host ?? address.trim();
}

/// [text] with the login's secrets taken out (a provider's error may echo
/// a link).
String _withoutSecrets(String text, List<String?> secrets) {
  var out = text;
  for (final s in secrets) {
    if (s != null && s.length >= 3) out = out.replaceAll(s, '***');
  }
  return out.replaceAll(
      RegExp(r'(password|pass|token|api_key)=[^&\s]+', caseSensitive: false),
      r'$1=***');
}

Map<String, Object?> _listSources(VesperToolbox box) => {
      'playlists': [
        for (final p in box.playlist.profiles)
          {
            'name': p.name,
            'kind': p.isXtream ? 'xtream' : (p.localFile ? 'file' : 'm3u'),
            'host': _hostOf(p.isXtream ? p.xtreamServer ?? '' : p.m3uUrl ?? ''),
            if (p.isXtream) 'username': p.xtreamUsername,
            'has_password': (p.xtreamPassword ?? '').isNotEmpty,
            'enabled': p.enabled,
          }
      ],
      if (box.archive case final hub?)
        'media_hub': [
          for (final s in hub.sources)
            {
              'name': s.name,
              'kind': s.server?.kind.label.toLowerCase() ??
                  (s.tracker != null ? 'tracker' : 'addon'),
              'host': _hostOf(s.manifestUrl),
              if (s.server case final login?) 'username': login.userName,
              'has_password': s.server != null || s.tracker != null,
            }
        ],
    };

/// Why a login was refused, in plain words.
({String reason, String words}) _refusal(Object e, List<String?> secrets) {
  final text = _withoutSecrets('$e'.replaceFirst('Exception: ', ''), secrets);
  final t = text.toLowerCase();
  if (e is MediaServerLoginException ||
      t.contains('invalid') ||
      t.contains('username/password') ||
      t.contains('401') ||
      t.contains('unauthor')) {
    return (
      reason: 'wrong_login',
      words: 'The server refused this login: check the username and '
          'password.'
    );
  }
  if (t.contains('not active') ||
      t.contains('expired') ||
      t.contains('banned') ||
      t.contains('disabled')) {
    return (
      reason: 'expired',
      words: 'The account is not active ($text): it may have expired.'
    );
  }
  if (e is SocketException ||
      e is TimeoutException ||
      e is http.ClientException ||
      t.contains('host lookup') ||
      t.contains('timed out') ||
      t.contains('connection')) {
    return (
      reason: 'not_reachable',
      words: 'The server could not be reached: check the address, or try '
          'again later.'
    );
  }
  return (reason: 'refused', words: 'It did not work: $text');
}

Map<String, Object?> _notSaved(({String reason, String words}) r) => {
      'added': false,
      'reason': r.reason,
      'error': '${r.words} Nothing was saved.',
    };

/// The Xtream login in a pasted player_api.php link.
({String server, String username, String password})? _playerApiLogin(
    String link) {
  final u = Uri.tryParse(link.trim());
  if (u == null || !u.path.toLowerCase().endsWith('player_api.php')) {
    return null;
  }
  final user = u.queryParameters['username'] ?? '';
  final pass = u.queryParameters['password'] ?? '';
  if (user.isEmpty || pass.isEmpty) return null;
  final path = u.path.substring(0, u.path.length - 'player_api.php'.length);
  final base = u.replace(path: path, query: '').toString();
  return (
    server: XtreamHelper.normalizeServer(base.replaceAll(RegExp(r'\?$'), '')),
    username: user,
    password: pass
  );
}

Future<Map<String, Object?>> _addPlaylist(VesperToolbox box,
    Map<String, Object?> args, VesperCaller caller, String kind) async {
  final link = _str(args, 'url');
  var server = XtreamHelper.normalizeServer(_str(args, 'server'));
  var user = _str(args, 'username');
  var pass = '${args['password'] ?? ''}'.trim();
  if (server.isEmpty && link.isNotEmpty) {
    final login = _playerApiLogin(link) ??
        await XtreamSwitch.loginOf(link).catchError((_) => null);
    if (login != null) {
      server = XtreamHelper.normalizeServer(login.server);
      user = login.username;
      pass = login.password;
    }
  }
  final xtream = server.isNotEmpty;
  if (xtream && (user.isEmpty || pass.isEmpty)) {
    throw VesperToolError('An Xtream login needs server, username and '
        'password (or a get.php / player_api.php link).');
  }
  if (!xtream && link.isEmpty) {
    throw VesperToolError(kind == 'xtream'
        ? 'Give server, username and password, or the get.php link.'
        : 'Give the playlist link (url).');
  }
  final secrets = [pass, if (!xtream) link];
  final host = _hostOf(xtream ? server : link);
  // Already there: the same server and user, or the same link.
  for (final p in box.playlist.profiles) {
    final same = xtream
        ? p.isXtream &&
            _hostOf(p.xtreamServer ?? '') == host &&
            (p.xtreamUsername ?? '') == user
        : !p.isXtream && (p.m3uUrl ?? '').trim() == link;
    if (same) {
      return {
        'added': false,
        'already_added': p.name,
        'note': 'This playlist is already on the TV as "${p.name}".',
      };
    }
  }
  final name = _str(args, 'name').isEmpty ? host : _str(args, 'name');
  await _confirmRemote(
      box,
      caller,
      'An AI app wants to add the playlist {name} ({host}).',
      {'name': name, 'host': host});
  final id = DateTime.now().microsecondsSinceEpoch.toString();
  if (xtream) {
    try {
      await XtreamApiService(
              server: server, username: user, password: pass, playlistId: id)
          .authenticate()
          .timeout(const Duration(seconds: 25));
    } catch (e) {
      debugPrint('Vesper: add_source $host refused: '
          '${_refusal(e, secrets).reason}');
      return _notSaved(_refusal(e, secrets));
    }
  }
  final custom = _str(args, 'epg_url');
  final epgUrl = custom.isNotEmpty
      ? custom
      : xtream
          ? XtreamHelper.buildEpgUrl(
              server: server, username: user, password: pass)
          : '';
  final profile = PlaylistProfile(
    id: id,
    name: name,
    mode: xtream ? 'xtream' : 'm3u',
    xtreamServer: xtream ? server : null,
    xtreamUsername: xtream ? user : null,
    xtreamPassword: xtream ? pass : null,
    m3uUrl: xtream ? null : link,
    epgUrl: epgUrl.isEmpty ? null : epgUrl,
    sortOrder: box.playlist.profiles.length,
    createdAt: DateTime.now(),
  );
  final manager = box.playlist;
  await manager.addPlaylist(profile);
  await manager.loadPlaylist(id);
  final error = manager.error;
  if (error != null) {
    await manager.removePlaylist(id);
    debugPrint('Vesper: add_source $host failed to load');
    return _notSaved(_refusal(error, secrets));
  }
  debugPrint('Vesper: add_source added a ${xtream ? 'Xtream' : 'M3U'} '
      'playlist ($host)');
  if (epgUrl.isNotEmpty) {
    unawaited(box.epg
        .refresh(epgUrl, knownChannelIds: manager.knownChannelIdsFor(id))
        .catchError((Object _) {}));
  }
  if (xtream) {
    // Movies / TV Shows a little later: a hide in the next call is left out
    // of the download (the add page's Download content step).
    unawaited(Future<void>.delayed(addSourceWarmDelay).then((_) {
      if (manager.profiles.any((p) => p.id == id)) {
        return manager.warmAllCategories(id);
      }
    }).catchError((Object _) {}));
  }
  final watch = Stopwatch()..start();
  List<String> groups() => [
        for (final g in manager.tvGroups)
          if (g.playlistId == id) g.title
      ];
  var live = groups();
  while (live.isEmpty && watch.elapsed < addSourceGroupWait) {
    await Future<void>.delayed(const Duration(seconds: 2));
    live = groups();
  }
  return {
    'added': true,
    'playlist': name,
    'kind': xtream ? 'xtream' : 'm3u',
    'host': host,
    if (live.isEmpty)
      'note': 'Still loading its live groups: ask groups list (tab tv) in a '
          'minute.'
    else ...{
      'live_groups': live.length,
      'groups': live.take(300).toList(),
      'note': 'To keep only some countries: groups hide with keep_prefixes '
          '(dry_run first).${xtream ? ' Movies and TV Shows start '
              'downloading in about ${addSourceWarmDelay.inSeconds} s; hide '
              'their categories before then to leave them out.' : ''}',
    },
  };
}

Future<Map<String, Object?>> _addMediaServer(
    VesperToolbox box, Map<String, Object?> args, VesperCaller caller) async {
  final hub = box.archive ?? (throw VesperToolError('No Media Hub here.'));
  final address = _str(args, 'address');
  final user = _str(args, 'username');
  final pass = '${args['password'] ?? ''}';
  if (address.isEmpty || user.isEmpty) {
    throw VesperToolError('Give address, username and password.');
  }
  final host = _hostOf(MediaServerApi.normalizeUrl(address));
  if (hub.sources.any((s) =>
      s.server != null &&
      _hostOf(s.manifestUrl) == host &&
      s.server!.userName.toLowerCase() == user.toLowerCase())) {
    return {
      'added': false,
      'already_added': host,
      'note': 'This server and user are already in the Media Hub.',
    };
  }
  await _confirmRemote(box, caller,
      'An AI app wants to add the media server {host}.', {'host': host});
  try {
    final source = await hub.addMediaServer(address, user, pass);
    return {
      'added': true,
      'media_hub': source.name,
      'libraries': source.catalogs.length,
    };
  } on MediaServerNoLibraryException {
    return {
      'added': false,
      'reason': 'no_library',
      'error': 'This account has no movie or TV library. Nothing was saved.',
    };
  } catch (e) {
    return _notSaved(_refusal(e, [pass]));
  }
}

Future<Map<String, Object?>> _addSilo(
    VesperToolbox box, Map<String, Object?> args, VesperCaller caller) async {
  final hub = box.archive ?? (throw VesperToolError('No Media Hub here.'));
  final address = _str(args, 'address');
  final user = _str(args, 'username');
  final pass = '${args['password'] ?? ''}';
  if (address.isEmpty || user.isEmpty) {
    throw VesperToolError('Give the Silo address, username and password.');
  }
  final api = SiloApi(addSourceClient());
  final String base;
  try {
    base = await api.discover(address);
  } catch (e) {
    return _notSaved(_refusal(e, [pass]));
  }
  final host = _hostOf(base);
  await _confirmRemote(box, caller,
      'An AI app wants to add the media server {host}.', {'host': host});
  // The device id the Silo page uses, so the server sees one device.
  var deviceId = '';
  try {
    final v =
        jsonDecode(box.storage.getArchiveOptionsJson('silo_client') ?? '');
    if (v is Map && v['id'] is String) deviceId = v['id'] as String;
  } catch (_) {}
  if (deviceId.isEmpty) {
    deviceId = 'vespertv-${DateTime.now().microsecondsSinceEpoch}';
    await box.storage.setArchiveOptionsJson(
        'silo_client', jsonEncode({'id': deviceId, 'address': address}));
  }
  try {
    final sign = await api.login(base, deviceId, user, pass);
    final profiles = await api.profiles(sign);
    final wanted = _str(args, 'profile').toLowerCase();
    final profile = wanted.isNotEmpty
        ? profiles.where((p) => p.name.toLowerCase() == wanted).firstOrNull
        : profiles.where((p) => p.isPrimary).firstOrNull ??
            (profiles.length == 1 ? profiles.single : null);
    if (profile == null) {
      return {
        'added': false,
        'reason': 'pick_profile',
        'profiles': [for (final p in profiles) p.name],
        'note': 'Say which profile (profile), with its PIN when it has one.',
      };
    }
    // A PIN is only ever typed on the TV (no AI tool takes one).
    if (profile.hasPin) {
      return {
        'added': false,
        'reason': 'pin_on_tv',
        'note': 'The profile ${profile.name} has a PIN: add this server on '
            'the TV (Settings > Media Hub sources > Connect Silo), or pick a '
            'profile without one.',
      };
    }
    final source = await api.connect(sign, profile);
    await hub.addSiloServer(source);
    return {
      'added': true,
      'media_hub': source.name,
      'libraries': source.catalogs.length,
    };
  } on MediaServerNoLibraryException {
    return {
      'added': false,
      'reason': 'no_library',
      'error': 'This profile has no movie or TV library. Nothing was saved.',
    };
  } catch (e) {
    return _notSaved(_refusal(e, [pass]));
  }
}

Future<String> _plexDeviceId(VesperToolbox box) async {
  try {
    final v =
        jsonDecode(box.storage.getArchiveOptionsJson('plex_client') ?? '');
    if (v is Map && v['id'] is String) return v['id'] as String;
  } catch (_) {}
  final id = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
  await box.storage
      .setArchiveOptionsJson('plex_client', jsonEncode({'id': id}));
  return id;
}

Future<Map<String, Object?>> _startPlex(
    VesperToolbox box, VesperCaller caller) async {
  if (box.archive == null) throw VesperToolError('No Media Hub here.');
  await _confirmRemote(
      box, caller, 'An AI app wants to sign in to Plex on this TV.', const {});
  final deviceId = await _plexDeviceId(box);
  try {
    final pin = await PlexApi(addSourceClient()).createPin(deviceId);
    _plexPending = (deviceId: deviceId, pin: pin);
    return {
      'code': pin.code,
      'link': 'https://plex.tv/link',
      'expires_at': pin.expiresAt.toIso8601String(),
      'note': 'Ask the viewer to open plex.tv/link, sign in and enter the '
          'code, then call add_source action status.',
    };
  } catch (_) {
    return {
      'added': false,
      'reason': 'not_reachable',
      'error': 'Could not connect to Plex. Try again.',
    };
  }
}

Future<Map<String, Object?>> _plexStatus(
    VesperToolbox box, Map<String, Object?> args) async {
  final hub = box.archive ?? (throw VesperToolError('No Media Hub here.'));
  final pending = _plexPending;
  if (pending == null) {
    throw VesperToolError('No Plex sign-in is waiting: add_source add kind '
        'plex first.');
  }
  if (DateTime.now().isAfter(pending.pin.expiresAt)) {
    _plexPending = null;
    return {
      'added': false,
      'reason': 'expired',
      'error': 'The Plex code expired. Start again with add kind plex.',
    };
  }
  final api = PlexApi(addSourceClient());
  try {
    final token = await api.pollPin(pending.deviceId, pending.pin);
    if (token == null) {
      return {
        'waiting': true,
        'code': pending.pin.code,
        'note': 'Not entered on plex.tv/link yet. Ask again in a moment.',
      };
    }
    final servers = await api.servers(pending.deviceId, token);
    if (servers.isEmpty) {
      _plexPending = null;
      return {
        'added': false,
        'reason': 'no_server',
        'error': 'This Plex account has no server.',
      };
    }
    final wanted = _str(args, 'plex_server').toLowerCase();
    final server = wanted.isNotEmpty
        ? servers.where((s) => s.name.toLowerCase() == wanted).firstOrNull
        : (servers.length == 1 ? servers.single : null);
    if (server == null) {
      return {
        'added': false,
        'reason': 'pick_server',
        'servers': [for (final s in servers) s.name],
        'note': 'Say which server (plex_server) and call status again.',
      };
    }
    final source = await hub.addPlexServer(server, pending.deviceId);
    _plexPending = null;
    return {
      'added': true,
      'media_hub': source.name,
      'libraries': source.catalogs.length,
    };
  } on MediaServerNoLibraryException {
    _plexPending = null;
    return {
      'added': false,
      'reason': 'no_library',
      'error': 'This server has no movie or TV library. Nothing was saved.',
    };
  } catch (e) {
    return _notSaved(_refusal(e, const []));
  }
}

Future<Map<String, Object?>> _addAddons(
    VesperToolbox box, Map<String, Object?> args, VesperCaller caller) async {
  final hub = box.archive ?? (throw VesperToolError('No Media Hub here.'));
  if (appStoreBuild) {
    throw VesperToolError('Add-ons are not part of this version.');
  }
  final raw = args['links'];
  final text = [
    if (raw is List) ...raw.map((e) => '$e') else if (raw != null) '$raw',
    _str(args, 'url'),
  ].join('\n');
  final links = AddonImporter.linksIn(text);
  if (links.isEmpty) {
    throw VesperToolError('Give one or more manifest.json links (links).');
  }
  final fresh = [
    for (final l in links)
      if (!hub.hasSource(l)) l
  ];
  if (fresh.isEmpty) {
    return {
      'added': false,
      'already_added': links.length,
      'note': 'These add-ons are already in the Media Hub.',
    };
  }
  await _confirmRemote(
      box,
      caller,
      'An AI app wants to add {count} Media Hub add-ons.',
      {'count': fresh.length});
  final found = <ArchiveSource>[];
  final failed = <Map<String, Object?>>[];
  for (final link in fresh) {
    try {
      found.add(await hub.checkSource(link));
    } catch (e) {
      failed.add({
        'host': _hostOf(link),
        'error': _withoutSecrets('$e', [link]),
      });
    }
  }
  final added = found.isEmpty
      ? const <ArchiveSource>[]
      : await hub.addCheckedSources(found);
  return {
    'added': [for (final s in added) s.name],
    if (failed.isNotEmpty) 'failed': failed,
    if (links.length > fresh.length)
      'already_added': links.length - fresh.length,
  };
}
