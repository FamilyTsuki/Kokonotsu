import 'dart:convert';
import 'dart:typed_data';

import 'package:shelf/shelf.dart';

import '../progress/request_errors.dart';
import 'github_events.dart';
import 'github_signature.dart';
import 'hook_message.dart';
import 'hook_reader.dart';
import 'webhook.dart';

/// Appels envoyés par GitHub, signés avec le secret du webhook.
class GithubHookReader implements HookReader {
  const GithubHookReader();

  @override
  Future<HookMessage?> read(Request request, Webhook webhook) async {
    final body = await _readBytes(request);
    final hasValidSignature = await hasValidGithubSignature(
      body: body,
      signature: request.headers[githubSignatureHeader],
      secret: webhook.secret,
    );
    if (!hasValidSignature) {
      throw const InvalidHookSecretException(
        'Missing or wrong $githubSignatureHeader header.',
      );
    }
    return githubEventMessage(
      request.headers[githubEventHeader],
      _decodePayload(body),
    );
  }

  Future<Uint8List> _readBytes(Request request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  Map<String, Object?> _decodePayload(List<int> body) {
    try {
      final payload = jsonDecode(utf8.decode(body));
      if (payload is Map<String, Object?>) {
        return payload;
      }
    } on FormatException {
      throw const InvalidRequestException(
        'GitHub payload must be JSON: set the content type to application/json.',
      );
    }
    throw const InvalidRequestException(
      'GitHub payload must be a JSON object.',
    );
  }
}
