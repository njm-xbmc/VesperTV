import '../utils/focus_look.dart';
import '../utils/refined_finish.dart';
import 'player_options_order.dart';
import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/channel_name_events.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

import '../models/channel.dart';
import '../models/epg_program.dart';
import '../services/app_preferences.dart';
import '../services/epg_service.dart';
import '../services/display_match.dart';
import '../services/playback_service.dart';
import 'tv_pip_panel.dart';
import '../services/tv_pip.dart';
import '../services/playlist_manager.dart';
import '../services/addon_service.dart';
import '../services/storage_service.dart';
import '../services/subtitle_delay.dart';
import '../services/subtitle_tracks.dart';
import '../utils/subtitle_style.dart';
import '../services/audio_track_preferences.dart';
import '../services/catchup_session.dart';
import '../services/tuliprox.dart';
import '../services/vod_buffering.dart';
import '../utils/time_format.dart';
import '../utils/video_quality.dart';
import 'audio_delay_adjuster.dart';
import 'subtitle_delay_adjuster.dart';
import 'data_pool_card.dart';
import 'epg_guide.dart';
import 'guide_updating_cue.dart';
import 'gold_tag.dart';
import 'hold_to_activate.dart';
import 'live_buffer_picker.dart';
import 'native_video_hole.dart';
import 'rec_cue.dart';
import 'player_bar_title.dart';
import 'tv_menu_tile.dart';
import '../l10n/l10n.dart';
import 'radio_screen.dart';
import '../utils/app_store.dart';
import '../utils/scrub_steps.dart';
import '../utils/skip_step.dart';
import 'skip_step_picker.dart';
import 'sleep_timer_picker.dart';
import 'player_pill.dart';
import '../services/live_timeshift.dart';
import '../services/playback_speed.dart';
import '../utils/video_fit.dart';
import 'speed_picker.dart';

/// Renders whatever [PlaybackService] is currently playing.
///
/// Purely presentational — it doesn't own a controller or start playback
/// itself; call `context.read<PlaybackService>().play(channel)` to start
/// something, and every mounted [VideoPlayerPane] (inline pane, fullscreen
/// screen, mini-player) reflects the same live video.
class VideoPlayerPane extends StatelessWidget {
  const VideoPlayerPane(
      {super.key,
      this.showEpgBar = true,
      this.showControls = true,
      this.fit = VideoFit.fit,
      this.showBadges = false,
      this.fullScreen = false,
      this.switchButtonFocusNode});

  /// The full-screen player: the radio screen (an audio-only channel)
  /// drifts and dims there; the previews get a still, compact one.
  final bool fullScreen;

  /// HD / FHD / 4K + frame rate pills in the top-right corner, for the
  /// small previews (Settings > Interface > Live TV > Quality on the
  /// preview); the full-screen player has them in its bar.
  final bool showBadges;

  /// How the picture is sized in the pane — the fullscreen player's
  /// picture button (fit, stretched, crop, zooms). Not clipped here: the
  /// pane is the whole screen there, the display edge does the cropping (a
  /// clip on a platform view costs weak boxes a lot).
  final VideoFit fit;

  final bool showEpgBar;

  /// [PlayerScreen] renders its own auto-hiding controls overlay (so the
  /// seek bar can't permanently steal D-pad focus) and just wants the bare
  /// video here — pass false there.
  final bool showControls;

  /// [PlayerScreen] needs to know when this button has focus (and be able
  /// to move focus onto/off of it itself) so its own D-pad handling can
  /// treat it as a third explicit zone alongside its top/bottom bars,
  /// rather than leaving it to Flutter's directional focus search — that
  /// search isn't bounded to "the bar you're currently in" the way you'd
  /// expect, and was confirmed to jump straight from the bottom bar to the
  /// top bar, skipping this button entirely, once it existed as a third
  /// focusable thing geometrically between two very differently-shaped
  /// full-width bars. Null (this pane's small inline preview instances,
  /// tv_home_screen.dart/home_screen.dart) just falls back to an internal,
  /// non-autofocusing node — those have no such handling and shouldn't
  /// steal focus for an errored preview tile anyway.
  final FocusNode? switchButtonFocusNode;

  /// Sizes the video for [fit] (black bars, stretched, cropped or zoomed).
  /// The same widgets every time, so a new mode never recreates the
  /// platform view.
  Widget _fit(double ratio, Widget child) => LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          if (!w.isFinite || !h.isFinite || h == 0) return child;
          final size = fit.sizeIn(Size(w, h), ratio);
          return OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: SizedBox.fromSize(size: size, child: child),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackService>();
    final channel = playback.currentChannel;
    final controller = playback.controller;

    // Mid-switch: the old player is still being released (see
    // PlaybackService.switching) — loading, not "nothing playing".
    if (controller == null && playback.switching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (channel == null || controller == null) {
      // play() can refuse before anything starts (a disabled playlist):
      // say why instead of "Select a channel".
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(playback.error ?? tr('Select a channel to start watching'),
            textAlign: TextAlign.center),
      ));
    }

    if (playback.error != null) {
      // Reached only once this playlist's own connection attempt *and*
      // its backup servers (see PlaylistProfile.backupServers) have both
      // already failed — a manually-linked channel on another playlist
      // (see PlayerControls.linkedChannel's doc comment) is offered here
      // front-and-center, since at this point this playlist genuinely has
      // nothing left to try on its own.
      final channelLink =
          context.watch<PlaylistManager>().channelLinkFor(channel);
      final linkedChannel = channelLink == null
          ? null
          : context.read<PlaylistManager>().resolveChannelLink(channelLink);
      // 48 px sides + width cap: a long message ran past both edges of a
      // TV with overscan (Formuler photo, 2026-10-21).
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // An event channel opened before its event: when it starts,
              // not the provider's 404.
              Text(
                  eventNotStartedMessage(channel.name, playback.error!) ??
                      friendlyPlaybackError(playback.error!),
                  textAlign: TextAlign.center),
              if (linkedChannel != null) ...[
                const SizedBox(height: 16),
                _SwitchToLinkedChannelButton(
                  focusNode: switchButtonFocusNode,
                  label: tr('Switch to {p}: {name}', {
                    'p': context
                        .read<PlaylistManager>()
                        .playlistNameFor(linkedChannel.playlistId),
                    'name': linkedChannel.name
                  }),
                  onPressed: () =>
                      context.read<PlaybackService>().play(linkedChannel),
                ),
              ],
              const SizedBox(height: 12),
              // Always shown (not collapsed): user reports arrive as a
              // photo of the TV, and the raw error is what diagnoses them.
              Text(tr('Technical details'),
                  style: const TextStyle(fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 4),
              Text(
                playback.error!,
                textAlign: TextAlign.center,
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white54),
              ),
            ],
          ),
        ),
      );
    }

    return FutureBuilder<void>(
      future: playback.initFuture,
      builder: (context, snapshot) {
        if (!controller.value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // rawId, not the composite `id` — see
            // PlaylistManager.knownChannelIdsFor's doc comment.
            if (showEpgBar) EpgGuide(channelId: channel.epgId),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Plain AspectRatio again — the FittedBox-at-native-size
                  // workaround tried here was for the stock `video_player`
                  // package's Texture-stretch bug specifically, which is
                  // exactly what switching to `video_player_hdr`'s
                  // platform-view rendering is meant to avoid needing a
                  // workaround for at all.
                  _fit(
                    controller.value.aspectRatio == 0
                        ? 16 / 9
                        : controller.value.aspectRatio,
                    AspectRatio(
                      aspectRatio: controller.value.aspectRatio == 0
                          ? 16 / 9
                          : controller.value.aspectRatio,
                      // Keyed to the controller instance — confirmed on
                      // real hardware as the cause of a frozen frame
                      // surviving a channel switch: with no key here,
                      // Flutter sees "same widget type, same position"
                      // when a new controller replaces the old one and
                      // tries to update the existing platform view
                      // element in place instead of tearing it down and
                      // creating a fresh one. On this device's renderer
                      // that in-place rebind doesn't actually take — the
                      // native surface keeps showing whatever the
                      // previous channel last painted. Same fix shape as
                      // Group Management's checkbox stale-repaint bug
                      // earlier this session: force element recreation
                      // via a changing key instead of relying on an
                      // in-place update this hardware silently drops.
                      // Native video surface (beta): a hole the
                      // SurfaceView behind Flutter shows through.
                      child: ValueListenableBuilder<Channel?>(
                        valueListenable: TvPip.instance.floating,
                        builder: (context, _, __) => TvPip.instance
                                .floats(controller)
                            // In the PiP window: its logo and "Playing in
                            // PiP" here (OK = full screen again).
                            ? TvPipPlaceholder(
                                channel: playback.liveChannel ?? channel)
                            : PlaybackService.drawsNativeSurface(controller)
                                ? NativeVideoHole(
                                    // The plugin player id; no public getter.
                                    // ignore: invalid_use_of_visible_for_testing_member
                                    playerId: controller.textureId,
                                    key: ObjectKey(controller))
                                : VideoPlayerHdr(controller,
                                    key: ObjectKey(controller)),
                      ),
                    ),
                  ),
                  // A reconnect (either a manual Reload or an automatic
                  // backup-server retry) used to replace this whole pane
                  // with a plain `Center` — the frozen last frame has no
                  // reason to disappear while a fresh connection comes up
                  // behind it, and a full black takeover read as a crash,
                  // not a recovery in progress (reported directly: "looks
                  // less like Windows restart"). A small floating card is
                  // the same translucent-scrim look the Recall picker
                  // already uses, just centered over the video instead of
                  // anchored to the controls bar.
                  // Radio channels (sound, no video track): logo, name and
                  // guide instead of the last picture of the channel before.
                  Positioned.fill(
                    child: RadioLayer(
                      controller: controller,
                      channel: playback.liveChannel ?? channel,
                      full: fullScreen,
                      showGuide: playback.catchup == null,
                    ),
                  ),
                  if (playback.reconnectStatus != null)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 22),
                        decoration: RefinedFinish.decorate(
                            context,
                            BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.62),
                              borderRadius: BorderRadius.circular(16),
                            )),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                                width: 28,
                                height: 28,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)),
                            const SizedBox(height: 16),
                            Text(playback.reconnectStatus!,
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  if (showBadges)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IgnorePointer(
                          child: _QualityBadge(controller: controller)),
                    ),
                  if (showControls)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: PlayerControls(
                        controller: controller,
                        title: channel.name,
                        // rawId, not the composite `id` — see
                        // PlaylistManager.knownChannelIdsFor's doc comment.
                        channelId: channel.epgId,
                        isLive: channel.isLive,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Takes an externally-owned [FocusNode] when the caller needs to drive/
/// observe this button's focus itself (see
/// [VideoPlayerPane.switchButtonFocusNode]'s doc comment — [PlayerScreen]
/// is the only such caller) and requests focus for it once this widget is
/// actually built. A plain `autofocus: true` isn't reliable here: whoever
/// hosts this pane typically claims focus for its own key handling well
/// before a stream error (and this button) can exist, so an ambient
/// autofocus flag has nothing to preempt at that point. Falls back to an
/// owned, non-autofocusing node when none is supplied, for this pane's
/// small inline preview instances that have no need for any of this.
class _SwitchToLinkedChannelButton extends StatefulWidget {
  const _SwitchToLinkedChannelButton(
      {required this.label, required this.onPressed, this.focusNode});

  final String label;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  State<_SwitchToLinkedChannelButton> createState() =>
      _SwitchToLinkedChannelButtonState();
}

class _SwitchToLinkedChannelButtonState
    extends State<_SwitchToLinkedChannelButton> {
  FocusNode? _ownedFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownedFocusNode ??= FocusNode(debugLabel: 'switch-to-linked-channel'));

  @override
  void initState() {
    super.initState();
    if (widget.focusNode != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => widget.focusNode!.requestFocus());
    }
  }

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      focusNode: _focusNode,
      icon: const Icon(Icons.swap_horiz),
      label: Text(widget.label),
      onPressed: widget.onPressed,
    );
  }
}

/// Translates the handful of raw platform exceptions actually seen in the
/// wild into something a viewer can act on. Confirmed on real hardware
/// (a Formuler box) via a `MediaCodecVideoRenderer` error dumping a 4K
/// HEVC 10-bit HDR (`ColorInfo(BT2020, ..., ST2084 PQ, ..., 10bit)`)
/// stream's format — the device's decoder reports the format as
/// supported (`format_supported=YES`) but still fails to actually decode
/// it. That's a real hardware/driver limitation on that box, not
/// something `video_player`/Flutter can route around — no amount of app
/// code makes an incapable decoder chip decode 10-bit HDR. This just
/// stops surfacing that as a raw stack-trace-shaped string.
String friendlyPlaybackError(String raw) {
  // Tuliprox said why it served no stream (X-Tuliprox-Fallback): its words,
  // plus channels already playing on the server that can be joined.
  final reason = tuliproxReasonOf(raw);
  final said = reason == null ? null : tuliproxFallbackMessage(reason);
  if (said != null) return said;
  // No decoder for the video at all (ExoPlayerEventListener's
  // [UNSUPPORTED_VIDEO: mime codecs size] tag). Dolby Vision profile 5/7 is
  // the usual one: profile 8 already plays as HDR10 on a plain HEVC decoder.
  if (raw.contains('[UNSUPPORTED_VIDEO: video/dolby-vision')) {
    return tr(
        "This is a Dolby Vision video, and this device can't play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.");
  }
  // ExoPlayerEventListener.restartLooping: kept failing and restarting, and
  // a fresh reload didn't hold either (PlaybackService._watchRestartLoop).
  if (raw.contains('[RESTART_LOOP')) {
    return tr(
        'This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.');
  }
  // The video's protection can't be opened here (ExoPlayerEventListener's
  // [UNSUPPORTED_DRM: ...] tag: every video track unsupported for its DRM),
  // not the codec: a 320x240 H.264 track is decodable anywhere (LOG-SWFYNR).
  if (raw.contains('[UNSUPPORTED_DRM:')) {
    return tr(
        "This channel's protection (DRM) couldn't be opened on this device, so its picture can't play. Check that your playlist's keys for it are current; if another app plays it here, please report it with a photo of the technical details below.");
  }
  // ExoPlayer's DRM errors (6000s): the playlist's ClearKey keys are wrong
  // or old, the license server refused, or the box has no such DRM.
  if (raw.contains('ERROR_CODE_DRM_')) {
    return tr(
        "This channel is protected (DRM) and couldn't be unlocked. The keys in your playlist may be out of date, or this device can't play this kind of protection.");
  }
  if (isDecoderPlaybackError(raw)) {
    return tr(
        'This device\'s video decoder couldn\'t play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.');
  }
  // What the link really served (PlaybackService._sniffUnreadable).
  final reply = RegExp(r'\[SOURCE_REPLY:(\w+)[^\]]*\] ?(.*)').firstMatch(raw);
  // A manifest (HLS / DASH) is the video, never "a message": the normal
  // error below.
  if (reply != null && reply[1] != 'dash' && reply[1] != 'hls') {
    // A success status with no body (sniffStream): the server sent nothing.
    if (reply[1] == 'empty') {
      return tr(
          'The server sent an empty answer instead of the video. This channel may only play in its own country.');
    }
    if (reply[1] == 'binary') {
      return tr(
          'This file\'s format can\'t be played here. Try another stream (an MKV or MP4 one).');
    }
    final said = reply[2]?.trim() ?? '';
    return [
      tr('Your source sent a message instead of the video:'),
      if (said.isNotEmpty) '"$said"',
      appStoreBuild
          ? tr(
              'Check your source (plan limits, active downloads), or pick another stream.')
          : tr(
              'Check your source or debrid account (plan limits, active downloads), or pick another stream.'),
    ].join('\n');
  }
  final status = httpStatusFromPlaybackError(raw);
  if (status != null) {
    final hint = status >= 500
        ? tr('The provider\'s server had a problem. Try again in a moment.')
        : status == 401 || status == 403
            ? tr(
                'The provider refused the stream: check that your account is active and not already in use on another device.')
            : status == 404 || status == 410
                ? tr(
                    'The provider has no stream at this address: the channel or title may have been removed.')
                : tr('The provider rejected the request.');
    return '${tr('Server error {code}', {'code': '$status'})}\n$hint';
  }
  if (_isDnsLookupFailure(raw)) {
    return tr(
        'Couldn\'t find the provider\'s server address. Check your internet connection or DNS settings, or try again later.');
  }
  if (raw.contains('ERROR_CODE_IO_NETWORK_CONNECTION_FAILED') ||
      raw.contains('ERROR_CODE_IO_NETWORK_CONNECTION_TIMEOUT')) {
    return tr(
        'Couldn\'t reach the provider\'s server. Check your internet connection, or the server may be down.');
  }
  // Details are printed in full below the message, so only name the code.
  final code = RegExp(r'\[(ERROR_CODE_\w+)\]').firstMatch(raw)?.group(1);
  return tr('Playback error:\n{raw}', {'raw': code ?? tr('unknown error')});
}

bool _isDnsLookupFailure(String raw) {
  final lower = raw.toLowerCase();
  return lower.contains('unknownhostexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('unable to resolve host') ||
      lower.contains('no address associated with hostname') ||
      lower.contains('getaddrinfo failed') ||
      lower.contains('eai_noname') ||
      lower.contains('name or service not known') ||
      lower.contains('nodename nor servname');
}

/// Settings > Playback > Player bar / Options row transparency: the alpha
/// for a background whose alpha at the default 15 % is [base]. 0 % = solid,
/// 15 % = [base], 100 % = clear.
double playerMenuAlpha(double base, int transparency) {
  const d = AppPreferences.defaultPlayerMenuTransparency;
  final t = transparency.clamp(0, 100);
  if (t <= d) return base + (1 - base) * (d - t) / d;
  return base * (100 - t) / (100 - d);
}

/// [c] at [transparency] ([playerMenuAlpha]).
Color playerMenuColor(Color c, int transparency) =>
    c.withValues(alpha: playerMenuAlpha(c.a, transparency));

/// The viewer's Player bar / Options row transparency. Read in a build (it
/// selects; never inside a LayoutBuilder).
int playerBarTransparency(BuildContext context) {
  try {
    return context.select<AppPreferences, int>((p) => p.playerBarTransparency);
  } on ProviderNotFoundException {
    return AppPreferences.defaultPlayerMenuTransparency;
  }
}

int playerOptionsTransparency(BuildContext context) {
  try {
    return context
        .select<AppPreferences, int>((p) => p.playerOptionsTransparency);
  } on ProviderNotFoundException {
    return AppPreferences.defaultPlayerMenuTransparency;
  }
}

/// A seek from these controls: through [playback] when it owns [controller]
/// (a catch-up seek past what's loaded starts a new request, GitHub #31),
/// else on the controller itself.
void _seekOn(PlaybackService? playback, VideoPlayerHdrController controller,
    Duration to) {
  if (playback != null && playback.controller == controller) {
    unawaited(playback.seekPlayer(controller, to));
  } else {
    unawaited(controller.seekTo(to));
  }
}

/// Bottom-anchored playback controls: play/pause, seek bar, elapsed/total
/// duration. Rebuilds on every controller tick via [ValueListenableBuilder]
/// rather than manual `setState` calls. Fullscreen/immersive mode is a
/// screen-level concern (see [PlayerScreen]), not a control-bar one.
class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.controller,
    required this.title,
    required this.channelId,
    required this.isLive,
    this.isFavorite,
    this.onToggleFavorite,
    this.onPrevious,
    this.onNext,
    this.onActivity,
    this.linkedChannel,
    this.channel,
    this.showMore = false,
    this.onToggleMore,
    this.onOpenMultiview,
    this.onPip,
    this.onStreamInfo,
    this.onToggleDataOverlay,
    this.dataOverlayShown = true,
    this.onGameStats,
    this.onPlayOnTv,
    this.playFocusNode,
    this.showActions = true,
    this.optionsRow = false,
    this.leadingOptions = const [],
    this.trailingOptions = const [],
    this.insetForSystemBars = false,
    this.touchLayout = false,
    this.active = true,
    this.liveInfoBar = false,
    this.infoBarButtons = false,
    this.onSchedule,
  });

  /// Remote, live channel: the one bottom info bar ([_buildLiveInfoBar])
  /// instead of the bar + the info card at the top.
  final bool liveInfoBar;

  /// [liveInfoBar] after OK: ☆ / Play-Pause / Channel schedule at the end
  /// of the description line. Off (a zap): display only.
  final bool infoBarButtons;

  /// The info bar's Channel schedule button.
  final VoidCallback? onSchedule;

  /// False while the bar is hidden: it shows a still of the player's value
  /// instead of following it. The position changes every 100 ms, so the
  /// hidden bar rebuilt and a frame was drawn 10 times a second for as long
  /// as anything played full screen (frame cost audit, 2026-11-13). Same
  /// widgets either way: the buttons keep their focus nodes.
  final bool active;

  ValueListenable<VideoPlayerHdrValue> get _value =>
      active ? controller : _Still(controller.value);

  /// Phones / tablets, full-screen player (the iPhone player's look, owner
  /// 2026-11-09): no title (it's in the top bar) and no transport (big
  /// round buttons in the middle of the picture, [PlayerTouchTransport]).
  /// The bar keeps elapsed | seek bar | length, then the badges and the
  /// other buttons at full touch size. TV boxes keep the one-row bar.
  final bool touchLayout;

  /// The full-screen player's bar: kept clear of the system navigation bar
  /// and cutouts (it sat under a phone's 3-button bar, Pixel 10 Pro XL), and
  /// laid out on two lines on a portrait phone.
  final bool insetForSystemBars;

  final VideoPlayerHdrController controller;
  final String title;

  /// Which EPG programme to check remaining time against — only read
  /// when [isLive] is true.
  final String channelId;

  /// Whether [controller]'s own `duration`/`position` should be trusted
  /// at all for the seek bar and skip buttons. Confirmed on real hardware:
  /// some live HLS streams report a small *nonzero* duration here — the
  /// length of their current DVR sliding window (e.g. ~60s), not the
  /// zero/unknown value a clean live stream reports — which made the seek
  /// bar activate and show a constantly-resetting ~1-minute timer instead
  /// of staying hidden the way a real live stream's `duration == 0` case
  /// already did. `video_player_hdr` has no live/VOD signal of its own to
  /// check instead (its `VideoPlayerHdrValue` has no `isLive` field) — so
  /// this comes from the caller, which already knows the channel's
  /// catalog classification (`Channel.isLive`), never from the video
  /// duration. When true, the seek bar/skip buttons/elapsed-duration text
  /// are replaced by the current EPG programme's remaining time instead
  /// (see [_LiveRemainingLabel]) — actually meaningful for a live channel,
  /// unlike a number that resets every minute.
  final bool isLive;

  /// Null hides the favorite button entirely (the shared inline preview
  /// panes don't pass these) — [PlayerScreen] is the one caller that does,
  /// so pressing Down to reveal these controls also surfaces "add to
  /// favorites" for whatever's playing.
  final bool? isFavorite;
  final VoidCallback? onToggleFavorite;

  /// Null hides the button entirely — a movie or live channel has no
  /// previous/next *episode* concept (see PlaybackService.previousUpChannel/
  /// nextUpChannel, both null in that case), and only [PlayerScreen] passes
  /// these at all, same as [onToggleFavorite] above.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Called on every skip-button seek tick (a tap, or each tick of a
  /// held fast-seek) — reported directly: this bar's own auto-hide timer
  /// keeps counting down completely untouched by an in-progress fast-
  /// seek, since nothing about pressing Select on the skip button was
  /// ever wired to reset it. A hold long enough to be worth doing at all
  /// (several seconds, easily past the 6s auto-hide) could have the bar
  /// disappear mid-seek, leaving the user to bring it back and start
  /// over. [PlayerScreen] wires this to the same reset its own Up/Down
  /// handling already calls.
  final VoidCallback? onActivity;

  /// Null hides the button entirely — see [Channel.epgIdOverride]'s
  /// sibling concept, `PlaylistManager.channelLinkFor`: a manually-linked
  /// equivalent channel on another playlist, always offered here
  /// (whether or not anything's currently wrong) as a one-press manual
  /// failover, requested directly for exactly the case a shared/rebranded
  /// provider outage takes one playlist down but not another. Deliberately
  /// not automatic — see [VideoPlayerPane]'s own error-state version of
  /// this same button for why the app can't yet tell a genuine outage
  /// apart from an ordinary rebuffer on its own.
  final Channel? linkedChannel;

  /// The live channel actually playing — only used to exclude it from its
  /// own Recall history below. Null hides that button entirely, same
  /// convention as [onToggleFavorite]/[linkedChannel] — the shared inline
  /// preview panes don't pass it.
  final Channel? channel;

  /// Whether the secondary ("more") action row — Recall, Reload, audio
  /// track, linked-channel failover — is currently expanded. Owned by the
  /// caller (`PlayerScreen`'s `_moreVisible`), same "parent owns bar
  /// visibility" convention [PlayerScreen] already uses for its own top/
  /// bottom bars — this widget stays presentational, not stateful.
  final bool showMore;

  /// Reveals/hides the secondary row — null (the default, and what
  /// `VideoPlayerPane`'s own bare inline construction passes implicitly by
  /// omission) hides the chevron hint entirely, so a caller that hasn't
  /// wired this up gets the unchanged single-row layout rather than a
  /// chevron that does nothing.
  final VoidCallback? onToggleMore;

  /// Opens Multiview with whatever's currently playing already loaded as
  /// the first cell — lives in the secondary row, gated at the call site
  /// (live channels and recordings).
  /// Null hides the button entirely, same convention as every other
  /// optional action here; kept as a callback rather than this widget
  /// importing `MultiviewScreen` itself and navigating directly, so this
  /// file stays navigation-agnostic — [PlayerScreen] owns the actual
  /// `Navigator.push`.
  final VoidCallback? onOpenMultiview;

  /// TV boxes: the picture to a small window over other apps (TvPip). Null
  /// hides the tile.
  final VoidCallback? onPip;

  /// [touchLayout]: the Data pool card (Settings > Advanced > Info and tips >
  /// Data pool display). A remote opens it from the options row's Stream
  /// info; a phone had no way to (owner, 2026-11-29). Null hides it.
  final VoidCallback? onStreamInfo;

  /// [touchLayout]: the pill's More > Hide overlay / Show overlay, while
  /// Settings > Data pool overlay is on. Null hides it.
  final VoidCallback? onToggleDataOverlay;
  final bool dataOverlayShown;

  /// [touchLayout]: the pill's More > Game stats, while the live channel
  /// shows a game Sports Trak knows (a remote has it in the options row).
  /// Null hides it.
  final VoidCallback? onGameStats;

  /// [touchLayout]: the pill's More > Play on TV (a phone sends what plays
  /// to a TV, at the same point). Null hides it.
  final VoidCallback? onPlayOnTv;

  /// Play/Pause's node, so the caller can land the remote's focus on it
  /// when the bar opens (PlayerScreen._focusBottomBar).
  final FocusNode? playFocusNode;

  /// False: the bar keeps only the transport (TV: the actions live in the
  /// options row instead, owner 2026-11-05).
  final bool showActions;

  /// Build the TV options row (big tiles) instead of the bar.
  final bool optionsRow;

  /// Options-row items before / after the bar's own actions.
  final List<PlayerOption> leadingOptions;
  final List<PlayerOption> trailingOptions;

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = d.inHours;
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  /// Recall, Watch from the start, Reload, tracks, Audio sync, linked
  /// channel, Multiview: in the bar on phones, in the options row on TV.
  List<Widget> _actionButtons(
          BuildContext context, PlaybackService? playback) =>
      [for (final (_, tile) in _actionTiles(context, playback)) tile];

  /// [_actionButtons] with each one's id, for the viewer's options row
  /// order (ids are saved: never rename one).
  List<(String, Widget)> _actionTiles(
      BuildContext context, PlaybackService? playback) {
    int? audioDelay;
    try {
      audioDelay = context.watch<AppPreferences>().audioDelayMs;
    } on ProviderNotFoundException {
      audioDelay = null;
    }
    return [
      if (isLive && channel != null)
        (
          'recall',
          LabeledIconButton(
            icon: Icons.history,
            label: tr('Recall — go back to a recent channel'),
            shortLabel: tr('Recent'),
            onPressed: () {
              onActivity?.call();
              showRecallPicker(context, channel!);
            },
          )
        ),
      // Start over: the programme on now, from
      // its start (catch-up channels only).
      if (isLive && channel != null && channel!.hasCatchup)
        (
          'start_over',
          LabeledIconButton(
            icon: Icons.restart_alt,
            label: tr('Watch from the start'),
            shortLabel: tr('Start over'),
            onPressed: () {
              onActivity?.call();
              final now =
                  context.read<EpgService>().getCurrentProgram(channel!.epgId);
              if (now != null) {
                playback?.playCatchup(channel!, now.start);
              }
            },
          )
        ),
      // Manual recovery for a channel that's silently
      // stalled (frozen frame, no spinner, no error) — see
      // PlaybackService.reloadCurrentChannel's doc comment
      // for why this is a manual button rather than an
      // automatic watchdog. Live only, same gating as Recall
      // above.
      if (isLive && channel != null)
        (
          'reload',
          LabeledIconButton(
            icon: Icons.refresh,
            label: tr('Reload channel'),
            shortLabel: tr('Reload'),
            onPressed: () {
              onActivity?.call();
              context.read<PlaybackService>().reloadCurrentChannel();
            },
          )
        ),
      // Keyed by stream: the bar stays mounted
      // across zaps (and a native live zap
      // keeps the controller), so without a
      // new key the track lists were read
      // once per player screen and a later
      // channel's audio tracks never showed
      // (CBC Montreal described-video track,
      // owner 2026-10-26).
      (
        'audio',
        _AudioTrackButton(
            key: ValueKey(Object.hash('audio', controller, channel?.id)),
            controller: controller)
      ),
      (
        'subtitles',
        _SubtitleButton(
            key: ValueKey(Object.hash('subs', controller, channel?.id)),
            controller: controller)
      ),
      // Every stream, not only multi-track ones: the
      // sound can be off on any channel (Shield +
      // soundbar user, 2026-11-05).
      (
        'audio_sync',
        LabeledIconButton(
          icon: Icons.av_timer,
          label: tr('Audio sync'),
          detail: audioDelay == null || audioDelay == 0
              ? null
              : '${audioDelay > 0 ? '+' : '-'}${audioDelay.abs()} ms',
          onPressed: () {
            onActivity?.call();
            showAudioDelayAdjuster(context);
          },
        )
      ),
      // Subtitle sync, kept per title (Discord suggestion, owner
      // 2026-12-05): while picked subtitles show, or the title has a delay.
      if (channel != null)
        (
          'subtitle_sync',
          _SubtitleSyncButton(
              key: ValueKey(Object.hash('subsync', controller, channel?.id)),
              controller: controller,
              channel: channel!,
              onActivity: onActivity)
        ),
      // How far the -/+ buttons jump (Settings > Playback > Player > Skip
      // buttons) from the player (owner, 2026-11-25). Where they jump:
      // movies, episodes, catch-up and paused live TV. No "15 s" under it
      // (owner, 1018): the skip arrows show the number, the menu ticks it.
      if (!isLive || playback?.catchup != null || LiveTimeshift.minutes > 0)
        (
          'skip_step',
          LabeledIconButton(
            icon: Icons.fast_forward_outlined,
            label: tr('Skip buttons'),
            shortLabel: tr('Skip'),
            onPressed: () {
              onActivity?.call();
              showSkipStepPicker(context);
            },
          )
        ),
      // Playback speed (Jfrsn, Discord 2026-12-07), for what isn't live:
      // movies, episodes, recordings, downloads, catch-up.
      if (playback != null &&
          playback.controller == controller &&
          PlaybackSpeed.offeredFor(playback.currentChannel))
        (
          'speed',
          LabeledIconButton(
            icon: Icons.slow_motion_video,
            label: tr('Speed'),
            detail: PlaybackSpeed.label(playback.speed),
            onPressed: () async {
              onActivity?.call();
              final picked = await showSpeedPicker(context, playback.speed);
              if (picked != null) await playback.setSpeed(picked);
            },
          )
        ),
      // Sleep timer (owner, 2026-12-04): playback stops after the picked
      // time or at the end of the programme on now; the tile counts down.
      (
        'sleep',
        SleepTimerLabel(
          builder: (context, left) => LabeledIconButton(
            icon: left == null ? Icons.bedtime_outlined : Icons.bedtime,
            label: tr('Sleep timer'),
            shortLabel: sleepTimerTileLabel(left),
            onPressed: () {
              onActivity?.call();
              final live = channel;
              showSleepTimerPicker(context,
                  programmeEnd: isLive && live != null
                      ? context
                          .read<EpgService>()
                          .getCurrentProgram(live.epgId)
                          ?.stop
                      : null);
            },
          ),
        )
      ),
      // Live buffer (Settings > Playback) from the player: the native player
      // takes the new reserve at once, so a stalling channel can be tried
      // with a bigger one without leaving it.
      if (isLive && channel != null)
        (
          'buffer',
          _LiveBufferButton(
            controller: controller,
            channel: channel!,
            ownsPlayer: playback?.controller == controller,
            onActivity: onActivity,
          )
        ),
      if (linkedChannel != null)
        ('linked', _LinkedChannelButton(linkedChannel: linkedChannel!)),
      if (onOpenMultiview != null)
        (
          'multiview',
          LabeledIconButton(
            icon: Icons.grid_view,
            label: tr('Open in Multiview'),
            shortLabel: tr('Multiview'),
            onPressed: () {
              onActivity?.call();
              onOpenMultiview!();
            },
          )
        ),
      // The same short word in every language (owner, 2026-12-13: "it's a
      // lot of wording for a small icon in a menu").
      if (onPip != null)
        (
          'pip',
          LabeledIconButton(
            icon: Icons.picture_in_picture_alt,
            label: 'PiP',
            shortLabel: 'PiP',
            onPressed: () {
              onActivity?.call();
              onPip!();
            },
          )
        ),
    ];
  }

  /// The TV options row (Down from the player bar): the caller's own
  /// items around the bar's actions, as big icon + label tiles
  /// ([PlayerOptionsPill], shared with the Apple TV player).
  Widget _buildOptionsRow(BuildContext context) {
    PlaybackService? playback;
    try {
      playback = context.watch<PlaybackService>();
    } on ProviderNotFoundException {
      playback = null;
    }
    final inset = insetForSystemBars
        ? MediaQuery.viewPaddingOf(context)
        : EdgeInsets.zero;
    Widget option(PlayerOption o) => LabeledIconButton(
        icon: o.icon,
        label: o.label,
        detail: o.detail,
        onPressed: () {
          onActivity?.call();
          o.onPressed();
        });
    return PlayerOptionsPill(
      inset: inset,
      live: isLive,
      catchup: playback?.catchup != null,
      title: _OptionsTitle(
          controller: controller,
          channel: channel,
          title: title,
          isLive: isLive),
      sound: _AudioSummary(
          key: ValueKey(Object.hash('sound', controller, channel?.id)),
          controller: controller),
      // One movable row in the viewer's order (hold OK on a tile).
      tiles: [
        ReorderableOptionTiles(
          active: active,
          onActivity: onActivity,
          tiles: [
            for (final o in leadingOptions) (o.id ?? o.label, option(o)),
            ..._actionTiles(context, playback),
            for (final o in trailingOptions) (o.id ?? o.label, option(o)),
          ],
        ),
      ],
    );
  }

  /// [liveInfoBar]'s height at 1x (225 px at 1080p on a 2x box), the same
  /// with or without its buttons; the system-bar inset comes on top.
  static const double liveInfoBarHeight = 112;

  /// One bar for a live channel on the remote (owner's Discord poll,
  /// 2026-11-17: ~90 % for the bottom). The info card at the top and the
  /// bar under it showed the name, the times and the progress twice and
  /// took ~370 px of a 1080p picture. Mockups: dev-notes/player-info-bar.md.
  /// - Line 1: clock | logo, channel, playlist | programme ... time left,
  ///   REC, quality / FPS / sound.
  /// - Line 2: start ─ progress ─ end; on a catch-up channel Up reaches it
  ///   and Left/Right go back in time ([_LiveTimeline]).
  /// - Line 3: the description. A zap ([infoBarButtons] off): full width
  ///   and nothing here takes focus, so Up/Down keep zapping. OK: it
  ///   shortens and ☆ / Play-Pause / Channel schedule appear at its right.
  Widget _buildLiveInfoBar(BuildContext context) {
    PlaybackService? playback;
    try {
      playback = context.watch<PlaybackService>();
    } on ProviderNotFoundException {
      playback = null;
    }
    final live = channel;
    final accent = Theme.of(context).colorScheme.primary;
    return LiveInfoBar(
      title: title,
      epgId: channelId,
      channel: live,
      inset: insetForSystemBars
          ? MediaQuery.viewPaddingOf(context)
          : EdgeInsets.zero,
      buttons: infoBarButtons,
      isFavorite: isFavorite,
      onToggleFavorite: onToggleFavorite,
      onSchedule: onSchedule,
      onActivity: onActivity,
      badges: [
        if (playback != null && playback.controller == controller)
          TimeshiftBehindTag(playback: playback),
        _QualityBadge(controller: controller, gold: true),
        _AudioChannelBadge(controller: controller, gold: true),
      ],
      timeline:
          playback != null && live != null && playback.controller == controller
              ? _LiveTimeline(
                  channel: live,
                  epgId: channelId,
                  playback: playback,
                  onActivity: onActivity,
                  fill: accent,
                  timeStyle: LiveInfoBar.timeStyle)
              : const SizedBox.shrink(),
      playPause: _withTimeshift(
        playback,
        ValueListenableBuilder<VideoPlayerHdrValue>(
          valueListenable: _value,
          builder: (context, value, _) => LiveInfoBar.playPauseButton(
            playing: value.isPlaying,
            focusNode: playFocusNode,
            // The service's toggle: pausing a live channel with catch-up
            // is a timeshift.
            onPressed: () {
              onActivity?.call();
              if (playback != null && playback.controller == controller) {
                playback.togglePlayPause();
              } else if (value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            },
          ),
        ),
      ),
    );
  }

  /// "1.5x" beside the badges while the speed isn't 1x.
  List<Widget> _speedTag(PlaybackService? playback) => [
        if (playback != null &&
            playback.controller == controller &&
            playback.speed != PlaybackSpeed.normal) ...[
          const SizedBox(width: 4),
          GoldTag(label: PlaybackSpeed.label(playback.speed)),
        ],
      ];

  /// Live pause & rewind on: -N / Play-Pause / +N, and LIVE when behind.
  Widget _withTimeshift(PlaybackService? playback, Widget playPause) {
    if (playback == null || playback.controller != controller) {
      return playPause;
    }
    return ValueListenableBuilder<TimeshiftState?>(
      valueListenable: playback.timeshift,
      builder: (context, ts, _) {
        if (ts == null || !ts.on) return playPause;
        void nudge(int sign) {
          onActivity?.call();
          playback.timeshiftNudge(SkipStep.tap * sign);
        }

        return Row(mainAxisSize: MainAxisSize.min, children: [
          LiveInfoBar.roundButton(
            label: tr('Back {seconds} s', {'seconds': '${SkipStep.seconds}'}),
            onPressed: () => nudge(-1),
            child:
                const SkipIcon(forward: false, size: 24, color: Colors.white),
          ),
          const SizedBox(width: 8),
          playPause,
          const SizedBox(width: 8),
          LiveInfoBar.roundButton(
            label: tr('Ahead {seconds} s', {'seconds': '${SkipStep.seconds}'}),
            onPressed: () => nudge(1),
            child: const SkipIcon(forward: true, size: 24, color: Colors.white),
          ),
          if (!ts.atLive) ...[
            const SizedBox(width: 8),
            LiveInfoBar.textButton(
              label: tr('LIVE'),
              icon: Icons.fast_forward,
              onPressed: () {
                onActivity?.call();
                playback.timeshiftToLive();
              },
            ),
          ],
        ]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (optionsRow) return _buildOptionsRow(context);
    if (liveInfoBar) return _buildLiveInfoBar(context);
    if (touchLayout) return _buildTouchBar(context);
    final inset = insetForSystemBars
        ? MediaQuery.viewPaddingOf(context)
        : EdgeInsets.zero;
    return Container(
      color: RefinedFinish.surface(context,
          playerMenuColor(Colors.black54, playerBarTransparency(context))),
      padding: EdgeInsets.fromLTRB(
          12 + inset.left, 6, 12 + inset.right, 6 + inset.bottom),
      child: ValueListenableBuilder<VideoPlayerHdrValue>(
        valueListenable: _value,
        builder: (context, value, _) {
          final position = value.position;
          final duration = value.duration;
          // See [isLive]'s doc comment — never inferred from duration.
          final showSeek = !isLive && duration.inMilliseconds > 0;
          // Not every host provides the service (widget tests).
          PlaybackService? playback;
          try {
            playback = context.watch<PlaybackService>();
          } on ProviderNotFoundException {
            playback = null;
          }
          // A past programme from the live channel's catch-up: programme
          // jumps, Start and Back to live join the transport.
          final session = playback?.catchup;
          final catchup = session != null &&
                  channel != null &&
                  session.channel.id == channel!.id
              ? session
              : null;
          final ownsPlayer =
              playback != null && playback.controller == controller;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Excluded from D-pad focus always: a focused Slider consumes
              // Left/Right itself for seeking, ahead of any ancestor
              // Shortcuts/CallbackShortcuts trying to use those keys for
              // navigation (e.g. PlayerScreen's "Left always goes back").
              // Touch/mouse dragging is unaffected — this only removes it
              // from keyboard/remote focus traversal.
              // The Slider itself stays out of focus; [ScrubBar] is the
              // remote's way onto it (Up from the buttons).
              // Live: the programme on now, how far in, and (catch-up
              // channels) Left/Right back into catch-up (owner, 2026-11-05).
              if (isLive && catchup == null && ownsPlayer && channel != null)
                _LiveTimeline(
                  channel: channel!,
                  epgId: channelId,
                  playback: playback,
                  onActivity: onActivity,
                ),
              if (showSeek)
                ScrubBar(
                  onSeek: (to) => _seekOn(playback, controller, to),
                  position: position,
                  duration: duration,
                  onActivity: onActivity,
                ),
              // Favorite sits with the transport: alone above the seek bar
              // it was out of reach of up/down movement within this bar.
              // One line for every button (owner, 2026-10-18: cleaner than
              // the old chevron-revealed second row). The situational ones
              // (Recall, Reload, tracks, failover, Multiview) only in the
              // fullscreen player — the caller that passes [onToggleMore];
              // inline previews keep just the transport. Never wraps (a
              // second line made the bar huge): compact buttons, and the
              // whole line scales down where it doesn't fit (phone portrait).
              // One row (owner, 2026-10-18: slimmer): title left, buttons
              // centred, badges + time right — the two sides share the
              // leftover width equally so the buttons stay centred.
              // Portrait phone (full-screen player only): title and time on
              // one line, the buttons on their own full-width line below —
              // squeezed into 60% of a portrait width they were tiny
              // (owner + Discord, 2026-10-28).
              LayoutBuilder(builder: (context, box) {
                final twoLines = insetForSystemBars && box.maxWidth < 600;
                final titleCell = Expanded(
                  child: catchup == null
                      ? PlayerBarTitle(title: title)
                      : Row(children: [
                          GoldTag(
                              label: tr('Catch-up').toUpperCase(),
                              margin: const EdgeInsets.only(right: 6)),
                          Expanded(
                              child: PlayerBarTitle(
                                  title: _catchupTitle(
                                      context, catchup, position))),
                        ]),
                );
                final buttons = ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: twoLines ? box.maxWidth : box.maxWidth * 0.6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(visualDensity: VisualDensity.compact),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (onToggleFavorite != null)
                            RingIconButton(
                              icon: isFavorite == true
                                  ? Icons.star
                                  : Icons.star_border,
                              color: isFavorite == true
                                  ? Colors.amber
                                  : Colors.white,
                              tooltip: isFavorite == true
                                  ? tr('Remove from favorites')
                                  : tr('Add to favorites'),
                              onPressed: onToggleFavorite,
                            ),
                          // Episode nav — distinct icon shape (skip_previous/next,
                          // not replay_10/forward_10) so it doesn't read as "seek
                          // within this episode" the way the buttons either side
                          // of play/pause already do.
                          if (onPrevious != null)
                            RingIconButton(
                              icon: Icons.skip_previous,
                              tooltip: tr('Previous episode'),
                              onPressed: onPrevious,
                            ),
                          if (catchup != null)
                            ..._catchupLeading(context, playback!, catchup),
                          // Skip/fast-seek only makes sense for VOD — and
                          // for live with Live pause & rewind on.
                          if (!showSeek &&
                              isLive &&
                              ownsPlayer &&
                              catchup == null)
                            TimeshiftSkipButton(
                                playback: playback!,
                                forward: false,
                                onActivity: onActivity),
                          if (showSeek)
                            SkipHoldButton(
                              forward: false,
                              onSeek: (amount) {
                                onActivity?.call();
                                final target = position - amount;
                                _seekOn(
                                    playback,
                                    controller,
                                    target < Duration.zero
                                        ? Duration.zero
                                        : target);
                              },
                            ),
                          RingIconButton(
                            tooltip: value.isPlaying ? tr('Pause') : tr('Play'),
                            focusNode: playFocusNode,
                            icon: value.isPlaying
                                ? Icons.pause
                                : Icons.play_arrow,
                            // The service's toggle: pausing a live
                            // channel with catch-up is a timeshift.
                            onPressed: () => ownsPlayer
                                ? playback!.togglePlayPause()
                                : value.isPlaying
                                    ? controller.pause()
                                    : controller.play(),
                          ),
                          if (showSeek)
                            SkipHoldButton(
                              forward: true,
                              onSeek: (amount) {
                                onActivity?.call();
                                final target = position + amount;
                                _seekOn(playback, controller,
                                    target > duration ? duration : target);
                              },
                            ),
                          if (!showSeek &&
                              isLive &&
                              ownsPlayer &&
                              catchup == null) ...[
                            TimeshiftSkipButton(
                                playback: playback!,
                                forward: true,
                                onActivity: onActivity),
                            TimeshiftToLiveButton(
                                playback: playback, onActivity: onActivity),
                          ],
                          if (onNext != null)
                            RingIconButton(
                              icon: Icons.skip_next,
                              tooltip: tr('Next episode'),
                              onPressed: onNext,
                            ),
                          if (catchup != null)
                            ..._catchupTrailing(context, playback!, catchup),
                          // Phones keep them here; the TV remote reaches
                          // them in the options row (Down from the bar).
                          if (onToggleMore != null && showActions)
                            ..._actionButtons(context, playback),
                        ],
                      ),
                    ),
                  ),
                );
                final side = Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (channel != null && isLive) RecPill(channel: channel),
                      _QualityBadge(controller: controller),
                      const SizedBox(width: 4),
                      _AudioChannelBadge(controller: controller),
                      ..._speedTag(playback),
                      const SizedBox(width: 8),
                      if (catchup != null)
                        Flexible(
                          child: _CatchupClock(
                              session: catchup, position: position),
                        )
                      else if (showSeek)
                        Flexible(
                          child: Text(
                            '${_formatDuration(position)} / ${_formatDuration(duration)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        )
                      else if (isLive)
                        Flexible(
                            child: _LiveRemainingLabel(channelId: channelId)),
                    ],
                  ),
                );
                if (!twoLines) return Row(children: [titleCell, buttons, side]);
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [titleCell, side]),
                  const SizedBox(height: 2),
                  buttons,
                ]);
              }),
            ],
          );
        },
      ),
    );
  }

  /// [touchLayout]: the phone bar. Badges on the left, buttons on the
  /// right (a sideways-scrolling row when they don't fit); portrait puts
  /// the buttons on their own line.
  Widget _buildTouchBar(BuildContext context) {
    final inset = insetForSystemBars
        ? MediaQuery.viewPaddingOf(context)
        : EdgeInsets.zero;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            playerMenuColor(Colors.black.withValues(alpha: 0.8),
                playerBarTransparency(context)),
            Colors.transparent
          ],
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          12 + inset.left, 28, 8 + inset.right, 4 + inset.bottom),
      child: ValueListenableBuilder<VideoPlayerHdrValue>(
        valueListenable: _value,
        builder: (context, value, _) {
          final position = value.position;
          final duration = value.duration;
          final showSeek = !isLive && duration.inMilliseconds > 0;
          PlaybackService? playback;
          try {
            playback = context.watch<PlaybackService>();
          } on ProviderNotFoundException {
            playback = null;
          }
          final session = playback?.catchup;
          final catchup = session != null &&
                  channel != null &&
                  session.channel.id == channel!.id
              ? session
              : null;
          final ownsPlayer =
              playback != null && playback.controller == controller;
          const time = TextStyle(color: Colors.white70, fontSize: 13);
          final info = Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (catchup != null) ...[
                GoldTag(label: tr('Catch-up').toUpperCase()),
                Text(_catchupTitle(context, catchup, position),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
              if (channel != null && isLive) RecPill(channel: channel),
              _QualityBadge(controller: controller),
              _AudioChannelBadge(controller: controller),
              ..._speedTag(playback),
              if (catchup != null)
                _CatchupClock(session: catchup, position: position)
              else if (isLive)
                _LiveRemainingLabel(channelId: channelId),
            ],
          );
          final buttons = PlayerPill(
            visible: active,
            slots: _pillSlots(context, playback, catchup),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isLive && catchup == null && ownsPlayer && channel != null)
                _LiveTimeline(
                  channel: channel!,
                  epgId: channelId,
                  playback: playback,
                  onActivity: onActivity,
                ),
              if (showSeek)
                Row(children: [
                  Text(_formatDuration(position), style: time),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ScrubBar(
                      onSeek: (to) => _seekOn(playback, controller, to),
                      position: position,
                      duration: duration,
                      onActivity: onActivity,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(_formatDuration(duration), style: time),
                ]),
              PlayerPillRow(info: info, pill: buttons, narrowTopGap: 4),
            ],
          );
        },
      ),
    );
  }

  /// "Programme · Channel" at the catch-up playhead (the channel alone
  /// when the guide has no listing then).
  String _catchupTitle(
      BuildContext context, CatchupSession s, Duration position) {
    final on = CatchupSession.programmeAt(
        context.read<EpgService>().getPrograms(s.live.epgId),
        s.playhead(position));
    return on == null ? title : '${on.title} · $title';
  }

  /// The catch-up's programmes and its playhead, read at press time.
  ({List<EpgProgram> list, DateTime at}) _catchupPlace(
      BuildContext context, CatchupSession s) {
    final list = context.read<EpgService>().getPrograms(s.live.epgId);
    return (list: list, at: s.playhead(controller.value.position));
  }

  void _catchupPrevious(
      BuildContext context, PlaybackService playback, CatchupSession s) {
    onActivity?.call();
    final place = _catchupPlace(context, s);
    final before = CatchupSession.programmeBefore(place.list, place.at);
    if (before != null) playback.playCatchup(s.live, before.start);
  }

  void _catchupStartOver(
      BuildContext context, PlaybackService playback, CatchupSession s) {
    onActivity?.call();
    final place = _catchupPlace(context, s);
    final on = CatchupSession.programmeAt(place.list, place.at);
    if (on != null) playback.playCatchup(s.live, on.start);
  }

  void _catchupNext(
      BuildContext context, PlaybackService playback, CatchupSession s) {
    onActivity?.call();
    final place = _catchupPlace(context, s);
    final after = CatchupSession.programmeAfter(place.list, place.at);
    // No later programme known: that's now, so live.
    if (after == null) {
      playback.backToLive();
    } else {
      playback.playCatchup(s.live, after.start);
    }
  }

  void _catchupLive(PlaybackService playback) {
    onActivity?.call();
    playback.backToLive();
  }

  List<Widget> _catchupLeading(
          BuildContext context, PlaybackService playback, CatchupSession s) =>
      [
        RingIconButton(
          icon: Icons.skip_previous,
          tooltip: tr('Previous programme'),
          onPressed: () => _catchupPrevious(context, playback, s),
        ),
        RingIconButton(
          icon: Icons.restart_alt,
          tooltip: tr('Watch from the start'),
          onPressed: () => _catchupStartOver(context, playback, s),
        ),
      ];

  List<Widget> _catchupTrailing(
          BuildContext context, PlaybackService playback, CatchupSession s) =>
      [
        RingIconButton(
          icon: Icons.skip_next,
          tooltip: tr('Next programme'),
          onPressed: () => _catchupNext(context, playback, s),
        ),
        BackToLiveButton(onPressed: () => _catchupLive(playback)),
      ];

  /// [touchLayout]: the player pill's slots (owner, 2026-11-29). The first
  /// pill holds what a phone reaches for most; Audio & subtitles and More
  /// swap it for their own ([PlayerPillPage]).
  /// Live: Favourite, Recent, Audio & subtitles, Info, More.
  /// Catch-up: LIVE, Previous / Next programme, Audio & subtitles, More.
  /// Movies / episodes: Favourite, Next episode, Audio & subtitles, Info,
  /// More. Info = the Data pool card ([onStreamInfo]).
  List<Widget> _pillSlots(BuildContext context, PlaybackService? playback,
      CatchupSession? catchup) {
    // The bar's actions by id, in their usual order; what isn't placed
    // below goes to More.
    final tiles = <String, Widget>{
      if (onToggleMore != null && showActions)
        for (final (id, tile) in _actionTiles(context, playback)) id: tile,
    };
    final audio = [
      for (final id in const [
        'audio',
        'subtitles',
        'audio_sync',
        'subtitle_sync'
      ])
        if (tiles.remove(id) case final tile?) tile,
    ];
    final favourite = onToggleFavorite == null
        ? null
        : PlayerPill.slot(
            icon: isFavorite == true ? Icons.star : Icons.star_border,
            iconColor: isFavorite == true ? Colors.amber : null,
            label: tr('Favourite'),
            semanticLabel: isFavorite == true
                ? tr('Remove from favorites')
                : tr('Add to favorites'),
            onTap: () {
              onActivity?.call();
              onToggleFavorite!();
            });
    final info = onStreamInfo == null
        ? null
        : LabeledIconButton(
            icon: Icons.analytics_outlined,
            label: tr('Stream info'),
            shortLabel: tr('Info'),
            onPressed: () {
              onActivity?.call();
              onStreamInfo!();
            });
    final first = <Widget>[];
    final more = <Widget>[];
    if (catchup != null && playback != null) {
      // Start over on the live channel = the programme on now; catch-up
      // has its own (the programme at the replay position).
      tiles.remove('start_over');
      first.addAll([
        PlayerPill.slot(
            icon: Icons.fiber_manual_record,
            iconColor: Colors.redAccent,
            label: tr('LIVE'),
            onTap: () => _catchupLive(playback)),
        LabeledIconButton(
            icon: Icons.skip_previous,
            label: tr('Previous programme'),
            shortLabel: tr('Previous'),
            onPressed: () => _catchupPrevious(context, playback, catchup)),
        LabeledIconButton(
            icon: Icons.skip_next,
            label: tr('Next programme'),
            shortLabel: tr('Next'),
            onPressed: () => _catchupNext(context, playback, catchup)),
      ]);
      more.addAll([
        LabeledIconButton(
            icon: Icons.restart_alt,
            label: tr('Watch from the start'),
            shortLabel: tr('Start over'),
            onPressed: () => _catchupStartOver(context, playback, catchup)),
        if (favourite != null) favourite,
        if (info != null) info,
      ]);
    } else {
      if (favourite != null) first.add(favourite);
      if (isLive) {
        if (tiles.remove('recall') case final recall?) first.add(recall);
      } else if (onNext != null) {
        first.add(LabeledIconButton(
            icon: Icons.skip_next,
            label: tr('Next episode'),
            onPressed: () {
              onActivity?.call();
              onNext!();
            }));
      }
      if (onPrevious != null) {
        more.add(LabeledIconButton(
            icon: Icons.skip_previous,
            label: tr('Previous episode'),
            onPressed: () {
              onActivity?.call();
              onPrevious!();
            }));
      }
    }
    first.add(PlayerPillPage(
        id: 'audio',
        icon: Icons.multitrack_audio,
        label: tr('Audio & subtitles'),
        slots: audio));
    if (catchup == null && info != null) first.add(info);
    // First in More: it only shows while a game is on.
    if (onGameStats != null) {
      more.add(LabeledIconButton(
          icon: Icons.scoreboard_outlined,
          label: tr('Game stats'),
          onPressed: () {
            onActivity?.call();
            onGameStats!();
          }));
    }
    if (onPlayOnTv != null) {
      more.add(PlayerPill.slot(
          icon: Icons.cast,
          label: tr('Play on TV'),
          onTap: () {
            onActivity?.call();
            onPlayOnTv!();
          }));
    }
    more.addAll(tiles.values);
    if (onToggleDataOverlay != null) {
      more.add(PlayerPill.slot(
          icon: Icons.speed,
          label: dataOverlayShown ? tr('Hide overlay') : tr('Show overlay'),
          selected: dataOverlayShown,
          onTap: () {
            onActivity?.call();
            onToggleDataOverlay!();
          }));
    }
    first.add(PlayerPillPage(
        id: 'more', icon: Icons.more_horiz, label: tr('More'), slots: more));
    return first;
  }
}

/// Phones / tablets: the full-screen player's big round transport in the
/// middle of the picture (the iPhone player's look, owner 2026-11-09):
/// -10 / play-pause / +10 on movies, episodes and catch-up, play-pause
/// alone on live. Holding -10 / +10 seeks faster, like the bar's.
class PlayerTouchTransport extends StatelessWidget {
  const PlayerTouchTransport({
    super.key,
    required this.controller,
    required this.isLive,
    this.onActivity,
  });

  final VideoPlayerHdrController controller;
  final bool isLive;
  final VoidCallback? onActivity;

  static Widget _disc(Widget child) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    PlaybackService? playback;
    try {
      playback = context.watch<PlaybackService>();
    } on ProviderNotFoundException {
      playback = null;
    }
    final ownsPlayer = playback != null && playback.controller == controller;
    return ValueListenableBuilder<VideoPlayerHdrValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final position = value.position;
        final duration = value.duration;
        final showSeek = !isLive && duration.inMilliseconds > 0;
        final shift = isLive && ownsPlayer;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shift)
              TimeshiftSkipButton(
                  playback: playback!,
                  forward: false,
                  iconSize: 34,
                  disc: true,
                  gapAfter: 40,
                  onActivity: onActivity),
            if (showSeek) ...[
              _disc(SkipHoldButton(
                forward: false,
                iconSize: 34,
                onSeek: (amount) {
                  onActivity?.call();
                  final target = position - amount;
                  _seekOn(playback, controller,
                      target < Duration.zero ? Duration.zero : target);
                },
              )),
              const SizedBox(width: 40),
            ],
            _disc(IconButton(
              iconSize: 48,
              padding: const EdgeInsets.all(14),
              color: Colors.white,
              tooltip: value.isPlaying ? tr('Pause') : tr('Play'),
              icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
              // The service's toggle: pausing a live channel with
              // catch-up is a timeshift.
              onPressed: () {
                onActivity?.call();
                if (ownsPlayer) {
                  playback!.togglePlayPause();
                } else if (value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }
              },
            )),
            if (showSeek) ...[
              const SizedBox(width: 40),
              _disc(SkipHoldButton(
                forward: true,
                iconSize: 34,
                onSeek: (amount) {
                  onActivity?.call();
                  final target = position + amount;
                  _seekOn(playback, controller,
                      target > duration ? duration : target);
                },
              )),
            ],
            if (shift)
              TimeshiftSkipButton(
                  playback: playback!,
                  forward: true,
                  iconSize: 34,
                  disc: true,
                  gapBefore: 40,
                  onActivity: onActivity),
          ],
        );
      },
    );
  }
}

/// Catch-up's gold Back to live: the way out of the past, always visible.
/// A button of the live info bar ([PlayerControls.liveInfoBar]): round
/// (☆, Play/Pause) or a pill (Channel schedule), an accent ring when
/// focused. OK acts on the press only: the Homatics remote sends an OK
/// repeat ~420 ms after a press when the release is late, which would
/// pause the channel the same OK just opened the bar on.
class _InfoBarButton extends StatefulWidget {
  const _InfoBarButton({
    required this.onPressed,
    required this.label,
    required this.child,
    this.focusNode,
    this.round = false,
  });

  final VoidCallback onPressed;
  final String label;
  final Widget child;
  final FocusNode? focusNode;
  final bool round;

  @override
  State<_InfoBarButton> createState() => _InfoBarButtonState();
}

class _InfoBarButtonState extends State<_InfoBarButton> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.select &&
        key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter &&
        key != LogicalKeyboardKey.gameButtonA) {
      return KeyEventResult.ignored;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event is KeyDownEvent) widget.onPressed();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final focused = _focused;
    // Focus style Quiet (FocusLook): tint + off-white outline.
    final quiet = FocusLook.of(context);
    return Focus(
      focusNode: widget.focusNode,
      onKeyEvent: _onKey,
      onFocusChange: (f) => setState(() => _focused = f),
      child: Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Container(
            width: widget.round ? 38 : null,
            height: widget.round ? 38 : 34,
            padding: widget.round
                ? null
                : const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: widget.round ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: widget.round ? null : BorderRadius.circular(10),
              color: focused
                  ? (quiet
                      ? FocusLook.tint
                      : Color.lerp(Colors.black, accent, 0.25))
                  : Colors.transparent,
              border: Border.all(
                  color: focused
                      ? (quiet ? FocusLook.outline : accent)
                      : widget.round
                          ? Colors.transparent
                          : Colors.white38,
                  width: focused ? 2 : 1.2),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class BackToLiveButton extends StatelessWidget {
  const BackToLiveButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.amber,
            side: const BorderSide(color: Colors.amber, width: 1.4),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            visualDensity: VisualDensity.compact,
          ).copyWith(
            backgroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.focused)
                    ? Colors.amber.withValues(alpha: 0.28)
                    : null),
          ),
          icon: const Icon(Icons.fast_forward, size: 18),
          label: Text(tr('LIVE'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          onPressed: onPressed,
        ),
      );
}

/// Where catch-up is: the playhead's clock time and how far behind live.
class _CatchupClock extends StatelessWidget {
  const _CatchupClock({required this.session, required this.position});

  final CatchupSession session;
  final Duration position;

  @override
  Widget build(BuildContext context) {
    context.select<AppPreferences, bool>((p) => p.use24h);
    final at = session.playhead(position);
    final behind = DateTime.now().difference(at);
    final h = behind.inHours;
    final m = behind.inMinutes % 60;
    final lag = h > 0 ? '$h:${m.toString().padLeft(2, '0')}' : '$m min';
    return Text(
      '${TimeFormat.hm.format(at.toLocal())} · '
      '${tr('{time} behind live', {'time': lag})}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: Colors.white70, fontSize: 12),
    );
  }
}

/// Opens the Recall picker — a bottom sheet listing the last few *live*
/// channels actually watched before this one (not a program guide, not
/// catchup/timeshift — a plain "go back to what I was just watching"
/// shortcut, the same concept as a cable remote's dedicated Recall/Last
/// button). Built entirely from [PlaybackService.recentlyPlayed], which
/// every [PlaybackService.play] call already records — no new tracking
/// needed. Filtered to live entries only ([Channel.isLiveId]) and deduped
/// by id, since the same underlying list also carries VOD/episode history
/// for the "Continue Watching" row.
Future<void> showRecallPicker(BuildContext context, Channel current) async {
  final playback = context.read<PlaybackService>();
  final seen = <String>{current.id};
  final history = <Channel>[];
  for (final c in playback.recentlyPlayed) {
    if (!c.isLive) continue;
    if (!seen.add(c.id)) continue;
    history.add(c);
    if (history.length >= 4) break;
  }

  await showModalBottomSheet<void>(
    context: context,
    // Transparent sheet chrome + transparent barrier — the actual visible
    // panel is the translucent scrim inside _RecallPickerSheet, matching
    // the Live TV channel list's own floating-over-the-video look
    // (Colors.black.withValues(alpha: 0.62), see tv_home_screen.dart)
    // rather than the default opaque modal sheet dimming everything
    // behind it.
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    builder: (sheetContext) => _RecallPickerSheet(channels: history),
  );
}

class _RecallPickerSheet extends StatelessWidget {
  const _RecallPickerSheet({required this.channels});

  final List<Channel> channels;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: RefinedFinish.decorate(
            context,
            BoxDecoration(
              color: Colors.black.withValues(alpha: 0.62),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            )),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                tr('Recall — recently watched'),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ),
            ),
            if (channels.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  tr('No other live channels watched yet this session.'),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              )
            else
              ...channels.map((c) => TvMenuTile(
                    icon: Icons.tv,
                    title: c.name,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.read<PlaybackService>().play(c);
                    },
                  )),
          ],
        ),
      ),
    );
  }
}

/// Replaces the elapsed/duration text for a live channel with something
/// actually meaningful: how long is left in whatever's currently airing,
/// from EPG data (`EpgProgram.stop`) — not the video controller's own
/// duration, which is exactly the number that turned out not to be
/// trustworthy for live streams (see [PlayerControls.isLive]). Sits
/// inside the same [ValueListenableBuilder] that already rebuilds on
/// every video position tick, so "N min left" counts down at the same
/// cadence for free, no separate timer needed; `context.watch<EpgService>`
/// additionally keeps it correct across a real EPG data refresh.
class _LiveRemainingLabel extends StatelessWidget {
  const _LiveRemainingLabel({required this.channelId, this.style});

  final String channelId;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final epg = context.watch<EpgService>();
    final programme = epg.getCurrentProgram(channelId);
    if (programme == null) return const SizedBox.shrink();
    final remaining = programme.stop.difference(DateTime.now());
    if (remaining.isNegative) return const SizedBox.shrink();
    final minutes = remaining.inMinutes;
    return Text(
      minutes < 1
          ? tr('Ending now')
          : tr('{minutes} min left', {'minutes': minutes}),
      style: style ?? const TextStyle(color: Colors.white70, fontSize: 12),
    );
  }
}

/// Real decoded resolution/frame-rate tier, not the channel's (often
/// aspirational) name — see `video_quality.dart`'s own doc comment for
/// why this reads the actual selected video track instead. Polls rather
/// than reacting to an event: `video_player_hdr` doesn't publicly expose
/// its internal video-track-changed event stream, and polling every few
/// seconds is more than enough for a cosmetic badge — adaptive-bitrate
/// switches aren't frequent enough to need anything faster. Hidden
/// entirely below 1080p or whenever track info isn't available at all,
/// same "don't show something that can't be trusted" reasoning as
/// [_AudioTrackButton] hiding for a single-track stream.
class _QualityBadge extends StatefulWidget {
  const _QualityBadge({required this.controller, this.gold = false});

  final VideoPlayerHdrController controller;

  /// [GoldTag]s instead of the glowing pills (the live info bar).
  final bool gold;

  @override
  State<_QualityBadge> createState() => _QualityBadgeState();
}

class _QualityBadgeState extends State<_QualityBadge> {
  String? _label;

  /// The same selected video track's own frame rate, shown as a second
  /// pill alongside the quality label. Rounded for display.
  int? _frameRate;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _refresh());
  }

  @override
  void didUpdateWidget(_QualityBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _label = null;
      _frameRate = null;
      _refresh();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!widget.controller.isVideoTrackSupportAvailable()) return;
    try {
      final tracks = await widget.controller.getVideoTracks();
      VideoTrack? selected;
      for (final track in tracks) {
        if (track.isSelected) {
          selected = track;
          break;
        }
      }
      final height = selected?.height;
      if (!mounted || height == null) return;
      final label =
          qualityLabelForTrack(height: height, width: selected?.width);
      var frameRate = selected?.frameRate?.round();
      // A .ts stream's track rarely says: the player's measured rate.
      if (frameRate == null || frameRate <= 0) {
        frameRate =
            (await DisplayMatch.frameRateOf(widget.controller))?.round();
        if (!mounted) return;
      }
      if (label != _label || frameRate != _frameRate) {
        setState(() {
          _label = label;
          _frameRate = frameRate;
        });
      }
    } catch (_) {
      // Not every stream/platform combination reports track info — leave
      // the badge hidden rather than show something stale/wrong.
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _label;
    if (label == null) return const SizedBox.shrink();
    if (widget.gold) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        _goldTag(label),
        if (_frameRate case final fps?) _goldTag('$fps FPS'),
      ]);
    }
    final scheme = Theme.of(context).colorScheme;
    // Same blended duo-tone glow as poster_card.dart's own focus glow —
    // one shadow, not two, for the same compositing-cost reason
    // documented there.
    final glowColor = Color.lerp(scheme.primary, scheme.secondary, 0.5)!;
    final frameRate = _frameRate;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _InfoPill(label, glowColor: glowColor),
        if (frameRate != null) ...[
          const SizedBox(width: 4),
          _InfoPill('$frameRate FPS', glowColor: glowColor),
        ],
      ],
    );
  }
}

/// The live info bar's quality / FPS / sound tags.
Widget _goldTag(String label) =>
    GoldTag(label: label, fontSize: 12, margin: const EdgeInsets.only(left: 8));

/// Shared small pill style for [_QualityBadge]/[_AudioChannelBadge] —
/// extracted once a second badge needed the exact same look rather than
/// duplicating the container/glow decoration a third time.
class _InfoPill extends StatelessWidget {
  const _InfoPill(this.text, {required this.glowColor});

  final String text;
  final Color glowColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: glowColor, width: 1),
        boxShadow: GlassBlur.shadows([
          BoxShadow(
            color: glowColor.withValues(alpha: 0.6),
            blurRadius: 10,
            spreadRadius: 0.5,
          ),
        ]),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: glowColor,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5),
      ),
    );
  }
}

/// Real selected audio channel layout (stereo/5.1/7.1), not the stream's
/// own advertised label — same "decoded, not aspirational" reasoning as
/// [_QualityBadge], polling on the same cadence for the same reason (no
/// track-changed event to react to instead). Hidden for a plain mono/
/// stereo track (`channelCount <= 2`) — not worth a badge for the common
/// case — or whenever track info isn't available at all.
class _AudioChannelBadge extends StatefulWidget {
  const _AudioChannelBadge({required this.controller, this.gold = false});

  final VideoPlayerHdrController controller;

  /// A [GoldTag] instead of the glowing pill (the live info bar).
  final bool gold;

  @override
  State<_AudioChannelBadge> createState() => _AudioChannelBadgeState();
}

class _AudioChannelBadgeState extends State<_AudioChannelBadge> {
  String? _label;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _refresh());
  }

  @override
  void didUpdateWidget(_AudioChannelBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _label = null;
      _refresh();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String? _channelLabel(int channels) {
    return switch (channels) {
      <= 2 => null,
      6 => '5.1',
      8 => '7.1',
      _ => '${channels}ch',
    };
  }

  Future<void> _refresh() async {
    if (!widget.controller.isAudioTrackSupportAvailable()) return;
    try {
      final tracks = await widget.controller.getAudioTracks();
      VideoAudioTrack? selected;
      for (final track in tracks) {
        if (track.isSelected) {
          selected = track;
          break;
        }
      }
      final channels = selected?.channelCount;
      if (!mounted) return;
      // Dolby Atmos (E-AC-3 JOC, read from the audio frames) beats the
      // channel count: Atmos is 5.1/7.1 + objects.
      final label = DataPoolCard.isAtmos(selected?.codec)
          ? 'ATMOS'
          : channels == null
              ? null
              : _channelLabel(channels);
      if (label != _label) setState(() => _label = label);
    } catch (_) {
      // Same "leave it hidden rather than show something stale/wrong"
      // reasoning as _QualityBadge.
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _label;
    if (label == null) return const SizedBox.shrink();
    if (widget.gold) return _goldTag(label);
    final scheme = Theme.of(context).colorScheme;
    final glowColor = Color.lerp(scheme.primary, scheme.secondary, 0.5)!;
    return _InfoPill(label, glowColor: glowColor);
  }
}

/// Lets the user pick an audio track — some providers mislabel a stream's
/// language in its title (confirmed: a title that says "EN" but whose
/// actual audio track isn't English), and there's no way to tell or fix
/// that without a picker like this. `video_player_hdr`'s underlying
/// platform interface already exposes multi-track audio (it wraps
/// ExoPlayer on Android, which has always supported this internally) —
/// this is a UI on top of an existing capability, not new plumbing.
/// Hidden entirely for a stream with only one (or zero known) tracks —
/// showing a picker with a single, unchangeable option is just noise.
class _AudioTrackButton extends StatefulWidget {
  const _AudioTrackButton({super.key, required this.controller});

  final VideoPlayerHdrController controller;

  @override
  State<_AudioTrackButton> createState() => _AudioTrackButtonState();
}

class _AudioTrackButtonState extends State<_AudioTrackButton> {
  List<VideoAudioTrack>? _tracks;
  Timer? _retry;
  int _tries = 0;

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  Future<void> _loadTracks() async {
    if (!widget.controller.isAudioTrackSupportAvailable()) return;
    try {
      final tracks = await widget.controller.getAudioTracks();
      if (mounted) setState(() => _tracks = tracks);
      // Once per stream, for Send log: what the player actually exposes
      // (a channel whose audio menu never appears, CBC Montreal 2026-10-26).
      if (_tries == 5 && mounted) {
        final channel = context.read<PlaybackService>().currentChannel;
        final url = channel?.url.toLowerCase() ?? '';
        debugPrint('AudioTracks: ${channel?.name} n=${tracks.length} '
            'm3u8=${url.contains('.m3u8')} ts=${url.contains('.ts')} '
            '${tracks.map((t) => '[${t.language}|${t.label}|${t.codec}|'
                '${t.channelCount}ch${t.isSelected ? '*' : ''}]').join(' ')}');
      }
    } catch (_) {
      // Not every stream/platform combination actually has track info
      // available even when the capability check passes — leave the
      // button hidden (_tracks stays null) rather than show a picker
      // that can't do anything.
    }
    // Loaded once only, the list could be read before the file's header
    // was (controls shown early): a multi-language movie then never got
    // the button. Re-read a few times (user report, 2026-10-18) — even
    // after 2+ tracks: right after a native live zap the old stream's
    // tracks are still the player's current ones.
    if (!mounted || ++_tries > 5) return;
    _retry = Timer(const Duration(seconds: 3), _loadTracks);
  }

  static const _noLanguage = noTrackLanguage;

  /// Language and track name ([audioTrackName]), else "Audio n" — then
  /// codec and channel layout, which is what tells two same-language
  /// tracks apart.
  String _trackLabel(VideoAudioTrack track, int index) {
    final name = audioTrackName(track.label, track.language);
    return [
      name.isNotEmpty ? name : tr('Audio {n}', {'n': index + 1}),
      DataPoolCard.codecName(track.codec),
      DataPoolCard.channelsName(track.channelCount),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
  }

  Future<void> _openPicker() async {
    // Re-fetch right before showing rather than trusting the initState
    // snapshot — reflects the actual current selection (isSelected) even
    // if something else changed it since this button first loaded.
    List<VideoAudioTrack> tracks;
    try {
      tracks = await widget.controller.getAudioTracks();
    } catch (_) {
      return;
    }
    if (!mounted || tracks.length < 2) return;
    setState(() => _tracks = tracks);

    final chosen = await showModalBottomSheet<VideoAudioTrack>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      // Scrolls past ~5 tracks (a 12-language movie ran off the screen,
      // owner 2026-10-18). Not lazy: autofocus needs the selected tile built.
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.8),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    tr('Audio Track'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
                // TvMenuTile: the app's gold focus look (a plain ListTile
                // showed Material's pastel fill on TV, owner 2026-10-18).
                for (final (i, track) in tracks.indexed)
                  TvMenuTile(
                    autofocus: track.isSelected,
                    leading: Icon(
                      track.isSelected
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: track.isSelected ? Colors.amber : Colors.white54,
                    ),
                    title: _trackLabel(track, i),
                    onTap: () => Navigator.of(sheetContext).pop(track),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (chosen != null && mounted) {
      final storage = context.read<StorageService>();
      final playback = context.read<PlaybackService>();
      final channel = playback.currentChannel;
      final controller = widget.controller;
      final viewer = storage.getActiveViewerId();
      await controller.selectAudioTrack(chosen.id);
      if (channel != null &&
          storage.getActiveViewerId() == viewer &&
          playback.controller == controller &&
          playback.currentChannel == channel) {
        await AudioTrackPreferences.remember(storage, channel, chosen);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tracks = _tracks;
    if (tracks == null || tracks.length < 2) return const SizedBox.shrink();
    return LabeledIconButton(
      icon: Icons.multitrack_audio,
      label: tr('Audio track'),
      shortLabel: tr('Audio'),
      onPressed: _openPicker,
    );
  }
}

/// Subtitles built into the file (MKV/MP4 text tracks) — providers' movie
/// files often carry 20-30 languages (user report, 2026-10-18). Same shape
/// as [_AudioTrackButton]: hidden when the file has none. The text is drawn
/// by PlayerScreen's subtitle overlay (see SubtitleTracks).
class _SubtitleButton extends StatefulWidget {
  const _SubtitleButton({super.key, required this.controller});

  final VideoPlayerHdrController controller;

  @override
  State<_SubtitleButton> createState() => _SubtitleButtonState();
}

class _SubtitleButtonState extends State<_SubtitleButton> {
  List<SubtitleTrack> _tracks = const [];
  Timer? _retry;
  int _tries = 0;

  int get _playerId => SubtitleTracks.playerIdOf(widget.controller);

  Channel? get _channel => context.read<PlaybackService>().currentChannel;

  AddonService get _addons => AddonService(context.read<StorageService>());

  /// Movies/episodes can get subtitles from an add-on (Settings > Add-ons).
  bool get _canSearchOnline {
    final c = _channel;
    return c != null &&
        (c.subtitles.isNotEmpty ||
            (AddonService.supports(c) && _addons.anyEnabled));
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  // The track list only exists once the file's header is read, which can
  // be after this button is built — retry a few times.
  Future<void> _load() async {
    try {
      final tracks = await SubtitleTracks.list(_playerId);
      if (!mounted) return;
      setState(() => _tracks = tracks);
    } catch (_) {
      // No player yet: stay hidden.
    }
    if (!mounted || ++_tries > 5) return;
    _retry = Timer(const Duration(seconds: 3), _load);
  }

  /// The file's own track name when it has one ("French (France) Full"),
  /// else the language; "Forced" added unless the name already says it
  /// (it read "Français · French (France) Forced · Forced").
  String _trackLabel(SubtitleTrack t) {
    if (t.closedCaptions) {
      return tr('Closed captions (CC) — if the channel broadcasts them');
    }
    final label = t.label?.trim() ?? '';
    final name = languageName(t.language);
    final base = label.isNotEmpty
        ? label
        : name.isNotEmpty
            ? name
            : tr('Track {id}', {'id': t.track + 1});
    return t.forced && !base.toLowerCase().contains('forced')
        ? '$base · ${tr('Forced')}'
        : base;
  }

  Widget _option(BuildContext sheetContext,
      {required bool selected,
      required String title,
      String? subtitle,
      IconData? icon,
      required Object result}) {
    return TvMenuTile(
      autofocus: selected,
      leading: Icon(
        icon ?? (selected ? Icons.check_circle : Icons.circle_outlined),
        color: selected ? Colors.amber : Colors.white54,
      ),
      title: title,
      subtitle: subtitle,
      onTap: () => Navigator.of(sheetContext).pop(result),
    );
  }

  Future<T?> _sheet<T>(
      String title, List<Widget> Function(BuildContext) items) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.8),
          // Not a lazy ListView: autofocus on the selected language (often
          // far down a 30-track list) needs its tile built.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
                ...items(sheetContext),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openPicker() async {
    final id = _playerId;
    var tracks = const <SubtitleTrack>[];
    try {
      tracks = await SubtitleTracks.list(id);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _tracks = tracks);
    final online = _canSearchOnline;
    if (tracks.isEmpty && !online) return;
    final external = SubtitleTracks.externalFor.value == id
        ? SubtitleTracks.externalLabel[id]
        : null;
    final anySelected = external != null || tracks.any((t) => t.selected);
    final remembered = online
        ? context.read<StorageService>().getOnlineSubtitleLangs()
        : const <String>[];
    // 'off', 'online', or a SubtitleTrack.
    final chosen = await _sheet<Object>(
      tr('Subtitles'),
      (sheet) => [
        _option(sheet,
            selected: false,
            icon: Icons.translate,
            title: tr('Preferred subtitle language'),
            subtitle: _preferredName(),
            result: 'preferred'),
        _option(sheet, selected: !anySelected, title: tr('Off'), result: 'off'),
        if (external != null)
          _option(sheet,
              selected: true,
              title: external,
              subtitle: tr('Online'),
              result: 'keep'),
        for (final t in tracks)
          _option(sheet,
              selected: external == null && t.selected,
              title: _trackLabel(t),
              result: t),
        // Languages picked online before, one press each (owner,
        // 2026-10-18): the first match in that language for this title.
        if (online)
          for (final lang in remembered)
            if (external != _langLabel(lang))
              _option(sheet,
                  selected: false,
                  icon: Icons.cloud_outlined,
                  title: _langLabel(lang),
                  subtitle: tr('Online'),
                  result: (lang: lang)),
        if (online)
          _option(sheet,
              selected: false,
              icon: Icons.cloud_download_outlined,
              title: tr('Search online subtitles'),
              subtitle: tr(
                  'From your add-ons (Settings > Playlists & sources > Online subtitles)'),
              result: 'online'),
        if (_channel case final channel?)
          _option(sheet,
              selected: false,
              icon: Icons.subtitles_outlined,
              title: tr('Subtitle sync'),
              subtitle: SubtitleDelay.label(SubtitleDelay.instance
                  .of(context.read<StorageService>(), channel)),
              result: 'sync'),
        _option(sheet,
            selected: false,
            icon: Icons.format_size,
            title: tr('Subtitle size'),
            subtitle: tr(AppPreferences.subtitleSizeName(
                context.read<AppPreferences>().subtitleScale)),
            result: 'size'),
        _option(sheet,
            selected: false,
            icon: Icons.format_color_text,
            title: tr('Subtitle style'),
            subtitle: context.read<AppPreferences>().subtitleStyle.summary,
            result: 'style'),
      ],
    );
    if (chosen == null || chosen == 'keep' || !mounted) return;
    if (chosen == 'sync') {
      if (_channel case final channel?) {
        return showSubtitleDelayAdjuster(context, channel);
      }
      return;
    }
    if (chosen == 'size') return _pickSize();
    if (chosen == 'style') return _pickStyle();
    if (chosen == 'preferred') return _pickPreferred();
    if (chosen == 'online') return _searchOnline();
    if (chosen is ({String lang})) return _applyOnlineLang(chosen.lang);
    final track = chosen is SubtitleTrack ? chosen : null;
    // An episode: the choice carries on to the rest of the series; Off
    // forgets it (SubtitleTracks.rememberForSeries).
    unawaited(SubtitleTracks.rememberForSeries(
        context.read<StorageService>(), _channel,
        kind: track == null ? null : 'embedded',
        lang: track?.language,
        label: track?.label,
        forced: track?.forced ?? false));
    try {
      await SubtitleTracks.clearExternal(widget.controller);
      await SubtitleTracks.select(id, track);
    } catch (_) {
      // The stream changed underneath: nothing to select any more.
    }
  }

  String _preferredName() {
    final code = context.read<StorageService>().getPreferredSubtitleLanguage();
    return code == 'off' ? tr('Off') : languageName(code);
  }

  /// The viewer's preferred subtitle language (also Settings > Playback >
  /// Audio), set from the player: saved, and applied to this title now
  /// (its own remembered choice dropped). Not in the file = an add-on's.
  Future<void> _pickPreferred() async {
    final storage = context.read<StorageService>();
    final current = storage.getPreferredSubtitleLanguage();
    final picked = await _sheet<String>(
      tr('Preferred subtitle language'),
      (sheet) => [
        for (final code in ['off', ...trackLanguages])
          _option(sheet,
              selected: code == current,
              title: code == 'off' ? tr('Off') : languageName(code),
              result: code),
      ],
    );
    final channel = _channel;
    if (picked == null || channel == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final language = {'language': languageName(picked)};
    await storage.setPreferredSubtitleLanguage(picked);
    await SubtitleTracks.forgetForSeries(storage, channel);
    if (!mounted) return;
    if (picked != 'off') {
      messenger.showSnackBar(SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(tr('Looking for {language} subtitles…', language))));
    }
    final applied = await SubtitleTracks.applyForSeries(
        storage, channel, widget.controller,
        isCurrent: () =>
            mounted &&
            context.read<PlaybackService>().controller == widget.controller);
    if (!mounted) return;
    if (!applied && picked != 'off') {
      messenger.showSnackBar(SnackBar(
          content:
              Text(tr('No {language} subtitles for this title.', language))));
    }
  }

  /// Background, colour and font ([SubtitleStyle]); one pick per opening.
  Future<void> _pickStyle() async {
    final prefs = context.read<AppPreferences>();
    final style = prefs.subtitleStyle;
    Widget heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                fontWeight: FontWeight.w600)));
    final picked = await _sheet<(String, String)>(
      tr('Subtitle style'),
      (sheet) => [
        heading(tr('Subtitle background')),
        for (final (id, name) in SubtitleStyle.backgrounds)
          _option(sheet,
              selected: id == style.background,
              title: tr(name),
              result: ('background', id)),
        heading(tr('Subtitle colour')),
        for (final (id, name) in SubtitleStyle.colours)
          _option(sheet,
              selected: id == style.colour,
              title: tr(name),
              result: ('colour', id)),
        heading(tr('Subtitle font')),
        for (final (id, name) in SubtitleStyle.fonts)
          _option(sheet,
              selected: id == style.font,
              title: tr(name),
              result: ('font', id)),
      ],
    );
    switch (picked) {
      case ('background', final id):
        prefs.setSubtitleBackground(id);
      case ('colour', final id):
        prefs.setSubtitleColour(id);
      case ('font', final id):
        prefs.setSubtitleFont(id);
    }
  }

  /// Extra small / Small / Normal / Large / Extra large ([AppPreferences.subtitleScale]).
  Future<void> _pickSize() async {
    final prefs = context.read<AppPreferences>();
    final current = AppPreferences.subtitleSizeName(prefs.subtitleScale);
    final scale = await _sheet<double>(
      tr('Subtitle size'),
      (sheet) => [
        for (final (value, name) in AppPreferences.subtitleSizes)
          _option(sheet,
              selected: name == current, title: tr(name), result: value),
      ],
    );
    if (scale != null) prefs.setSubtitleScale(scale);
  }

  Future<void> _searchOnline() async {
    final channel = _channel;
    if (channel == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final results = _addons.search(channel);
    final chosen = await _sheet<OnlineSubtitle>(
      tr('Online subtitles'),
      (sheet) => [
        FutureBuilder<List<OnlineSubtitle>>(
          future: results,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final list = snap.data ?? const <OnlineSubtitle>[];
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Text(tr('No subtitles found for this title.'),
                    style: const TextStyle(color: Colors.white70)),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < list.length; i++)
                  TvMenuTile(
                    autofocus: i == 0,
                    icon: Icons.subtitles_outlined,
                    title: languageName(list[i].lang).isEmpty
                        ? list[i].lang
                        : languageName(list[i].lang),
                    subtitle: [list[i].addonName, list[i].fileName ?? '']
                        .where((x) => x.isNotEmpty)
                        .join(' · '),
                    onTap: () => Navigator.of(sheet).pop(list[i]),
                  ),
              ],
            );
          },
        ),
      ],
    );
    if (chosen == null || !mounted) return;
    await _applyOnline(chosen, messenger);
  }

  static String _langLabel(String lang) =>
      languageName(lang).isEmpty ? lang : languageName(lang);

  Future<void> _applyOnline(
      OnlineSubtitle chosen, ScaffoldMessengerState messenger,
      {bool automatic = false}) async {
    final storage = context.read<StorageService>();
    try {
      final text =
          await AddonService.download(chosen, automatic: automatic);
      await SubtitleTracks.useExternal(widget.controller, text);
      SubtitleTracks.externalLabel[_playerId] = _langLabel(chosen.lang);
      await storage.addOnlineSubtitleLang(chosen.lang);
      await SubtitleTracks.rememberForSeries(storage, _channel,
          kind: 'online', lang: chosen.lang);
    } catch (_) {
      messenger.showSnackBar(SnackBar(
          content: Text(tr('Couldn\'t download that subtitle. Try another.'))));
    }
  }

  /// A remembered language: the first match for this title, else the full
  /// online list to pick from.
  Future<void> _applyOnlineLang(String lang) async {
    final channel = _channel;
    if (channel == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(tr('Looking for {language} subtitles…',
            {'language': _langLabel(lang)}))));
    final results = await _addons.search(channel, sureOnly: true);
    if (!mounted) return;
    final match = results.where((s) => s.lang == lang).firstOrNull;
    if (match == null) {
      messenger.showSnackBar(SnackBar(
          content: Text(tr('No {language} subtitles online for this title.',
              {'language': _langLabel(lang)}))));
      return _searchOnline();
    }
    await _applyOnline(match, messenger, automatic: true);
  }

  @override
  Widget build(BuildContext context) {
    if (_tracks.isEmpty && !_canSearchOnline) return const SizedBox.shrink();
    return LabeledIconButton(
      icon: Icons.subtitles,
      label: tr('Subtitles'),
      onPressed: _openPicker,
    );
  }
}

/// The Subtitle sync tile ([showSubtitleDelayAdjuster], kept per title by
/// [SubtitleDelay]): there while subtitles the viewer picked show on this
/// player, or while the title has a delay (so it can go back to none), with
/// the delay under it. Subtitles > Subtitle sync is there either way.
class _SubtitleSyncButton extends StatelessWidget {
  const _SubtitleSyncButton({
    super.key,
    required this.controller,
    required this.channel,
    this.onActivity,
  });

  final VideoPlayerHdrController controller;
  final Channel channel;
  final VoidCallback? onActivity;

  @override
  Widget build(BuildContext context) {
    StorageService? storage;
    try {
      storage = context.read<StorageService>();
    } on ProviderNotFoundException {
      storage = null;
    }
    return ListenableBuilder(
      listenable: Listenable.merge([
        SubtitleTracks.trackOn,
        SubtitleTracks.externalFor,
        SubtitleDelay.instance,
      ]),
      builder: (context, _) {
        final ms =
            storage == null ? 0 : SubtitleDelay.instance.of(storage, channel);
        if (ms == 0 &&
            !SubtitleTracks.showsSubtitles(
                SubtitleTracks.playerIdOf(controller))) {
          return const SizedBox.shrink();
        }
        return LabeledIconButton(
          icon: Icons.subtitles_outlined,
          label: tr('Subtitle sync'),
          detail: SubtitleDelay.detail(ms),
          onPressed: () {
            onActivity?.call();
            showSubtitleDelayAdjuster(context, channel);
          },
        );
      },
    );
  }
}

/// Manual one-press failover to a linked channel on another playlist —
/// see [PlayerControls.linkedChannel]'s doc comment. Always shown (not
/// conditional on anything actually being wrong right now), same
/// "there whether you need it or not" shape as the skip/next-episode
/// buttons either side of it. The bare swap icon means nothing on its
/// own — there's no established icon convention for "cross-playlist
/// failover" the way there is for play/pause or skip — so this was the
/// first button to get [LabeledIconButton]'s on-focus label treatment;
/// every other situational button in the secondary row has it now too.
/// Options row: the live buffer (Settings > Playback > Live buffer). The
/// native player takes a new reserve at once, so a channel that keeps
/// stalling can be tried with a bigger one without leaving it.
class _LiveBufferButton extends StatefulWidget {
  const _LiveBufferButton({
    required this.controller,
    required this.channel,
    required this.ownsPlayer,
    this.onActivity,
  });

  final VideoPlayerHdrController controller;
  final Channel channel;

  /// The main player (PlaybackService's): only it has a live buffer.
  final bool ownsPlayer;
  final VoidCallback? onActivity;

  @override
  State<_LiveBufferButton> createState() => _LiveBufferButtonState();
}

class _LiveBufferButtonState extends State<_LiveBufferButton> {
  int? _ms;

  @override
  Widget build(BuildContext context) {
    int ms;
    try {
      ms = _ms ?? context.read<StorageService>().getLiveBufferMs();
    } on ProviderNotFoundException {
      ms = 0;
    }
    return LabeledIconButton(
      icon: Icons.hourglass_bottom,
      label: tr('Buffer'),
      detail: liveBufferShortName(ms),
      onPressed: () async {
        widget.onActivity?.call();
        final picked = await pickLiveBuffer(context);
        if (picked == null || !mounted) return;
        setState(() => _ms = picked);
        widget.onActivity?.call();
        if (widget.ownsPlayer) {
          await VodBuffering.configure(widget.controller, widget.channel);
        }
      },
    );
  }
}

class _LinkedChannelButton extends StatelessWidget {
  const _LinkedChannelButton({required this.linkedChannel});

  final Channel linkedChannel;

  @override
  Widget build(BuildContext context) {
    final playlistName = context
        .watch<PlaylistManager>()
        .playlistNameFor(linkedChannel.playlistId);
    return LabeledIconButton(
      icon: Icons.swap_horiz,
      label: tr('Switch to {playlistName}: {name}',
          {'playlistName': playlistName, 'name': linkedChannel.name}),
      shortLabel: playlistName,
      onPressed: () => context.read<PlaybackService>().play(linkedChannel),
    );
  }
}

/// An icon button that explains itself on focus — [IconButton]'s own
/// `tooltip` doesn't reach anyone driving by D-pad remote (no hover, no
/// long-press-for-tooltip gesture, so that text only ever reached a
/// screen reader). Originally built just for [_LinkedChannelButton];
/// reported directly that revealing `PlayerControls`'s secondary row at
/// all only solved "I didn't know this existed" and not "I don't know
/// what this icon does" for every *other* button in it — this is now
/// shared by all of them (Recall, Reload, audio track, linked-channel)
/// instead of leaving one explained and the rest bare.
/// The options row's status line, left side: the channel and the
/// programme on now ("TSN 1 | NHL Hockey"; catch-up: the programme at the
/// replay position), or a movie / episode's own title. Owner, 2026-11-06.
class _OptionsTitle extends StatelessWidget {
  const _OptionsTitle(
      {required this.controller,
      required this.channel,
      required this.title,
      required this.isLive});

  final VideoPlayerHdrController controller;
  final Channel? channel;
  final String title;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    EpgService? epg;
    PlaybackService? playback;
    try {
      epg = context.watch<EpgService>();
    } on ProviderNotFoundException {
      epg = null;
    }
    try {
      playback = context.read<PlaybackService>();
    } on ProviderNotFoundException {
      playback = null;
    }
    final session = playback?.catchup;
    final live = session?.live ?? channel;
    final name = session != null || isLive ? (live?.name ?? title) : title;
    String? programme;
    if (session != null && epg != null) {
      programme = CatchupSession.programmeAt(
              epg.getPrograms(session.live.epgId),
              session.playhead(controller.value.position))
          ?.title;
    } else if (isLive && live != null) {
      programme = epg?.getCurrentProgram(live.epgId)?.title;
    }
    return OptionsTitleText(name: name, programme: programme);
  }
}

/// The options row's status line, right side: the playing sound as
/// "English • Stereo" / "English • Dolby Atmos" (selected audio track's
/// language and layout, the Android picker's rules). Read every 5 s like the badges; empty while
/// the stream reports nothing.
class _AudioSummary extends StatefulWidget {
  const _AudioSummary({super.key, required this.controller});

  final VideoPlayerHdrController controller;

  @override
  State<_AudioSummary> createState() => _AudioSummaryState();
}

class _AudioSummaryState extends State<_AudioSummary> {
  String? _text;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final c = widget.controller;
    if (!c.isAudioTrackSupportAvailable()) return;
    try {
      final tracks = await c.getAudioTracks();
      VideoAudioTrack? selected;
      for (final t in tracks) {
        if (t.isSelected) selected = t;
      }
      final language = selected?.language?.toLowerCase() ?? '';
      final text = [
        if (language.isNotEmpty &&
            !_AudioTrackButtonState._noLanguage.contains(language))
          languageName(language),
        // Atmos (E-AC-3 JOC) the way the ATMOS badge reads it, else the
        // layout (owner, 2026-11-06: an Atmos channel said "5.1").
        DataPoolCard.isAtmos(selected?.codec)
            ? 'Dolby Atmos'
            : DataPoolCard.channelsName(selected?.channelCount),
      ].whereType<String>().where((s) => s.isNotEmpty).join(' • ');
      if (mounted && text != _text) setState(() => _text = text);
    } catch (_) {
      // No track info for this stream: nothing shown.
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = _text;
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Text(text,
        style: const TextStyle(color: Colors.white, fontSize: 12));
  }
}

/// The live player's one bottom bar on a TV remote (owner's Discord poll,
/// 2026-11-17: ~90 % for the bottom). The info card at the top and the bar
/// under it showed the name, the times and the progress twice and took
/// ~370 px of a 1080p picture. Mockups: dev-notes/player-info-bar.md.
/// - Line 1: clock | logo, channel, playlist | programme ... time left,
///   REC, [badges] (quality / FPS / sound).
/// - Line 2: [timeline] (start - progress - end; on Android, a catch-up
///   channel's Up reaches it and Left/Right go back in time).
/// - Line 3: the description. A zap ([buttons] off): full width and nothing
///   here takes focus, so Up/Down keep zapping. OK: it shortens and
///   star / [playPause] / Channel schedule appear at its right.
///
/// Android's player ([PlayerControls.liveInfoBar]) and the Apple TV player
/// (`DesktopPlayerScreen` on a remote) both draw it, with their own
/// player's badges, timeline and Play / Pause: the two TV players look the
/// same (owner, 2026-11-20: he guides Apple TV users from his Android box).
class LiveInfoBar extends StatelessWidget {
  const LiveInfoBar({
    super.key,
    required this.title,
    required this.epgId,
    required this.channel,
    required this.badges,
    required this.timeline,
    required this.playPause,
    this.buttons = false,
    this.isFavorite,
    this.onToggleFavorite,
    this.onSchedule,
    this.onActivity,
    this.inset = EdgeInsets.zero,
  });

  final String title;

  /// The guide id of [channel] (rawId or a manual override).
  final String epgId;
  final Channel? channel;

  /// Line 1's end: the player's quality / FPS / sound badges.
  final List<Widget> badges;

  /// Line 2.
  final Widget timeline;

  /// Line 3's Play / Pause ([playPauseButton]), shown with [buttons].
  final Widget playPause;

  /// OK: star / Play-Pause / Channel schedule at the end of line 3.
  final bool buttons;
  final bool? isFavorite;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onSchedule;
  final VoidCallback? onActivity;

  /// Kept clear of the system bars (phones; zero on a TV).
  final EdgeInsets inset;

  /// The start / end times of line 2 (line 3 lines up with them).
  static const timeStyle = TextStyle(color: Colors.white70, fontSize: 13);

  /// Line 3's round button with [child] (Live pause & rewind's -N / +N).
  static Widget roundButton(
          {required String label,
          required VoidCallback onPressed,
          required Widget child}) =>
      _InfoBarButton(
          round: true, label: label, onPressed: onPressed, child: child);

  /// Line 3's text button (Live pause & rewind's LIVE).
  static Widget textButton(
          {required String label,
          required IconData icon,
          required VoidCallback onPressed}) =>
      _InfoBarButton(
        label: label,
        onPressed: onPressed,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 17, color: Colors.amber),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ]),
      );

  /// Line 3's round Play / Pause.
  static Widget playPauseButton(
          {required bool playing,
          required VoidCallback onPressed,
          FocusNode? focusNode}) =>
      _InfoBarButton(
        round: true,
        focusNode: focusNode,
        label: playing ? tr('Pause') : tr('Play'),
        onPressed: onPressed,
        child: Icon(playing ? Icons.pause : Icons.play_arrow,
            size: 24, color: Colors.white),
      );

  @override
  Widget build(BuildContext context) {
    EpgService? epg;
    try {
      epg = context.watch<EpgService>();
    } on ProviderNotFoundException {
      epg = null;
    }
    final live = channel;
    var playlist = '';
    if (live != null) {
      try {
        // select: the catalog warm-up notifies up to every 400 ms
        // (CLAUDE.md §10 (14)).
        playlist = context.select<PlaylistManager, String>(
            (m) => m.playlistNameFor(live.playlistId).trim());
      } on ProviderNotFoundException {
        playlist = '';
      }
    }
    final program = epg?.getCurrentProgram(epgId);
    const strong = TextStyle(
        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700);
    const dim = TextStyle(color: Colors.white70, fontSize: 13);
    final logo = live?.logoUrl;
    Widget divider() => Container(
        width: 1,
        height: 22,
        margin: const EdgeInsets.symmetric(horizontal: 14),
        color: Colors.white24);

    final line1 = LayoutBuilder(
      builder: (context, box) => Row(children: [
        const PlayerBarClock(
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
        divider(),
        if (logo != null && logo.isNotEmpty) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 64, maxHeight: 22),
            child: CachedNetworkImage(
                imageUrl: logo,
                fit: BoxFit.contain,
                // Decoded small (CLAUDE.md §10 (6)).
                memCacheWidth: 160,
                errorWidget: (_, __, ___) => const SizedBox.shrink()),
          ),
          const SizedBox(width: 10),
        ],
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * 0.26),
          child: Text(title,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: strong),
        ),
        if (playlist.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: GoldTag(
                label: playlist,
                fontSize: 12,
                margin: const EdgeInsets.only(left: 10)),
          ),
        divider(),
        Expanded(
          child: program == null
              // "Loading guide…" while a full guide update runs.
              ? NoGuideDataText(
                  loading: epg?.loadingGuide,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: dim)
              : Text(program.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: strong),
        ),
        const SizedBox(width: 12),
        _LiveRemainingLabel(channelId: epgId, style: dim),
        if (live != null) RecPill(channel: live),
        ...badges,
      ]),
    );

    const timeStyle = LiveInfoBar.timeStyle;
    final line2 = timeline;

    // Invisible start / end times: the description lines up with the
    // progress bar above it.
    Widget ghostTime(DateTime t) => Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Text(TimeFormat.hm.format(t), style: timeStyle));
    final description =
        (program?.description ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    final line3 = Row(children: [
      if (program != null) ...[
        ghostTime(program.start),
        const SizedBox(width: 10),
      ],
      Expanded(
        // Two lines (owner photo, +824: one left room beside the buttons);
        // 2 x 15.6 fits the 38 px line, the bar keeps its height.
        child: Text(description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: dim.copyWith(height: 1.2)),
      ),
      if (!buttons && program != null) ...[
        const SizedBox(width: 10),
        ghostTime(program.stop),
      ],
      if (buttons) ...[
        const SizedBox(width: 16),
        if (onToggleFavorite != null) ...[
          _InfoBarButton(
            round: true,
            label: isFavorite == true
                ? tr('Remove from favorites')
                : tr('Add to favorites'),
            onPressed: () {
              onActivity?.call();
              onToggleFavorite!();
            },
            child: Icon(isFavorite == true ? Icons.star : Icons.star_border,
                size: 24,
                color: isFavorite == true ? Colors.amber : Colors.white),
          ),
          const SizedBox(width: 8),
        ],
        playPause,
        if (onSchedule != null) ...[
          const SizedBox(width: 12),
          _InfoBarButton(
            label: tr('Channel schedule'),
            onPressed: onSchedule!,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.event_note, size: 17, color: Colors.white),
              const SizedBox(width: 7),
              Text(tr('Channel schedule'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
        ],
      ],
    ]);

    return Container(
      key: const ValueKey('live-info-bar'),
      height: PlayerControls.liveInfoBarHeight + inset.bottom,
      // 7 + the 1 px top border.
      padding: EdgeInsets.fromLTRB(
          20 + inset.left, 7, 20 + inset.right, 8 + inset.bottom),
      decoration: BoxDecoration(
        color: RefinedFinish.surface(
            context,
            playerMenuColor(
                const Color(0xD90D1014), playerBarTransparency(context))),
        border: const Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 34, child: line1),
          SizedBox(height: 24, child: Center(child: line2)),
          SizedBox(height: 38, child: line3),
        ],
      ),
    );
  }
}

/// The TV options row's look (Down from the player bar): the Media Hub top
/// menu's glass pill with round icon tiles ([LabeledIconButton] draws as a
/// tile inside it) and short labels under them, a status line above it
/// (what is playing on the left, the sound on the right). Android's player
/// ([PlayerControls.optionsRow]) and the Apple TV player draw it.
class PlayerOptionsPill extends StatelessWidget {
  const PlayerOptionsPill({
    super.key,
    required this.tiles,
    required this.title,
    required this.live,
    required this.catchup,
    this.sound,
    this.inset = EdgeInsets.zero,
  });

  final List<Widget> tiles;

  /// The status line's left side ([OptionsTitleText]).
  final Widget title;

  /// The LIVE / CATCH-UP pill after [title].
  final bool live;
  final bool catchup;

  /// The status line's right side: the playing sound.
  final Widget? sound;
  final EdgeInsets inset;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    // Options row transparency: the fade behind the row, and the pill gets
    // a dark fill below 15 % (none at 15 %: its gradient replaced the
    // colour, the old look) up to solid at 0 %.
    final t = playerOptionsTransparency(context);
    final pillFill = Colors.black.withValues(alpha: playerMenuAlpha(0, t));
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          stops: const [0, 0.65, 1],
          colors: [
            playerMenuColor(const Color(0xCC000000), t),
            playerMenuColor(const Color(0x66000000), t),
            const Color(0x00000000),
          ],
        ),
      ),
      // 40 at the sides clears TV overscan (the first tile was cut off on
      // the Formuler's TV).
      padding: EdgeInsets.fromLTRB(
          40 + inset.left, 14, 40 + inset.right, 4 + inset.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hugs its buttons, centred (owner photo, 2026-11-06); a long
          // row still scrolls inside the screen width.
          Align(
            // The title line sits on the pill, as wide as it (owner photo,
            // 2026-11-06): the Stack takes the pill's size, the line floats
            // in the space reserved above it.
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Color.alphaBlend(
                            Colors.white.withValues(alpha: 0.10), pillFill),
                        Color.alphaBlend(
                            Colors.white.withValues(alpha: 0.04), pillFill),
                      ]),
                      color: const Color(0xE6000000),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white24),
                      boxShadow: GlassBlur.shadows([
                        BoxShadow(
                            color: playerMenuColor(Colors.black54, t),
                            blurRadius: 8),
                      ]),
                    ),
                    child: _OptionTiles(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          // Top-aligned: a tile with a value line (Buffer
                          // "Off") is taller and, centred, sat higher than
                          // the rest (owner photo, 2026-11-12).
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...tiles,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: -24,
                    height: 20,
                    child: Row(
                      children: [
                        Flexible(child: title),
                        if (live || catchup) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                                color: catchup ? Colors.transparent : accent,
                                border: Border.all(color: accent),
                                borderRadius: BorderRadius.circular(12)),
                            child: Text(
                                catchup
                                    ? tr('Catch-up').toUpperCase()
                                    : tr('LIVE'),
                                style: TextStyle(
                                    color: catchup ? accent : Colors.black,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6)),
                          ),
                        ],
                        const Spacer(),
                        if (sound case final sound?) sound,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The options row's status line, left side: "TSN 1 | NHL Hockey" (the
/// channel and the programme on now or at the replay position), or a
/// movie / episode's own title alone.
class OptionsTitleText extends StatelessWidget {
  const OptionsTitleText({super.key, required this.name, this.programme});

  final String name;
  final String? programme;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: Colors.white, fontSize: 12);
    final programme = this.programme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(fontWeight: FontWeight.w700)),
        ),
        if (programme != null && programme.isNotEmpty) ...[
          Container(
              width: 1,
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: Colors.white38),
          Flexible(
            flex: 2,
            child: Text(programme,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
          ),
        ],
      ],
    );
  }
}

/// One tile of the TV options row that the player screen adds itself
/// (Channels list, Channel schedule, Sources, Fill, Data pool, Search).
class PlayerOption {
  const PlayerOption(
      {required this.icon,
      required this.label,
      required this.onPressed,
      this.detail,
      this.id});

  /// Its place in the viewer's options row order
  /// ([ReorderableOptionTiles]); [label] when null.
  final String? id;

  final IconData icon;
  final String label;
  final String? detail;
  final VoidCallback onPressed;
}

/// Under the options row, [LabeledIconButton]s draw as big tiles (icon
/// over a label, TiviMate-style) instead of the bar's icon + hover label.
class _OptionTiles extends InheritedWidget {
  const _OptionTiles({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OptionTiles>() != null;

  @override
  bool updateShouldNotify(_OptionTiles oldWidget) => false;
}

class LabeledIconButton extends StatefulWidget {
  const LabeledIconButton(
      {super.key,
      required this.icon,
      required this.label,
      required this.onPressed,
      this.detail,
      this.shortLabel});

  final IconData icon;
  final String label;

  /// The options row's one- or two-word name under the round button
  /// ("Recent", "Multiview"); [label] when null.
  final String? shortLabel;
  final VoidCallback onPressed;

  /// Second line under the label in the options row (e.g. "+150 ms").
  final String? detail;

  @override
  State<LabeledIconButton> createState() => _LabeledIconButtonState();
}

class _LabeledIconButtonState extends State<LabeledIconButton> {
  // IconButton has no onFocusChange of its own to hook — an explicit
  // FocusNode passed to it, listened to directly, is the reliable way to
  // track its real D-pad focus state regardless of that (a second, outer
  // Focus wrapper risks not being the node the D-pad actually lands on,
  // since IconButton manages its own internally when none is given).
  final FocusNode _focusNode = FocusNode(debugLabel: 'labeled-icon-button');
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  /// The options row's button: a round icon (filled with the accent when
  /// focused, like the Media Hub top menu's lit buttons) over a short
  /// label that turns the accent colour too.
  Widget _buildTile(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    // Focus style Quiet (FocusLook): a light tint and an off-white ring
    // instead of the accent-filled circle and its glow; white label.
    final quiet = FocusLook.of(context);
    return InkWell(
      focusNode: _focusNode,
      onTap: widget.onPressed,
      borderRadius: BorderRadius.circular(16),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: FocusLook.duration(
                  context, const Duration(milliseconds: 140)),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _focused
                    ? (quiet ? FocusLook.tint : accent)
                    : Colors.white.withValues(alpha: 0.06),
                border: Border.all(
                    color: _focused
                        ? (quiet ? FocusLook.outline : accent)
                        : Colors.white38,
                    width: _focused && quiet ? FocusLook.outlineWidth : 1),
                boxShadow: GlassBlur.shadows(_focused && !quiet
                    ? [
                        BoxShadow(
                            color: accent.withValues(alpha: 0.45),
                            blurRadius: 8)
                      ]
                    : null),
              ),
              child: Icon(widget.icon,
                  color: _focused && !quiet ? Colors.black : Colors.white,
                  size: 18),
            ),
            const SizedBox(height: 4),
            Text(
              widget.shortLabel ?? widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _focused ? FocusLook.focusedText(context, accent) : Colors.white,
                  fontSize: 10,
                  fontWeight: _focused ? FontWeight.w700 : FontWeight.w500),
            ),
            if (widget.detail case final detail?)
              Text(detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: accent, fontSize: 9)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Phone player: a slot of the pill (touch only, no focus to show).
    if (PlayerPill.inPill(context)) {
      return PlayerPill.slot(
          icon: widget.icon,
          label: widget.shortLabel ?? widget.label,
          semanticLabel: widget.label,
          detail: widget.detail,
          onTap: widget.onPressed);
    }
    if (_OptionTiles.of(context)) return _buildTile(context);
    // Stack, not a Column — a Column makes the label a real sibling of
    // the icon, growing (and visibly shifting) the whole row every time a
    // label appears, confirmed directly on real hardware the first time
    // this pattern was built. Clip.none plus Positioned below means only
    // the IconButton itself (the sole non-positioned child) sizes this
    // Stack — the label floats up over the video without the row's own
    // layout ever knowing it's there.
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        IconButton(
          focusNode: _focusNode,
          icon: Icon(widget.icon, color: Colors.white),
          tooltip: widget.label,
          onPressed: widget.onPressed,
        ),
        // A negative `bottom` (not just stacked above via normal flow) is
        // what actually lets this float free of the button's own
        // footprint — paired with Clip.none above, so it renders over the
        // video rather than being clipped at the button's edge.
        // Deliberately quiet (no border, lower opacity, small text) — a
        // "ghost" hint reads as unfocused decoration, not another solid
        // control competing with the real button underneath it.
        if (_focused)
          Positioned(
            bottom: 44,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                constraints: const BoxConstraints(maxWidth: 220),
                decoration: RefinedFinish.decorate(
                    context,
                    BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(6),
                    )),
                child: Text(
                  widget.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A tap jumps 10 seconds; holding it down keeps seeking in that direction,
/// accelerating the longer it's held — same "hold to fast-forward" most
/// video players have. Handles both touch (hold gesture) and D-pad (a
/// held Select/Enter key) — Flutter has no built-in "key held for N ms"
/// primitive, so this tracks key down/up timing by hand, the same
/// technique used for the group-row long-press menu in TvHomeScreen.
/// The VOD seek bar. Touch/mouse drag it as before; on a remote, Up from
/// the buttons focuses it and Left/Right scrub a target marker — a tap is
/// 10 s, jumps grow while the key is held ([ScrubSteps]) — then one seek
/// lands 700 ms after the last press (or at once on OK). One seek instead
/// of one per step: each seek re-buffers, and IPTV servers are slow to.
class ScrubBar extends StatefulWidget {
  const ScrubBar({
    super.key,
    required this.onSeek,
    required this.position,
    required this.duration,
    this.onActivity,
  });

  /// The player's seek (Android's controller, the Apple TV player's mpv):
  /// both TV players share this bar.
  final void Function(Duration to) onSeek;
  final Duration position;
  final Duration duration;
  final VoidCallback? onActivity;

  @override
  State<ScrubBar> createState() => _ScrubBarState();
}

class _ScrubBarState extends State<ScrubBar> {
  final _focus = FocusNode(debugLabel: 'scrub-bar');
  Duration? _target;
  final _steps = ScrubSteps();
  Timer? _commit;

  /// The seek just sent: the marker stays on it until the player reports a
  /// position near it (at most [_landingWait]). Without it the marker went
  /// back to the old position for a moment, then jumped to the new one.
  Duration? _landing;
  DateTime? _landingSince;

  static const _commitDelay = Duration(milliseconds: 700);
  static const _landingWait = Duration(seconds: 3);

  @override
  void dispose() {
    _commit?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _move(int sign, {required bool repeat}) {
    widget.onActivity?.call();
    final step = _steps.next(repeat: repeat);
    if (step == null) return;
    final from = _target ?? _landed ?? widget.position;
    final next = from + step * sign;
    setState(() => _target = next < Duration.zero
        ? Duration.zero
        : next > widget.duration
            ? widget.duration
            : next);
    _commit?.cancel();
    _commit = Timer(_commitDelay, _seek);
  }

  void _seek() {
    _commit?.cancel();
    final target = _target;
    if (target != null) {
      widget.onSeek(target);
      _landing = target;
      _landingSince = DateTime.now();
    }
    if (mounted) setState(() => _target = null);
    _steps.reset();
  }

  /// [_landing] while the player hasn't reached it yet, else null.
  Duration? get _landed {
    final landing = _landing;
    if (landing == null) return null;
    final near = (widget.position - landing).abs() < const Duration(seconds: 2);
    if (near || DateTime.now().difference(_landingSince!) > _landingWait) {
      _landing = null;
      return null;
    }
    return landing;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _move(-1, repeat: event is KeyRepeatEvent);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _move(1, repeat: event is KeyRepeatEvent);
      return KeyEventResult.handled;
    }
    if (_target != null &&
        event is KeyDownEvent &&
        (key == LogicalKeyboardKey.select ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _seek();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final focused = _focus.hasFocus;
    final shown = _target ?? _landed ?? widget.position;
    final max = widget.duration.inMilliseconds;
    final value = shown.inMilliseconds.clamp(0, max).toDouble();
    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      onFocusChange: (has) {
        // Leaving mid-scrub still lands the seek the viewer picked.
        if (!has && _target != null) _seek();
        setState(() {});
      },
      // The target's time floats above the thumb. Beside the bar it took its
      // width: the whole bar shrank, so one 10 s press moved the thumb back
      // minutes, and forward again when the seek landed (owner's video,
      // 2026-11-17).
      child: Stack(clipBehavior: Clip.none, children: [
        ExcludeFocus(
          // 24 px instead of Slider's 48: the bar was too tall.
          child: SizedBox(
            height: 24,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: focused ? 5 : 3,
                activeTrackColor: focused ? scheme.primary : null,
                thumbColor: focused ? Colors.white : null,
                thumbShape:
                    RoundSliderThumbShape(enabledThumbRadius: focused ? 9 : 6),
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                value: value,
                max: max.toDouble(),
                onChanged: (v) =>
                    widget.onSeek(Duration(milliseconds: v.toInt())),
              ),
            ),
          ),
        ),
        if (_target != null)
          _FloatingNote(
            at: max > 0 ? value / max : 0,
            text:
                '${_clock(shown)}  (${_target! >= widget.position ? '+' : '−'}'
                '${_clock((_target! - widget.position).abs())})',
          ),
      ]),
    );
  }

  static String _clock(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
  }
}

/// A seek bar's label floating above it, over the video, at [at] (0 = left
/// end, 1 = right end; it never runs past either). A direct child of the
/// bar's Stack: it takes no room, so the bar keeps its width.
class _FloatingNote extends StatelessWidget {
  const _FloatingNote({required this.at, required this.text, this.color});

  final double at;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 26,
      child: IgnorePointer(
        child: Align(
          alignment: Alignment(at.clamp(0.0, 1.0) * 2 - 1, 1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color ?? Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// The live programme's timeline in the player bar: start and end times,
/// a bar up to now. On a catch-up channel it's a remote target (Up from
/// the buttons): Left/Right move a time back (growing steps, like
/// [ScrubBar]), and 700 ms after the last press (or OK) catch-up plays
/// from there; back to now = live. Without a guide listing it's hidden.
class _LiveTimeline extends StatefulWidget {
  const _LiveTimeline({
    required this.channel,
    required this.epgId,
    required this.playback,
    this.onActivity,
    this.fill,
    this.timeStyle,
  });

  final Channel channel;
  final String epgId;
  final PlaybackService playback;
  final VoidCallback? onActivity;

  /// The bar up to now while not focused (the live info bar: the accent).
  final Color? fill;
  final TextStyle? timeStyle;

  @override
  State<_LiveTimeline> createState() => _LiveTimelineState();
}

class _LiveTimelineState extends State<_LiveTimeline> {
  final _focus = FocusNode(debugLabel: 'live-timeline');
  DateTime? _target;
  final _steps = ScrubSteps();
  Timer? _commit;

  @override
  void initState() {
    super.initState();
    widget.playback.timeshift.addListener(_onShift);
  }

  @override
  void didUpdateWidget(covariant _LiveTimeline old) {
    super.didUpdateWidget(old);
    if (old.playback != widget.playback) {
      old.playback.timeshift.removeListener(_onShift);
      widget.playback.timeshift.addListener(_onShift);
    }
  }

  void _onShift() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.playback.timeshift.removeListener(_onShift);
    _commit?.cancel();
    _focus.dispose();
    super.dispose();
  }

  /// Live pause & rewind's copy, when it runs: the bar rewinds inside it
  /// (and past it through catch-up on a catch-up channel).
  TimeshiftState? get _shift {
    final ts = widget.playback.timeshift.value;
    return ts != null && ts.on ? ts : null;
  }

  /// The time on screen: now (the viewer's live: the channel's own delay),
  /// or behind it in the copy.
  DateTime _playingAt(DateTime now) {
    final ts = _shift;
    return ts == null || ts.atLive ? now : now.subtract(ts.away);
  }

  void _move(int sign, {required bool repeat}) {
    widget.onActivity?.call();
    final step = _steps.next(repeat: repeat);
    if (step == null) return;
    final now = DateTime.now();
    final from = _target ?? _playingAt(now);
    var next = from.add(step * sign);
    final ts = _shift;
    final oldest = widget.channel.hasCatchup
        ? CatchupSession.oldest(widget.channel, now)
        : now.subtract(ts?.reach ?? Duration.zero);
    if (next.isBefore(oldest)) next = oldest;
    if (next.isAfter(now)) next = now;
    setState(() => _target = next);
    _commit?.cancel();
    _commit = Timer(const Duration(milliseconds: 700), _go);
  }

  void _go() {
    _commit?.cancel();
    final target = _target;
    _steps.reset();
    if (mounted) setState(() => _target = null);
    if (target == null) return;
    if (_shift != null) {
      unawaited(
          widget.playback.timeshiftGoTo(DateTime.now().difference(target)));
      return;
    }
    if (DateTime.now().difference(target) < CatchupSession.liveEdge) return;
    unawaited(widget.playback.playCatchup(widget.channel, target));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _move(-1, repeat: event is KeyRepeatEvent);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _move(1, repeat: event is KeyRepeatEvent);
      return KeyEventResult.handled;
    }
    if (_target != null &&
        event is KeyDownEvent &&
        (key == LogicalKeyboardKey.select ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _go();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    EpgService? epg;
    try {
      epg = context.watch<EpgService>();
    } on ProviderNotFoundException {
      epg = null;
    }
    final now = DateTime.now();
    final programme = epg?.getCurrentProgram(widget.epgId);
    if (programme == null) return const SizedBox.shrink();
    final span = programme.stop.difference(programme.start).inSeconds;
    if (span <= 0) return const SizedBox.shrink();
    double at(DateTime t) =>
        (t.difference(programme.start).inSeconds / span).clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    final focused = _focus.hasFocus;
    final shift = _shift;
    final canScrub = widget.channel.hasCatchup || shift != null;
    final target = _target;
    final playing = _playingAt(now);
    final behind = shift != null && !shift.atLive;
    final hm = TimeFormat.hm;
    final bar = SizedBox(
      height: 18,
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth;
        return Stack(
          alignment: Alignment.centerLeft,
          clipBehavior: Clip.none,
          children: [
            Container(
                height: focused ? 5 : 3,
                decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(3))),
            Container(
                width: w * at(now),
                height: focused ? 5 : 3,
                decoration: BoxDecoration(
                    color: focused
                        ? scheme.primary
                        : widget.fill ?? Colors.white70,
                    borderRadius: BorderRadius.circular(3))),
            if (target != null || focused || behind)
              Positioned(
                left: (w * at(target ?? playing)) - (focused ? 8 : 6),
                child: Container(
                  width: focused ? 16 : 12,
                  height: focused ? 16 : 12,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.primary, width: 2)),
                ),
              ),
          ],
        );
      }),
    );
    // The target time and the Catch-up hint float above the bar, like
    // [ScrubBar]'s: beside it they took its width and moved every point.
    final timeStyle = widget.timeStyle ??
        const TextStyle(color: Colors.white70, fontSize: 12);
    final row = Stack(clipBehavior: Clip.none, children: [
      Row(children: [
        Text(hm.format(programme.start), style: timeStyle),
        const SizedBox(width: 10),
        Expanded(child: bar),
        const SizedBox(width: 10),
        Text(hm.format(programme.stop), style: timeStyle),
      ]),
      if (target != null)
        _FloatingNote(
          at: at(target),
          text: '${hm.format(target)}  '
              '(−${_ScrubBarState._clock(now.difference(target))})',
        )
      else if (focused)
        _FloatingNote(
            at: behind ? at(playing) : 1,
            text: shift != null && !widget.channel.hasCatchup
                ? tr('◀ Rewind')
                : tr('◀ Catch-up'),
            color: scheme.primary),
    ]);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: canScrub
          ? Focus(
              focusNode: _focus,
              onKeyEvent: _onKey,
              onFocusChange: (has) {
                if (!has && _target != null) _go();
                setState(() {});
              },
              child: row,
            )
          : ExcludeFocus(child: row),
    );
  }
}

class SkipHoldButton extends StatefulWidget {
  const SkipHoldButton(
      {super.key,
      required this.forward,
      required this.onSeek,
      this.iconSize = 28});

  /// +N (forward) or -N; N = [SkipStep.seconds] (Settings > Skip buttons).
  final bool forward;

  /// 28 in the bar; bigger in [PlayerTouchTransport].
  final double iconSize;

  /// Called once with [SkipStep.tap] for a normal tap/click, or
  /// repeatedly with a growing amount for as long as it's held.
  final void Function(Duration amount) onSeek;

  @override
  State<SkipHoldButton> createState() => _SkipButtonState();
}

class _SkipButtonState extends State<SkipHoldButton> {
  Timer? _holdTimer;
  int _tick = 0;
  bool _heldPastTap = false;
  bool _focused = false;

  static const _holdInterval = Duration(milliseconds: 400);

  // Reported directly, and confirmed by exactly how it was reproduced —
  // "even if you'd stop hold, hit stop or hit -10, it would never stop
  // the ticks": pressing *any other button* moves D-pad focus away from
  // this one, so the KeyUpEvent this relied on to call _endHold() lands
  // on whatever's focused now instead — never here. Nothing ever told
  // this widget's own Timer.periodic to stop, so it kept firing forever,
  // independent of anything the user did afterward. `_holdTimer` isn't
  // tied to the widget's own lifecycle either — it survives a rebuild,
  // and only Flutter calling dispose() (this widget actually being torn
  // down) would stop it on its own.
  //
  // Two backstops, not just one, since the trigger for the stuck state
  // wasn't really "no way to detect key-up" (that part already worked
  // for a clean single press) — it was "no *other* signal ever stops an
  // in-progress hold once focus moves." onFocusChange below closes the
  // actual gap (losing focus always means losing control over whether
  // this is still being held, regardless of why); _maxHoldTicks is a
  // hard ceiling regardless of cause, so a hold can never run away
  // indefinitely even if some other, not-yet-seen path has the same gap.
  static const _maxHoldTicks = 50; // 50 * 400ms = 20s of continuous hold

  void _startHold() {
    _tick = 0;
    _heldPastTap = false;
    _holdTimer?.cancel();
    _holdTimer = Timer.periodic(_holdInterval, (timer) {
      _heldPastTap = true;
      _tick++;
      if (_tick >= _maxHoldTicks) {
        timer.cancel();
        _holdTimer = null;
      }
      // Accelerates the longer it's held: one step (10 s by default), three
      // times, then two steps a tick, then three, and so on — not just a
      // constant fast-seek speed.
      widget.onSeek(Duration(seconds: SkipStep.seconds * (1 + _tick ~/ 3)));
    });
  }

  void _endHold() {
    _holdTimer?.cancel();
    _holdTimer = null;
    if (!_heldPastTap) widget.onSeek(SkipStep.tap);
  }

  /// Same cleanup as [_endHold], minus the tap-fallback seek — losing
  /// focus mid-hold isn't a clean release to treat as "was actually just
  /// a tap," it's an interruption; the only thing that matters here is
  /// making sure nothing keeps running.
  void _stopHoldOnFocusLoss() {
    _holdTimer?.cancel();
    _holdTimer = null;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final isActivateKey = event.logicalKey == LogicalKeyboardKey.select ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter ||
        event.logicalKey == LogicalKeyboardKey.gameButtonA;
    if (!isActivateKey) return KeyEventResult.ignored;
    if (event is KeyDownEvent) {
      _startHold();
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) {
      _endHold();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Every palette now gets the same contour + gradient-sheen treatment
    // — see `TvHomeScreen._SelectableRow`'s doc comment for the full
    // story.
    return Focus(
      onKeyEvent: _handleKeyEvent,
      onFocusChange: (f) {
        setState(() => _focused = f);
        if (!f) _stopHoldOnFocusLoss();
      },
      child: GestureDetector(
        onTapDown: (_) => _startHold(),
        onTapUp: (_) => _endHold(),
        onTapCancel: _endHold,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: _ringDecoration(context, _focused),
          // `scheme.tertiary` — a dedicated icon/symbol-glyph accent,
          // separate from the border/gradient accent (`scheme.primary`)
          // — see `buildPaletteColorScheme`'s own doc comment for why
          // (Habs: white contour, blue icons).
          child: SkipIcon(
              forward: widget.forward,
              color: _focused
                  ? FocusLook.focusedText(context, scheme.tertiary)
                  : Colors.white,
              size: widget.iconSize),
        ),
      ),
    );
  }
}

/// The bar's round-button focus look: accent ring, dark sheen and glow, on
/// at once (no fade). [SkipHoldButton] and [RingIconButton] share it, so the
/// bar has one focus highlight.
Decoration _ringDecoration(BuildContext context, bool focused) {
  final scheme = Theme.of(context).colorScheme;
  // Focus style Quiet (FocusLook): tint + off-white ring, no glow.
  if (FocusLook.of(context)) {
    return BoxDecoration(
        shape: BoxShape.circle,
        color: focused ? FocusLook.tint : Colors.transparent,
        border: focused
            ? Border.all(
                color: FocusLook.outline, width: FocusLook.outlineWidth)
            : null);
  }
  return RefinedFinish.decorate(
      context,
      BoxDecoration(
        shape: BoxShape.circle,
        color: focused ? null : Colors.transparent,
        gradient: focused
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black,
                  Color.lerp(Colors.black, scheme.primaryContainer, 0.4)!,
                  Colors.black,
                ],
                stops: const [0.0, 0.5, 1.0],
              )
            : null,
        border: focused ? Border.all(color: scheme.primary, width: 2) : null,
        boxShadow: GlassBlur.shadows(focused
            ? [
                BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.45),
                    blurRadius: 12)
              ]
            : const []),
      ),
      focused: focused);
}

/// A round bar button (star, previous / next, restart, play / pause) with
/// [SkipHoldButton]'s focus ring. Stock IconButtons showed Material's faint
/// grey focus circle, fading in, beside the -10 / +10 rings (owner photos,
/// 2026-11-19: "two focus highlights is weird, the lighter one is barely
/// noticeable"). OK acts on the press only: the Homatics remote sends an
/// OK repeat ~420 ms after a press, which paused and played again.
class RingIconButton extends StatefulWidget {
  const RingIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = Colors.white,
    this.focusNode,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// The icon's colour at rest (the star is amber when set).
  final Color color;
  final FocusNode? focusNode;

  @override
  State<RingIconButton> createState() => _RingIconButtonState();
}

class _RingIconButtonState extends State<RingIconButton> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!isActivateKey(event.logicalKey)) return KeyEventResult.ignored;
    if (event is KeyDownEvent) widget.onPressed?.call();
    // The repeat and the release too: nothing else may act on them.
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rest = widget.color;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: Focus(
          focusNode: widget.focusNode,
          onKeyEvent: _onKey,
          onFocusChange: (f) => setState(() => _focused = f),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: _ringDecoration(context, _focused),
              child: Icon(widget.icon,
                  color: _focused && rest == Colors.white
                      ? FocusLook.focusedText(context, scheme.tertiary)
                      : rest),
            ),
          ),
        ),
      ),
    );
  }
}

/// A value that never changes ([PlayerControls.active] off).
class _Still<T> implements ValueListenable<T> {
  const _Still(this.value);

  @override
  final T value;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// Live pause & rewind's -N / +N on the bar and the phone transport: only
/// while the copy runs ([PlaybackService.timeshift]); presses gather and
/// land as one jump ([PlaybackService.timeshiftNudge]).
class TimeshiftSkipButton extends StatelessWidget {
  const TimeshiftSkipButton({
    super.key,
    required this.playback,
    required this.forward,
    this.onActivity,
    this.iconSize = 28,
    this.disc = false,
    this.gapBefore = 0,
    this.gapAfter = 0,
  });

  final PlaybackService playback;
  final bool forward;
  final VoidCallback? onActivity;
  final double iconSize;

  /// The phone transport's dark disc behind the button.
  final bool disc;
  final double gapBefore;
  final double gapAfter;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<TimeshiftState?>(
        valueListenable: playback.timeshift,
        builder: (context, ts, _) {
          if (ts == null || !ts.on) return const SizedBox.shrink();
          Widget button = SkipHoldButton(
            forward: forward,
            iconSize: iconSize,
            onSeek: (amount) {
              onActivity?.call();
              playback.timeshiftNudge(forward ? amount : -amount);
            },
          );
          if (disc) {
            button = DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.35),
              ),
              child: button,
            );
          }
          return Row(mainAxisSize: MainAxisSize.min, children: [
            if (gapBefore > 0) SizedBox(width: gapBefore),
            button,
            if (gapAfter > 0) SizedBox(width: gapAfter),
          ]);
        },
      );
}

/// LIVE on the bar while Live pause & rewind is behind live.
class TimeshiftToLiveButton extends StatelessWidget {
  const TimeshiftToLiveButton(
      {super.key, required this.playback, this.onActivity});

  final PlaybackService playback;
  final VoidCallback? onActivity;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<TimeshiftState?>(
        valueListenable: playback.timeshift,
        builder: (context, ts, _) => ts == null || !ts.on || ts.atLive
            ? const SizedBox.shrink()
            : BackToLiveButton(onPressed: () {
                onActivity?.call();
                playback.timeshiftToLive();
              }),
      );
}

/// "−1:23" on the bar while the picture is behind live (Live pause &
/// rewind), or where the gathered skip presses will land.
class TimeshiftBehindTag extends StatelessWidget {
  const TimeshiftBehindTag({super.key, required this.playback});

  final PlaybackService playback;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Duration?>(
        valueListenable: playback.timeshiftTarget,
        builder: (context, target, _) =>
            ValueListenableBuilder<TimeshiftState?>(
          valueListenable: playback.timeshift,
          builder: (context, ts, _) {
            if (ts == null || !ts.on) return const SizedBox.shrink();
            final behind = target ?? ts.away;
            if (target == null && ts.atLive) return const SizedBox.shrink();
            // LIVE where gathered presses will land at live; else how far
            // behind (a small skip back reads "−0:05", not LIVE).
            final landsLive = target != null &&
                target <= TimeshiftState.liveEdge &&
                target <= ts.away;
            return GoldTag(
              label: landsLive ? tr('LIVE') : LiveTimeshift.behindLabel(behind),
              fontSize: 12,
              margin: const EdgeInsets.only(left: 8),
            );
          },
        ),
      );
}
