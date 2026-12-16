import 'dart:convert';

import 'package:test/test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

final serverUrl = Uri.parse('http://localhost:8080');

Map<String, Object?> projectJson(String id, String name) {
  return {
    'id': id,
    'name': name,
    'created_at': '2026-12-13T10:00:00.000Z',
    'updated_at': '2026-12-13T10:00:00.000Z',
    'deleted_at': null,
  };
}

String messageOf(ApiException error) {
  return error.message;
}

bool isUnauthorizedOf(ApiException error) {
  return error.isUnauthorized;
}

void main() {
  test('logging in returns the token from the server', () async {
    final httpClient = MockClient((request) async {
      expect(request.url.path, '/auth/login');
      expect(jsonDecode(request.body), {'password': 'secret'});
      return http.Response(jsonEncode({'token': 'koko_abc'}), 201);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    expect(await client.login('secret'), 'koko_abc');
  });

  test('sends the token with every request', () async {
    String? sentAuthorization;
    final httpClient = MockClient((request) async {
      sentAuthorization = request.headers['authorization'];
      return http.Response(jsonEncode([projectJson('1', 'Kokonotsu')]), 200);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);
    client.token = 'koko_abc';

    final projects = await client.listProjects();

    expect(sentAuthorization, 'Bearer koko_abc');
    expect(projects.single.name, 'Kokonotsu');
  });

  test('turns an error response into an api exception', () async {
    final httpClient = MockClient((request) async {
      return http.Response(jsonEncode({'error': 'Wrong password.'}), 401);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    await expectLater(
      client.login('nope'),
      throwsA(
        isA<ApiException>()
            .having(messageOf, 'message', 'Wrong password.')
            .having(isUnauthorizedOf, 'isUnauthorized', true),
      ),
    );
  });

  test('sends a notification and returns the channels used', () async {
    final httpClient = MockClient((request) async {
      expect(request.url.path, '/notifications');
      expect(jsonDecode(request.body), {'message': 'Salut', 'title': 'IA'});
      return http.Response(
        jsonEncode({
          'sent': ['ntfy', 'discord'],
        }),
        200,
      );
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    final sent = await client.sendNotification(message: 'Salut', title: 'IA');

    expect(sent, ['ntfy', 'discord']);
  });

  test('deletes a block', () async {
    String? deletedPath;
    final httpClient = MockClient((request) async {
      expect(request.method, 'DELETE');
      deletedPath = request.url.path;
      return http.Response('', 204);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    await client.deleteBlock('block-1');

    expect(deletedPath, '/blocks/block-1');
  });
}
