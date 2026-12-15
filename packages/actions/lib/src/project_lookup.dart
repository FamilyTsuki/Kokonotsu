import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'action_exception.dart';

/// Trouve un projet par son id ou par son nom, sans tenir compte de la casse.
Future<Project> findProject(ApiClient apiClient, String reference) async {
  final projects = await apiClient.listProjects();
  for (final project in projects) {
    if (project.id == reference) {
      return project;
    }
  }

  final wantedName = reference.toLowerCase();
  final matches = <Project>[];
  for (final project in projects) {
    if (project.name.toLowerCase() == wantedName) {
      matches.add(project);
    }
  }

  if (matches.isEmpty) {
    throw ActionException('Aucun projet « $reference ».');
  }
  if (matches.length > 1) {
    throw ActionException(
      'Plusieurs projets s\'appellent « $reference » : utiliser leur id.',
    );
  }
  return matches.single;
}
