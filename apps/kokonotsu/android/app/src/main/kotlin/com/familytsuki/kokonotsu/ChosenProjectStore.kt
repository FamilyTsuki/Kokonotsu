package com.familytsuki.kokonotsu

import android.content.Context

private const val PREFERENCES_NAME = "kokonotsu_widget_choices"
private const val PROJECT_KEY_PREFIX = "project_"

/** Retient le projet choisi pour chaque widget posé sur l'écran d'accueil. */
class ChosenProjectStore(context: Context) {
    private val preferences = context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    fun read(appWidgetId: Int): String? {
        return preferences.getString(keyFor(appWidgetId), null)
    }

    fun save(appWidgetId: Int, projectId: String) {
        preferences.edit().putString(keyFor(appWidgetId), projectId).apply()
    }

    fun forget(appWidgetId: Int) {
        preferences.edit().remove(keyFor(appWidgetId)).apply()
    }

    private fun keyFor(appWidgetId: Int): String {
        return "$PROJECT_KEY_PREFIX$appWidgetId"
    }
}
