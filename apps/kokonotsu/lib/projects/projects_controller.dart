import 'package:flutter/foundation.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../storage/app_data.dart';
import '../widget/widget_publisher.dart';
import '../widget/widget_summary.dart';
import 'loaded_project.dart';
import 'project_overview.dart';

/// Liste des projets affichée sur l'écran principal, lue dans la copie locale.
class ProjectsController extends ChangeNotifier {
  ProjectsController({required this.data, required this.widgetPublisher}) {
    data.syncer.addListener(_reloadAfterSync);
  }

  final AppData data;
  final WidgetPublisher widgetPublisher;

  List<ProjectOverview> projects = [];

  /// Faux tant que la copie locale n'a pas encore été lue.
  bool hasLoaded = false;
  bool _disposed = false;

  /// Pourquoi la dernière synchronisation a échoué, ou `null`.
  String? get syncProblem {
    return data.syncer.problem;
  }

  /// Affiche la copie locale, puis la met à jour avec le serveur.
  Future<void> load() async {
    await _reload();
    await data.syncer.sync();
    await _reload();
  }

  Future<void> createProject(String name) async {
    await data.changes.createProject(name);
    await load();
  }

  @override
  void dispose() {
    _disposed = true;
    data.syncer.removeListener(_reloadAfterSync);
    super.dispose();
  }

  void _reloadAfterSync() {
    _reload();
  }

  Future<void> _reload() async {
    final loadedProjects = await loadLocalProjects(data.store);
    if (_disposed) {
      return;
    }
    projects = _buildOverviews(loadedProjects);
    hasLoaded = true;
    notifyListeners();
    await widgetPublisher.publish(
      summarizeProjects(loadedProjects, data.registry),
    );
  }

  List<ProjectOverview> _buildOverviews(List<LoadedProject> loadedProjects) {
    final overviews = <ProjectOverview>[];
    for (final loaded in loadedProjects) {
      final progress = computeProjectProgress(loaded.blocks, data.registry);
      overviews.add(
        ProjectOverview(project: loaded.project, progress: progress),
      );
    }
    return overviews;
  }
}
