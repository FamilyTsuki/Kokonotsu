import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import '../support/memory_session_store.dart';

final serverUrl = Uri.parse('http://localhost:8080');

Session buildSession(MockClient httpClient, MemorySessionStore sessionStore) {
  return Session(
    apiClient: ApiClient(baseUrl: serverUrl, httpClient: httpClient),
    store: sessionStore,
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
    final session = buildSession(MockClient(acceptLogin), MemorySessionStore());

    await session.restore();

    expect(session.status, SessionStatus.signedOut);
  });

  test('a saved token signs the user in', () async {
    final session = buildSession(
      MockClient(acceptLogin),
      MemorySessionStore(token: 'koko_saved'),
    );

    await session.restore();

    expect(session.status, SessionStatus.signedIn);
    expect(session.apiClient.token, 'koko_saved');
  });

  test('logging in saves the token', () async {
    final sessionStore = MemorySessionStore();
    final session = buildSession(MockClient(acceptLogin), sessionStore);

    await session.login(serverAddress: 'koko.example.org/', password: 'secret');

    expect(session.status, SessionStatus.signedIn);
    expect(sessionStore.token, 'koko_abc');
    expect(sessionStore.serverAddress, 'https://koko.example.org');
    expect(session.serverAddress, 'https://koko.example.org');
  });

  test('logging in calls the server that was typed', () async {
    Uri? calledUrl;
    Future<http.Response> recordUrl(http.Request request) async {
      calledUrl = request.url;
      return acceptLogin(request);
    }

    final session = buildSession(MockClient(recordUrl), MemorySessionStore());

    await session.login(
      serverAddress: 'http://192.168.1.20:8080',
      password: 'secret',
    );

    expect(calledUrl.toString(), 'http://192.168.1.20:8080/auth/login');
  });

  test('a saved server address is used again', () async {
    final session = buildSession(
      MockClient(acceptLogin),
      MemorySessionStore(
        token: 'koko_saved',
        serverAddress: 'https://koko.example.org',
      ),
    );

    await session.restore();

    expect(session.serverAddress, 'https://koko.example.org');
  });

  test('logging out forgets the token', () async {
    final sessionStore = MemorySessionStore(token: 'koko_saved');
    final session = buildSession(MockClient(acceptLogout), sessionStore);
    await session.restore();

    await session.logout();

    expect(session.status, SessionStatus.signedOut);
    expect(sessionStore.token, isNull);
    expect(session.apiClient.token, isNull);
  });
}
