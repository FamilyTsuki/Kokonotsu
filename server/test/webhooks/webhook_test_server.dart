import 'dart:convert';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../notifications/fake_channel.dart';

const projectId = 'project-1';
const webhookSecret = 'koko_webhook_secret';
final fixedTime = DateTime.utc(2026, 12, 14, 9);

/// Serveur de test avec un projet « Kokonotsu » et les routes des webhooks.
class WebhookTestServer {
  WebhookTestServer() {
    projectBlocks = ProjectBlocks(
      projectRepository: projectRepository,
      blockRepository: blockRepository,
      generateId: _generateId,
      now: _now,
    );
    final router = Router();
    WebhookRoutes(
      repository: webhookRepository,
      projectBlocks: projectBlocks,
      generateId: _generateId,
      generateSecret: _generateSecret,
      now: _now,
    ).register(router);
    HookRoutes(
      repository: webhookRepository,
      projectBlocks: projectBlocks,
      notifier: Notifier([channel]),
    ).register(router);
    handler = router.call;
  }

  final projectRepository = InMemoryProjectRepository();
  final blockRepository = InMemoryBlockRepository();
  final webhookRepository = InMemoryWebhookRepository();
  final channel = FakeChannel('test');
  late final ProjectBlocks projectBlocks;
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

  /// Crée un webhook `id-1` pour le projet et renvoie son adresse.
  Future<String> addWebhook({
    bool notify = false,
    String format = 'plain',
  }) async {
    await addProject();
    await send(
      'POST',
      '/webhooks',
      body: {
        'name': 'CI',
        'project_id': projectId,
        'notify': notify,
        'format': format,
      },
    );
    return '/hooks/id-1';
  }

  /// Entrées du journal du projet, dans l'ordre d'écriture.
  Future<List<JournalEntry>> journalEntries() async {
    final block = await projectBlocks.findBlockOfType(
      projectId,
      const JournalBlockType().id,
    );
    if (block == null) {
      return [];
    }
    return Journal.fromData(block.data).entries;
  }

  Future<Response> send(
    String method,
    String path, {
    Object? body,
    Map<String, String> headers = const {},
  }) async {
    String? encodedBody;
    if (body is String) {
      encodedBody = body;
    } else if (body != null) {
      encodedBody = jsonEncode(body);
    }
    return await handler(
      Request(
        method,
        Uri.parse('http://localhost$path'),
        body: encodedBody,
        headers: headers,
      ),
    );
  }

  String _generateId() {
    _nextId += 1;
    return 'id-$_nextId';
  }

  String _generateSecret() {
    return webhookSecret;
  }

  DateTime _now() {
    return fixedTime;
  }
}

Future<Object?> readJson(Response response) async {
  return jsonDecode(await response.readAsString());
}
