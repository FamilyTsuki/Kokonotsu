import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../auth/constant_time.dart';
import '../progress/request_errors.dart';
import '../progress/request_fields.dart';
import 'hook_message.dart';
import 'hook_reader.dart';
import 'webhook.dart';

const webhookSecretHeader = 'x-webhook-secret';
const _jsonMimeType = 'application/json';
const _titleField = 'title';
const _textField = 'text';

/// Appels authentifiés par l'en-tête `X-Webhook-Secret`, avec un objet JSON
/// `{title, text}` ou un texte brut. Le titre par défaut est le nom du
/// webhook.
class PlainHookReader implements HookReader {
  const PlainHookReader();

  @override
  Future<HookMessage?> read(Request request, Webhook webhook) async {
    if (!_hasValidSecret(request, webhook)) {
      throw const InvalidHookSecretException(
        'Missing or wrong $webhookSecretHeader header.',
      );
    }
    if (request.mimeType != _jsonMimeType) {
      final text = (await request.readAsString()).trim();
      return HookMessage(title: webhook.name, text: text);
    }

    final body = await readRequestObject(request);
    var title = readOptionalText(body, _titleField);
    if (title.isEmpty) {
      title = webhook.name;
    }
    return HookMessage(title: title, text: readOptionalText(body, _textField));
  }

  bool _hasValidSecret(Request request, Webhook webhook) {
    final givenSecret = request.headers[webhookSecretHeader];
    if (givenSecret == null) {
      return false;
    }
    return constantTimeEquals(
      utf8.encode(givenSecret),
      utf8.encode(webhook.secret),
    );
  }
}
