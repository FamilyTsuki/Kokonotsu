import 'dart:io';

import 'package:test/test.dart';

import 'auth_test_server.dart';

void main() {
  test('logging in with the right password returns a token', () async {
    final server = await AuthTestServer.start();

    final response = await server.send(
      'POST',
      '/auth/login',
      body: {'password': testPassword},
    );

    expect(response.statusCode, HttpStatus.created);
    final body = await readJson(response) as Map;
    expect(body['token'], startsWith('koko_'));
  });

  test('logging in with a wrong password fails', () async {
    final server = await AuthTestServer.start();

    final response = await server.send(
      'POST',
      '/auth/login',
      body: {'password': 'wrong'},
    );

    expect(response.statusCode, HttpStatus.unauthorized);
  });

  test('a protected route needs a token', () async {
    final server = await AuthTestServer.start();

    final response = await server.send('GET', protectedPath);

    expect(response.statusCode, HttpStatus.unauthorized);
  });

  test('a protected route accepts a session token', () async {
    final server = await AuthTestServer.start();
    final token = await server.login();

    final response = await server.send('GET', protectedPath, token: token);

    expect(response.statusCode, HttpStatus.ok);
  });

  test('a token no longer works after logging out', () async {
    final server = await AuthTestServer.start();
    final token = await server.login();

    final logoutResponse = await server.send(
      'POST',
      '/auth/logout',
      token: token,
    );
    final response = await server.send('GET', protectedPath, token: token);

    expect(logoutResponse.statusCode, HttpStatus.noContent);
    expect(response.statusCode, HttpStatus.unauthorized);
  });

  test('webhooks are reached without a token', () async {
    final server = await AuthTestServer.start();

    final response = await server.send('POST', hookPath);

    expect(response.statusCode, HttpStatus.ok);
  });

  test('anyone can download the app', () async {
    final server = await AuthTestServer.start();

    final response = await server.send('GET', appPath);

    expect(response.statusCode, HttpStatus.ok);
  });

  test('publishing the app needs a token', () async {
    final server = await AuthTestServer.start();

    final response = await server.send('PUT', appPath);

    expect(response.statusCode, HttpStatus.unauthorized);
  });
}
