# TV PiP: the playing stream in a corner over other apps (Android TV, 2026-12-13)

Owner: "Selecting it put the current stream on PiP then the user can leave vesper with Home on their
remote"; a viewer wants the game in a corner while a kid watches YouTube. Android TV's own picture in
picture plays no media on most boxes, so VesperTV moves its playing player's picture into a small
window of its own over other apps.

## How it works
- **Same player, same connection.** The vendored plugin's `FloatingPlayer.java` (MethodChannel
  `vespertv/floating_player`: `status`, `start`, `stop`, `setMuted`, `move`) adds a
  `TYPE_APPLICATION_OVERLAY` window (needs *Display over other apps*, `SYSTEM_ALERT_WINDOW`) holding a
  `SurfaceView`, and points the playing ExoPlayer at it (`p.nativeSurfaceHolder` = the window's holder,
  so `NativeVideoSurface.attach` and the texture / platform-view rebinds leave it there:
  `FloatingPlayer.isFloating(player)` guards). Closing hands the picture back to the player's own holder
  (or `restoreOwnOutput()`). No reload, no second provider connection.
- **Window**: 25 / 33 / 42 % of the screen width (S / M / L), the video's shape, 5 % from the corner,
  title "VesperTV PiP". Flags: `FLAG_NOT_FOCUSABLE` (the remote stays with the app in front) +
  `NOT_TOUCH_MODAL`; a click (air mouse) opens VesperTV.
  - **Not `FLAG_NOT_TOUCHABLE`** (box 1291, owner's Homatics, 2026-12-13): Android 12+ caps an untrusted
    overlay that lets touches through at alpha 0.8, and over the Amlogic's video plane the picture sat
    under an 80 % black layer (`dumpsys window`: `alpha=0.8`; screencap looked perfect).
  - **The SurfaceView is on top of its window** (`setZOrderOnTop`): below its window it adds a black
    "Background for SurfaceView" layer (SurfaceFlinger, CLIENT composition), which was that black layer.
    The window itself draws nothing (transparent).
- `FloatingPlayerService.java`: foreground service type `mediaPlayback` (ID 47641, channel
  `vespertv_pip`) while the window shows; notification buttons Sound on / off, Back to VesperTV, Close.
  `onTaskRemoved` closes the window.
- Every 30 s the window reports frames shown / dropped, video size, window size, decoder. A player error
  4000-4999 (decoder) closes the window: the box's only 4K decoder taken by another app.

## In VesperTV (Dart)
- `lib/services/tv_pip.dart` (`TvPip`, `supported` = Android TV boxes): `start` / `end(why, handBack,
  stop)`, `move` (corner / size while floating), `setSound`, `floats(controller)`, `floating` (the
  channel). Anything else playing in VesperTV ends it (`_onPlayback`). Home / another app: video_player
  pauses its players on `paused`, the window's is played again (`_onPaused`). Back in VesperTV: the
  window closes and the stream is full screen (`_cameBack`; a profile due to relock asks its PIN first and
  the window closes) - only when the viewer really left: `MainActivity.onUserLeaveHint` ->
  `FloatingPlayer.noteUserLeft()`, asked with `takeUserLeft`. The TV's notification panel, quick settings
  or a permission page stop VesperTV too but give no hint: the window stays floating (box 1293: closing
  the notification panel took it full screen). The decoder-taken notice shows when VesperTV is next on screen.
- Player options row tile **PiP** (`pip`) opens `showTvPipPanel` (`lib/widgets/tv_pip_panel.dart`,
  owner: "I wasn't asked which corner"): the four corners as a 2x2, the last one used focused (OK twice =
  start), Size S / M / L, Sound off / on, remembered (device-only keys `vesper_pip_corner` / `_size` /
  `_sound`, never synced). First time: `askTvPipPermission` explains and opens Android's page.
  Starting it goes back to the guide / page and shows for 7 s "Press Home to leave VesperTV. OK on the
  channel brings it back to full screen."
- While it floats:
  - the guide's preview box = the channel's logo + "Playing in PiP" (`TvPipPlaceholder` in
    `VideoPlayerPane`);
  - a **PiP** tab first in the top pill / on top of the left column (`_openPipMenu` -> `showTvPipMenu`):
    Full screen, Move to another corner, Sound on / off, Close PiP (a live channel carries on in the
    preview, a movie stops);
    Home's own top pill has it too (same menu; Close PiP there without Home's mini player stops the channel
    and leaves it resumable: only its sound would go on);
  - a full screen opened on its channel (OK on the channel or the preview, the menu) closes the window
    and takes the picture back (`PlayerScreen.initState`);
  - Movies / TV Shows / Media Hub / Home don't park it (`_parkLiveChannel`, `_parkMini`); Preview on
    highlight, Home's mini player and card trailers (sound) stay quiet (owner: only something the viewer
    really plays ends it).
- `NativeVideoSurface.floatAway` / `floatBack`: the hole of a floating player is skipped.

## Where it isn't offered
`TvPip.offers` (the player's tile; everything else follows the window): only Android TV boxes (`supported`: not
phones, computers, Apple), only when the box allows Display over other apps or has Android's page for it (`possible`,
asked through `GoalOverlayProbe` at start and on each return; some Fire TVs have neither), never on a kids profile (the
window would play on over every app), for a trailer or for a channel without a picture (radio). Leaving VesperTV with Back at the tabs is an exit: it stops playback, so the window goes.

## Send log
`TvPip: <channel> in the window (bottomRight, medium, sound off; window alpha 1, video on top, no
background layer)`, `TvPip: floating 30 s: last 30 s 750 frames shown, 0 dropped, video 1280x720 in a
634x357 window, decoder c2...`, `TvPip: window closed (back in VesperTV) after 42 s: ...`, `TvPip: moved
to topLeft, small`, `TvPip: sound on`, `TvPip: player error while floating: ...`. logcat tag `VesperPip`.

## Who brings VesperTV back (diagnostics)
HVACMike (onn 4K Pro, Google TV, LOG-RGYBPY): Home with the window up, then VesperTV in front again by itself 2-5 s
later, three times; nothing said who. Every intent of ours that opens VesperTV now carries `vesper_from` (`pip_click`:
the window clicked, logcat `VesperPip: window clicked, opening VesperTV`; `pip_notification`; `music`;
`music_server_notification`; `recorder_notification`; `episode_notification`; `sports_notification`; AutoStart's own
extra as `autostart:<why>`). `AppFront.kt` notes the first resume after an onStop: that extra, else the intent's
referrer (launcher / another app), else "no new intent" (the task came back by itself); action + flags. Dart's
`AppFront` (lib/services/app_front.dart) logs `AppFront: back in front from ...` on every return, and `TvPip._cameBack`
`TvPip: back in VesperTV while floating, brought by ...`. No behaviour change.
## Android's own picture in picture (the fallback)
Google TV's own home screen hides other apps' overlay windows: the window kept playing but wasn't drawn there (it showed
again over his own launcher / other apps) (HVACMike, onn 4K Pro, Android 14, 2026-12-16). Some Fire TVs have no Display
over other apps at all (`possible` false = no PiP offered before). Settings > Playback > Player > **PiP window style**
(TV boxes, device-only `vesper_pip_style`): Automatic (default) = VesperTV's window when Display over other apps is
allowed (or Android's page for it exists), else Android's picture in picture; VesperTV's window; Android's picture in
picture. `resolveTvPipStyle`; `TvPip.offers` = either one available (kids profiles still never). A forced style the
box can't do falls back to the other (box 1322, owner's Homatics: Android 14 but no `android.software.picture_in_picture`
in `pm list features`, so "Android's picture in picture" made the PiP tile vanish): log `TvPip: style android chosen
but not on this box (the box has no picture in picture): using VesperTV's window`, and the other way round. Settings
greys a choice the box doesn't offer ("This box doesn't offer it") and the help ends with "On this box: <style>".
Android's PiP (`TvSystemPip.kt` + lib/services/tv_system_pip.dart, channel `vespertv/tv_system_pip`): offered on a TV
box with FEATURE_PICTURE_IN_PICTURE and Android 14+, or Fire OS on Android 7+ (no params before 8). The player's PiP
tile skips the corner panel and puts the whole activity in PiP with the video's aspect (`_openSystemPip`); the player
shows only its picture (`TvSystemPip.active` -> PlayerScreen's `inPip`, the phone path's builder), Home keeps it
there. Back to full size (`modeChanged` false while started) = the player as it was; closed (the activity stops while
in PiP, or leaves PiP stopped) = `closed` -> the stream stops and the player closes. While small, an early key handler
swallows every key (Android sends the remote to its PiP menu anyway). The phone's PiP (`PhonePictureInPicture.kt`)
stays a separate path, off on TV. Send log: `TvPip: style Android's picture in picture (choice automatic; no Display
over other apps; Android's PiP available)`, `TvSystemPip: offered / not offered (why)`, `in / back to full screen /
closed`; logcat `VesperSysPip`. Not run on a box or an emulator yet (the Android TV emulator didn't start in this
session): check the native video surface follows the PiP size, sound, closing from the PiP menu.

## Limits
- The TV's notification panel doesn't list the PiP notification (a low-importance ongoing one, owner's
  Homatics): its buttons can't be reached there; the PiP tab covers them.
- Android's own Settings app and some system pages hide overlay windows while they are open (Android
  rule). On the emulator the TV notification panel opens under the window.
- The window is drawn over VesperTV too (it floats while the viewer browses).
- Not Multiview tiles, recordings, phones (phones keep Android's own picture in picture), Apple TV.

## Tests
`test/tv_pip_test.dart` (11: the panel's 2x2 + Size / Sound + Back, the placeholder, floats only for its
own player, move / sound reach Android, card trailers quiet while it floats, the closing summary line).
Emulator (Android TV 16): permission page, window over the launcher / Play Store, back = full screen on
the same connection, panel, PiP tab + menu, corner move while floating (window gravity + size in `dumpsys
window`), notification actions listed. Box 1291 (Homatics): frames fine, picture almost black (alpha 0.8,
fixed in 1293). Not run: the texture (Compatibility video) player, notification buttons pressed.
