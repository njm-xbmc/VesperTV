// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

package io.flutter.plugins.videoplayer;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.os.Build;
import android.os.IBinder;
import android.util.Log;
import androidx.annotation.Nullable;

/**
 * Keeps VesperTV's process in the foreground while {@link FloatingPlayer}'s window shows over
 * other apps (type mediaPlayback): without it Android freezes or ends a background app and the
 * picture stops. Its notification: Sound on / off, Back to VesperTV, Close.
 */
public final class FloatingPlayerService extends Service {
  private static final String TAG = "VesperPip";
  private static final String CHANNEL = "vespertv_pip";
  private static final int ID = 47641;
  static final String ACTION_SOUND = "io.flutter.plugins.videoplayer.PIP_SOUND";
  static final String ACTION_CLOSE = "io.flutter.plugins.videoplayer.PIP_CLOSE";

  @Override
  public int onStartCommand(@Nullable Intent intent, int flags, int startId) {
    String action = intent == null ? null : intent.getAction();
    FloatingPlayer owner = FloatingPlayer.showing;
    if (ACTION_SOUND.equals(action)) {
      if (owner != null) owner.toggleMuted();
    } else if (ACTION_CLOSE.equals(action)) {
      if (owner != null) owner.closeFromNotification();
    }
    owner = FloatingPlayer.showing;
    if (owner == null) {
      // Nothing floats (closed meanwhile, or the process came back without it).
      stopSelf();
      return START_NOT_STICKY;
    }
    Notification n = notification(this, owner);
    try {
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        startForeground(ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
      } else {
        startForeground(ID, n);
      }
    } catch (RuntimeException e) {
      Log.w(TAG, "startForeground refused", e);
    }
    return START_NOT_STICKY;
  }

  @Override
  public void onTaskRemoved(Intent rootIntent) {
    // VesperTV swiped away from recents: its player goes with it.
    FloatingPlayer owner = FloatingPlayer.showing;
    if (owner != null) owner.closeFromNotification();
    stopSelf();
  }

  @Override
  public void onDestroy() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
      stopForeground(STOP_FOREGROUND_REMOVE);
    } else {
      stopForeground(true);
    }
    super.onDestroy();
  }

  @Nullable
  @Override
  public IBinder onBind(Intent intent) {
    return null;
  }

  /** The notification again (the Sound button's label), without starting anything. */
  static void refresh(Context context, FloatingPlayer owner) {
    NotificationManager nm =
        (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
    try {
      nm.notify(ID, notification(context, owner));
    } catch (RuntimeException e) {
      Log.w(TAG, "notification refused", e);
    }
  }

  @SuppressWarnings("deprecation")
  private static Notification notification(Context c, FloatingPlayer owner) {
    NotificationManager nm =
        (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
    Notification.Builder b;
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      if (nm.getNotificationChannel(CHANNEL) == null) {
        NotificationChannel ch =
            new NotificationChannel(
                CHANNEL, owner.text("channel", "Picture in picture"),
                NotificationManager.IMPORTANCE_LOW);
        ch.setShowBadge(false);
        nm.createNotificationChannel(ch);
      }
      b = new Notification.Builder(c, CHANNEL);
    } else {
      b = new Notification.Builder(c).setPriority(Notification.PRIORITY_LOW);
    }
    int immutable = Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0;
    Intent open = launchIntent(c);
    PendingIntent back =
        open == null
            ? null
            : PendingIntent.getActivity(
                c, 1, open, PendingIntent.FLAG_UPDATE_CURRENT | immutable);
    PendingIntent sound =
        PendingIntent.getService(
            c, 2, new Intent(c, FloatingPlayerService.class).setAction(ACTION_SOUND),
            PendingIntent.FLAG_UPDATE_CURRENT | immutable);
    PendingIntent close =
        PendingIntent.getService(
            c, 3, new Intent(c, FloatingPlayerService.class).setAction(ACTION_CLOSE),
            PendingIntent.FLAG_UPDATE_CURRENT | immutable);
    b.setSmallIcon(android.R.drawable.ic_media_play)
        .setContentTitle(owner.text("title", "VesperTV"))
        .setContentText(owner.text("channelName", ""))
        .setOngoing(true)
        .setShowWhen(false)
        .setOnlyAlertOnce(true)
        .addAction(
            new Notification.Action.Builder(
                    android.R.drawable.ic_lock_silent_mode_off,
                    owner.isMuted()
                        ? owner.text("soundOn", "Sound on")
                        : owner.text("soundOff", "Sound off"),
                    sound)
                .build());
    if (back != null) {
      b.setContentIntent(back)
          .addAction(
              new Notification.Action.Builder(
                      android.R.drawable.ic_menu_revert,
                      owner.text("back", "Back to VesperTV"),
                      back)
                  .build());
    }
    b.addAction(
        new Notification.Action.Builder(
                android.R.drawable.ic_menu_close_clear_cancel, owner.text("close", "Close"), close)
            .build());
    return b.build();
  }

  @Nullable
  private static Intent launchIntent(Context c) {
    Intent i = null;
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
      i = c.getPackageManager().getLeanbackLaunchIntentForPackage(c.getPackageName());
    }
    if (i == null) i = c.getPackageManager().getLaunchIntentForPackage(c.getPackageName());
    if (i != null) {
      i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
      i.putExtra(FloatingPlayer.FROM_EXTRA, "pip_notification");
    }
    return i;
  }
}
