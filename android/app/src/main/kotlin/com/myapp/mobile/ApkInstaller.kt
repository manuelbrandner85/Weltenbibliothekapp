package com.myapp.mobile

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest

/**
 * Native APK update (Weltenbibliothek 7.0, items 22-24).
 *
 * - install: writes the checked APK into a PackageInstaller session and
 *   commits it. The result arrives in [ApkInstallReceiver]. When Android
 *   needs a confirmation, the confirm screen is opened; if that is not
 *   possible (app in the background) it is kept and opened later by
 *   [confirmPending] when the user is back.
 * - inspect: reads package name, version and signer of the APK file and
 *   compares the signer with the installed app, before anything is installed.
 * - deviceInfo: manufacturer, Android version and free storage for better
 *   hints on the update screen. Nothing of this leaves the device.
 */
object ApkInstaller {
    const val ACTION = "com.myapp.mobile.APK_INSTALL_STATUS"

    /** Set by MainActivity while Flutter is attached; called on the main thread. */
    var listener: ((Map<String, Any?>) -> Unit)? = null

    /** Last status, so Flutter can ask again after it was away. */
    @Volatile
    var lastStatus: Map<String, Any?>? = null
        private set

    /** Confirm screen that could not be opened yet. */
    @Volatile
    private var pendingConfirm: Intent? = null

    private val main = Handler(Looper.getMainLooper())

    fun emit(status: Int, message: String?, sessionId: Int) {
        val m = mapOf<String, Any?>(
            "status" to status,
            "message" to message,
            "sessionId" to sessionId,
            "at" to System.currentTimeMillis(),
        )
        lastStatus = m
        main.post { listener?.invoke(m) }
    }

    fun keepConfirm(intent: Intent) {
        pendingConfirm = intent
    }

    /** Opens a confirm screen that is still waiting. Returns true if opened. */
    fun confirmPending(context: Context): Boolean {
        val i = pendingConfirm ?: return false
        return try {
            context.startActivity(i)
            pendingConfirm = null
            true
        } catch (e: Exception) {
            false
        }
    }

    fun hasPendingConfirm(): Boolean = pendingConfirm != null

    /**
     * Starts the installation on a background thread. [done] gets a map with
     * "started" (Boolean) and, on failure, "error" (short technical reason).
     */
    fun install(context: Context, path: String, done: (Map<String, Any?>) -> Unit) {
        val app = context.applicationContext
        Thread {
            val result: Map<String, Any?> = try {
                val file = File(path)
                if (!file.isFile || file.length() <= 0L) {
                    mapOf("started" to false, "error" to "file_missing")
                } else {
                    val sessionId = writeSession(app, file)
                    mapOf("started" to true, "sessionId" to sessionId)
                }
            } catch (e: java.io.IOException) {
                val msg = e.message ?: ""
                val noSpace = msg.contains("ENOSPC") || msg.contains("No space", true)
                mapOf("started" to false, "error" to if (noSpace) "no_space" else "io")
            } catch (e: SecurityException) {
                mapOf("started" to false, "error" to "security")
            } catch (e: Exception) {
                mapOf("started" to false, "error" to (e.javaClass.simpleName ?: "error"))
            }
            main.post { done(result) }
        }.start()
    }

    private fun writeSession(context: Context, file: File): Int {
        val installer = context.packageManager.packageInstaller
        // Old sessions of this app (from an earlier, interrupted try) only
        // take storage; a new session starts clean.
        for (s in installer.mySessions) {
            try {
                installer.abandonSession(s.sessionId)
            } catch (_: Exception) {
            }
        }
        pendingConfirm = null
        val params = PackageInstaller.SessionParams(
            PackageInstaller.SessionParams.MODE_FULL_INSTALL,
        )
        params.setAppPackageName(context.packageName)
        params.setSize(file.length())
        params.setInstallReason(PackageManager.INSTALL_REASON_USER)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android only skips the confirmation when it allows it (this app
            // installed the current version); otherwise it still asks.
            params.setRequireUserAction(
                PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED,
            )
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            params.setPackageSource(PackageInstaller.PACKAGE_SOURCE_DOWNLOADED_FILE)
        }
        val sessionId = installer.createSession(params)
        val session = installer.openSession(sessionId)
        try {
            FileInputStream(file).use { input ->
                session.openWrite("base.apk", 0, file.length()).use { out ->
                    input.copyTo(out, 1 shl 16)
                    session.fsync(out)
                }
            }
            val intent = Intent(context, ApkInstallReceiver::class.java)
                .setAction(ACTION)
                .setPackage(context.packageName)
            var flags = PendingIntent.FLAG_UPDATE_CURRENT
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // The installer adds the result to this intent.
                flags = flags or PendingIntent.FLAG_MUTABLE
            }
            val pi = PendingIntent.getBroadcast(context, sessionId, intent, flags)
            session.commit(pi.intentSender)
        } catch (e: Exception) {
            try {
                session.abandon()
            } catch (_: Exception) {
            }
            throw e
        } finally {
            session.close()
        }
        return sessionId
    }

    /** Free bytes where the APK and the install session live. */
    private fun freeBytes(context: Context): Long = try {
        StatFs(context.cacheDir.path).availableBytes
    } catch (e: Exception) {
        -1L
    }

    fun deviceInfo(context: Context): Map<String, Any?> {
        val canInstall = try {
            context.packageManager.canRequestPackageInstalls()
        } catch (e: Exception) {
            true
        }
        return mapOf(
            "manufacturer" to Build.MANUFACTURER,
            "brand" to Build.BRAND,
            "sdk" to Build.VERSION.SDK_INT,
            "freeBytes" to freeBytes(context),
            "canInstall" to canInstall,
        )
    }

    @Suppress("DEPRECATION")
    private fun archiveInfo(pm: PackageManager, path: String): PackageInfo? {
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            PackageManager.GET_SIGNATURES
        }
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageArchiveInfo(path, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            pm.getPackageArchiveInfo(path, flags)
        }
    }

    @Suppress("DEPRECATION")
    private fun ownInfo(context: Context): PackageInfo? = try {
        val pm = context.packageManager
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            PackageManager.GET_SIGNATURES
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageInfo(context.packageName, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            pm.getPackageInfo(context.packageName, flags)
        }
    } catch (e: Exception) {
        null
    }

    private fun sha256(bytes: ByteArray): String =
        MessageDigest.getInstance("SHA-256").digest(bytes)
            .joinToString("") { "%02x".format(it) }

    /** Current signers and, if known, the older ones (key rotation). */
    @Suppress("DEPRECATION")
    private fun signers(info: PackageInfo?, withHistory: Boolean): Set<String> {
        if (info == null) return emptySet()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val s = info.signingInfo ?: return emptySet()
            val out = mutableSetOf<String>()
            if (s.hasMultipleSigners()) {
                s.apkContentsSigners?.forEach { out.add(sha256(it.toByteArray())) }
            } else {
                val h = s.signingCertificateHistory
                if (h != null && h.isNotEmpty()) {
                    if (withHistory) {
                        h.forEach { out.add(sha256(it.toByteArray())) }
                    } else {
                        out.add(sha256(h.last().toByteArray()))
                    }
                }
            }
            return out
        }
        return info.signatures?.map { sha256(it.toByteArray()) }?.toSet() ?: emptySet()
    }

    @Suppress("DEPRECATION")
    private fun versionCodeOf(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode
        else info.versionCode.toLong()

    /** Reads the APK file without installing it. */
    fun inspect(context: Context, path: String): Map<String, Any?> {
        val file = File(path)
        if (!file.isFile) return mapOf("readable" to false)
        val info = try {
            archiveInfo(context.packageManager, path)
        } catch (e: Exception) {
            null
        } ?: return mapOf("readable" to false)
        val own = ownInfo(context)
        val apkSigners = signers(info, withHistory = true)
        val ownSigners = signers(own, withHistory = false)
        val known = apkSigners.isNotEmpty() && ownSigners.isNotEmpty()
        return mapOf(
            "readable" to true,
            "packageName" to info.packageName,
            "versionName" to info.versionName,
            "versionCode" to versionCodeOf(info),
            "ownPackage" to context.packageName,
            "ownVersionCode" to (own?.let { versionCodeOf(it) } ?: -1L),
            "signerKnown" to known,
            "sameSigner" to (known && apkSigners.intersect(ownSigners).isNotEmpty()),
        )
    }
}

/** Receives the result of a PackageInstaller session. */
class ApkInstallReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val status = intent.getIntExtra(
            PackageInstaller.EXTRA_STATUS,
            PackageInstaller.STATUS_FAILURE,
        )
        val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
        val sessionId = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            val confirm: Intent? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra(Intent.EXTRA_INTENT)
            }
            if (confirm != null) {
                confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                ApkInstaller.keepConfirm(confirm)
                // Opens now if the app is in front; otherwise Flutter opens it
                // with confirmPending when the user comes back.
                ApkInstaller.confirmPending(context)
            }
        }
        ApkInstaller.emit(status, message, sessionId)
    }
}
