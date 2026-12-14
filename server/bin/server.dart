import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

const _portVariable = 'KOKONOTSU_PORT';
const _passwordVariable = 'KOKONOTSU_PASSWORD';
const _defaultPort = 8080;

Future<void> main() async {
  final pool = openDatabasePool(
    DatabaseConfig.fromEnvironment(Platform.environment),
  );
  await runMigrations(pool, migrations);

  final tokenRepository = PostgresAccessTokenRepository(pool);
  final tokenIssuer = TokenIssuer(
    repository: tokenRepository,
    generateId: generateUuidV4,
    now: currentUtcTime,
  );
  final passwordCheck = await PasswordCheck.fromPassword(
    readPassword(),
    algorithm: recommendedPasswordAlgorithm,
  );

  final projectRepository = PostgresProjectRepository(pool);
  final blockRegistry = BlockRegistry();
  blockRegistry.register(const TasksBlockType());

  final router = Router();
  ProjectRoutes(
    repository: projectRepository,
    generateId: generateUuidV4,
    now: currentUtcTime,
  ).register(router);
  BlockRoutes(
    projectRepository: projectRepository,
    blockRepository: PostgresBlockRepository(pool),
    registry: blockRegistry,
    generateId: generateUuidV4,
    now: currentUtcTime,
  ).register(router);
  AuthRoutes(
    passwordCheck: passwordCheck,
    tokenIssuer: tokenIssuer,
    repository: tokenRepository,
    now: currentUtcTime,
  ).register(router);
  TokenRoutes(
    tokenIssuer: tokenIssuer,
    repository: tokenRepository,
    now: currentUtcTime,
  ).register(router);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(AccessTokenGuard(tokenRepository).call)
      .addHandler(router.call);

  final server = await shelf_io.serve(
    handler,
    InternetAddress.loopbackIPv4,
    readPort(),
  );
  print('Kokonotsu server listening on http://localhost:${server.port}');
}

DateTime currentUtcTime() {
  return DateTime.now().toUtc();
}

String readPassword() {
  final password = Platform.environment[_passwordVariable];
  if (password == null || password.isEmpty) {
    throw StateError('Environment variable $_passwordVariable is missing.');
  }
  return password;
}

int readPort() {
  final value = Platform.environment[_portVariable];
  if (value == null) {
    return _defaultPort;
  }
  final port = int.tryParse(value);
  if (port == null) {
    throw ArgumentError('$_portVariable must be a number, got "$value".');
  }
  return port;
}
