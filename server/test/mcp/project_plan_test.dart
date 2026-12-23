import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

import '../database/isolated_database.dart';
import '../database/test_database.dart';
import 'connector.dart';

void main() {
  final config = readTestDatabaseConfig();
  test('le plan confirmé crée le projet, ses blocs et sa note', () async {
    final database = IsolatedDatabase(config!);
    await database.open();
    addTearDown(database.close);
    final pool = database.pool;
    await runMigrations(pool, migrations);
    final router = Router();
    final projects = PostgresProjectRepository(pool);
    final registry = buildServerBlockRegistry(serverBlocks);
    ProjectRoutes(
      repository: projects,
      generateId: generateUuidV4,
      now: DateTime.now,
    ).register(router);
    BlockRoutes(
      projectRepository: projects,
      blockRepository: PostgresBlockRepository(pool),
      registry: registry,
      generateId: generateUuidV4,
      now: DateTime.now,
    ).register(router);
    NoteRoutes(pool).register(router);
    postgresSyncRoutes(pool, registry).register(router);
    final remote = Connector();
    await remote.start(router.call);
    final token = (await remote.login())['access_token'] as String;
    const plan = {
      'name': 'Potager',
      'tasks': [
        {'title': 'Semer'},
      ],
      'milestones': [
        {'title': 'Récolte'},
      ],
      'notes': [
        {'text': 'Basilic'},
      ],
    };
    await remote.tool(token, 'create_project_plan', plan);
    expect(await projects.listProjects(), isEmpty);
    final saved = await remote.tool(token, 'create_project_plan', {
      ...plan,
      'confirmed': true,
    }) as Map;
    final query = {'project': saved['id'] as String};
    final project = await remote.tool(token, 'get_project', query) as Map;
    expect(project['name'], plan['name']);
    expect(project['tasks'], contains(containsPair('title', 'Semer')));
    expect(project['milestones'], contains(containsPair('title', 'Récolte')));
    final notes = await remote.tool(token, 'list_notes', query);
    expect(notes, contains(containsPair('text', 'Basilic')));
  }, skip: config == null);
}
