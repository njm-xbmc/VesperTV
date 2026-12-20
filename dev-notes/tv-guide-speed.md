# TV guide speed (2026-11-18, +838..+847, `claude/dispatcharr`)

Owner on +837 (Homatics, two Xtream playlists of ~27k live channels, ~500k movies, ~70k shows): "The live view
does look and feel a little slow", "groups and channels all three feel slow and a little glitchy". Measured by
driving the box over adb, one kind of move per 10 s `Frames:` window, with per-part timers added for it.

## What cost the time
1. **Every PlaylistManager notify rebuilt the whole TV screen** (`context.watch`). The Movies / TV Shows warm-up
   notifies every few hundred ms for minutes: 5-10 rebuilds per 10 s while just moving in the tabs, 300-850 ms each.
2. **Group counts recounted ~53k channels on every rebuild** (`notifyListeners` drops `_liveCounts`): 330-610 ms.
3. **A group change scanned every live channel of each playlist** (`liveGroupOf` per channel): ~120 ms per new group.
4. **Favourites** did the same scan for starred channels and favourited groups: ~145 ms.

## Fixes
- `TvHomeScreen` listens to PlaylistManager (`_onPlaylistChanged`) and, on the TV tab, rebuilds only when
  `PlaylistManager.liveViewSignature()` changes (computed once per notify). `_TvTopBar` reads `isLoading` itself.
  Browse tabs: every change, as before. `LiveView: changed [liveLists, edits, groups]` = what moved.
- `liveGroupCountShown`: the last counts until `_liveCountsSignature` changes, then a recount after 1.5 s quiet;
  `liveCountsShown` (ValueNotifier) repaints only the groups column. `liveGroupCount` stays exact (editor, tests).
- `PlaylistSession._liveChannelsOfGroup`: index of live channels by group, keyed by the live list, edits and the
  manager's `_liveCountsSignature` (`liveGroupsToken`). Xtream lists; M3U keeps its own path.
- `_favoritesOf`: starred channels via the cheap flag first, favourited groups from the index, playlist order kept.

## Measured on the Homatics (same moves)
| | +837 | +847 |
|---|---|---|
| Tabs moves during warm-up | 5-10 rebuilds / 10 s, 300-850 ms | 0 rebuilds |
| Stopping on a new group | 350-430 ms frames | <= 156 ms, list ready in ~8 ms |
| Favourites list | 145 ms | 8 ms |
| Channel moves | 0 rebuilds | 0 rebuilds |

Left: drawing ~24-28 ms per frame with a 59 fps channel behind the full-video guide (GPU); a legitimate
rebuild when the event-channel refresh renames ~27k channels after start (`LiveRefresh`).

## Diagnostics kept
`Frames: ... parts(max/total ms): groups=.. tabs=.. list=.. row=.. listMake=.. visible=.. favourites=.. counts=..`
(`TimedSubtree` = a subtree's build; `*Make` = the eager part of a column's build; parts inside LayoutBuilders
are their own timers). Only printed when a 10 s window had jank.

Databases, same 10 s window (`lib/services/db_waits.dart`, `claude/db-lock-diag`, 2026-12-13):
- `DbLocks: N calls waited over 10 s for a database in the last 10 s (T this run)`: sqflite's own "Warning database
  has been locked for 0:00:10" (one print per waiting call) counted instead (`DbLockWarnings`, installed at the top
  of `_main`). LOG-QTEEMX / LOG-M64H85 printed 20-90 a second for minutes: they filled Send log's last 3,000 lines
  and the session file's 1 MB, so both logs lost their launch. The line doesn't say which database.
- `MainStall ... dbWait catalog= epg= epgRead= hub= posters=`: one `SELECT 1` per database (`DbPings`), all at once;
  printed when the UI stalled or a read took 1 s or more. `epgRead` = the guide's Android read connection, `hub` =
  Media Hub's cache (vesper_archive.db), `posters` = flutter_cache_manager's index of the poster cache (sqflite on
  Android / Apple, a JSON file on Windows / Linux: left out); each only once its database is open. A database whose
  last read hasn't answered gets no new one: `hub=waiting 40s`. Values: `Nms`, `>30s`, `waiting Ns`, `failed`.
  A `DbLocks:` line next to a slow `dbWait` names the database the queue is on.

## Driving the box for measurements
Leave focus where the owner put it and check a screenshot before each step: Right in the channel list opens
full screen (`_goFullscreenIfPlaying`) and Up / Down there then zap (+847 run: wrong numbers, owner had to
bring the box back).

## Lighter guide updates + a read connection (2026-12-04, Claude, `claude/hub-wide-ready`)
Owner (Homatics, 2 playlists, 5 guides): "it feels like the app has slow down on launch", then "You can make the EPG
lighter". His logcat: a due guide update ~1 min after launch ran 507 s (blcktv 174,597 programmes in 216 s, Tuliprox
36,615 in 101 s), ~66 `SlowDb: epg insert n=1000` at 0.5-2 s, "database has been locked for 0:00:10", `MainStall ...
dbWait epg=15425ms`, `SlowDb: epg soon 17659ms`. The guide's reads waited behind the writes. Interval: "Every 3
hours" on both devices (it syncs; the last update time and the guide itself don't: each device downloads its own).
- **Every update rewrote every row** (`INSERT OR REPLACE` with a new `gen`, then `deleteStaleFromSource` deleted the
  older gens): each row's delete + insert moved its entries in both indexes, on flash.
- **Now** (`EpgDatabase.startSync` / `syncBatch` / `finishSync`, schema 4: column `h` = `rowHash` = FNV-1a 64 of
  stop + title + description, added by `ALTER TABLE`, nothing rewritten): a channel met for the first time in the
  update gets its stored rows of this guide read once (`channel_id IN (...) AND +source_url = ?`: the `+` keeps SQLite
  on the table's own key instead of the guide index), each new row is compared; same value + same guide = nothing
  written; new / changed / another guide's = `INSERT OR REPLACE` with `h`. After the whole guide was read, the rows it
  didn't send again are deleted, and its channels it no longer fills; rows that ended before the reader's window
  (`keepFrom` = `XmltvParseSetup.minStopMsFor`, catch-up days included) are left to the trim (`deleteEndedBefore`, one
  sweep) instead of one delete each. Works whatever order the guide lists programmes in (a channel's rows are read
  once, kept until the end; only what's not sent again stays in memory). A failed guide skips `finishSync` (old rows
  stay), as before. The first update after installing writes every row once (old rows have no `h`).
- **A guide that comes back short keeps what it left out (2026-12-10, owner's Homatics).** The provider's guide came
  back with programmes for 1,290 channels instead of ~4,580 (71 s instead of ~240 s) and `finishSync` deleted the
  other 3,294 channels' programmes (TVA, LCN, Noovo, the 4K and Français groups). A download that ends early but
  cleanly reads without an error (package:xml's event reader doesn't check the document closed): `parseXmltv` now
  says `complete` (the root element ended). Not complete = `finishSync(partial: true)`, nothing deleted. Complete but
  the missing channels (filled before, still asked for, not an earlier guide's) outnumber the ones it sent and are 20+
  (`EpgService.keepMissingChannels`) = their rows stay (`keepGone`), they count as this guide's for the later guides
  (no second schedule mixed in), and the guide goes on the failed guides' retry (15 / 30 / 60 / 120 min). Hidden
  channels, channels an earlier guide fills now and a few dropped channels are deleted as before. Kept rows end on
  their own (the trim). Send log: `(..., N missing channel(s) kept)`, `guide <host> came back with N of its
  channel(s) missing` / `cut short (no </tv>)`, `update took ...: 4 guide(s) loaded (1 short), 0 failed`.
- **Read connection (Android only):** `EpgDatabase._readDb`: a second, read-only sqflite connection
  (`singleInstance: false`) for the guide's reads (`programmesFor`, `programmesBetween`, the sports slices, counts,
  stats); with WAL it reads the last saved state while a write runs, and sqflite gives it its own worker (main.dart:
  4 threads; one connection's calls run one after another). Fails to open or a read fails = the main connection for
  the rest of the run (`EpgDatabase: read connection ...` in Send log). Computers, iPhone and Apple TV keep one
  connection.
- Send log per guide: `EpgService: guide <host>: N programmes for ... in X s (W written, U unchanged, R removed)`.
- PC benchmark (`test/benchmarks/epg_sync_benchmark.dart`, 208,000 rows, WAL file DB on an SSD, writes cheap there):
  first update old 2.0 s / new 2.3 s (all written + the reads); same guide again 2.2 s / 0.55 s; window moved 3 h
  (8 % new) 2.6 s / 1.2 s. On the box the writes were the cost: expect more than that. Not measured on a box yet.
- Tests: test/epg_light_update_test.dart (9) + the existing guide tests (priority, filters, catch-up, hourly, free
  guides, M3U header guides, launch slice).


## Search's programmes: asked as you type, on an index (2026-12-08, `claude/programme-search-fast`)
Programme search (`claude/programme-search`, 2026-12-06) read every title of the next 7 days when Search opened
(`EpgService.warmProgrammeSearch` -> `SELECT DISTINCT title`) and matched them in Dart. Measured: Homatics 4.6 s per
Search open (LOG-R9AZZH); Fire Stick, 715k-programme guide during a guide update: "50128 programme titles for search in
241157 ms" plus 78 "database has been locked" (LOG-JREGT4).
- **Nothing when Search opens.** The Programmes row asks from 3 letters on (`programmeSearchMinLetters`), 400 ms after
  typing pauses (as before). test/search_lists_test.dart "opening Search asks the guide nothing; 3 letters do".
- **A LIKE sieve in SQL, ranked in Dart.** `programmeSievePatterns` (programme_search.dart): the query's first word as
  "starts with" (up to 500 titles, the best rank first) + its longest word as "contains" (up to 1000), accentable
  letters (aeiouycnsz + Greek vowels) as `_`, non-ASCII words also UPPER / Capitalized (SQLite's LIKE folds ASCII case
  only). `EpgDatabase.titlesMatching` (DISTINCT ... LIMIT, read connection), then `rankProgrammeTitles` on those few, then
  `programmesTitled` picks the airings' keys inside the index and reads only those rows (one query read every row of
  the window for `descr` first: ~330 ms at 154k).
- **Index `idx_programme_stop_start_title` = (stop, start, channel_id, title)** replaces (stop, start): every query that
  used it keeps its plan (channel_id before title keeps the launch slice's `ORDER BY stop, start, channel_id` sort-free:
  test/epg_launch_slice_test.dart); title inside makes the sieve a covering scan. New guides get it in `createSchema`; a
  guide from before builds it once (`EpgDatabase.buildSearchIndex`: CREATE, then DROP the old one) 3 min after launch,
  after a running guide update, or on the first programme search, whichever comes first. Log `EpgDatabase: search index
  built in N ms`.
- **During a guide update** (`EpgService.isLoading`): Android asks on the read connection (WAL: the writer isn't
  held up) and waits 3 s (`updateSearchWait`), one search at a time, never building the index then. Too slow, or no
  separate connection (Apple, computers) = the last answer for the same words, else none.
- Window stays now -> +7 days (cheap with the index).
- **GLOB where LIKE can't** (review, same day): a word with fewer than 2 letters left after the `_` (ecole, ete,
  idee, genies) was asked as typed and found nothing accented; such words, and ones with oe / ae, get a GLOB of each
  letter's forms (+ œ / æ). GLOB is 2-6x slower on a no-hit scan (715k, PC: 26-85 ms against 11-15), so LIKE stays
  the rule. Nothing found for a word of 6+ letters = asked again with its first 4 ("spiderman" -> "Spider-Man").
- **Index build on a Fire Stick:** 0.75 s for 710k rows on the PC; that box looks 10-30x slower: about 8-25 s once
  (estimate). Guide reads go on (Android's read connection); writes wait.
- Known differences from the in-memory match: a word written apart in the guide is found only when nothing else
  matches; ł and other accented consonants in an unaccented search; titles with combining accents; and with more matching titles than the sieve holds (500 starting with the word,
  1000 containing it), it keeps the soonest-ending ones where the old code kept the shortest names.

PC benchmark (`test/benchmarks/programme_search_benchmark.dart`, synthetic: 615,485 programmes, 2800 channels, 8 days,
WAL on disk; a quiet run):

| | old: read at each Search open | each keystroke, no index | each keystroke, with the index |
|---|---|---|---|
| now -> +24 h | 44,374 titles, 1832 ms | ~1.9 s (3.5 s no hit) | 30-43 ms |
| now -> +7 days | 227,546 titles, 2852 ms | ~2.0 s (3.4 s no hit) | 55-68 ms |

Building the index on that guide: 398 ms (PC). A guide update on its own isolate + connection (Android's writer vs its
read connection), 40 batches of 1000 rows: median 6 ms / max 13 ms with the old index, 8 / 12 ms with the new one, and
8 / 12 ms while a search runs every 300 ms (searches 4 ms meanwhile): typing doesn't hold an update up. Box numbers: not
measured yet (Send log `EpgService: programme search N titles sieved, K kept, A airings in X ms`).

## Fire Stick round: the next-hours slice, index builds, a title list for Search (2026-12-08, `claude/guide-slice-speed`)
Owner's work Fire Stick 4K Max (1238): LOG-XDMFCK (6,092 channels, 239k programmes, 184k movies, 61k shows) and
LOG-63BD76 (idle, indexes built).
- **Next-hours slice** (`EpgDatabase.programmesBetween`, launch + every 15 min): `epg soon` 20.7 s at launch, 7-14 s per
  reload, guide reads waiting 1-4 s behind it. Not the scan bound or the paging (EXPLAIN: one range on stop, keys alone 8 ms
  on a PC): the one query naming `descr` read the table row of every programme in the stop window before testing its
  start. Now two steps: the slice off the (stop, start, channel_id, title) index alone, then the descriptions of only what's
  on now, looked up in table order. PC, 6,092 channels / 337k programmes: 450 -> 45 ms; same rows as the old query
  (test/epg_launch_slice_test.dart compares them). test/benchmarks/epg_slice_benchmark.dart.
- **Index builds**: the owner's first search 40 s after a launch built the catalog indexes (6.3 + 3.1 s) and the guide's
  (9.6 s) on top of the launch's work: an 8.5 s show search, a 21.4 s programme search. Now a search never builds; the catalog
  timer is 3 minutes like the guide's, and both wait a minute at a time while `PerfDiagnostics.activeJobs` (epgInit,
  preload, sync...) or a guide update run.
- **Title list** (LOG-63BD76: "6 titles sieved ... 10 airings in 26035 ms", no update running: the LIKE sieve over the
  window's index entries, ~400x the PC there). `title_list` (title, folded key with no spaces = `TitleSearch.key`, last
  stop), remade at the end of every guide update on its connection (`rebuildTitleList`: GROUP BY title off the new
  (title, stop) index, folded on an isolate, one transaction; readers keep the old list until it commits), and once for an
  existing guide by `buildSearchIndex` (idle-gated as above). A keystroke: `instr` over the list's short strings (each
  folded word in the key: accents, any script, "spiderman" = "Spider-Man"), titles starting with the words first, then
  `rankProgrammeTitles`, then the 60 titles' airings through (title, stop). Window back to 7 days (its length no longer
  costs). No list yet = the old sieve over 48 hours at most (search queries now also bounded on stop: 24 h 22-37 ms, 48 h
  30-53, 7 days 58-115 per keystroke on 615k).
  PC (test/benchmarks/title_list_benchmark.dart, ~22k titles): 243k programmes: list 1-16 ms per keystroke vs sieve 21-39;
  718k: list 1-13 ms vs sieve 56-100. List remade in ~210 ms; index + list built once in 354 / 685 ms. The (title, stop)
  index adds ~18 % to a first full write and 0-5 % to later updates (epg_sync_benchmark). The list's scan is ~1 ms; the rest
  is the 300 airings' reads. On the stick: expect the list scan in milliseconds and the airings in well under a second; the
  index build once (~15-30 s, idle) and ~5-10 s more per guide update for the list. Box numbers: Send log `EpgService:
  programme search (title list) ...` and `EpgDatabase: title list N titles in X ms`.

`title_list` keeps each title's folded key between updates (only new titles are folded), so a change to `TitleSearch`'s folding needs the table emptied once (or its rows would keep the old keys).

## MainStall names its work (2026-12-19, `claude/stall-diag`, diagnostics only)
The owner's Homatics (LOG-FZA7RM, 1362): idle `MainStall:` of 0.7-0.8 s about once a minute with `jobs=[]`, and
`dbWait catalog=19714ms` 90 s after launch, with nothing saying what held either.
- `slow=[...]` on `MainStall:` (only when the window had a stall): the slowest 4 Dart callbacks that ran 250 ms or more on
  their own (time in slow callbacks they ran themselves is theirs), e.g. `slow=[timer live_refresh.dart:88
  PlaylistManager._tick 812ms, async catalog_database.dart:2090 CatalogDatabase.vodTmdbIds 304ms]`. `timer` = a timer's
  callback, by where it was made; `async` = an async function's continuation, a `.then`, a stream event, by where it was
  registered; `call X` = a callback the zone never saw registered (the engine's frame callback: `_handleBeginFrame`).
  `slow=[none in Dart callbacks]` = the stall was outside Dart callbacks: a GC (`rss` beside it) or the engine.
  `lib/services/slow_calls.dart` = the app zone's run / runUnary / runBinary / register* / createTimer hooks
  (`AppLog.capture`): one Stopwatch read per callback, one stack capture per timer, and per registration only for 2 min
  after a stall was seen (`SlowCalls.arm`, from the stall tick): the next stall is named. Measured (AOT on the PC,
  3 async calls + 3 awaits per iteration): plain zone 0.14 us, hooks not armed 0.57 us, armed 5.1 us (a stack per async
  call ~1.7 us). Not armed = ~0.07 us per callback here, maybe ~0.3 us on the Homatics (~0.3 % of the UI thread at
  10,000 callbacks a second). A stall before the arming names timers and frame callbacks only.
- `catalog busy[...]` on `MainStall:` when the catalog ping was slow: the catalog's calls still out, oldest first (sqflite
  runs one database's calls one at a time: the first is running, the rest wait behind it), at most 3 + `+N more`, each
  `operation table in method<-caller N.Ns`, e.g. `catalog busy[query vod_channels in vodTmdbIds<-TrackerSync.syncCatalog
  18.4s, select vod_channels in categoryCounts<-... 9.1s]`. No SQL text or values, only the statement's first word and
  table. `lib/services/db_busy.dart`: `CatalogDatabase._database` hands out `DbBusy.track('catalog', db)` (every call to the
  real database unchanged; batches by `batch N <first statement>`, transactions as a whole).
- The 19.7 s in LOG-FZA7RM, read from the log alone (the new line will say for sure): `TrackerSync.syncCatalog` (the
  `trackers` startup job, 09:57:39-09:58:10) reads every film with a TMDB id of every enabled playlist
  (`CatalogDatabase.vodTmdbIds`: `playlist_id IN (...) AND tmdb_id ...`, no tmdb_id index), ~742k vod rows over the 4
  household playlists; `categoryCounts vod_channels 2746ms` finished right after the ping got its answer (09:58:16), queued
  behind it.
- Tests: stall_diag_test (6).
