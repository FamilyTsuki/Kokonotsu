/// Façon dont un webhook vérifie et lit les appels qu'il reçoit.
enum WebhookFormat {
  /// Objet JSON `{title, text}` ou texte brut, avec l'en-tête
  /// `X-Webhook-Secret`.
  plain,

  /// Événements GitHub, signés avec l'en-tête `X-Hub-Signature-256`.
  github;

  /// Format nommé [name], ou `null` s'il n'existe pas.
  static WebhookFormat? fromName(String name) {
    for (final format in values) {
      if (format.name == name) {
        return format;
      }
    }
    return null;
  }
}
