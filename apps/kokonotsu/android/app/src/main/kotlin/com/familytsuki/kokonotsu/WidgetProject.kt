package com.familytsuki.kokonotsu

import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject

private const val PROJECTS_KEY = "kokonotsu_projects"
private const val UPDATED_AT_KEY = "kokonotsu_updated_at"
private const val ID_FIELD = "id"
private const val NAME_FIELD = "name"
private const val PROGRESS_FIELD = "progress"
private const val TASKS_DONE_FIELD = "tasks_done"
private const val TASKS_TOTAL_FIELD = "tasks_total"
private const val TIME_START_INDEX = 11
private const val TIME_END_INDEX = 16

/** Résumé d'un projet envoyé par l'app Flutter. */
data class WidgetProject(
    val id: String,
    val name: String,
    val progress: Double?,
    val tasksDone: Int,
    val tasksTotal: Int,
)

/** Projets enregistrés par l'app lors de son dernier chargement. */
fun readWidgetProjects(widgetData: SharedPreferences): List<WidgetProject> {
    val projectsJson = widgetData.getString(PROJECTS_KEY, null)
    if (projectsJson == null) {
        return emptyList()
    }

    val array = JSONArray(projectsJson)
    val projects = mutableListOf<WidgetProject>()
    for (index in 0 until array.length()) {
        projects.add(parseWidgetProject(array.getJSONObject(index)))
    }
    return projects
}

/** Heure du dernier chargement, au format HH:mm. */
fun readUpdatedAtTime(widgetData: SharedPreferences): String? {
    val updatedAt = widgetData.getString(UPDATED_AT_KEY, null)
    if (updatedAt == null) {
        return null
    }
    if (updatedAt.length < TIME_END_INDEX) {
        return null
    }
    return updatedAt.substring(TIME_START_INDEX, TIME_END_INDEX)
}

fun findWidgetProject(projects: List<WidgetProject>, projectId: String?): WidgetProject? {
    for (project in projects) {
        if (project.id == projectId) {
            return project
        }
    }
    return null
}

private fun parseWidgetProject(json: JSONObject): WidgetProject {
    var progress: Double? = null
    if (!json.isNull(PROGRESS_FIELD)) {
        progress = json.getDouble(PROGRESS_FIELD)
    }
    return WidgetProject(
        id = json.getString(ID_FIELD),
        name = json.getString(NAME_FIELD),
        progress = progress,
        tasksDone = json.getInt(TASKS_DONE_FIELD),
        tasksTotal = json.getInt(TASKS_TOTAL_FIELD),
    )
}
