import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';

/// Actions branchées sur le faux serveur.
ProjectActions buildActions(FakeServer server) {
  final apiClient = ApiClient(
    baseUrl: Uri.parse('http://localhost:8080'),
    httpClient: server.client,
  );
  return ProjectActions(apiClient: apiClient, registry: buildBlockRegistry());
}

/// Tâches du premier bloc d'un projet du faux serveur.
List<Object?> storedTasks(FakeServer server, String projectId) {
  final block = server.blocksByProject[projectId]!.first;
  final data = block['data'] as Map;
  return data['tasks'] as List;
}
