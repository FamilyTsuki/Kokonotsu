import 'package:dart_mcp/server.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import 'kokonotsu_mcp_server.dart';
import 'mcp_blocks.dart';
import 'tools/kokonotsu_tool.dart';

const mcpVersions = ['2025-11-25', '2025-06-18', '2025-03-26'];
const _invalidRequest = -32600;
const _invalidParams = -32602;
const _methodNotFound = -32601;
const _rpcVersion = '2.0';

typedef JsonObject = Map<String, Object?>;

class McpRpc {
  McpRpc(http.Client client, Uri baseUrl) {
    final api = ApiClient(baseUrl: baseUrl, httpClient: client);
    final actions = ProjectActions(
      apiClient: api,
      registry: buildMcpBlockRegistry(mcpBlocks),
    );
    for (final tool in buildMcpTools(actions, mcpBlocks)) {
      _tools[tool.definition.name] = tool;
    }
  }

  final _tools = <String, KokonotsuTool>{};

  Future<JsonObject?> handle(JsonObject message) async {
    final id = message['id'];
    final method = message['method'];
    if (message['jsonrpc'] != _rpcVersion || method is! String) {
      return _error(null, _invalidRequest, 'Invalid request');
    }
    if (!message.containsKey('id')) {
      return null;
    }
    if (id == null || (id is! String && id is! int)) {
      return _error(null, _invalidRequest, 'Invalid request id');
    }
    final params = message['params'] ?? <String, Object?>{};
    if (params is! JsonObject) {
      return _error(id, _invalidParams, 'Invalid params');
    }
    switch (method) {
      case 'initialize':
        final requested = params['protocolVersion'];
        if (requested is! String) {
          return _error(id, _invalidParams, 'Missing protocolVersion');
        }
        var version = mcpVersions.first;
        if (mcpVersions.contains(requested)) {
          version = requested;
        }
        return _result(id, {
          'protocolVersion': version,
          'capabilities': {'tools': <String, Object?>{}},
          'serverInfo': {'name': mcpServerName, 'version': mcpServerVersion},
          'instructions': mcpInstructions,
        });
      case 'ping':
        return _result(id, <String, Object?>{});
      case 'tools/list':
        return _result(id, {
          'tools': [for (final tool in _tools.values) tool.definition],
        });
      case 'tools/call':
        return _call(id, params);
      default:
        return _error(id, _methodNotFound, 'Method not found');
    }
  }

  Future<JsonObject> _call(Object id, JsonObject params) async {
    final name = params['name'];
    final tool = _tools[name];
    final arguments = params['arguments'] ?? <String, Object?>{};
    if (tool == null || name is! String || arguments is! JsonObject) {
      return _error(id, _invalidParams, 'Unknown tool or invalid arguments');
    }
    final request = CallToolRequest(name: name, arguments: arguments);
    return _result(id, await tool.call(request));
  }

  JsonObject _result(Object id, Object? result) {
    return {'jsonrpc': _rpcVersion, 'id': id, 'result': result};
  }

  JsonObject _error(Object? id, int code, String message) {
    return {
      'jsonrpc': _rpcVersion,
      'id': id,
      'error': {'code': code, 'message': message},
    };
  }
}
