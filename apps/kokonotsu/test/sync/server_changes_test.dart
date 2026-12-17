import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/sync/server_changes.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import '../support/test_store.dart';

final monday = DateTime.utc(2026, 12, 14);
final tuesday = DateTime.utc(2026, 12, 15);

Project buildProject(String name, DateTime changedAt) {
  return Project(
    id: 'project-1',
    name: name,
    createdAt: monday,
    updatedAt: changedAt,
    nameUpdatedAt: changedAt,
  );
}

SyncResponse responseWith(Project project) {
  return SyncResponse(changeNumber: 3, projects: [project], blocks: []);
}

void main() {
  test('replaces a version that is not pending', () async {
    final store = openTestStore();
    await store.saveProject(buildProject('Koko', tuesday), pending: false);

    await applyServerChanges(store, responseWith(buildProject('Old', monday)));

    expect((await store.findProject('project-1'))?.name, 'Old');
    expect(await store.isProjectPending('project-1'), isFalse);
  });

  test('keeps a newer pending change and still sends it', () async {
    final store = openTestStore();
    await store.saveProject(buildProject('Koko', tuesday), pending: true);

    await applyServerChanges(store, responseWith(buildProject('Old', monday)));

    expect((await store.findProject('project-1'))?.name, 'Koko');
    expect(await store.isProjectPending('project-1'), isTrue);
  });

  test('takes a newer server version over a pending change', () async {
    final store = openTestStore();
    await store.saveProject(buildProject('Koko', monday), pending: true);

    await applyServerChanges(store, responseWith(buildProject('New', tuesday)));

    expect((await store.findProject('project-1'))?.name, 'New');
  });
}
