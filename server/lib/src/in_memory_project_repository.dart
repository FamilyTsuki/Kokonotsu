import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'project_repository.dart';
import 'sync/changes.dart';
import 'sync/in_memory_changes.dart';

/// Stockage des projets en mémoire, perdu à l'arrêt du serveur.
class InMemoryProjectRepository implements ProjectRepository {
  InMemoryProjectRepository({ChangeCounter? changeCounter})
    : _changes = InMemoryChanges(changeCounter ?? ChangeCounter());

  final Map<String, Project> _projectsById = {};
  final InMemoryChanges _changes;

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
    _changes.recordChange(project.id);
  }

  @override
  Future<Changes<Project>> listProjectsChangedSince(int changeNumber) async {
    final projects = <Project>[];
    for (final id in _changes.idsChangedSince(changeNumber)) {
      projects.add(_projectsById[id]!);
    }
    return Changes(projects, _changes.lastNumberSince(changeNumber));
  }
}
