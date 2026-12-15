import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/config.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'memory_token_store.dart';

BlockRegistry buildRegistry() {
  return buildBlockRegistry();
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
