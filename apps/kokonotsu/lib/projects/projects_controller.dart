import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../api/api_controller.dart';
import '../auth/session.dart';
import '../widget/widget_publisher.dart';
import '../widget/widget_summary.dart';
import 'loaded_project.dart';
import 'project_overview.dart';

/// Liste des projets affichée sur l'écran principal.
class ProjectsController extends ApiController {
  ProjectsController({
    required this.apiClient,
    required this.registry,
    required this.widgetPublisher,
    required Session session,
  }) : super(session);

  final ApiClient apiClient;
  final BlockRegistry registry;
  final WidgetPublisher widgetPublisher;

  List<ProjectOverview> projects = [];

  Future<void> load() async {
    await runApiCall(_loadProjects);
  }

  Future<void> createProject(String name) async {
    Future<void> createThenLoad() async {
      await apiClient.createProject(name);
      await _loadProjects();
    }

    await runApiCall(createThenLoad);
  }

  Future<void> _loadProjects() async {
    final loadedProjects = await loadProjectsWithBlocks(apiClient);
    projects = _buildOverviews(loadedProjects);
    await widgetPublisher.publish(summarizeProjects(loadedProjects, registry));
  }

  List<ProjectOverview> _buildOverviews(List<LoadedProject> loadedProjects) {
    final overviews = <ProjectOverview>[];
    for (final loaded in loadedProjects) {
      final progress = computeProjectProgress(loaded.blocks, registry);
      overviews.add(
        ProjectOverview(project: loaded.project, progress: progress),
      );
    }
    return overviews;
  }
}
