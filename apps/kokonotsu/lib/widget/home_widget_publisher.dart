import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import 'widget_project.dart';
import 'widget_publisher.dart';

const _projectsKey = 'kokonotsu_projects';
const _updatedAtKey = 'kokonotsu_updated_at';
const _androidProvider = 'com.familytsuki.kokonotsu.ProjectWidgetProvider';

/// Enregistre les projets pour le widget Android puis le redessine.
class HomeWidgetPublisher implements WidgetPublisher {
  const HomeWidgetPublisher();

  @override
  Future<void> publish(List<WidgetProject> projects) async {
    final projectsJson = <Map<String, Object?>>[];
    for (final project in projects) {
      projectsJson.add(project.toJson());
    }
    await HomeWidget.saveWidgetData<String>(
      _projectsKey,
      jsonEncode(projectsJson),
    );
    await HomeWidget.saveWidgetData<String>(
      _updatedAtKey,
      DateTime.now().toIso8601String(),
    );
    await HomeWidget.updateWidget(qualifiedAndroidName: _androidProvider);
  }
}
