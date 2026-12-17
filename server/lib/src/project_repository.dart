import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'sync/changes.dart';

/// Stockage des projets.
abstract class ProjectRepository {
  Future<List<Project>> listProjects();

  Future<Project?> findProject(String id);

  Future<void> saveProject(Project project);

  /// Projets, supprimés compris, changés après [changeNumber].
  Future<Changes<Project>> listProjectsChangedSince(int changeNumber);
}
