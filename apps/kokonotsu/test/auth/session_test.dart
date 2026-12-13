import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import '../support/memory_token_store.dart';

final serverUrl = Uri.parse('http://localhost:8080');

Session buildSession(MockClient httpClient, MemoryTokenStore tokenStore) {
  return Session(
    apiClient: ApiClient(baseUrl: serverUrl, httpClient: httpClient),
    tokenStore: tokenStore,
  );
}

Future<http.Response> acceptLogin(http.Request request) async {
  return http.Response(jsonEncode({'token': 'koko_abc'}), 201);
}

Future<http.Response> acceptLogout(http.Request request) async {
  return http.Response('', 204);
}

void main() {
  test('without a saved token the user is signed out', () async {
    final session = buildSession(MockClient(acceptLogin), MemoryTokenStore());

    await session.restore();

    expect(session.status, SessionStatus.signedOut);
  });

  test('a saved token signs the user in', () async {
    final session = buildSession(
      MockClient(acceptLogin),
      MemoryTokenStore(token: 'koko_saved'),
    );

    await session.restore();

    expect(session.status, SessionStatus.signedIn);
    expect(session.apiClient.token, 'koko_saved');
  });

  test('logging in saves the token', () async {
    final tokenStore = MemoryTokenStore();
    final session = buildSession(MockClient(acceptLogin), tokenStore);

    await session.login('secret');

    expect(session.status, SessionStatus.signedIn);
    expect(tokenStore.token, 'koko_abc');
  });

  test('logging out forgets the token', () async {
    final tokenStore = MemoryTokenStore(token: 'koko_saved');
    final session = buildSession(MockClient(acceptLogout), tokenStore);
    await session.restore();

    await session.logout();

    expect(session.status, SessionStatus.signedOut);
    expect(tokenStore.token, isNull);
    expect(session.apiClient.token, isNull);
  });
}
