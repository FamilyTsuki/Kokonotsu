import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/sync/sync_timer.dart';
import 'package:kokonotsu/sync/syncer.dart';
import 'package:kokonotsu_client/testing.dart';

import '../support/test_app.dart';
import '../support/test_store.dart';

const shortDelay = Duration(milliseconds: 10);
const longDelay = Duration(hours: 1);
const waitLongerThanShortDelay = Duration(milliseconds: 60);

Syncer buildSyncer(FakeServer server) {
  return Syncer(store: openTestStore(), session: buildSignedInSession(server));
}

void main() {
  test('syncs again after the interval', () async {
    final server = FakeServer();
    final timer = SyncTimer(
      syncer: buildSyncer(server),
      syncInterval: shortDelay,
      retryDelay: longDelay,
    );

    timer.start();
    await Future<void>.delayed(waitLongerThanShortDelay);
    timer.stop();

    expect(server.syncRequests, isNotEmpty);
  });

  test('retries soon after a failed sync', () async {
    final server = FakeServer();
    server.offline = true;
    final syncer = buildSyncer(server);
    final timer = SyncTimer(
      syncer: syncer,
      syncInterval: longDelay,
      retryDelay: shortDelay,
    );
    timer.start();

    await syncer.sync();
    server.offline = false;
    await Future<void>.delayed(waitLongerThanShortDelay);
    timer.stop();

    expect(server.syncRequests, isNotEmpty);
    expect(syncer.problem, isNull);
  });

  test('does not sync while signed out', () async {
    final server = FakeServer();
    final syncer = buildSyncer(server);
    syncer.session.status = SessionStatus.signedOut;
    final timer = SyncTimer(
      syncer: syncer,
      syncInterval: shortDelay,
      retryDelay: shortDelay,
    );

    timer.start();
    await Future<void>.delayed(waitLongerThanShortDelay);
    timer.stop();

    expect(server.syncRequests, isEmpty);
  });
}
