import 'package:shelf/shelf.dart';

import 'hook_message.dart';
import 'webhook.dart';

/// Appel refusé parce que son secret ou sa signature est faux.
class InvalidHookSecretException implements Exception {
  const InvalidHookSecretException(this.message);

  final String message;
}

/// Vérifie un appel de webhook et en tire la note à écrire.
abstract interface class HookReader {
  /// La note à écrire, ou `null` si l'appel est valide mais n'apporte rien
  /// au journal. Lance [InvalidHookSecretException] si l'appel n'est pas
  /// authentifié.
  Future<HookMessage?> read(Request request, Webhook webhook);
}
