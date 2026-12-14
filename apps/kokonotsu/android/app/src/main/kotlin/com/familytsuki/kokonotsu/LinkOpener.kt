package com.familytsuki.kokonotsu

import android.content.Context
import android.content.Intent
import android.net.Uri

/** Ouvre une adresse dans l'application choisie par Android, souvent le navigateur. */
class LinkOpener(private val context: Context) {
    fun open(url: String) {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }
}
