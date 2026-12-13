import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import 'access_token.dart';
import 'access_token_guard.dart';
import 'access_token_repository.dart';
import 'password_check.dart';
import 'token_issuer.dart';

const _passwordField = 'password';
const _tokenField = 'token';
const _sessionName = 'app session';

/// Routes de connexion et de déconnexion.
class AuthRoutes {
  AuthRoutes({
    required this.passwordCheck,
    required this.tokenIssuer,
    required this.repository,
    required this.now,
  });

  final PasswordCheck passwordCheck;
  final TokenIssuer tokenIssuer;
  final AccessTokenRepository repository;
  final DateTime Function() now;

  void register(Router router) {
    router.post('/auth/login', _login);
    router.post('/auth/logout', _logout);
  }

  Future<Response> _login(Request request) async {
    final body = await readJsonObject(request);
    if (body == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Request body must be a JSON object.',
      );
    }

    final password = body[_passwordField];
    if (password is! String) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_passwordField" must be a string.',
      );
    }

    final passwordMatches = await passwordCheck.matches(password);
    if (!passwordMatches) {
      return errorResponse(HttpStatus.unauthorized, 'Wrong password.');
    }

    final issued = await tokenIssuer.issue(
      AccessTokenKind.session,
      _sessionName,
    );
    return jsonResponse(HttpStatus.created, {_tokenField: issued.secret});
  }

  Future<Response> _logout(Request request) async {
    final token = currentAccessToken(request);
    await repository.saveToken(token.revoke(now()));
    return Response(HttpStatus.noContent);
  }
}
