import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

import '../database/isolated_database.dart';
import '../database/test_database.dart';

/// Serveur local du test Flutter, arrêté à la fermeture de l'entrée standard.
Future<void> main() async {
  final database = IsolatedDatabase(readTestDatabaseConfig()!);
  await database.open();
  try {
    await runMigrations(database.pool, migrations);
    final router = Router();
    postgresSyncRoutes(
      database.pool,
      buildServerBlockRegistry(serverBlocks),
    ).register(router);
    final server = await shelf_io.serve(
      router.call,
      InternetAddress.loopbackIPv4,
      0,
    );
    stdout.writeln('http://127.0.0.1:${server.port}');
    await stdin.drain<void>();
    await server.close(force: true);
  } finally {
    await database.close();
  }
}
