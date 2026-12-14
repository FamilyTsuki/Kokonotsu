import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/config.dart';
import 'package:kokonotsu/storage/app_data.dart';
import 'package:kokonotsu/storage/local_changes.dart';
import 'package:kokonotsu/sync/syncer.dart';
import 'package:kokonotsu/updates/update_controller.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'memory_session_store.dart';
import 'test_store.dart';

BlockRegistry buildRegistry() {
  return buildBlockRegistry();
}

Session buildSignedInSession(FakeServer server) {
  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: server.client,
    ),
    store: MemorySessionStore(token: 'koko_test'),
  );
  session.apiClient.token = 'koko_test';
  session.status = SessionStatus.signedIn;
  return session;
}

/// Données de l'app : copie locale vide en mémoire, synchronisée avec [server].
AppData buildAppData(
  FakeServer server, {
  Session? session,
  UpdateController? updates,
}) {
  final store = openTestStore();
  final registry = buildRegistry();
  var nextId = 0;
  String generateId() {
    nextId += 1;
    return 'local-$nextId';
  }

  return AppData(
    store: store,
    changes: LocalChanges(
      store: store,
      registry: registry,
      generateId: generateId,
      now: DateTime.now,
    ),
    syncer: Syncer(
      store: store,
      session: session ?? buildSignedInSession(server),
    ),
    registry: registry,
    updates: updates,
  );
}
