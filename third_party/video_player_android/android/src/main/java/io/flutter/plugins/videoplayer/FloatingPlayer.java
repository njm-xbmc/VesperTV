// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package io.flutter.plugins.videoplayer;

import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.PixelFormat;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.util.DisplayMetrics;
import android.util.Log;
import android.util.LongSparseArray;
import android.view.Gravity;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.view.WindowManager;
import android.widget.FrameLayout;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.OptIn;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.common.VideoSize;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.exoplayer.DecoderCounters;
import androidx.media3.exoplayer.ExoPlayer;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.WeakHashMap;

/**
 * TV picture in picture (owner, 2026-12-13: "Selecting it put the current stream on PiP then the
 * user can leave vesper with Home on their remote"). Android TV's own picture in picture doesn't
 * play media on most boxes (the Homatics has no {@code android.software.picture_in_picture}), so
 * the playing player's picture goes to a small window of ours over other apps
 * ({@code TYPE_APPLICATION_OVERLAY}, Display over other apps). The same ExoPlayer moves its output
 * to the window's surface: same decoder session, same provider connection (many accounts allow
 * one). The window never takes focus or touch: the remote stays with the app in front.
 * {@link FloatingPlayerService} keeps the app's process in the foreground while it shows.
 *
 * <p>While a player floats, every other place that would take its output back (the main native
 * surface's attach, a platform view's new surface, a texture's surface callbacks) leaves it alone:
 * {@link #isFloating}. Dart ends it ({@code stop}) with the output handed back.
 */
@OptIn(markerClass = UnstableApi.class)
public final class FloatingPlayer implements MethodChannel.MethodCallHandler {
  private static final String TAG = "VesperPip";

  /** Players whose picture is in a floating window now. */
  private static final Set<ExoPlayer> floating =
      Collections.newSetFromMap(new WeakHashMap<>());

  /** The instance whose window shows (one at a time; a headless engine has its own). */
  @Nullable static FloatingPlayer showing;

  /**
   * The viewer left VesperTV by their own choice (Home, another app: the activity's
   * onUserLeaveHint) since the window started or since Dart last asked. A system panel (the TV's
   * notifications, quick settings, volume, a permission page) gives no such hint: coming back
   * from one leaves the window floating (The Prez, box 1293, 2026-12-13).
   */
  private static volatile boolean userLeft;

  /** MainActivity.onUserLeaveHint. */
  public static void noteUserLeft() {
    if (showing != null) userLeft = true;
  }

  public static boolean isFloating(@Nullable Player player) {
    return player != null && floating.contains(player);
  }

  private final Context context;
  private final MethodChannel methods;
  private final LongSparseArray<VideoPlayer> players;
  @Nullable private final NativeVideoSurface nativeSurface;
  private final Handler main = new Handler(Looper.getMainLooper());

  @Nullable private FrameLayout window;
  @Nullable private SurfaceView surfaceView;
  @Nullable private VideoPlayer player;
  /** The player's main native surface (its own output), handed back on close. */
  @Nullable private SurfaceHolder ownHolder;
  private long playerId = -1;
  private float volumeBefore = 1f;
  private boolean muted;
  private String corner = "br";
  private String size = "medium";
  @Nullable private Player.Listener listener;
  /** Texts for the notification (Dart's, translated). */
  private Map<String, String> texts = new HashMap<>();

  // Send log (Dart prints them): the owner's first box test is 4K YouTube under a live game.
  private long floatStartMs;
  private int renderedAtStart;
  private int droppedAtStart;
  private int renderedLast;
  private int droppedLast;
  private int windowW;
  private int windowH;
  private static final long STATS_EVERY_MS = 30_000;
  private final Runnable statsTask =
      new Runnable() {
        @Override
        public void run() {
          if (window == null || player == null) return;
          methods.invokeMethod("stats", stats(true));
          main.postDelayed(this, STATS_EVERY_MS);
        }
      };

  FloatingPlayer(
      @NonNull Context context,
      @NonNull BinaryMessenger messenger,
      @NonNull LongSparseArray<VideoPlayer> players,
      @Nullable NativeVideoSurface nativeSurface) {
    this.context = context.getApplicationContext();
    this.players = players;
    this.nativeSurface = nativeSurface;
    methods = new MethodChannel(messenger, "vespertv/floating_player");
    methods.setMethodCallHandler(this);
  }

  void dispose() {
    methods.setMethodCallHandler(null);
    close("engine gone", false);
  }

  /** The plugin is disposing a player: a floating one closes its window first. */
  void onPlayerDisposed(long id) {
    if (id == playerId && window != null) {
      close("player disposed", false);
      notifyClosed("disposed");
    }
  }

  @Override
  public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
    try {
      switch (call.method) {
        case "takeUserLeft":
          {
            boolean left = userLeft;
            userLeft = false;
            result.success(left);
            return;
          }
        case "status":
          {
            Map<String, Object> s = new HashMap<>();
            s.put("canDraw", canDraw());
            s.put("showing", window != null);
            s.put("playerId", playerId);
            result.success(s);
            return;
          }
        case "start":
          userLeft = false;
          start(call, result);
          return;
        case "stop":
          {
            String reason = call.argument("reason");
            result.success(
                close(reason == null ? "dart" : reason,
                    Boolean.TRUE.equals(call.argument("handBack"))));
            return;
          }
        case "setMuted":
          setMuted(Boolean.TRUE.equals(call.argument("muted")));
          result.success(null);
          return;
        case "move":
          {
            String c = call.argument("corner");
            String s = call.argument("size");
            if (c != null) corner = c;
            if (s != null) size = s;
            VideoPlayer p = player;
            if (p != null) resize(p.getExoPlayer().getVideoSize());
            result.success(window != null);
            return;
          }
        default:
          result.notImplemented();
      }
    } catch (Exception e) {
      Log.w(TAG, call.method + " failed", e);
      result.error("floating_player", String.valueOf(e), null);
    }
  }

  private boolean canDraw() {
    return Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context);
  }

  @SuppressWarnings("unchecked")
  private void start(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
    Number id = call.argument("playerId");
    VideoPlayer p = id == null ? null : players.get(id.longValue());
    if (p == null) {
      Log.w(TAG, "start: no player " + id);
      result.success("no player");
      return;
    }
    if (!canDraw()) {
      result.success("permission");
      return;
    }
    if (window != null) close("another start", true);
    if (showing != null && showing != this) showing.close("another engine started one", true);
    String c = call.argument("corner");
    String s = call.argument("size");
    corner = c == null ? "br" : c;
    size = s == null ? "medium" : s;
    muted = Boolean.TRUE.equals(call.argument("muted"));
    Object t = call.argument("texts");
    texts = t instanceof Map ? new HashMap<>((Map<String, String>) t) : new HashMap<>();
    player = p;
    ownHolder = p.nativeSurfaceHolder;
    playerId = id.longValue();
    ExoPlayer exo = p.getExoPlayer();
    floating.add(exo);
    showing = this;
    // The main native surface stops tracking it (its attach would take the output back).
    if (nativeSurface != null) nativeSurface.letGo(playerId);

    // Nothing drawn by the window itself: on the owner's Homatics (Amlogic, HDR10 output) the
    // picture showed only just through a black frame layer (1291, 2026-12-13); the window is the
    // video's size and shape anyway.
    FrameLayout frame = new FrameLayout(context);
    frame.setBackgroundColor(Color.TRANSPARENT);
    frame.setOnClickListener(v -> openApp());
    SurfaceView view = new SurfaceView(context);
    // On top of its window: a SurfaceView below its window (default or media overlay) adds a
    // black "Background for SurfaceView" layer under an opaque video surface, and that layer was
    // the dark box over the Homatics' video plane (with the window's alpha capped at 0.8). On
    // top, it has none, and the window draws nothing around it.
    view.setZOrderOnTop(true);
    frame.addView(
        view,
        new FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT));
    final boolean[] answered = {false};
    Runnable move =
        () -> {
          if (answered[0]) return;
          answered[0] = true;
          if (player != p || surfaceView != view) {
            result.success("closed");
            return;
          }
          exo.setVideoSurfaceHolder(view.getHolder());
          int[] c0 = counters(exo);
          renderedAtStart = renderedLast = c0[0];
          droppedAtStart = droppedLast = c0[1];
          floatStartMs = android.os.SystemClock.elapsedRealtime();
          main.postDelayed(statsTask, STATS_EVERY_MS);
          // As a Multiview tile does (MultiviewTiles.adopt): a native player's output field
          // names where it draws, so the main surface's next attach binds it again.
          if (p.nativeSurfaceHolder != null) p.nativeSurfaceHolder = view.getHolder();
          Log.i(TAG, "player " + playerId + " floats (" + corner + ", " + size
              + "), touchable window (alpha 1), video on top of it (no background layer)");
          result.success("ok");
        };
    view.getHolder()
        .addCallback(
            new SurfaceHolder.Callback() {
              @Override
              public void surfaceCreated(@NonNull SurfaceHolder holder) {
                move.run();
              }

              @Override
              public void surfaceChanged(@NonNull SurfaceHolder holder, int f, int w, int h) {}

              @Override
              public void surfaceDestroyed(@NonNull SurfaceHolder holder) {}
            });
    WindowManager wm = (WindowManager) context.getSystemService(Context.WINDOW_SERVICE);
    WindowManager.LayoutParams lp = layoutParams(exo.getVideoSize());
    windowW = lp.width;
    windowH = lp.height;
    try {
      wm.addView(frame, lp);
    } catch (RuntimeException e) {
      // Display over other apps refused after all (revoked meanwhile, a box that blocks it).
      Log.w(TAG, "window refused", e);
      floating.remove(exo);
      showing = null;
      player = null;
      playerId = -1;
      answered[0] = true;
      result.success("refused");
      return;
    }
    window = frame;
    surfaceView = view;
    volumeBefore = exo.getVolume();
    if (muted) exo.setVolume(0f);
    listener =
        new Player.Listener() {
          @Override
          public void onPlayerError(@NonNull PlaybackException error) {
            boolean decoder = error.errorCode >= 4000 && error.errorCode < 5000;
            Map<String, Object> e = new HashMap<>();
            e.put("code", error.getErrorCodeName());
            e.put("closes", decoder);
            Throwable cause = error.getCause();
            e.put("cause", cause == null ? "-" : cause.getClass().getSimpleName());
            methods.invokeMethod("error", e);
            // The decoder taken (a box's single 4K decoder, YouTube asking for it), or none for
            // this stream on the new surface: the window closes, Dart says why.
            if (decoder) {
              Log.w(TAG, "decoder error while floating: " + error.getErrorCodeName());
              close("decoder", false);
              notifyClosed("decoder");
            }
          }

          @Override
          public void onVideoSizeChanged(@NonNull VideoSize videoSize) {
            resize(videoSize);
          }
        };
    exo.addListener(listener);
    startService();
    // Never created (a box that won't draw it): move anyway, ExoPlayer waits for the surface.
    main.postDelayed(move, 1500);
  }

  /** The window's place and size: a corner, a share of the screen's width, the video's shape. */
  private WindowManager.LayoutParams layoutParams(@Nullable VideoSize video) {
    DisplayMetrics m = context.getResources().getDisplayMetrics();
    int screenW = Math.max(m.widthPixels, m.heightPixels);
    int screenH = Math.min(m.widthPixels, m.heightPixels);
    double share = "small".equals(size) ? 0.25 : "large".equals(size) ? 0.42 : 0.33;
    int w = (int) Math.round(screenW * share);
    double ratio = 16.0 / 9.0;
    if (video != null && video.width > 0 && video.height > 0) {
      ratio = video.width * (double) video.pixelWidthHeightRatio / video.height;
      if (ratio < 1.0 || ratio > 2.5) ratio = 16.0 / 9.0;
    }
    int h = (int) Math.round(w / ratio);
    int type =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            ? WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            : WindowManager.LayoutParams.TYPE_PHONE;
    WindowManager.LayoutParams lp =
        new WindowManager.LayoutParams(
            w,
            h,
            type,
            // Not FLAG_NOT_TOUCHABLE: Android 12+ caps such an overlay's alpha at 0.8 (the most
            // that lets touches through), and over the Homatics' video plane that left the
            // picture under an 80 % black layer (1291, 2026-12-13, `dumpsys window`: alpha=0.8).
            // Not focusable: the remote stays with the app in front; a click (air mouse) opens
            // VesperTV.
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
                | WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL
                | WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN
                | WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
            PixelFormat.TRANSLUCENT);
    int vertical = corner.startsWith("t") ? Gravity.TOP : Gravity.BOTTOM;
    int horizontal = corner.endsWith("l") ? Gravity.LEFT : Gravity.RIGHT;
    lp.gravity = vertical | horizontal;
    // TV overscan: 5 % of the height from the edges, like the TV safe area.
    int margin = (int) Math.round(screenH * 0.05);
    lp.x = margin;
    lp.y = margin;
    lp.setTitle("VesperTV PiP");
    return lp;
  }

  private void resize(@NonNull VideoSize video) {
    FrameLayout w = window;
    if (w == null) return;
    WindowManager wm = (WindowManager) context.getSystemService(Context.WINDOW_SERVICE);
    WindowManager.LayoutParams lp = layoutParams(video);
    WindowManager.LayoutParams now = (WindowManager.LayoutParams) w.getLayoutParams();
    if (now != null && now.width == lp.width && now.height == lp.height
        && now.gravity == lp.gravity) {
      return;
    }
    windowW = lp.width;
    windowH = lp.height;
    try {
      wm.updateViewLayout(w, lp);
    } catch (RuntimeException e) {
      Log.w(TAG, "resize failed", e);
    }
  }

  void setMuted(boolean on) {
    muted = on;
    VideoPlayer p = player;
    if (p == null || window == null) return;
    p.getExoPlayer().setVolume(on ? 0f : volumeBefore);
    FloatingPlayerService.refresh(context, this); // the notification's Sound button follows
  }

  boolean isMuted() {
    return muted;
  }

  String text(String key, String fallback) {
    String t = texts.get(key);
    return t == null || t.isEmpty() ? fallback : t;
  }

  /** The notification's Sound button. */
  void toggleMuted() {
    setMuted(!muted);
    methods.invokeMethod("muted", Collections.singletonMap("muted", muted));
  }

  /** The notification's Close. */
  void closeFromNotification() {
    close("notification", false);
    notifyClosed("closed");
  }

  /**
   * The window goes. [handBack]: VesperTV is in front and takes the picture back (Dart attaches
   * the main surface first; a texture player gets its own surface again here).
   */
  Map<String, Object> close(String why, boolean handBack) {
    main.removeCallbacksAndMessages(null);
    lastSummary = window == null ? new HashMap<>() : stats(false);
    VideoPlayer p = player;
    FrameLayout w = window;
    SurfaceView view = surfaceView;
    SurfaceHolder own = ownHolder;
    ownHolder = null;
    player = null;
    playerId = -1;
    window = null;
    surfaceView = null;
    if (showing == this) showing = null;
    if (p != null) {
      ExoPlayer exo = p.getExoPlayer();
      floating.remove(exo);
      if (listener != null) exo.removeListener(listener);
      listener = null;
      if (view != null) {
        if (p.nativeSurfaceHolder == view.getHolder()) {
          // Handed back: its main native surface again. Not handed back (VesperTV away): none,
          // so the main surface's next attach binds it.
          p.nativeSurfaceHolder = handBack ? own : null;
        }
        exo.clearVideoSurfaceHolder(view.getHolder());
      }
      if (handBack && !p.isDisposed()) {
        if (own != null && p.nativeSurfaceHolder == own) {
          exo.setVideoSurfaceHolder(own);
        } else {
          p.restoreOwnOutput();
        }
      }
      exo.setVolume(volumeBefore);
    }
    if (w != null) {
      try {
        ((WindowManager) context.getSystemService(Context.WINDOW_SERVICE)).removeView(w);
      } catch (RuntimeException e) {
        Log.w(TAG, "remove failed", e);
      }
      Log.i(TAG, "window closed (" + why + ")");
    }
    context.stopService(new Intent(context, FloatingPlayerService.class));
    return lastSummary;
  }

  /** The app's AppFront.EXTRA: which of ours opened VesperTV (Send log only). */
  static final String FROM_EXTRA = "vesper_from";

  /** A click on the window (an air mouse): VesperTV comes back (its own PiP close follows). */
  private void openApp() {
    Intent i = null;
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
      i = context.getPackageManager().getLeanbackLaunchIntentForPackage(context.getPackageName());
    }
    if (i == null) i = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
    if (i == null) return;
    i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
    // Send log (the app's AppFront): who opened VesperTV.
    i.putExtra(FROM_EXTRA, "pip_click");
    Log.i(TAG, "window clicked, opening VesperTV");
    try {
      context.startActivity(i);
    } catch (RuntimeException e) {
      Log.w(TAG, "open VesperTV failed", e);
    }
  }

  private void notifyClosed(String reason) {
    Map<String, Object> m = new HashMap<>(lastSummary);
    m.put("reason", reason);
    main.post(() -> methods.invokeMethod("closed", m));
  }

  /** The window's last numbers, kept by [close] for the Send log. */
  private Map<String, Object> lastSummary = new HashMap<>();

  /** {rendered, dropped} of the player's video decoder now. */
  private static int[] counters(@NonNull ExoPlayer exo) {
    DecoderCounters c = exo.getVideoDecoderCounters();
    if (c == null) return new int[] {0, 0};
    c.ensureUpdated();
    return new int[] {c.renderedOutputBufferCount, c.droppedBufferCount};
  }

  /** Frames rendered / dropped since the last call ([sinceLast]) or since it floats. */
  private Map<String, Object> stats(boolean sinceLast) {
    Map<String, Object> m = new HashMap<>();
    VideoPlayer p = player;
    if (p == null) return m;
    ExoPlayer exo = p.getExoPlayer();
    int[] c = counters(exo);
    int fromR = sinceLast ? renderedLast : renderedAtStart;
    int fromD = sinceLast ? droppedLast : droppedAtStart;
    // A new decoder starts its counters again.
    if (c[0] < fromR || c[1] < fromD) {
      fromR = 0;
      fromD = 0;
    }
    m.put("rendered", c[0] - fromR);
    m.put("dropped", c[1] - fromD);
    renderedLast = c[0];
    droppedLast = c[1];
    m.put("seconds", (android.os.SystemClock.elapsedRealtime() - floatStartMs) / 1000);
    VideoSize v = exo.getVideoSize();
    m.put("video", v.width + "x" + v.height);
    m.put("window", windowW + "x" + windowH);
    m.put("decoder", p.nativeVideoDecoderName == null ? "-" : p.nativeVideoDecoderName);
    m.put("playing", exo.isPlaying());
    m.put("state", exo.getPlaybackState());
    return m;
  }

  private void startService() {
    Intent intent = new Intent(context, FloatingPlayerService.class);
    try {
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        context.startForegroundService(intent);
      } else {
        context.startService(intent);
      }
    } catch (RuntimeException e) {
      // Android 12+ refuses a foreground service started from the background: the window
      // still shows while the app's process lives.
      Log.w(TAG, "service refused", e);
    }
  }
}
