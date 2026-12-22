import 'dart:convert';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

import 'isolated_database.dart';
import 'test_database.dart';

void main() {
  final config = readTestDatabaseConfig();
  group('API des notes', () {
    late Router router;
    late IsolatedDatabase database;
    setUp(() async {
      database = IsolatedDatabase(config!);
      await database.open();
      addTearDown(database.close);
      await runMigrations(database.pool, migrations);
      router = Router();
      NoteRoutes(database.pool).register(router);
    });

    Future<Response> send(String method, String path, [Object? body]) async {
      return router.call(
        Request(
          method,
          Uri.parse('http://localhost$path'),
          body: jsonEncode(body),
        ),
      );
    }

    test('créer, lire, ranger, archiver et propager la suppression', () async {
      final date = DateTime.utc(2026);
      await PostgresProjectRepository(database.pool).saveProject(
        Project(id: 'p', name: 'Projet', createdAt: date, updatedAt: date),
      );
      final response = await send('POST', '/notes', {
        'text': 'Départ',
        'kind': 'idea',
      });
      expect(response.statusCode, 201);
      final path = response.headers['location']!;
      expect((await send('GET', path)).statusCode, 200);
      final filed = await send('PATCH', path, {'project_id': 'p'});
      expect(filed.statusCode, 200);
      final list = await send('GET', '/notes?project_id=p&status=filed');
      final item =
          (jsonDecode(await list.readAsString()) as List).single as Map;
      expect(item['text'], 'Départ');
      expect(item['kind'], 'idea');
      final archive = await send('PATCH', path, {'status': 'archived'});
      expect(
        (jsonDecode(await archive.readAsString()) as Map)['status'],
        'archived',
      );
      expect((await send('DELETE', path)).statusCode, 204);
      expect((await send('GET', path)).statusCode, 404);
      expect(await (await send('GET', '/notes')).readAsString(), '[]');
      final changes = await PostgresNoteRepository(database.pool)
          .listNotesChangedSince(0);
      expect(changes.items.single.isDeleted, isTrue);
    });

    test('refuse texte vide, projet inconnu et valeurs invalides', () async {
      expect((await send('POST', '/notes', {'text': ' '})).statusCode, 400);
      expect(
        (await send('POST', '/notes', {
          'text': 'a',
          'project_id': 'absent',
        })).statusCode,
        404,
      );
      expect(
        (await send('POST', '/notes', {
          'text': 'a',
          'kind': 'invalid',
        })).statusCode,
        400,
      );
      expect((await send('GET', '/notes/invalide')).statusCode, 404);
    });
  }, skip: databaseSkipReason(config));
}
