import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'test_database.dart';

final createdAt = DateTime.utc(2026, 12, 1, 10);
final updatedAt = DateTime.utc(2026, 12, 2, 18, 30);

Project buildProject(String id, String name, {DateTime? deletedAt}) {
  return Project(
    id: id,
    name: name,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

void main() {
  final config = readTestDatabaseConfig();

  group('PostgresProjectRepository', () {
    late Pool<void> pool;
    late PostgresProjectRepository repository;

    setUp(() async {
      pool = openDatabasePool(config!);
      await runMigrations(pool, migrations);
      await pool.execute('DELETE FROM blocks');
      await pool.execute('DELETE FROM projects');
      repository = PostgresProjectRepository(pool);
    });

    tearDown(() async {
      await pool.close();
    });

    test('a saved project can be found by its id', () async {
      await repository.saveProject(buildProject('project-1', 'Kokonotsu'));

      final project = await repository.findProject('project-1');

      expect(project?.name, 'Kokonotsu');
      expect(project?.createdAt, createdAt);
      expect(project?.updatedAt, updatedAt);
      expect(project?.isDeleted, isFalse);
    });

    test('keeps the date of the name', () async {
      final renamedAt = DateTime.utc(2026, 12, 2);
      await repository.saveProject(
        Project(
          id: 'project-1',
          name: 'Kokonotsu',
          createdAt: createdAt,
          updatedAt: updatedAt,
          nameUpdatedAt: renamedAt,
        ),
      );

      final project = await repository.findProject('project-1');

      expect(project?.nameUpdatedAt, renamedAt);
    });

    test('keeps the description and its date', () async {
      final describedAt = DateTime.utc(2026, 12, 3);
      await repository.saveProject(
        buildProject(
          'project-1',
          'Kokonotsu',
        ).withDescription('Suivi\nde projets', describedAt),
      );

      final project = await repository.findProject('project-1');

      expect(project?.description, 'Suivi\nde projets');
      expect(project?.descriptionUpdatedAt, describedAt);
    });

    test('lists the projects changed after a number', () async {
      await repository.saveProject(buildProject('project-1', 'Kokonotsu'));
      final before = await repository.listProjectsChangedSince(0);
      await repository.saveProject(buildProject('project-2', 'Autre'));

      final changes = await repository.listProjectsChangedSince(
        before.lastChangeNumber,
      );

      expect(changes.items.single.id, 'project-2');
      expect(changes.lastChangeNumber, greaterThan(before.lastChangeNumber));
    });

    test('an unknown project is not found', () async {
      expect(await repository.findProject('unknown'), isNull);
    });

    test('saving a project with the same id replaces it', () async {
      await repository.saveProject(buildProject('project-1', 'Old name'));
      await repository.saveProject(buildProject('project-1', 'New name'));

      final projects = await repository.listProjects();

      expect(projects, hasLength(1));
      expect(projects.first.name, 'New name');
    });

    test('keeps the deletion date of a project', () async {
      await repository.saveProject(
        buildProject('project-1', 'Kokonotsu', deletedAt: updatedAt),
      );

      final project = await repository.findProject('project-1');

      expect(project?.deletedAt, updatedAt);
    });
  }, skip: databaseSkipReason(config));
}
