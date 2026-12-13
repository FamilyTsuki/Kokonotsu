import 'dart:convert';

import 'package:shelf/shelf.dart';

const _jsonHeaders = {'content-type': 'application/json'};
const _errorField = 'error';

/// Réponse HTTP avec un corps JSON.
Response jsonResponse(int statusCode, Object? body) {
  return Response(statusCode, body: jsonEncode(body), headers: _jsonHeaders);
}

/// Réponse d'erreur au format `{"error": message}`.
Response errorResponse(int statusCode, String message) {
  return jsonResponse(statusCode, {_errorField: message});
}

/// Lit le corps de la requête comme un objet JSON, ou `null` s'il n'en est pas un.
Future<Map<String, Object?>?> readJsonObject(Request request) async {
  final body = await request.readAsString();
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, Object?>) {
      return decoded;
    }
    return null;
  } on FormatException {
    return null;
  }
}
