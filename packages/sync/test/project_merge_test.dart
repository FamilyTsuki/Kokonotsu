import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:test/test.dart';

final monday = DateTime.utc(2026, 12, 14);
final tuesday = DateTime.utc(2026, 12, 15);
final wednesday = DateTime.utc(2026, 12, 16);

Project buildProject(
  String name, {
  required DateTime nameUpdatedAt,
  DateTime? deletedAt,
}) {
  var updatedAt = nameUpdatedAt;
  if (deletedAt != null) {
    updatedAt = latestOf(nameUpdatedAt, deletedAt);
  }
  return Project(
    id: 'project-1',
    name: name,
    createdAt: monday,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    nameUpdatedAt: nameUpdatedAt,
  );
}

void main() {
  test('the most recent name wins', () {
    final stored = buildProject('Kokonotsu', nameUpdatedAt: monday);
    final incoming = buildProject('Koko', nameUpdatedAt: tuesday);

    final merge = mergeProject(stored, incoming);

    expect(merge.changed, isTrue);
    expect(merge.value.name, 'Koko');
    expect(merge.value.nameUpdatedAt, tuesday);
    expect(merge.value.updatedAt, tuesday);
  });

  test('an older name does not replace the stored one', () {
    final stored = buildProject('Kokonotsu', nameUpdatedAt: tuesday);
    final incoming = buildProject('Koko', nameUpdatedAt: monday);

    final merge = mergeProject(stored, incoming);

    expect(merge.changed, isFalse);
    expect(merge.value, same(stored));
  });

  test('the same version changes nothing', () {
    final stored = buildProject('Kokonotsu', nameUpdatedAt: monday);

    final merge = mergeProject(stored, stored);

    expect(merge.changed, isFalse);
  });

  test('a deletion wins even with an older name', () {
    final stored = buildProject('Kokonotsu', nameUpdatedAt: wednesday);
    final incoming = buildProject(
      'Koko',
      nameUpdatedAt: monday,
      deletedAt: tuesday,
    );

    final merge = mergeProject(stored, incoming);

    expect(merge.changed, isTrue);
    expect(merge.value.isDeleted, isTrue);
    expect(merge.value.deletedAt, tuesday);
    expect(merge.value.name, 'Kokonotsu');
  });

  test('a deleted project stays deleted', () {
    final stored = buildProject(
      'Kokonotsu',
      nameUpdatedAt: monday,
      deletedAt: tuesday,
    );
    final incoming = buildProject('Koko', nameUpdatedAt: wednesday);

    final merge = mergeProject(stored, incoming);

    expect(merge.value.isDeleted, isTrue);
    expect(merge.value.name, 'Koko');
  });
}
