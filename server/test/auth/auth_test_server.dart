import 'dart:convert';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'fast_password_algorithm.dart';

const testPassword = 'correct horse';
const baseUrl = 'http://localhost';
const protectedPath = '/protected';
const hookPath = '/hooks/hook-1';
const appPath = '/app/android';

Response respondOk(Request request) {
  return Response.ok('');
}

/// Serveur de test avec les routes d'authentification, protégé par le guard.
class AuthTestServer {
  AuthTestServer._(this.handler, this.repository);

  static Future<AuthTestServer> start() async {
    final repository = InMemoryAccessTokenRepository();
    var nextIdNumber = 0;

    String generateTestId() {
      nextIdNumber += 1;
      return 'token-$nextIdNumber';
    }

    DateTime fixedNow() {
      return DateTime.utc(2026, 12, 13);
    }

    final issuer = TokenIssuer(
      repository: repository,
      generateId: generateTestId,
      now: fixedNow,
    );
    final passwordCheck = await PasswordCheck.fromPassword(
      testPassword,
      algorithm: fastPasswordAlgorithm,
    );

    final router = Router();
    router.get(protectedPath, respondOk);
    router.post(hookPath, respondOk);
    router.get(appPath, respondOk);
    router.put(appPath, respondOk);
    AuthRoutes(
      passwordCheck: passwordCheck,
      tokenIssuer: issuer,
      repository: repository,
      now: fixedNow,
    ).register(router);
    TokenRoutes(
      tokenIssuer: issuer,
      repository: repository,
      now: fixedNow,
    ).register(router);

    final handler = const Pipeline()
        .addMiddleware(AccessTokenGuard(repository).call)
        .addHandler(router.call);
    return AuthTestServer._(handler, repository);
  }

  final Handler handler;
  final InMemoryAccessTokenRepository repository;

  Future<Response> send(
    String method,
    String path, {
    Object? body,
    String? token,
  }) async {
    String? encodedBody;
    if (body != null) {
      encodedBody = jsonEncode(body);
    }
    final headers = <String, String>{};
    if (token != null) {
      headers['authorization'] = 'Bearer $token';
    }
    final request = Request(
      method,
      Uri.parse('$baseUrl$path'),
      body: encodedBody,
      headers: headers,
    );
    return handler(request);
  }

  Future<String> login() async {
    final response = await send(
      'POST',
      '/auth/login',
      body: {'password': testPassword},
    );
    final body = jsonDecode(await response.readAsString()) as Map;
    return body['token'] as String;
  }
}

Future<Object?> readJson(Response response) async {
  return jsonDecode(await response.readAsString());
}
