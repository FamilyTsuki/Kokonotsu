const serverUrlVariable = 'KOKONOTSU_SERVER_URL';
const tokenVariable = 'KOKONOTSU_TOKEN';
const _defaultServerUrl = 'http://localhost:8080';

/// Configuration manquante ou invalide.
class ClientConfigException implements Exception {
  const ClientConfigException(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}

/// Adresse du serveur et token d'API, lus dans l'environnement.
class ClientConfig {
  const ClientConfig({required this.serverUrl, required this.token});

  factory ClientConfig.fromEnvironment(Map<String, String> environment) {
    final token = environment[tokenVariable];
    if (token == null || token.isEmpty) {
      throw const ClientConfigException(
        'La variable $tokenVariable est vide : '
        'créer un token d\'API avec POST /tokens et le mettre dedans.',
      );
    }

    var serverUrl = environment[serverUrlVariable];
    if (serverUrl == null || serverUrl.isEmpty) {
      serverUrl = _defaultServerUrl;
    }
    return ClientConfig(serverUrl: Uri.parse(serverUrl), token: token);
  }

  final Uri serverUrl;
  final String token;
}
