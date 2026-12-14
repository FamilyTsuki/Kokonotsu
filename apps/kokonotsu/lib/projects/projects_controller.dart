import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../api/api_client.dart';
import '../api/api_controller.dart';
import '../auth/session.dart';
import 'project_overview.dart';

/// Liste des projets affichée sur l'écran principal.
class ProjectsController extends ApiController {
  ProjectsController({
    required this.apiClient,
    required this.registry,
    required Session session,
  }) : super(session);

  final ApiClient apiClient;
  final BlockRegistry registry;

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
    final overviews = <ProjectOverview>[];
    for (final project in await apiClient.listProjects()) {
      final blocks = await apiClient.listBlocks(project.id);
      final progress = computeProjectProgress(blocks, registry);
      overviews.add(ProjectOverview(project: project, progress: progress));
    }
    projects = overviews;
  }
}
