package com.familytsuki.kokonotsu

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import java.io.File

private const val APK_NAME_IN_SESSION = "kokonotsu.apk"

/**
 * Installe un APK téléchargé par l'app avec le PackageInstaller d'Android,
 * qui demande ensuite à l'utilisateur de confirmer.
 */
class ApkInstaller(private val context: Context) {
    fun install(apkFile: File) {
        val packageInstaller = context.packageManager.packageInstaller
        val parameters = PackageInstaller.SessionParams(
            PackageInstaller.SessionParams.MODE_FULL_INSTALL
        )
        val sessionId = packageInstaller.createSession(parameters)
        packageInstaller.openSession(sessionId).use { session ->
            copyApkIntoSession(apkFile, session)
            session.commit(resultReceiver(sessionId).intentSender)
        }
    }

    private fun copyApkIntoSession(apkFile: File, session: PackageInstaller.Session) {
        apkFile.inputStream().use { input ->
            session.openWrite(APK_NAME_IN_SESSION, 0, apkFile.length()).use { output ->
                input.copyTo(output)
                session.fsync(output)
            }
        }
    }

    private fun resultReceiver(sessionId: Int): PendingIntent {
        val intent = Intent(context, InstallResultReceiver::class.java)
        return PendingIntent.getBroadcast(
            context,
            sessionId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or mutableFlag()
        )
    }

    private fun mutableFlag(): Int {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return PendingIntent.FLAG_MUTABLE
        }
        return 0
    }
}
