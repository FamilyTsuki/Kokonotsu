const _unauthorizedStatus = 401;

/// Erreur renvoyée par le serveur Kokonotsu.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  bool get isUnauthorized {
    return statusCode == _unauthorizedStatus;
  }

  @override
  String toString() {
    return message;
  }
}
