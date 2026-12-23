import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

void main() {
  final createdAt = DateTime.utc(2026, 12, 1, 10);
  final updatedAt = DateTime.utc(2026, 12, 2, 18, 30);

  test('a project survives a round trip through json', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );

    final restored = Project.fromJson(project.toJson());

    expect(restored.id, 'project-1');
    expect(restored.name, 'Kokonotsu');
    expect(restored.createdAt, createdAt);
    expect(restored.updatedAt, updatedAt);
    expect(restored.isDeleted, isFalse);
  });

  test('a project with a deletion date is deleted', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: updatedAt,
    );

    final restored = Project.fromJson(project.toJson());

    expect(restored.isDeleted, isTrue);
    expect(restored.deletedAt, updatedAt);
  });

  test('keeps the date of the name through json', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: updatedAt,
      nameUpdatedAt: createdAt,
    );

    expect(Project.fromJson(project.toJson()).nameUpdatedAt, createdAt);
  });

  test('a project without name date uses its modification date', () {
    final json = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: updatedAt,
    ).toJson();
    json.remove('name_updated_at');

    expect(Project.fromJson(json).nameUpdatedAt, updatedAt);
  });

  test('a new name is dated when it changes', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: createdAt,
    );

    final renamed = project.withName('Kokonotsu 2', updatedAt);

    expect(renamed.name, 'Kokonotsu 2');
    expect(renamed.nameUpdatedAt, updatedAt);
    expect(renamed.updatedAt, updatedAt);
    expect(renamed.createdAt, createdAt);
  });

  test('a deleted project keeps the date of its name', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: createdAt,
    );

    final deleted = project.delete(updatedAt);

    expect(deleted.isDeleted, isTrue);
    expect(deleted.deletedAt, updatedAt);
    expect(deleted.nameUpdatedAt, createdAt);
  });

  test('an old project without description reads as empty', () {
    final project = Project.fromJson({
      'id': 'project-1',
      'name': 'Kokonotsu',
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    });

    expect(project.description, '');
    expect(project.descriptionUpdatedAt, createdAt);
  });

  test('a description is trimmed and dated', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: createdAt,
    );

    final described = project.withDescription(
      '  Suivi\nde projets  ',
      updatedAt,
    );

    expect(described.description, 'Suivi\nde projets');
    expect(described.descriptionUpdatedAt, updatedAt);
    expect(described.updatedAt, updatedAt);
    expect(described.nameUpdatedAt, createdAt);
  });

  test('renaming and deleting keep the description and its date', () {
    final renamedAt = DateTime.utc(2026, 12, 3);
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: createdAt,
    ).withDescription('Suivi', updatedAt);

    final renamed = project.withName('Koko', renamedAt);
    final deleted = renamed.delete(renamedAt);

    expect(renamed.description, 'Suivi');
    expect(renamed.descriptionUpdatedAt, updatedAt);
    expect(deleted.description, 'Suivi');
    expect(deleted.descriptionUpdatedAt, updatedAt);
  });

  test('keeps the description and its date through json', () {
    final project = Project(
      id: 'project-1',
      name: 'Kokonotsu',
      createdAt: createdAt,
      updatedAt: createdAt,
    ).withDescription('Suivi', updatedAt);

    final restored = Project.fromJson(project.toJson());

    expect(restored.description, 'Suivi');
    expect(restored.descriptionUpdatedAt, updatedAt);
  });

  test('a description longer than the limit is an error', () {
    final tooLong = 'a' * (maxProjectDescriptionLength + 1);

    expect(
      findProjectDescriptionError('a' * maxProjectDescriptionLength),
      isNull,
    );
    expect(
      findProjectDescriptionError(tooLong),
      'Description must be at most 2000 characters.',
    );
  });
}
