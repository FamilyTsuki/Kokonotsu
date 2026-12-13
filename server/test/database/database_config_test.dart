import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

Map<String, String> buildEnvironment() {
  return {
    'KOKONOTSU_DB_HOST': 'localhost',
    'KOKONOTSU_DB_PORT': '5433',
    'KOKONOTSU_DB_NAME': 'kokonotsu',
    'KOKONOTSU_DB_USER': 'kokonotsu',
    'KOKONOTSU_DB_PASSWORD': 'secret',
  };
}

void main() {
  test('reads every setting from the environment', () {
    final config = DatabaseConfig.fromEnvironment(buildEnvironment());

    expect(config.host, 'localhost');
    expect(config.port, 5433);
    expect(config.name, 'kokonotsu');
    expect(config.user, 'kokonotsu');
    expect(config.password, 'secret');
  });

  test('fails when a variable is missing', () {
    final environment = buildEnvironment();
    environment.remove('KOKONOTSU_DB_PASSWORD');

    void readConfig() {
      DatabaseConfig.fromEnvironment(environment);
    }

    expect(readConfig, throwsStateError);
  });

  test('fails when the port is not a number', () {
    final environment = buildEnvironment();
    environment['KOKONOTSU_DB_PORT'] = 'abc';

    void readConfig() {
      DatabaseConfig.fromEnvironment(environment);
    }

    expect(readConfig, throwsStateError);
  });
}
