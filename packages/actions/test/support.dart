import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

/// Actions branchées sur le faux serveur.
ProjectActions buildActions(FakeServer server) {
  final apiClient = ApiClient(
    baseUrl: Uri.parse('http://localhost:8080'),
    httpClient: server.client,
  );
  return ProjectActions(apiClient: apiClient, registry: _buildRegistry());
}

BlockRegistry _buildRegistry() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());
  registry.register(const MilestonesBlockType());
  registry.register(const JournalBlockType());
  registry.register(const LinksBlockType());
  return registry;
}

/// Tâches du premier bloc d'un projet du faux serveur.
List<Object?> storedTasks(FakeServer server, String projectId) {
  final block = server.blocksByProject[projectId]!.first;
  final data = block['data'] as Map;
  return data['tasks'] as List;
}

/// Étapes du bloc étapes d'un projet du faux serveur.
List<Object?> storedMilestones(FakeServer server, String projectId) {
  for (final block in server.blocksByProject[projectId]!) {
    if (block['type'] == 'milestones') {
      final data = block['data'] as Map;
      return data['milestones'] as List;
    }
  }
  throw StateError('Project $projectId has no milestones block.');
}

/// Notes du bloc journal d'un projet du faux serveur.
List<Object?> storedJournalEntries(FakeServer server, String projectId) {
  for (final block in server.blocksByProject[projectId]!) {
    if (block['type'] == 'journal') {
      final data = block['data'] as Map;
      return data['entries'] as List;
    }
  }
  throw StateError('Project $projectId has no journal block.');
}

/// Liens du bloc liens d'un projet du faux serveur.
List<Object?> storedLinks(FakeServer server, String projectId) {
  for (final block in server.blocksByProject[projectId]!) {
    if (block['type'] == 'links') {
      final data = block['data'] as Map;
      return data['links'] as List;
    }
  }
  throw StateError('Project $projectId has no links block.');
}
