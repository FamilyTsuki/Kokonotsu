import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Stockage des projets.
abstract class ProjectRepository {
  Future<List<Project>> listProjects();

  Future<Project?> findProject(String id);

  Future<void> saveProject(Project project);
}
