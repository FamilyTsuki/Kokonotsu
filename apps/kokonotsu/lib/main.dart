import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'app.dart';
import 'auth/secure_token_store.dart';
import 'auth/session.dart';

const _serverUrl = String.fromEnvironment(
  'KOKONOTSU_SERVER_URL',
  defaultValue: 'http://localhost:8080',
);

void main() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());

  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse(_serverUrl),
      httpClient: http.Client(),
    ),
    tokenStore: const SecureTokenStore(FlutterSecureStorage()),
  );

  runApp(KokonotsuApp(session: session, registry: registry));
}
