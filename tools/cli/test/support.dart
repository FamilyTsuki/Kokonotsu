import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';

/// Résultat d'un appel à `koko` dans les tests.
class KokoRun {
  const KokoRun(this.exitCode, this.output, this.errors);

  final int exitCode;
  final String output;
  final String errors;
}

/// Lance `koko` avec [arguments] contre le faux serveur, avec les [blocks]
/// donnés.
Future<KokoRun> runAgainst(
  FakeServer server,
  List<String> arguments, {
  List<CliBlock> blocks = cliBlocks,
}) async {
  final output = StringBuffer();
  final errors = StringBuffer();

  ProjectActions connect() {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: server.client,
    );
    apiClient.token = 'koko_test';
    return ProjectActions(
      apiClient: apiClient,
      registry: buildCliBlockRegistry(blocks),
    );
  }

  final exitCode = await runKoko(
    arguments,
    connect: connect,
    output: output,
    errors: errors,
    blocks: blocks,
  );
  return KokoRun(exitCode, output.toString(), errors.toString());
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
