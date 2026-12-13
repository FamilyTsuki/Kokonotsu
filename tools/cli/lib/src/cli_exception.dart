/// Erreur à afficher telle quelle à l'utilisateur de la CLI.
class CliException implements Exception {
  const CliException(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}
