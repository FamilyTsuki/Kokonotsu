import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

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

class _CounterServerBlock extends ServerBlock {
  const _CounterServerBlock();

  @override
  BlockType get type {
    return const _CounterBlockType();
  }

  @override
  void registerRoutes(Router router, ProjectBlocks projectBlocks) {
    Response count(Request request) {
      return Response.ok('0');
    }

    router.get('/counter', count);
  }
}

ProjectBlocks _projectBlocks() {
  DateTime now() {
    return DateTime.utc(2026, 12, 14);
  }

  String generateId() {
    return 'block-1';
  }

  return ProjectBlocks(
    projectRepository: InMemoryProjectRepository(),
    blockRepository: InMemoryBlockRepository(),
    generateId: generateId,
    now: now,
  );
}

void main() {
  test('the server knows every block type', () {
    final registry = buildServerBlockRegistry(serverBlocks);

    for (final typeId in ['tasks', 'milestones', 'journal', 'links']) {
      expect(registry.find(typeId), isNotNull, reason: typeId);
    }
  });

  test('a new block brings its type and its routes', () async {
    const blocks = [_CounterServerBlock()];
    final router = Router();

    registerServerBlockRoutes(router, _projectBlocks(), blocks);
    final registry = buildServerBlockRegistry(blocks);
    final response = await router.call(
      Request('GET', Uri.parse('http://localhost/counter')),
    );

    expect(registry.find('counter'), isNotNull);
    expect(response.statusCode, 200);
  });
}
