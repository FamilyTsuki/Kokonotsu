import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import 'access_token.dart';
import 'access_token_repository.dart';
import 'token_issuer.dart';

const _nameField = 'name';
const _tokenField = 'token';

/// Routes de gestion des tokens d'API.
class TokenRoutes {
  TokenRoutes({
    required this.tokenIssuer,
    required this.repository,
    required this.now,
  });

  final TokenIssuer tokenIssuer;
  final AccessTokenRepository repository;
  final DateTime Function() now;

  void register(Router router) {
    router.get('/tokens', _listTokens);
    router.post('/tokens', _createToken);
    router.delete('/tokens/<id>', _revokeToken);
  }

  Future<Response> _listTokens(Request request) async {
    final tokensJson = <Map<String, Object?>>[];
    for (final token in await repository.listActiveTokens(
      AccessTokenKind.api,
    )) {
      tokensJson.add(token.toPublicJson());
    }
    return jsonResponse(HttpStatus.ok, tokensJson);
  }

  Future<Response> _createToken(Request request) async {
    final body = await readJsonObject(request);
    if (body == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Request body must be a JSON object.',
      );
    }

    final name = body[_nameField];
    if (name is! String || name.trim().isEmpty) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_nameField" must be a non-empty string.',
      );
    }

    final issued = await tokenIssuer.issue(AccessTokenKind.api, name.trim());
    final tokenJson = issued.token.toPublicJson();
    tokenJson[_tokenField] = issued.secret;
    return jsonResponse(HttpStatus.created, tokenJson);
  }

  Future<Response> _revokeToken(Request request, String id) async {
    final token = await _findActiveApiToken(id);
    if (token == null) {
      return errorResponse(
        HttpStatus.notFound,
        'API token "$id" does not exist.',
      );
    }
    await repository.saveToken(token.revoke(now()));
    return Response(HttpStatus.noContent);
  }

  Future<AccessToken?> _findActiveApiToken(String id) async {
    final token = await repository.findToken(id);
    if (token == null) {
      return null;
    }
    if (token.kind != AccessTokenKind.api) {
      return null;
    }
    if (token.isRevoked) {
      return null;
    }
    return token;
  }
}
