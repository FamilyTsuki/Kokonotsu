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
    if (_isPublic(request.url.path)) {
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

  /// Vrai pour la connexion et pour les webhooks, qui ont leur propre secret.
  bool _isPublic(String path) {
    if (_publicPaths.contains(path)) {
      return true;
    }
    for (final prefix in _publicPathPrefixes) {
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
