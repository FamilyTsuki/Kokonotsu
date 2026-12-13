import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

Project buildProject(String id, String name) {
  final createdAt = DateTime.utc(2026, 12, 1);
  return Project(
    id: id,
    name: name,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}

void main() {
  test('a saved project can be found by its id', () async {
    final repository = InMemoryProjectRepository();

    await repository.saveProject(buildProject('project-1', 'Kokonotsu'));

    final project = await repository.findProject('project-1');
    expect(project?.name, 'Kokonotsu');
  });

  test('an unknown project is not found', () async {
    final repository = InMemoryProjectRepository();

    expect(await repository.findProject('unknown'), isNull);
  });

  test('saving a project with the same id replaces it', () async {
    final repository = InMemoryProjectRepository();

    await repository.saveProject(buildProject('project-1', 'Old name'));
    await repository.saveProject(buildProject('project-1', 'New name'));

    final projects = await repository.listProjects();
    expect(projects, hasLength(1));
    expect(projects.first.name, 'New name');
  });
}
