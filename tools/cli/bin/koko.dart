import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

Future<void> main(List<String> arguments) async {
  final httpClient = http.Client();

  ProjectActions connect() {
    final config = ClientConfig.fromEnvironment(Platform.environment);
    final apiClient = ApiClient(
      baseUrl: config.serverUrl,
      httpClient: httpClient,
    );
    apiClient.token = config.token;
    return ProjectActions(
      apiClient: apiClient,
      registry: buildCliBlockRegistry(cliBlocks),
    );
  }

  exitCode = await runKoko(
    arguments,
    connect: connect,
    output: stdout,
    errors: stderr,
  );
  httpClient.close();
}
