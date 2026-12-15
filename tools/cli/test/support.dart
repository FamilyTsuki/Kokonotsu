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

/// Lance `koko` avec [arguments] contre le faux serveur.
Future<KokoRun> runAgainst(FakeServer server, List<String> arguments) async {
  final output = StringBuffer();
  final errors = StringBuffer();

  ApiClient connect() {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: server.client,
    );
    apiClient.token = 'koko_test';
    return apiClient;
  }

  final exitCode = await runKoko(
    arguments,
    connect: connect,
    output: output,
    errors: errors,
  );
  return KokoRun(exitCode, output.toString(), errors.toString());
}
