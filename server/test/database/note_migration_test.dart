import 'dart:convert';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

import 'isolated_database.dart';
import 'test_database.dart';

const _lastLegacyVersion = 8;
final _date = DateTime.utc(2026, 12, 12);
final _project = Project(
  id: 'old',
  name: 'Avant',
  createdAt: _date,
  updatedAt: _date,
);
final _block = Block(
  id: 'tasks',
  projectId: _project.id,
  type: 'tasks',
  position: 0,
  schemaVersion: 1,
  data: {
    'tasks': [
      {'id': '1', 'title': 'Garder', 'done': false},
    ],
  },
  updatedAt: _date,
);

void main() {
  final config = readTestDatabaseConfig();
  group('Migration des notes', () {
    late IsolatedDatabase database;
    late PostgresProjectRepository projects;
    late PostgresBlockRepository blocks;
    late PostgresNoteRepository notes;
    late Router router;

    setUp(() async {
      database = IsolatedDatabase(config!);
      await database.open();
      addTearDown(database.close);
      final pool = database.pool;
      await runMigrations(pool, [
        for (final migration in migrations)
          if (migration.version <= _lastLegacyVersion) migration,
      ]);
      projects = PostgresProjectRepository(pool);
      blocks = PostgresBlockRepository(pool);
      notes = PostgresNoteRepository(pool);
      await _saveLegacyProject(pool, _project);
      await blocks.saveBlock(_block);
      await runMigrations(pool, migrations);
      router = Router();
      postgresSyncRoutes(
        pool,
        buildServerBlockRegistry(serverBlocks),
      ).register(router);
    });

    test('conserve le projet et le contenu du bloc de la version 8', () async {
      expect(
        (await projects.findProject(_project.id))!.toJson(),
        _project.toJson(),
      );
      expect((await blocks.findBlock(_block.id))!.toJson(), _block.toJson());
      expect((await notes.listNotesChangedSince(0)).items, isEmpty);
    });

    test(
      'un ancien client peut modifier son projet et se mettre à jour',
      () async {
        final note = Note.create(text: 'À conserver', projectId: _project.id);
        await notes.saveNote(note);
        final renamed = _project.withName('Après', DateTime.utc(2026, 12, 13));
        final legacy = await _sync(router, {
          'since': 0,
          'projects': [renamed.toJson()],
          'blocks': [],
        });
        expect(
          legacy.keys,
          unorderedEquals(['projects', 'blocks', 'change_number']),
        );
        final response = SyncResponse.fromJson(legacy);
        expect(response.projects.single.name, 'Après');
        expect(response.blocks.single.toJson(), _block.toJson());
        final updated = SyncRequest(
          since: response.changeNumber,
          notesSince: 0,
          projects: [],
          blocks: [],
        );
        final received = SyncResponse.fromJson(
          await _sync(router, updated.toJson()),
        );
        expect(received.notes.single.toJson(), note.toJson());
        expect(received.projects, isEmpty);
      },
    );

    test(
      'la suppression directe du projet détache les notes en base',
      () async {
        final note = Note.create(text: 'Garder', projectId: _project.id);
        await notes.saveNote(note);
        final cursor = (await notes.listNotesChangedSince(0)).lastChangeNumber;
        await projects.saveProject(_project.delete(DateTime.now().toUtc()));
        final saved = (await notes.listNotesChangedSince(cursor)).items.single;
        expect(saved.id, note.id);
        expect(saved.projectId.value, isNull);
        expect(saved.status.value, NoteStatus.inbox);
      },
    );
  }, skip: databaseSkipReason(config));
}

Future<void> _saveLegacyProject(Session session, Project project) async {
  await session.execute(
    Sql.named('''
      INSERT INTO projects (id, name, created_at, updated_at, name_updated_at)
      VALUES (@id, @name, @created_at, @updated_at, @name_updated_at)
    '''),
    parameters: {
      'id': project.id,
      'name': project.name,
      'created_at': TypedValue(Type.timestampTz, project.createdAt),
      'updated_at': TypedValue(Type.timestampTz, project.updatedAt),
      'name_updated_at': TypedValue(Type.timestampTz, project.nameUpdatedAt),
    },
  );
}

Future<Map<String, Object?>> _sync(
  Router router,
  Map<String, Object?> body,
) async {
  final response = await router.call(
    Request('POST', Uri.parse('http://localhost/sync'), body: jsonEncode(body)),
  );
  expect(response.statusCode, 200);
  return jsonDecode(await response.readAsString()) as Map<String, Object?>;
}
