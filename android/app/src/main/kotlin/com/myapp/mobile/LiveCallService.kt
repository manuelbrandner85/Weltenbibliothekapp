package com.myapp.mobile

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Keeps a live call running while the app is minimised or the screen is off,
 * and while the screen is being shared.
 *
 * Android 14 only lets an app capture the screen while a foreground service
 * of type "mediaProjection" runs, and only lets it start that service after
 * the person has allowed the capture. So the service starts as "microphone"
 * (or "mediaPlayback" for listeners without microphone permission) when the
 * call begins, and adds "mediaProjection" once the capture was allowed.
 */
class LiveCallService : Service() {

    companion object {
        private const val TAG = "LiveCallService"
        private const val CHANNEL_ID = "wb_live"
        private const val NOTE_ID = 4711
        private const val EXTRA_SCREEN = "screen"

        private var pending: ((Boolean) -> Unit)? = null

        /** Starts the service, or changes its type; [done] gets whether it runs. */
        fun start(context: Context, screen: Boolean, done: (Boolean) -> Unit) {
            val answered = AtomicBoolean(false)
            val once: (Boolean) -> Unit = { ok ->
                if (answered.compareAndSet(false, true)) done(ok)
            }
            pending = once
            Handler(Looper.getMainLooper()).postDelayed({ once(false) }, 5000)
            try {
                val intent = Intent(context, LiveCallService::class.java)
                    .putExtra(EXTRA_SCREEN, screen)
                ContextCompat.startForegroundService(context, intent)
            } catch (e: Exception) {
                // E.g. not allowed from the background on Android 12+.
                Log.w(TAG, "start failed", e)
                pending = null
                once(false)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, LiveCallService::class.java))
        }
    }

    private var running = false
    private var wakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val screen = intent?.getBooleanExtra(EXTRA_SCREEN, false) ?: false
        val ok = enterForeground(screen)
        if (!ok && screen && running) {
            // Capture not allowed: keep the call itself running.
            enterForeground(false)
        }
        if (!ok && !running) {
            // Never leave a started service without its notification: Android
            // would end the whole app for it.
            stopSelf()
        }
        if (ok) {
            running = true
            holdLocks()
        }
        val answer = pending
        pending = null
        answer?.invoke(ok)
        return START_NOT_STICKY
    }

    private fun enterForeground(screen: Boolean): Boolean {
        val note = notification(screen)
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                var type = if (hasMicrophone()) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
                } else {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                }
                if (screen) type = type or ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
                startForeground(NOTE_ID, note, type)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTE_ID, note,
                    if (screen) ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
                    else ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
                )
            } else {
                startForeground(NOTE_ID, note)
            }
            true
        } catch (e: Exception) {
            Log.w(TAG, "startForeground(screen=$screen) refused", e)
            false
        }
    }

    private fun hasMicrophone() = ContextCompat.checkSelfPermission(
        this, Manifest.permission.RECORD_AUDIO,
    ) == PackageManager.PERMISSION_GRANTED

    private fun notification(screen: Boolean): Notification {
        val manager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            manager.getNotificationChannel(CHANNEL_ID) == null
        ) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Live", NotificationManager.IMPORTANCE_LOW)
                    .apply { description = "Zeigt an, dass ein Live weiterläuft." },
            )
        }
        val open = packageManager.getLaunchIntentForPackage(packageName)?.let {
            PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE)
        }
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(if (screen) "Du teilst deinen Bildschirm" else "Live läuft")
            .setContentText(
                if (screen) "Alle im Live sehen deinen Bildschirm."
                else "Das Live läuft weiter, auch wenn die App minimiert ist.",
            )
            .setOngoing(true)
            .setSilent(true)
            .setContentIntent(open)
            .build()
    }

    private fun holdLocks() {
        if (wakeLock == null) {
            wakeLock = (getSystemService(POWER_SERVICE) as PowerManager)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "weltenbibliothek:live")
                .apply { setReferenceCounted(false); acquire() }
        }
        if (wifiLock == null) {
            @Suppress("DEPRECATION")
            wifiLock = (applicationContext.getSystemService(WIFI_SERVICE) as WifiManager)
                .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "weltenbibliothek:live")
                .apply { setReferenceCounted(false); acquire() }
        }
    }

    override fun onDestroy() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wifiLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
        wifiLock = null
        running = false
        pending?.invoke(false)
        pending = null
        super.onDestroy()
    }
}
