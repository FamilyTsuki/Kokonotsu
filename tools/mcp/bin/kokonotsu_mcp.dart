import 'dart:io';

import 'package:dart_mcp/stdio.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_mcp/kokonotsu_mcp.dart';

const _failureExitCode = 1;

Future<void> main() async {
  final ClientConfig config;
  try {
    config = ClientConfig.fromEnvironment(Platform.environment);
  } on ClientConfigException catch (error) {
    stderr.writeln(error.message);
    exitCode = _failureExitCode;
    return;
  }

  final httpClient = http.Client();
  final apiClient = ApiClient(
    baseUrl: config.serverUrl,
    httpClient: httpClient,
  );
  apiClient.token = config.token;

  final server = KokonotsuMcpServer(
    stdioChannel(input: stdin, output: stdout),
    actions: ProjectActions(
      apiClient: apiClient,
      registry: buildMcpBlockRegistry(mcpBlocks),
    ),
  );
  await server.done;
  httpClient.close();
}
