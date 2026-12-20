import 'dart:convert';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

const projectId = 'project-1';
final fixedTime = DateTime.utc(2026, 12, 14, 9);

/// Serveur de test avec un projet « Kokonotsu » et les routes d'avancement.
class ProgressTestServer {
  ProgressTestServer() {
    final registry = BlockRegistry();
    registry.register(const TasksBlockType());
    registry.register(const MilestonesBlockType());
    registry.register(const JournalBlockType());
    registry.register(const LinksBlockType());
    final projectBlocks = ProjectBlocks(
      projectRepository: projectRepository,
      blockRepository: blockRepository,
      generateId: _generateId,
      now: _now,
    );
    final router = Router();
    ProgressRoutes(
      projectBlocks: projectBlocks,
      registry: registry,
    ).register(router);
    TaskRoutes(projectBlocks).register(router);
    MilestoneRoutes(projectBlocks).register(router);
    JournalRoutes(projectBlocks).register(router);
    LinkRoutes(projectBlocks).register(router);
    handler = router.call;
  }

  final projectRepository = InMemoryProjectRepository();
  final blockRepository = InMemoryBlockRepository();
  late final Handler handler;
  var _nextId = 0;

  Future<void> addProject() async {
    await projectRepository.saveProject(
      Project(
        id: projectId,
        name: 'Kokonotsu',
        createdAt: fixedTime,
        updatedAt: fixedTime,
      ),
    );
  }

  Future<void> addBlock(String type, Map<String, Object?> data) async {
    final blocks = await blockRepository.listActiveBlocks(projectId);
    await blockRepository.saveBlock(
      Block(
        id: _generateId(),
        projectId: projectId,
        type: type,
        position: blocks.length,
        schemaVersion: 1,
        data: data,
        updatedAt: fixedTime,
      ),
    );
  }

  /// Données du premier bloc de type [type] du projet.
  Future<Map<String, Object?>> storedData(String type) async {
    for (final block in await blockRepository.listActiveBlocks(projectId)) {
      if (block.type == type) {
        return block.data;
      }
    }
    throw StateError('No $type block in $projectId.');
  }

  Future<Response> send(String method, String path, {Object? body}) async {
    String? encodedBody;
    if (body != null) {
      encodedBody = jsonEncode(body);
    }
    return await handler(
      Request(method, Uri.parse('http://localhost$path'), body: encodedBody),
    );
  }

  String _generateId() {
    _nextId += 1;
    return 'block-$_nextId';
  }

  DateTime _now() {
    return fixedTime;
  }
}

Future<Object?> readJson(Response response) async {
  return jsonDecode(await response.readAsString());
}
