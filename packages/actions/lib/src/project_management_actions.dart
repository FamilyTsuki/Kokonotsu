import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'action_exception.dart';
import 'project_actions.dart';
import 'project_description_check.dart';
import 'project_lookup.dart';

/// Renommage, description et suppression des projets.
extension ProjectManagementActions on ProjectActions {
  /// Donne au projet le nom [newName] et le renvoie renommé.
  Future<Project> renameProject(String projectReference, String newName) async {
    final name = newName.trim();
    if (name.isEmpty) {
      throw const ActionException('Le nouveau nom est vide.');
    }
    final project = await findProject(apiClient, projectReference);
    return apiClient.renameProject(project.id, name);
  }

  /// Donne au projet la description [newDescription], sans espaces autour,
  /// et le renvoie. Une description vide efface l'ancienne.
  Future<Project> describeProject(
    String projectReference,
    String newDescription,
  ) async {
    final description = checkProjectDescription(newDescription);
    final project = await findProject(apiClient, projectReference);
    return apiClient.describeProject(project.id, description);
  }

  /// Supprime le projet et renvoie ce qu'il était avant.
  Future<Project> deleteProject(String projectReference) async {
    final project = await findProject(apiClient, projectReference);
    await apiClient.deleteProject(project.id);
    return project;
  }
}
