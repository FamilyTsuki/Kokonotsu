import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_mcp/kokonotsu_mcp.dart';
import 'package:test/test.dart';

import 'support.dart';

class _CounterBlockType implements BlockType {
  const _CounterBlockType();

  @override
  String get id {
    return 'counter';
  }

  @override
  String get displayName {
    return 'Compteur';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return {'count': 0};
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    return null;
  }

  @override
  double? computeProgress(Map<String, Object?> data) {
    return null;
  }
}

class _CounterMcpBlock extends McpBlock {
  const _CounterMcpBlock();

  @override
  BlockType get type {
    return const _CounterBlockType();
  }

  @override
  String get detailsKey {
    return 'counter';
  }

  @override
  Object? detailsJson(List<Block> blocks) {
    for (final block in blocks) {
      if (block.type == type.id) {
        return block.data['count'];
      }
    }
    return null;
  }

  @override
  List<KokonotsuTool> buildTools(ProjectActions actions) {
    Future<Object?> count(ToolArguments arguments) async {
      return [1, 2, 3];
    }

    return [
      KokonotsuTool(
        definition: Tool(
          name: 'count',
          description: 'Compte.',
          inputSchema: Schema.object(),
        ),
        action: count,
      ),
    ];
  }
}

void main() {
  test('every block type is known to the mcp server', () {
    final registry = buildMcpBlockRegistry(mcpBlocks);

    for (final typeId in ['tasks', 'milestones', 'journal', 'links']) {
      expect(registry.find(typeId), isNotNull, reason: typeId);
    }
  });

  test('a new block brings its tools', () async {
    final connection = await connectTo(
      FakeServer(),
      blocks: const [_CounterMcpBlock()],
    );

    final result = await callTool(connection, 'count');

    expect(resultJson(result), [1, 2, 3]);
  });

  test('a new block adds its content to get_project', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addBlock(projectId, 'counter', {'count': 3});
    final connection = await connectTo(
      fakeServer,
      blocks: const [_CounterMcpBlock()],
    );

    final result = await callTool(connection, 'get_project', {
      'project': 'Kokonotsu',
    });

    expect(resultJson(result), {
      'id': projectId,
      'name': 'Kokonotsu',
      'description': '',
      'progress_percent': null,
      'counter': 3,
    });
  });
}
