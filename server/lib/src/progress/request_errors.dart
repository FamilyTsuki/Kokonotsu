import 'dart:io';

import 'package:shelf/shelf.dart';

import '../json_http.dart';

/// Requête mal formée : répond 400 avec [message].
class InvalidRequestException implements Exception {
  const InvalidRequestException(this.message);

  final String message;
}

/// Ressource introuvable : répond 404 avec [message].
class ResourceNotFoundException implements Exception {
  const ResourceNotFoundException(this.message);

  final String message;
}

/// Lance [handle] et transforme ses erreurs de requête en réponses HTTP.
Future<Response> respondWithErrors(Future<Response> Function() handle) async {
  try {
    return await handle();
  } on InvalidRequestException catch (error) {
    return errorResponse(HttpStatus.badRequest, error.message);
  } on ResourceNotFoundException catch (error) {
    return errorResponse(HttpStatus.notFound, error.message);
  }
}

/// Corps de la requête, qui doit être un objet JSON.
Future<Map<String, Object?>> readRequestObject(Request request) async {
  final body = await readJsonObject(request);
  if (body == null) {
    throw const InvalidRequestException('Request body must be a JSON object.');
  }
  return body;
}

/// Réponse 201 pour une ressource créée, avec son adresse dans `Location`.
Response createdResponse(String location, Object? body) {
  final response = jsonResponse(HttpStatus.created, body);
  return response.change(headers: {HttpHeaders.locationHeader: location});
}
