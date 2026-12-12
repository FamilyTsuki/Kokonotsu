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
}
