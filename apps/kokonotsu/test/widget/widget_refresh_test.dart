import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/sync/syncer.dart';
import 'package:kokonotsu/widget/widget_refresh.dart';
import 'package:kokonotsu_client/testing.dart';

import '../support/recording_publisher.dart';
import '../support/test_app.dart';
import '../support/test_store.dart';

void main() {
  test('sends the synced projects to the widget', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'App', 'done': false},
    ]);
    final publisher = RecordingPublisher();

    await syncThenRefreshWidget(
      syncer: Syncer(
        store: openTestStore(),
        session: buildSignedInSession(server),
      ),
      registry: buildRegistry(),
      publisher: publisher,
    );

    expect(publisher.published.single.name, 'Kokonotsu');
  });

  test('shows the local copy when offline', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    final syncer = Syncer(
      store: openTestStore(),
      session: buildSignedInSession(server),
    );
    await syncer.sync();
    server.offline = true;
    final publisher = RecordingPublisher();

    await syncThenRefreshWidget(
      syncer: syncer,
      registry: buildRegistry(),
      publisher: publisher,
    );

    expect(publisher.published.single.name, 'Kokonotsu');
    expect(syncer.problem, isNotNull);
  });
}
