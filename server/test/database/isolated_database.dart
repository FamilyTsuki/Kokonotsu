import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart';

class IsolatedDatabase {
  IsolatedDatabase(this.config);

  final DatabaseConfig config;
  final _schema = 'test_${generateUuidV4().replaceAll('-', '')}';
  late final Pool<void> pool;

  Future<void> open() async {
    pool = Pool.withEndpoints(
      [
        Endpoint(
          host: config.host,
          port: config.port,
          database: config.name,
          username: config.user,
          password: config.password,
        ),
      ],
      settings: PoolSettings(
        sslMode: SslMode.disable,
        onOpen: (connection) async {
          await connection.execute('SET search_path TO $_schema');
        },
      ),
    );
    await pool.execute('CREATE SCHEMA $_schema');
  }

  Future<void> close() async {
    try {
      await pool.execute('DROP SCHEMA $_schema CASCADE');
    } finally {
      await pool.close();
    }
  }
}
