package com.familytsuki.kokonotsu

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import android.util.Log

private const val LOG_TAG = "KokonotsuUpdate"

/**
 * Reçoit l'avancement d'une installation. Quand Android attend l'accord de
 * l'utilisateur, ouvre l'écran de confirmation.
 */
class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val status = intent.getIntExtra(
            PackageInstaller.EXTRA_STATUS,
            PackageInstaller.STATUS_FAILURE
        )
        if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            askUserToConfirm(context, intent)
            return
        }
        if (status != PackageInstaller.STATUS_SUCCESS) {
            val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
            Log.w(LOG_TAG, "Update failed with status $status: $message")
        }
    }

    private fun askUserToConfirm(context: Context, intent: Intent) {
        val confirmation = readConfirmationIntent(intent)
        if (confirmation == null) {
            Log.w(LOG_TAG, "Android asked for a confirmation without a screen to show.")
            return
        }
        confirmation.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(confirmation)
    }

    private fun readConfirmationIntent(intent: Intent): Intent? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            return intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
        }
        @Suppress("DEPRECATION")
        return intent.getParcelableExtra(Intent.EXTRA_INTENT)
    }
}
