import 'dart:io';

import 'package:shelf/shelf.dart';

import '../json_http.dart';
import 'access_token.dart';
import 'access_token_repository.dart';
import 'token_secret.dart';

const _authorizationHeader = 'authorization';
const _bearerPrefix = 'Bearer ';
const _accessTokenContextKey = 'kokonotsu.access_token';
const _publicPaths = {'auth/login'};
const _publicPathPrefixes = ['hooks/'];
const _publicReadPathPrefixes = ['app/'];
const _readMethod = 'GET';

/// Middleware qui exige un token valide sur toutes les routes non publiques.
class AccessTokenGuard {
  AccessTokenGuard(this._repository);

  final AccessTokenRepository _repository;

  Handler call(Handler innerHandler) {
    Future<Response> handle(Request request) {
      return _handle(request, innerHandler);
    }

    return handle;
  }

  Future<Response> _handle(Request request, Handler innerHandler) async {
    if (_isPublic(request)) {
      return innerHandler(request);
    }

    final secret = _readBearerSecret(request);
    if (secret == null) {
      return errorResponse(HttpStatus.unauthorized, 'Missing bearer token.');
    }

    final secretHash = await hashTokenSecret(secret);
    final token = await _repository.findActiveTokenBySecretHash(secretHash);
    if (token == null) {
      return errorResponse(
        HttpStatus.unauthorized,
        'Invalid or revoked token.',
      );
    }

    final authenticatedRequest = request.change(
      context: {_accessTokenContextKey: token},
    );
    return innerHandler(authenticatedRequest);
  }

  /// Vrai pour la connexion, pour les webhooks, qui ont leur propre secret,
  /// et pour le téléchargement de l'app.
  bool _isPublic(Request request) {
    final path = request.url.path;
    if (_publicPaths.contains(path)) {
      return true;
    }
    if (_startsWithAny(path, _publicPathPrefixes)) {
      return true;
    }
    if (request.method != _readMethod) {
      return false;
    }
    return _startsWithAny(path, _publicReadPathPrefixes);
  }

  bool _startsWithAny(String path, List<String> prefixes) {
    for (final prefix in prefixes) {
      if (path.startsWith(prefix)) {
        return true;
      }
    }
    return false;
  }

  String? _readBearerSecret(Request request) {
    final header = request.headers[_authorizationHeader];
    if (header == null) {
      return null;
    }
    if (!header.startsWith(_bearerPrefix)) {
      return null;
    }
    return header.substring(_bearerPrefix.length);
  }
}

/// Token de la requête, posé par [AccessTokenGuard].
AccessToken currentAccessToken(Request request) {
  return request.context[_accessTokenContextKey] as AccessToken;
}
