import 'dart:convert';

import 'package:dart_mcp/client.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_mcp/kokonotsu_mcp.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';

/// Démarre le serveur MCP contre le faux serveur, avec les [blocks] donnés,
/// et s'y connecte.
Future<ServerConnection> connectTo(
  FakeServer fakeServer, {
  List<McpBlock> blocks = mcpBlocks,
}) async {
  final apiClient = ApiClient(
    baseUrl: Uri.parse('http://localhost:8080'),
    httpClient: fakeServer.client,
  );
  final actions = ProjectActions(
    apiClient: apiClient,
    registry: buildMcpBlockRegistry(blocks),
  );

  final channel = StreamChannelController<String>();
  final server = KokonotsuMcpServer(
    channel.local,
    actions: actions,
    blocks: blocks,
  );
  final client = MCPClient(Implementation(name: 'test', version: '0.0.0'));
  final connection = client.connectServer(channel.foreign);

  await connection.initialize(
    InitializeRequest(
      protocolVersion: ProtocolVersion.latestSupported,
      capabilities: client.capabilities,
      clientInfo: client.implementation,
    ),
  );
  connection.notifyInitialized();

  Future<void> shutdown() async {
    await client.shutdown();
    await server.shutdown();
  }

  addTearDown(shutdown);
  return connection;
}

/// Appelle l'outil [name] et renvoie son résultat.
Future<CallToolResult> callTool(
  ServerConnection connection,
  String name, [
  Map<String, Object?> arguments = const {},
]) {
  return connection.callTool(CallToolRequest(name: name, arguments: arguments));
}

/// Texte renvoyé par un outil.
String resultText(CallToolResult result) {
  return (result.content.single as TextContent).text;
}

/// Résultat JSON renvoyé par un outil.
Object? resultJson(CallToolResult result) {
  return jsonDecode(resultText(result));
}
