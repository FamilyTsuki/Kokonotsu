package com.familytsuki.kokonotsu

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.AdapterView
import android.widget.ArrayAdapter
import android.widget.ListView
import android.widget.Toast
import es.antonborri.home_widget.HomeWidgetPlugin

/** Écran affiché à l'ajout du widget pour choisir le projet à suivre. */
class ProjectWidgetConfigureActivity : Activity() {
    private var appWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID
    private var projects: List<WidgetProject> = emptyList()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)

        appWidgetId = readAppWidgetId()
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        projects = readWidgetProjects(HomeWidgetPlugin.getData(this))
        if (projects.isEmpty()) {
            Toast.makeText(this, R.string.widget_open_app_first, Toast.LENGTH_LONG).show()
            finish()
            return
        }

        showProjectList()
    }

    private fun readAppWidgetId(): Int {
        val extras = intent.extras
        if (extras == null) {
            return AppWidgetManager.INVALID_APPWIDGET_ID
        }
        return extras.getInt(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
    }

    private fun showProjectList() {
        val names = mutableListOf<String>()
        for (project in projects) {
            names.add(project.name)
        }

        val listView = ListView(this)
        listView.adapter = ArrayAdapter(this, android.R.layout.simple_list_item_1, names)
        listView.onItemClickListener = AdapterView.OnItemClickListener(this::onProjectClicked)
        setContentView(listView)
    }

    private fun onProjectClicked(parent: AdapterView<*>, view: View, position: Int, id: Long) {
        ChosenProjectStore(this).save(appWidgetId, projects[position].id)

        val appWidgetManager = AppWidgetManager.getInstance(this)
        appWidgetManager.updateAppWidget(appWidgetId, buildProjectWidgetViews(this, appWidgetId))

        val result = Intent()
        result.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
        setResult(RESULT_OK, result)
        finish()
    }
}
