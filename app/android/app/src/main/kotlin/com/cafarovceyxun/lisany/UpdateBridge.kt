package com.cafarovceyxun.lisany

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.lang.ref.WeakReference
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Tətbiqdaxili APK yeniləməsinin native hissəsi (Dart: `lib/data/update/update_platform.dart`).
 *
 * Endirmə Dart-dadır; burada yalnız Dart-ın edə bilmədikləri var:
 *  - `appInfo`              — quraşdırılmış versionCode/versionName.
 *  - `canInstall`           — "Naməlum tətbiqləri quraşdır" icazəsi (API 26+).
 *  - `openInstallSettings`  — həmin icazənin ayar səhifəsi.
 *  - `inspectApk`           — endirilmiş faylın SHA-256-ı, paket adı, versionCode və imzanın
 *                             quraşdırılmış app-la eyni olub-olmaması. Quraşdırıcı imza fərqini
 *                             onsuz da rədd edir, amma istifadəçiyə 130 MB-dan sonra anlaşılmaz
 *                             "Tətbiq quraşdırılmadı" göstərməkdənsə əvvəlcədən demək yaxşıdır.
 *  - `install`              — PackageInstaller sessiyası (ACTION_INSTALL_PACKAGE API 29-da köhnəlib).
 *  - `openUrl`              — Google Play build-ində mağaza səhifəsi (Play app-ı varsa onda).
 *
 * Quraşdırmanın nəticəsi [InstallResultReceiver]-ə gəlir və `installStatus` ilə Dart-a ötürülür.
 * Uğurlu halda proses onsuz da öldürülür — Dart "success"-i adətən görmür.
 */
object UpdateBridge {
    private const val CHANNEL = "com.cafarovceyxun.lisany/updater"

    private var channel: MethodChannel? = null
    private var activityRef: WeakReference<Activity>? = null
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor()

    fun attach(activity: Activity, messenger: BinaryMessenger) {
        activityRef = WeakReference(activity)
        val ctx = activity.applicationContext
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "appInfo" -> result.success(appInfo(ctx))
                    "canInstall" -> result.success(canInstall(ctx))
                    "openInstallSettings" -> result.success(openInstallSettings(activity))
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                            ?: return@setMethodCallHandler result.error("args", "url", null)
                        result.success(openUrl(activityRef?.get() ?: activity, url))
                    }
                    "inspectApk" -> {
                        val path = call.argument<String>("path")
                            ?: return@setMethodCallHandler result.error("args", "path", null)
                        background(result) { inspectApk(ctx, path) }
                    }
                    "install" -> {
                        val path = call.argument<String>("path")
                            ?: return@setMethodCallHandler result.error("args", "path", null)
                        background(result) { install(ctx, path) }
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    fun detach(activity: Activity) {
        if (activityRef?.get() === activity) {
            channel?.setMethodCallHandler(null)
            channel = null
            activityRef = null
        }
    }

    /** Ağır iş (130 MB hash/köçürmə) UI axınında getməsin. */
    private fun background(result: MethodChannel.Result, block: () -> Any?) {
        io.execute {
            try {
                val value = block()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("native", e.message ?: e.javaClass.simpleName, null) }
            }
        }
    }

    /** [InstallResultReceiver]-dən — Dart hələ sağdırsa ona çatdırılır. */
    fun emit(status: String, code: Int = 0, message: String? = null) {
        main.post {
            channel?.invokeMethod(
                "installStatus",
                mapOf("status" to status, "code" to code, "message" to message),
            )
        }
    }

    /** Təsdiq pəncərəsini mümkünsə görünən activity-dən aç (arxa fondan başlatma məhdudiyyəti). */
    fun startConfirm(ctx: Context, confirm: Intent) {
        val activity = activityRef?.get()
        if (activity != null && !activity.isFinishing) {
            activity.startActivity(confirm)
        } else {
            ctx.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
    }

    // ---- metodlar ----

    /** Yalnız https. Play linki əvvəlcə Play Store app-ında açılır, yoxdursa brauzerdə. */
    private fun openUrl(activity: Activity, url: String): Boolean {
        val uri = Uri.parse(url)
        if (uri.scheme != "https") return false
        val view = Intent(Intent.ACTION_VIEW, uri)
        if (uri.host == "play.google.com") {
            try {
                activity.startActivity(Intent(view).setPackage("com.android.vending"))
                return true
            } catch (_: Exception) {
                // Play Store yoxdur — brauzerə keç.
            }
        }
        return try {
            activity.startActivity(view)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun appInfo(ctx: Context): Map<String, Any?> {
        val info = packageInfo(ctx.packageManager, ctx.packageName, 0)
        return mapOf(
            "packageName" to ctx.packageName,
            "versionCode" to versionCodeOf(info),
            "versionName" to info.versionName,
            "sdkInt" to Build.VERSION.SDK_INT,
        )
    }

    private fun canInstall(ctx: Context): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            ctx.packageManager.canRequestPackageInstalls()
        } else {
            // API 24–25: icazə qlobal "Naməlum mənbələr" ayarıdır; quraşdırıcı özü soruşur.
            true
        }

    private fun openInstallSettings(activity: Activity): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        activity.startActivity(
            Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${activity.packageName}"),
            ),
        )
        return true
    }

    private fun inspectApk(ctx: Context, path: String): Map<String, Any?> {
        val file = File(path)
        require(file.isFile) { "file not found" }
        val pm = ctx.packageManager

        @Suppress("DEPRECATION")
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            PackageManager.GET_SIGNATURES
        }
        val archive: PackageInfo? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageArchiveInfo(path, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageArchiveInfo(path, flags)
        }
        val installed = packageInfo(pm, ctx.packageName, flags)

        val archiveSigners = archive?.let { signerDigests(it) }.orEmpty()
        val installedSigners = signerDigests(installed)
        return mapOf(
            "sha256" to sha256(file),
            "size" to file.length(),
            "valid" to (archive != null),
            "packageName" to archive?.packageName,
            "versionCode" to archive?.let { versionCodeOf(it) },
            "versionName" to archive?.versionName,
            "sameSigner" to archiveSigners.any { it in installedSigners },
        )
    }

    private fun install(ctx: Context, path: String): Int {
        val file = File(path)
        require(file.isFile) { "file not found" }
        val installer = ctx.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
            setAppPackageName(ctx.packageName)
            setSize(file.length())
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // Bu app özünü əvvəl də yeniləyibsə (installer of record), Android 12+ bəzən
                // təsdiqsiz yeniləyir. Olmasa da sistem təsdiq pəncərəsini göstərəcək.
                setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
            }
        }
        val sessionId = installer.createSession(params)
        try {
            installer.openSession(sessionId).use { session ->
                session.openWrite("base.apk", 0, file.length()).use { out ->
                    file.inputStream().use { it.copyTo(out, 1 shl 16) }
                    session.fsync(out)
                }
                val intent = Intent(ctx, InstallResultReceiver::class.java).setPackage(ctx.packageName)
                var piFlags = PendingIntent.FLAG_UPDATE_CURRENT
                // Sistem nəticəni extra kimi əlavə edir, ona görə mutable olmalıdır (açıq intent).
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) piFlags = piFlags or PendingIntent.FLAG_MUTABLE
                val pending = PendingIntent.getBroadcast(ctx, sessionId, intent, piFlags)
                session.commit(pending.intentSender)
            }
        } catch (e: Exception) {
            runCatching { installer.abandonSession(sessionId) }
            throw e
        }
        return sessionId
    }

    // ---- köməkçilər ----

    private fun packageInfo(pm: PackageManager, name: String, flags: Int): PackageInfo =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageInfo(name, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageInfo(name, flags)
        }

    private fun versionCodeOf(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }

    private fun signerDigests(info: PackageInfo): Set<String> {
        val sigs = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val si = info.signingInfo ?: return emptySet()
            if (si.hasMultipleSigners()) si.apkContentsSigners else si.signingCertificateHistory
        } else {
            @Suppress("DEPRECATION")
            info.signatures
        }
        return sigs.orEmpty().map { hex(MessageDigest.getInstance("SHA-256").digest(it.toByteArray())) }.toSet()
    }

    private fun sha256(file: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buf = ByteArray(1 shl 16)
            while (true) {
                val n = input.read(buf)
                if (n < 0) break
                md.update(buf, 0, n)
            }
        }
        return hex(md.digest())
    }

    private fun hex(bytes: ByteArray): String = bytes.joinToString("") { "%02x".format(it) }
}
