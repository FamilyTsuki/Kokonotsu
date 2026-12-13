import 'dart:io';

import 'package:test/test.dart';

import 'auth_test_server.dart';

void main() {
  test('creates an api token that gives access', () async {
    final server = await AuthTestServer.start();
    final sessionToken = await server.login();

    final createResponse = await server.send(
      'POST',
      '/tokens',
      body: {'name': 'claude'},
      token: sessionToken,
    );
    final created = await readJson(createResponse) as Map;
    final apiResponse = await server.send(
      'GET',
      '/tokens',
      token: created['token'] as String,
    );

    expect(createResponse.statusCode, HttpStatus.created);
    expect(created['name'], 'claude');
    expect(apiResponse.statusCode, HttpStatus.ok);
  });

  test('lists api tokens without their secret', () async {
    final server = await AuthTestServer.start();
    final sessionToken = await server.login();
    await server.send(
      'POST',
      '/tokens',
      body: {'name': 'claude'},
      token: sessionToken,
    );

    final response = await server.send('GET', '/tokens', token: sessionToken);

    final tokens = await readJson(response) as List;
    expect(tokens, hasLength(1));
    final token = tokens.first as Map;
    expect(token['name'], 'claude');
    expect(token.containsKey('token'), isFalse);
  });

  test('a revoked api token no longer gives access', () async {
    final server = await AuthTestServer.start();
    final sessionToken = await server.login();
    final createResponse = await server.send(
      'POST',
      '/tokens',
      body: {'name': 'claude'},
      token: sessionToken,
    );
    final created = await readJson(createResponse) as Map;

    final revokeResponse = await server.send(
      'DELETE',
      '/tokens/${created['id']}',
      token: sessionToken,
    );
    final apiResponse = await server.send(
      'GET',
      '/tokens',
      token: created['token'] as String,
    );

    expect(revokeResponse.statusCode, HttpStatus.noContent);
    expect(apiResponse.statusCode, HttpStatus.unauthorized);
  });

  test('a session token cannot be revoked as an api token', () async {
    final server = await AuthTestServer.start();
    final sessionToken = await server.login();

    final response = await server.send(
      'DELETE',
      '/tokens/token-1',
      token: sessionToken,
    );

    expect(response.statusCode, HttpStatus.notFound);
  });

  test('rejects an api token without a name', () async {
    final server = await AuthTestServer.start();
    final sessionToken = await server.login();

    final response = await server.send(
      'POST',
      '/tokens',
      body: {'name': ''},
      token: sessionToken,
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });
}
