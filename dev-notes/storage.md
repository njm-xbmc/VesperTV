# Storage: what grows, what was fixed, the Storage page (2026-12-18)

Reports: EyePeeTeeVee (Discord, old TCL Fire TV): "Data after every content update gets larger and larger
using upwards of 3GB ... crashing ... Are there any settings to keep it less than 1GB. I am not using
recording or catch up." Owner: a fresh install already 1.17 GB; Homatics `dumpsys diskstats` app 147 MB,
data 1164 MB, cache 197 MB (10 playlists, 4 on; catalogs 279k / 279k / 131k / 52k movies + 40k / 40k /
37k / 22k shows; 92k movies + 7k shows still stored for turned-off playlists; guide 294k programmes).

Owner's rule: **no slowdown**, nothing heavy while the app is used, posters never slower; anything with a
trade-off is an opt-in switch on the Storage page that says what it changes.

## Measured

`test/benchmarks/storage_growth_benchmark.dart` (run by hand; `BENCH_SCALE`, `BENCH_UPDATES`,
`BENCH_ANDROID=1` = Android's framework limits on the connections, `BENCH_READER=1` = a second connection
holds a read snapshot through each guide update, `BENCH_ONLY=catalog|guide|m3u`). Real write paths:
`CatalogDatabase` category replace with the bulk-write search index drop / rebuild and the prune, the M3U
import's `writeM3uRows` / `finishM3uImport`, `EpgDatabase` sync / finish / trim / title list. One playlist of
279k movies + 40k shows (each update: 0.2 % gone, 0.5 % new in every category, 2000 TMDB fills between),
a guide of 301k programmes (7500 channels, 36 h ahead, 10 % catch-up channels with a day of past, each update
6 h later with 10 % of descriptions changed). PC (sqflite FFI), 5 updates:

| | before | after |
|---|---|---|
| catalog file / log after 5 updates | 152.0 MB / 19.9 MB | 152.0 MB / 0 MB (147.1 MB after Compact now) |
| catalog free pages | 1.0-1.4 % | same |
| guide file / log after 5 updates | 146.4 MB / 92.2 MB | 146.4 MB / 0 MB (113.8 MB after Compact now) |
| guide free pages | 1.3-1.6 % (file +23 MB at the first update: B-tree splits, then +0.4-2 MB) | same |
| Android limits + a reader through the load: guide log | **701.7 MB** after the first load, 0.5 MB once reset | 0 after every update |
| M3U (120k movies, 8k shows, 200k episodes): file | 75.5 -> 76.7 MB over 5 imports (+0.2 MB each = the new titles) | same |

What grows per update is the data (new titles, TMDB dates / pictures filled in), not a leak: free pages stay
~1-2 % (reused). What does grow:
1. **The write-ahead log** keeps the size of the biggest write it ever held (SQLite never truncates it
   without `journal_size_limit`): 20 MB (catalog) and 92 MB (guide) on a computer; the owner's Windows
   install had 71 MB + 23 MB. Android's framework already sets `journal_size_limit` 512 KB and
   `wal_autocheckpoint` 100 on its connections (AOSP SQLiteConnection; to confirm with a box's Send log
   `== Storage`), but while the guide's read connection holds a snapshot (a long query: the log had title
   scans of 10-31 s) a guide update can't reset it: 700 MB transient in the benchmark.
2. **Files don't give pages back** on a computer / Apple (SQLite's default `auto_vacuum` none): the owner's
   Windows guide was 145 MB with **90.7 % free pages** (20k programmes left). Android's SQLite build makes new
   databases with `auto_vacuum` FULL (AOSP `SQLITE_DEFAULT_AUTOVACUUM=1`), so there the freed pages go back at
   each commit (to confirm: `auto_vacuum` in the Send log).
3. **Poster files the cache forgot**: the owner's Windows `noxplayer_posters` held 1759 files for 1500 index
   entries: 259 orphans, 44 MB of 177 MB (median file 72 KB, p90 187 KB). Never deleted.
4. **Turned-off playlists** keep their whole catalog (owner: ~99k rows, ~47 MB) and their channel lists.
5. Removed playlists left their channel-list files in `nox_cache` for ever; an update killed mid-way left its
   `vesper_list_*` file (70 MB+) until the next one-request list download.
6. Not changed, noted: Live pause & rewind's copy (cache/timeshift, up to the minutes set, 6 GB at most,
   keeps 1 GB free, deleted when the channel stops) shows as its own line on the Storage page while it exists.

## On for everyone (no trade-off, timed)

- `DbMaintenance.limitJournal` in both databases' `onConfigure`: 16 MB, never loosening a smaller one
  (Android's 512 KB stays).
- `DbMaintenance.truncateWal` (`PRAGMA wal_checkpoint(TRUNCATE)` with `busy_timeout` 0 for that one
  statement, then restored; 2 retries 20 s apart) after a big write: `CatalogDatabase.afterBigWrite`
  (`endBulkWrite`'s end, an M3U import's end, `clearForPlaylist`, a prune that deleted rows; only when
  `writeGeneration` moved) and `EpgDatabase.afterUpdate` (EpgService's update end). On the database's own
  thread; a reader mid-query = "log kept", never waited for. Cost: 2-14 ms per update.
- `PosterCacheCare.sweep` (a minute after the launch settles, then every 20 min): orphan files an hour old
  deleted. A byte budget **only** when free storage is under 1.5 GB (120 MB) or with Smaller picture cache
  (60 MB): least recently shown files first, never one shown in the last 10 min. Otherwise 1500 files as
  before. Nothing in memory, no decode size, no lookup changed.
- Startup tidy (once a run): `vesper_list_*` older than an hour, cache files of playlists no longer listed.
  `removePlaylist` deletes its cache files too (`StorageService.deletePlaylistCacheFiles`).

Timings, same benchmark data, main vs this branch run in turns (PC; 5 updates; reads = median of 7):

| | before (main) | after |
|---|---|---|
| catalog: 5 updates | 42.3 / 48.5 / 40.3 s | 40.5 / 40.3 / 40.6 s |
| catalog reads: category of 300 / search / show search / Recently added / What's New (40 titles) | 2.0-2.1 / 24.5-32.7 / 4.7-5.3 / 0.3 / 425-538 ms | 1.9 / 21.9-22.2 / 4.7 / 0.3-0.4 / 425-431 ms |
| guide: 5 updates | 27.2 / 27.4 / 27.9 / 26.7 / 27.5 s (median 27.4) | 27.4 / 28.0 / 28.8 / 27.0 / 26.8 s (median 27.4) |
| guide reads: Timeline 60 rows / now-next slice / programme search | 1.7-1.8 / 72.6-79.0 / 1.4-1.5 ms | 1.7-1.9 / 72.3-75.6 / 1.4 ms |
| the checkpoint itself | | catalog 5-14 ms, guide 2-3 ms per update |
| Android limits + reader: guide 5 updates / first load | 24.1 s / 6.2 s | 21.8 s / 5.0 s |

Equal or better everywhere; the read queries themselves are unchanged. Compact now on a PC: guide 146.6 ->
113.8 MB in 0.6 s, catalog 152.1 -> 147.1 MB in 0.7 s (a weak box's flash is far slower: hence the 20 s
estimate rule for the idle one).

## Storage page (Settings > Backup & devices > Storage, every platform)

`screens/settings/storage_screen.dart`, `services/app_storage.dart`. Sizes per part (files walked on a
background isolate: Android the app's whole data folder; iPhone / Apple TV its three folders; computers the
support folder plus only VesperTV's own files in Documents and the temporary folder), free storage, a red
line at the top under 1.5 GB free.

Buttons (one-off): **Clear posters & pictures** (posters + V-Musik covers on disk), **Free space from
turned-off playlists** (asks first; `PlaylistManager.freeTurnedOffPlaylists`: their rows, M3U copies,
channel lists, a fresh session each; rows of playlists that are gone too; then a compaction where it's
worth it), **Compact the databases now** (`AppStorage.compactNow`, spinner).

Switches (device-only, off, key prefix `vesper_storage_`, never transferred / synced / backed up):
- **Smaller picture cache (about 60 MB)**.
- **Compact automatically when idle**: only when `BoxInUse.current()` is null (no remote for 30 min, nothing
  playing / recording / in Multiview), no update running, at least a quarter and 8 MB free, and only when this
  device would do it within 20 s (its last measured speed, else 8 MB/s on Android / Apple, 40 MB/s on a
  computer). A VACUUM can't be stopped half-way from Dart (sqflite has no interrupt), so a longer one is left
  to the button; the switch's text says so.
- **Shorter TV guide**: catch-up channels keep only the usual 2 h of past (`EpgService._readCatchupDays`
  returns none, `shortGuideChanged` trims at once). The future side was already short (36 h,
  `AppConstants.epgFutureWindow`), so there is nothing more to shorten there. The page shows the estimated MB
  (past rows' share of the guide's used bytes).

VACUUM rules (`DbMaintenance.compact`): free storage over twice the used bytes (its copy plus the log);
Android / Apple only for a file of at most 256 MB (Android's SQLite keeps a VACUUM's copy in memory:
`SQLITE_TEMP_STORE=3`).

**Low space notice**: the first time free storage is under 1 GB (once per device, `vesper_storage_low_notice`),
a top notice names the page; never while a full-screen player or Multiview is open (it waits for a later
check). A top notice can't take a press, so it names the page rather than opening it. To drop it: remove the
`checkLowSpace` call in `AppStorage._tick`.

Send log: `== Storage` (each part in MB, free storage, both databases' file / log / free pages /
`auto_vacuum`, the turned-off playlists' share, the guide's catch-up past, the switches). No names, no folders.

## Expected for the owner's Homatics

Catalog ~980k rows x ~480 B = ~470 MB (the turned-off playlists ~47 MB of it), guide ~145 MB, posters
~130-180 MB (minus the orphans), logs under 1 MB. With the button: ~420 MB catalog. With Smaller picture
cache: posters ~60 MB. Not measured on the box (no run-as): the first Send log's `== Storage` says.
