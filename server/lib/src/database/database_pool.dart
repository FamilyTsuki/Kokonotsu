import 'package:postgres/postgres.dart';

import 'database_config.dart';

const _maxConnectionCount = 4;

/// Ouvre un pool de connexions vers PostgreSQL.
Pool<void> openDatabasePool(DatabaseConfig config) {
  final endpoint = Endpoint(
    host: config.host,
    port: config.port,
    database: config.name,
    username: config.user,
    password: config.password,
  );
  return Pool.withEndpoints(
    [endpoint],
    settings: const PoolSettings(
      maxConnectionCount: _maxConnectionCount,
      sslMode: SslMode.disable,
    ),
  );
}
