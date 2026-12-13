import 'cli_exception.dart';

const serverUrlVariable = 'KOKONOTSU_SERVER_URL';
const tokenVariable = 'KOKONOTSU_TOKEN';
const _defaultServerUrl = 'http://localhost:8080';

/// Adresse du serveur et token d'API, lus dans l'environnement.
class CliConfig {
  const CliConfig({required this.serverUrl, required this.token});

  factory CliConfig.fromEnvironment(Map<String, String> environment) {
    final token = environment[tokenVariable];
    if (token == null || token.isEmpty) {
      throw const CliException(
        'La variable $tokenVariable est vide : '
        'créer un token d\'API avec POST /tokens et le mettre dedans.',
      );
    }

    var serverUrl = environment[serverUrlVariable];
    if (serverUrl == null || serverUrl.isEmpty) {
      serverUrl = _defaultServerUrl;
    }
    return CliConfig(serverUrl: Uri.parse(serverUrl), token: token);
  }

  final Uri serverUrl;
  final String token;
}
