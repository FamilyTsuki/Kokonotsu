const _hostVariable = 'KOKONOTSU_DB_HOST';
const _portVariable = 'KOKONOTSU_DB_PORT';
const _nameVariable = 'KOKONOTSU_DB_NAME';
const _userVariable = 'KOKONOTSU_DB_USER';
const _passwordVariable = 'KOKONOTSU_DB_PASSWORD';

/// Paramètres de connexion à PostgreSQL.
class DatabaseConfig {
  const DatabaseConfig({
    required this.host,
    required this.port,
    required this.name,
    required this.user,
    required this.password,
  });

  factory DatabaseConfig.fromEnvironment(Map<String, String> environment) {
    return DatabaseConfig(
      host: _readRequired(environment, _hostVariable),
      port: _readPort(environment),
      name: _readRequired(environment, _nameVariable),
      user: _readRequired(environment, _userVariable),
      password: _readRequired(environment, _passwordVariable),
    );
  }

  final String host;
  final int port;
  final String name;
  final String user;
  final String password;
}

String _readRequired(Map<String, String> environment, String variable) {
  final value = environment[variable];
  if (value == null || value.isEmpty) {
    throw StateError('Environment variable $variable is missing.');
  }
  return value;
}

int _readPort(Map<String, String> environment) {
  final value = _readRequired(environment, _portVariable);
  final port = int.tryParse(value);
  if (port == null) {
    throw StateError('$_portVariable must be a number, got "$value".');
  }
  return port;
}
