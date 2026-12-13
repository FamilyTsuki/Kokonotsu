package com.familytsuki.kokonotsu

import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import kotlin.math.roundToInt

private const val PERCENT_FACTOR = 100

/** Contenu du widget [appWidgetId] : le projet choisi et son avancement. */
fun buildProjectWidgetViews(context: Context, appWidgetId: Int): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.project_widget)
    val openApp = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
    views.setOnClickPendingIntent(R.id.widget_root, openApp)

    val widgetData = HomeWidgetPlugin.getData(context)
    val projectId = ChosenProjectStore(context).read(appWidgetId)
    if (projectId == null) {
        showMessage(views, context.getString(R.string.widget_no_project_chosen))
        return views
    }

    val project = findWidgetProject(readWidgetProjects(widgetData), projectId)
    if (project == null) {
        showMessage(views, context.getString(R.string.widget_project_missing))
        return views
    }

    showProject(context, views, project)
    showUpdatedAt(context, views, readUpdatedAtTime(widgetData))
    return views
}

private fun showProject(context: Context, views: RemoteViews, project: WidgetProject) {
    views.setTextViewText(R.id.widget_project_name, project.name)
    views.setProgressBar(R.id.widget_progress_bar, PERCENT_FACTOR, progressPercent(project), false)
    views.setTextViewText(R.id.widget_progress_label, progressLabel(context, project))
}

private fun showUpdatedAt(context: Context, views: RemoteViews, time: String?) {
    if (time == null) {
        views.setTextViewText(R.id.widget_updated_at, "")
        return
    }
    views.setTextViewText(R.id.widget_updated_at, context.getString(R.string.widget_updated_at, time))
}

private fun showMessage(views: RemoteViews, message: String) {
    views.setTextViewText(R.id.widget_project_name, message)
    views.setProgressBar(R.id.widget_progress_bar, PERCENT_FACTOR, 0, false)
    views.setTextViewText(R.id.widget_progress_label, "")
    views.setTextViewText(R.id.widget_updated_at, "")
}

private fun progressPercent(project: WidgetProject): Int {
    val progress = project.progress
    if (progress == null) {
        return 0
    }
    return (progress * PERCENT_FACTOR).roundToInt()
}

private fun progressLabel(context: Context, project: WidgetProject): String {
    var percentText = context.getString(R.string.widget_no_progress)
    if (project.progress != null) {
        percentText = "${progressPercent(project)} %"
    }
    if (project.tasksTotal == 0) {
        return context.getString(R.string.widget_progress_without_tasks, percentText)
    }
    return context.getString(
        R.string.widget_progress_with_tasks,
        percentText,
        project.tasksDone,
        project.tasksTotal,
    )
}
