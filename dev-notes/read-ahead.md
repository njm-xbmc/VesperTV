# Faster downloads for big files (was: read-ahead to storage), Android

**Now (2026-12-13, `claude/bigger-movie-buffer`): the ring is sized by the memory free when the movie
starts, and it lives outside the Java heap.** A Shield Pro froze on 100 GB remuxes (~111 Mbit/s over
2 h) that Vimu plays on the same box: the source is fast enough on average, so its dips must be ridden
out. The 64 MB ring + the player's 256 MB = ~23 s of such a file.
- **Not in the Java heap any more.** Android's `ByteBuffer.allocateDirect` is a non-movable array in
  the Java heap (ART), so the old 64 MB ring sat in the 512 MB heap beside the player's 256 MB buffer
  (GC pressure on the exact files that freeze). `ReadAheadStore` makes 4 MB blocks with
  `SharedMemory` (API 27+: native memory, backed only as written, unmapped + closed when freed; every
  access under ReadAhead's lock, since reading an unmapped buffer ends the app). Older Android or a
  refused `SharedMemory` = the old 1 MB direct buffers, 64 MB.
- **Size** (`ReadAheadMemory.plan`, at arm): low-RAM device or under 2.5 GB total = 64 MB ("a small
  box"); else keep = max(3 x Android's low-memory threshold, total / 5) for the rest of the box, ring
  = min(free - keep, total / 4, 1 GB), floored to 8 MB; 64 MB or less = 64 ("little memory free").
  Filled lazily: memory is only taken as the download gets ahead.

  | box (total, free at start) | ring | + player's 256 MB, at 111 Mbit/s |
  |---|---|---|
  | Homatics 4 GB, swap full (~600 free) | 64 MB (as today, now off-heap) | ~24 s (player's part 192 MB on a 384 MB heap: ~19 s) |
  | Homatics 4 GB, fresh (~2.4 GB free) | 968 MB (a quarter) | ~92 s |
  | Shield Pro 3 GB, 1.5 GB free | 752 MB | ~76 s |
  | Shield Pro 3 GB, 1.3 GB free | 648 MB | ~68 s |
  | Shield Pro 3 GB, 900 MB free | 248 MB | ~38 s |
  | Shield Pro 3 GB, 700 MB free | 64 MB | ~24 s |
  | Fire Stick 4K Max 2 GB / 1.7 GB stick | 64 MB ("a small box") | unchanged |
- **Gives memory back** without a hiccup: `onTrimMemory` UI_HIDDEN or worse (VesperTV off screen,
  PiP over another app) / RUNNING_CRITICAL = 64 MB, RUNNING_LOW = a quarter, MODERATE = half; and
  every 5 s while downloading (Android 14+ no longer sends the RUNNING_* levels) `lowMemory` or free
  under 2 x threshold = shrink, room again while on screen = grow back. A shrink keeps everything
  downloaded up to the new end (read position - kept behind + new size); past it the workers restart
  there (no `starts++`), so the player never waits for bytes it already had. Freed with the player
  (`VideoPlayer.dispose` -> release). Live, Multiview tiles, recordings never arm a ring (unchanged).
- **One connection too**: a 1-connection account (`maxConnections` 1) waits for the closed
  connection to go (up to 2 s, `closing` count) before opening the next one, so a seek or restart
  never has two open at once. The 2+ connections rule for extra connections is unchanged. No new
  Settings switch (Faster downloads covers it).
- **Send log** at arm: `VodBuffer: read-ahead on, up to 1 connection, 648 MB in memory outside the
  Java heap = 0:49 of this file at 111 Mbit/s (size: the memory free; box 1300 MB free of 3020, 648
  kept for the rest); the player's own 256 MB = 0:19; Java heap 190 of 512 MB`; a resize:
  `read-ahead ring 648 -> 64 MB (40 MB held, was 312): trim UI hidden` (`readAheadNote`); getStats
  `readAheadLimitMb`, `readAheadHeldMb`. Freeze verdicts as before. logcat only (`VesperReadAhead`,
  after the player closes): `off after N restarts; gave back 648 MB native memory in 3 ms`.
- **Other suspects in our own player** (looked at, not changed): the Java heap above (fixed by moving
  the ring); `OnDemandLoadControl` restarts a movie only with 10 s buffered after a stall, so near the
  file's rate each stall lasts long (a fix that costs nothing if the ring rides out dips); TrueHD /
  DTS-HD decoded by FFmpeg in software, whose audio underruns show in `VodBuffer` lines. Frame-rate
  switching happens once at start; 4K raster is not a candidate for a movie with no menus over it.
- **Tests**: `ReadAheadMemoryTest` (7: the table above), `ReadAheadTest` +3 (a shrink while playing
  keeps every byte in order and frees memory; never under 64 MB; a source alternating 800 / 40 KB/s
  every 600 ms played at 200 KB/s: a 16 KB ring froze 1.9 s, a 512 KB ring 0 s, three runs),
  `vod_stall_log_test` +1 (the line). Native suite 370. Not run on any box.

**Movie start and restart reserves (1.0.77, claude/one-connection, 2026-12-14).** `OnDemandLoadControl` (log tag `VesperBuffer`): Dart says "movie / episode" and where it starts before the player is built (reserved header `X-VesperTV-OnDemand`), so the first start already uses the movie rules, and a resume opens at the saved place (one load there, not 0:00 then a seek). Start (and after a seek): 2 s buffered once the download runs 1.1x the film, 5 s below that or while unknown; the speed is the buffer's growth, known after 1 s of samples. After a stop: what ~40 s of play needs at the measured speed (2-10 s); a stop within 10 s of a start waits at most the start reserve (2 s when the download keeps up). Emulator (vesper_readahead, the Go fake provider on the PC, 70 Mbit/s film and a 9.5 Mbit/s one served at a steady 1.3x, IPTV off), time from the Play press to the picture: 1298 1.50 s / 1.04 s (0.5 s buffered); 1300 (5 s reserve below 1.5x) 4.95 s / 2.38 s; with 2 s from 1.1x 2.80 s (twice) / 1.86 s; no stop in the first 30 s in any of them. Resume at ~60 s: 1298 6.88 s (opened at 0:00, sought, buffered again), 1300 5.60 s straight at the saved place. Strict provider (refuse=403, dips to 0.4x): 1298 and 1300 alike, one connection, no freeze. The 2 s reserve costs ~1.3 s over 1298 on that link (first data ~1.1 s, then 2 s of film at 1.3x).

**The brake + one connection for IPTV (1.0.76, 2026-12-13).** Kal-el23's clients: big IPTV movies froze in VesperTV
(VLC too), played in Vimu on the same box. Measured on the owner's Homatics, a fake provider on the box itself
(Go server, 8 min 4K HEVC film at 108.8 Mbit/s, dips to 0.4x): Vimu = 1 connection, one GET for the whole film, ~8 s
(~110 MB) ahead, plays what arrives; build 1293 = 35 connections for one film, 22 of them in 15 s at the first dip.
Provider that closes the older connection: 107 connections, 104 kicks, buffer 14.5 -> 2.7 s. Provider that answers 403 to
a second one: 128 opens, 517 refusals, every restart came back with 2 workers: buffer empty, an 88 s freeze to the end of
the test; Vimu played on. Now: Faster downloads is two switches, **Media Hub** (on) and **IPTV** (off = never a second
connection, whatever the account says; turning it on is refused when every playlist allows 1, else asked,
`FasterDownloadsCheck`), and `ReadAhead` has a brake: while 2+ connections run, ANY failure or early end = one connection
for the rest of the film, restarts and seeks included; trouble on a lone connection = no second one either; at most 6
unplanned opens a minute (retries, restarts after a failure, an added connection; a viewer's seek and a healthy hop to the
next 8 MB piece are free). Log: `one connection for this film: HTTP 403 on connection 2`. To refine: a network blip on a
lone Media Hub connection also rules out a second one for that film.

**Now (+956): several connections into a 64 MB memory ring.** The storage version (+954/+955,
below) worked as designed but froze on the owner's Homatics: with 3 connections at 114 Mbit/s
for an 80 Mbit/s file, the box wrote the ring file at 15 MB/s but read it back at only 6 MB/s
(`/proc/vmstat` pgpgin/pgpgout over 5 s; memory full, swap 811/819 MB, so the written pages left
the page cache before the player reached them). Storage held 1:30-2:40 of the movie while the
player refilled at ~0.7x real time: 10 s playing, 10-20 s frozen. The connections were the part
that worked (56 -> 86 -> 114 Mbit/s on TorBox), so the ring moved to memory: `Tuning.windowBytes`
64 MB of 1 MB direct `ByteBuffer`s (allocated as first written, dropped on release; on Android
these are Java heap, see the 2026-12-13 section), segments 8 MB, 4 MB kept behind, 8 MB wait gap. No storage, no flash wear, no free-space
rule. Setting renamed **Faster downloads for big files** (same key `vesper_read_ahead`); Send log
says `read-ahead on, up to 64 MB in memory` and `+ m:ss read ahead (3 connections)`. Lost: minutes
of cushion (memory ring + the player's 192 MB = ~25 s at 80 Mbit/s). If a box with plenty of RAM
ever needs minutes again, storage only works where the page cache holds the ring.

The history below describes the storage version; the segment / connection logic is unchanged.

Owner's Homatics, 2026-11-21: a Media Hub 4K remux (52 GB, 65 Mbit/s average) froze twice at
46:18 (10.6 s) and 47:05 (19 s). Send log: "download slower than the file: source or network"
(51-57 Mbit/s over the minute before, Wi-Fi 6 at 1200 Mbit/s, so the source). The movie buffer is
Java heap: `BufferBudget.onDemandBytes` gave 192 MB (half the 384 MB heap) = ~24 s of that file,
and the slowdown lasted ~3 minutes. Over the first 46 minutes the source had sent 60-80 Mbit/s, more
than the file needed: a bigger buffer would have filled then. RAM can't give minutes (Java heap), so
the read-ahead goes to storage. Owner: "Yes" to automatic for big files + a setting.

## How it works
- `ReadAhead.java` (vendored player): one per progressive HTTP asset (`StreamStats.readAhead`,
  created in `HttpVideoAsset.getMediaSourceFactory`, files under `cacheDir/readahead/`). Off until
  armed. Armed = a ring file of 4 GB (`WINDOW_BYTES`) and a background connection
  ("VesperReadAhead" thread) downloading from the reader's position, at most one window ahead
  (`readPos - KEEP_BEHIND + window`; 32 MB kept behind for small steps back).
- The download runs in 32 MB segments (`Tuning.segmentBytes`), claimed in order, each written at
  its place in the ring; the reader sees the contiguous part (`availableEnd`). One connection keeps
  reading on while its next segment follows on.
- **More connections** (owner, same night: a 94.5 GB / 80 Mbit/s file got 41-65 Mbit/s on one
  connection; "TorBox does not limit connections"): every 15 s the download speed is sampled. Slower
  than the file needs (Dart passes `fileMbps`) and less than half the window ahead -> a second, then
  a third connection (`maxConnections` 3) fetches the next segments. The sample after each step
  decides: under 15 % more = "no gain", back to the count before and no new try for 5 minutes. A
  sample during which the window was full is ignored. Send log: `VodBuffer: read-ahead 45 Mbit/s, the
  file needs 80: adding connection 2`, then `2 connections: 88 Mbit/s (1 less: 45)` or `... no gain
  ..., back to 1`; summaries say `(2 connections)`. More connections only with a known length.
- `ReadAheadDataSource.java` wraps `LiveReconnectDataSource` (made by a factory) for progressive
  files. Armed: reads come from the ring (waits for the download; interrupts end the wait).
  Switched on mid-read: the reader's open connection is handed over (`ReadAhead.adopt`) and carries
  on as the first download connection, so there's no reconnect (the 94.5 GB test froze 8.3 s at 0:00
  partly from reconnecting 5 s in). Switched off mid-read (`ReadAhead.STOPPED`): a new direct
  connection opens at that byte.
- An open inside [base, downloaded + 16 MB] reads the ring; outside, an unbounded open (a seek)
  restarts the download there, a bounded one (an index probe at the end of the file) reads the
  network directly without restarting.
- The download's own connection comes from the same `DefaultHttpDataSource.Factory`: same headers,
  counted in `StreamStats` (Send log's download speed is the read-ahead's then). Errors retry after
  1/2/4/8/8/8 s, then the reader gets the error (ExoPlayer's load retry reopens = restart); 404 / 410
  / 416 at once.
- Released (thread stopped, file deleted) on `VideoPlayer.dispose` (after `exoPlayer.release()`),
  `replaceNativeStream` (live zap), `attachStreamStats` of another asset, and
  `setOnDemandBuffering(false)`. `arm()` deletes leftover `readahead-*` files (a crash).
- Refused (Send log reason): not a single file, a loopback host (the network folder's local server),
  under 8 GB free (`MIN_FREE_BYTES`), not a movie / episode.

## Who arms it
Dart `VodStallLog._readAhead`: once per player, when `VodStallTracker.fileMbps` (size / duration,
known ~5 s after the start) is >= 40 Mbit/s (`readAheadMbps`: remuxes; a 4K WEB-DL at 15-25 keeps
up from memory) and Settings > Playback > Movies & TV Shows > **Read ahead to storage** is on
(`vesper_read_ahead`, on by default, device-only: `_transferOnlySkipPrefixes`, kept by backups;
`VodBuffering.readAhead`). `StatsBridge` method `setReadAhead {playerId, on}` -> `{on, reason?,
windowMb}`.

**Any file that falls behind (2026-11-29, LOG-88RB32 + owner: "extend that feature to all files ... only if your IPTV provider gives you more than 1 connection")**: a KPN box's 6.3 Mbit/s episode came in at 3.2-5.4 Mbit/s and froze at 0:34 / 1:21 while another player (Golku) played it. Now `VodStallLog._readAhead` also arms a smaller file once `VodStallTracker.downloadBehind` (a freeze with the download slower than the file, or the 4th+ look with under 8 s buffered and the last 10 s slower than 90 % of the file), and only when its source allows 2+ connections: `PlaybackService._readAheadConnections` = 3 for a Media Hub source, the playlist's Xtream `max_connections` (`PlaylistProfile.maxConnections`), 3 for an account that reports "0" (= unlimited, owner: "0 can be counted as unlimited"; `PlaylistProfile.unlimitedConnections`, Playlists shows Max connections: Unlimited), null (= off) for M3U / unknown. `VodStallLog.readAheadPlan` decides; `setReadAhead` now takes `maxConnections` (native `ReadAhead.setMaxConnections`, 1-3: a second connection on a 1-connection account cuts the first). Big files: 3, fewer when the account says so. Settings row renamed **Faster downloads** (8 languages). Log: `VodBuffer: read-ahead on (download slower than the file), up to 2 connections` / `... read-ahead not used: the subscription allows 1 connection`. Not box-tested.

**Two switches (2026-12-13, 1.0.76; owner: "Fast download should be off by default for IPTV a separate one for media hub is fine since they don't have the same kind of restrictions")**: **Faster downloads: Media Hub** (`vesper_read_ahead`, on: unchanged; off = no read-ahead) and **Faster downloads: IPTV** (`vesper_iptv_read_ahead`, off, device-only like the other). IPTV off = never more than ONE connection for a provider's file, whatever the account's limit says: a big file still reads ahead on that one, a smaller one is left alone. IPTV on = the account's limit; unknown (M3U) = 3 for a big file (the viewer said it allows more than one), off for a smaller one. `PlaybackService.readAheadSourceOf` says whose file it is: an IPTV copy picked in a Media Hub title's Sources plays as a Media Hub title but is the provider's file (`HubIptvSources.playlistOfCopy`; it got 3 connections before). `VodStallLog.readAheadPlan` decides; log `..., up to 1 connection (Faster downloads: IPTV is off)`. test/vod_stall_log_test.dart. Turning IPTV on is checked first (`FasterDownloadsCheck`, the limits of the viewer's shown playlists): every playlist allows 1 = refused; one allows 2+ = "can take up to 2 / 3" first; unknown only = asks (Cancel focused in both), with the playlists that stay on 1 named. Already on and an account allows 1: the row says "Off for <playlist>: 1 connection". Turning it off never asks. test/faster_downloads_test.dart.

## Send log
`VodBuffer: read-ahead on, up to 4096 MB on storage` / `... not used: only 6.1 GB free`; freezes and
the 5-minute summary say `buffer 23.0 s + 7:52 on storage` (getStats `readAheadOn`, `readAheadMb`,
converted with the file's bitrate); `VodBuffer: read-ahead HTTP 503, retry 1 in 1 s` when the
download has trouble (`readAheadNote`); `readAheadRestarts` = far seeks.

## Cost
Every byte of the movie is written to the box's flash once (52 GB for that remux); a 4 GB file while
playing. Accepted by the owner for big files only.

## Tests
`ReadAheadTest` (native, 11): whole file through the ring, window limit, far seek restart, bounded
probe direct, switch on mid-read keeps the same connection, retry, switch off mid-read + file
deleted, a per-connection limit gets a 2nd connection (bytes still in order), a shared limit drops
it ("no gain"), too little space, loopback. `test/vod_stall_log_test.dart`: the log lines.
+954 (one connection) box-tested: on, but the 80 Mbit/s file's source gave 41-65: froze. +955 adds
the connections and the handover.

## Closing a connection under a read (2026-12-07, LOG-R9AZZH)
`stopWorkersLocked` / `closeLater` close a worker's connection from another thread to end a blocked
read. media3's sources are not made for that: the read that returns next can throw a
NullPointerException (`DefaultBandwidthMeter.onBytesTransferred`, the `DataSpec` already null), which
ended the app on the owner's Homatics. A RuntimeException from open / read is a failed connection
(quiet after a stop, else retried: note `NullPointerException, retry 1 ...`), and nothing leaves a
worker thread (`workerDied`: note `worker stopped: X`, the reader gets an IOException, its next open
starts over). `ReadAheadDataSource` starts no thread; the closer thread already catches everything.
ReadAheadTest +4: stop and seek during a blocked read, a RuntimeException retried, an Error.
