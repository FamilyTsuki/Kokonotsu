import 'package:kokonotsu/api/api_client.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'fake_server.dart';
import 'memory_token_store.dart';

BlockRegistry buildRegistry() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());
  return registry;
}

Session buildSignedInSession(FakeServer server) {
  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: server.client,
    ),
    tokenStore: MemoryTokenStore(token: 'koko_test'),
  );
  session.apiClient.token = 'koko_test';
  session.status = SessionStatus.signedIn;
  return session;
}
