package com.myapp.mobile

import android.app.PictureInPictureParams
import android.content.ComponentName
import android.content.res.Configuration
import android.os.Build
import android.telecom.PhoneAccountHandle
import android.telecom.TelecomManager
import android.util.Log
import android.util.Rational
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val pipChannel = "weltenbibliothek/pip"
    private val restartChannel = "weltenbibliothek/restart"
    private var pipMethodChannel: MethodChannel? = null
    private var inPipMode = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        forgetOldPhoneAccount()
        super.configureFlutterEngine(flutterEngine)

        // ── PiP-Channel ────────────────────────────────────────────────────
        pipMethodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            pipChannel,
        )
        pipMethodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "enterPip" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val params = PictureInPictureParams.Builder()
                            .setAspectRatio(Rational(9, 16))
                            .build()
                        enterPictureInPictureMode(params)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "isSupported" -> {
                    result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                }
                else -> result.notImplemented()
            }
        }

        // ── Live-Dienst: Anruf im Hintergrund und Bildschirm teilen ────────
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "weltenbibliothek/live_service",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(true)
                "start" -> {
                    val screen = call.argument<Boolean>("screen") ?: false
                    LiveCallService.start(applicationContext, screen) { ok ->
                        result.success(ok)
                    }
                }
                "stop" -> {
                    LiveCallService.stop(applicationContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // ── Checked onion pages over the embedded Tor (DoorActivity.kt) ────
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "weltenbibliothek/door",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(true)
                "open" -> result.success(
                    DoorActivity.open(
                        this,
                        call.argument<String>("url") ?: "",
                        call.argument<String>("title") ?: "Darknet",
                        call.argument<List<String>>("hosts") ?: emptyList(),
                    ),
                )
                else -> result.notImplemented()
            }
        }

        // ── Native APK update (ApkInstaller.kt) ───────────────────────────
        val apkChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "weltenbibliothek/apk_installer",
        )
        ApkInstaller.listener = { status -> apkChannel.invokeMethod("onStatus", status) }
        apkChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(true)
                "deviceInfo" -> result.success(ApkInstaller.deviceInfo(this))
                "inspect" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("bad_args", "path missing", null)
                    } else {
                        Thread {
                            val info = ApkInstaller.inspect(applicationContext, path)
                            runOnUiThread { result.success(info) }
                        }.start()
                    }
                }
                "install" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("bad_args", "path missing", null)
                    } else {
                        ApkInstaller.install(this, path) { r -> result.success(r) }
                    }
                }
                "confirmPending" -> result.success(ApkInstaller.confirmPending(this))
                "hasPendingConfirm" -> result.success(ApkInstaller.hasPendingConfirm())
                "lastStatus" -> result.success(ApkInstaller.lastStatus)
                else -> result.notImplemented()
            }
        }

        // ── Restart-Channel (Phase 2 — bereits vorhanden) ──────────────────
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            restartChannel,
        ).setMethodCallHandler { call, result ->
            if (call.method == "restartApp") {
                val intent = packageManager.getLaunchIntentForPackage(packageName)
                val delay = call.argument<Int>("delayMs")?.toLong() ?: 500L
                val alarmMgr =
                    getSystemService(ALARM_SERVICE) as android.app.AlarmManager
                val pi = android.app.PendingIntent.getActivity(
                    this, 0, intent!!,
                    android.app.PendingIntent.FLAG_CANCEL_CURRENT or
                            android.app.PendingIntent.FLAG_IMMUTABLE,
                )
                alarmMgr.set(
                    android.app.AlarmManager.RTC,
                    System.currentTimeMillis() + delay,
                    pi,
                )
                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed(
                    { System.exit(0) }, 50,
                )
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    /**
     * Versions up to 5.81.0 registered calls with Android Telecom, and Android
     * remembers that across an update. Nothing to remove on a new install.
     */
    private fun forgetOldPhoneAccount() {
        try {
            val telecom = getSystemService(TELECOM_SERVICE) as? TelecomManager ?: return
            val service = ComponentName(
                this, "com.hiennv.flutter_callkit_incoming.CallkitConnectionService",
            )
            telecom.unregisterPhoneAccount(PhoneAccountHandle(service, "flutter_callkit_incoming_in_app_call_account"))
        } catch (e: Exception) {
            Log.w("MainActivity", "old phone account stays", e)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        ApkInstaller.listener = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    // Wenn User Home-Taste drückt während Call aktiv → Flutter informieren
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            pipMethodChannel?.invokeMethod("onUserLeaveHint", null)
        }
    }

    // PiP-Modus gewechselt → Flutter informieren
    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration,
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        inPipMode = isInPictureInPictureMode
        pipMethodChannel?.invokeMethod(
            "onPipModeChanged",
            mapOf("active" to isInPictureInPictureMode),
        )
    }

    override fun onStop() {
        super.onStop()
        if (inPipMode) {
            pipMethodChannel?.invokeMethod("onPipModeChanged", mapOf("active" to false))
            inPipMode = false
        }
    }
}
