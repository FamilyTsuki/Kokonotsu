import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/storage/local_store.dart';
import 'package:kokonotsu/sync/syncer.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../support/test_app.dart';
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

Syncer buildSyncer(FakeServer server, LocalStore store) {
  return Syncer(store: store, session: buildSignedInSession(server));
}

void main() {
  test('downloads the projects and blocks of the server', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    final store = openTestStore();

    await buildSyncer(server, store).sync();

    expect((await store.listProjects()).single.name, 'Kokonotsu');
    expect((await store.listBlocks(projectId)).single.type, 'tasks');
    expect(await store.readChangeNumber(), 1);
  });

  test('sends pending changes once', () async {
    final server = FakeServer();
    final store = openTestStore();
    await store.saveProject(buildProject('Koko', monday), pending: true);
    final syncer = buildSyncer(server, store);

    await syncer.sync();
    await syncer.sync();

    expect((server.syncRequests[0]['projects'] as List), hasLength(1));
    expect((server.syncRequests[1]['projects'] as List), isEmpty);
    expect(server.syncRequests[1]['since'], 1);
    expect(await store.isProjectPending('project-1'), isFalse);
  });

  test('keeps local changes and explains when offline', () async {
    final server = FakeServer();
    server.offline = true;
    final store = openTestStore();
    await store.saveProject(buildProject('Koko', monday), pending: true);
    final syncer = buildSyncer(server, store);

    await syncer.sync();

    expect(syncer.problem, contains('Hors ligne'));
    expect(syncer.lastSuccessfulSync, isNull);
    expect(await store.isProjectPending('project-1'), isTrue);
  });

  test('the problem goes away once the server answers', () async {
    final server = FakeServer();
    server.offline = true;
    final syncer = buildSyncer(server, openTestStore());
    await syncer.sync();

    server.offline = false;
    await syncer.sync();

    expect(syncer.problem, isNull);
    expect(syncer.lastSuccessfulSync, isNotNull);
  });

  test('a pending local change survives an older server version', () async {
    final server = FakeServer();
    final store = openTestStore();
    final syncer = buildSyncer(server, store);
    await store.saveProject(buildProject('Kokonotsu', monday), pending: true);
    await syncer.sync();
    await store.saveProject(buildProject('Koko', tuesday), pending: true);
    server.offline = true;
    await syncer.sync();
    server.offline = false;

    await syncer.sync();

    expect((await store.findProject('project-1'))?.name, 'Koko');
    final lastSent = server.syncRequests.last['projects'] as List;
    expect((lastSent.single as Map)['name'], 'Koko');
  });

  test('signs out when the server refuses the token', () async {
    final server = FakeServer();
    server.rejectedToken = true;
    final syncer = buildSyncer(server, openTestStore());

    await syncer.sync();

    expect(syncer.session.status, SessionStatus.signedOut);
  });
}
