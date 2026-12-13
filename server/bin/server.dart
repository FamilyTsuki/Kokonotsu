import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

const _portVariable = 'KOKONOTSU_PORT';
const _defaultPort = 8080;

Future<void> main() async {
  final pool = openDatabasePool(
    DatabaseConfig.fromEnvironment(Platform.environment),
  );
  await runMigrations(pool, migrations);

  final router = Router();
  ProjectRoutes(
    repository: PostgresProjectRepository(pool),
    generateId: generateUuidV4,
    now: currentUtcTime,
  ).register(router);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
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
