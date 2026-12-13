import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'project_repository.dart';

/// Stockage des projets en mémoire, perdu à l'arrêt du serveur.
class InMemoryProjectRepository implements ProjectRepository {
  final Map<String, Project> _projectsById = {};

  @override
  Future<List<Project>> listProjects() async {
    return List.of(_projectsById.values);
  }

  @override
  Future<Project?> findProject(String id) async {
    return _projectsById[id];
  }

  @override
  Future<void> saveProject(Project project) async {
    _projectsById[project.id] = project;
  }
}
