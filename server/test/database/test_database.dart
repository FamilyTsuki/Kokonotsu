import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';

const _testNameVariable = 'KOKONOTSU_TEST_DB_NAME';
const skipWithoutDatabase =
    'Set $_testNameVariable (see .env.example) to run database tests.';

/// Configuration de la base de test, ou `null` si elle n'est pas définie.
DatabaseConfig? readTestDatabaseConfig() {
  final environment = Platform.environment;
  final testName = environment[_testNameVariable];
  if (testName == null) {
    return null;
  }
  final config = DatabaseConfig.fromEnvironment(environment);
  return DatabaseConfig(
    host: config.host,
    port: config.port,
    name: testName,
    user: config.user,
    password: config.password,
  );
}

/// Raison de sauter les tests de base de données, ou `false` pour les lancer.
Object databaseSkipReason(DatabaseConfig? config) {
  if (config == null) {
    return skipWithoutDatabase;
  }
  return false;
}
