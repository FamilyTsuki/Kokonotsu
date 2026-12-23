import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:test/test.dart';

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

  test('renames a project', () async {
    Object? sentBody;
    final httpClient = MockClient((request) async {
      expect(request.method, 'PATCH');
      expect(request.url.path, '/projects/project-1');
      sentBody = jsonDecode(request.body);
      return http.Response(jsonEncode(projectJson('project-1', 'Neuf')), 200);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    final project = await client.renameProject('project-1', 'Neuf');

    expect(sentBody, {'name': 'Neuf'});
    expect(project.name, 'Neuf');
  });

  test('describes a project', () async {
    Object? sentBody;
    final httpClient = MockClient((request) async {
      expect(request.method, 'PATCH');
      expect(request.url.path, '/projects/project-1');
      sentBody = jsonDecode(request.body);
      return http.Response(jsonEncode(projectJson('project-1', 'Koko')), 200);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    await client.describeProject('project-1', 'Suivi');

    expect(sentBody, {'description': 'Suivi'});
  });

  test('creates a project with a description', () async {
    Object? sentBody;
    final httpClient = MockClient((request) async {
      sentBody = jsonDecode(request.body);
      return http.Response(jsonEncode(projectJson('project-1', 'Koko')), 201);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    await client.createProject('Koko', description: 'Suivi');

    expect(sentBody, {'name': 'Koko', 'description': 'Suivi'});
  });

  test('deletes a project', () async {
    String? deletedPath;
    final httpClient = MockClient((request) async {
      expect(request.method, 'DELETE');
      deletedPath = request.url.path;
      return http.Response('', 204);
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    await client.deleteProject('project-1');

    expect(deletedPath, '/projects/project-1');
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

  test('sends local changes and reads the changes of the server', () async {
    Map<String, Object?>? sentBody;
    final httpClient = MockClient((request) async {
      expect(request.url.path, '/sync');
      sentBody = jsonDecode(request.body) as Map<String, Object?>;
      return http.Response(
        jsonEncode({
          'change_number': 8,
          'projects': [projectJson('project-2', 'Autre')],
          'blocks': <Object?>[],
        }),
        200,
      );
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);
    final localProject = Project.fromJson(projectJson('project-1', 'Koko'));

    final response = await client.sync(
      SyncRequest(since: 3, projects: [localProject], blocks: []),
    );

    expect(sentBody?['since'], 3);
    expect(sentBody?['projects'], hasLength(1));
    expect(response.changeNumber, 8);
    expect(response.projects.single.name, 'Autre');
  });

  test('reads the notifications after a number', () async {
    Uri? requestedUrl;
    final httpClient = MockClient((request) async {
      requestedUrl = request.url;
      return http.Response(
        jsonEncode({
          'notifications': [
            {
              'number': 4,
              'title': 'Kokonotsu',
              'message': 'Rappel : CLI',
              'sent_at': '2026-12-14T09:00:00.000Z',
            },
          ],
          'last_number': 4,
        }),
        200,
      );
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    final feed = await client.listNotifications(afterNumber: 3);

    expect(requestedUrl?.path, '/notifications');
    expect(requestedUrl?.queryParameters['after'], '3');
    expect(feed.lastNumber, 4);
    expect(feed.notifications.single.message, 'Rappel : CLI');
    expect(feed.notifications.single.sentAt, DateTime.utc(2026, 12, 14, 9));
  });

  test('refuses a notification feed without last number', () {
    expect(
      () => NotificationFeed.fromJson({'notifications': <Object?>[]}),
      throwsFormatException,
    );
  });

  test('reads the published android release', () async {
    final httpClient = MockClient((request) async {
      expect(request.url.path, '/app/android');
      return http.Response(
        jsonEncode({
          'version': '0.2.0',
          'build_number': 2,
          'published_at': '2026-12-20T16:00:00.000Z',
          'size': 1024,
          'sha256': 'abcd',
        }),
        200,
      );
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    final release = await client.readAndroidRelease();

    expect(release!.versionName, '0.2.0');
    expect(release.buildNumber, 2);
    expect(release.size, 1024);
  });

  test('there is no android release before the first publication', () async {
    final httpClient = MockClient((request) async {
      return http.Response(
        jsonEncode({'error': 'No Android release yet.'}),
        404,
      );
    });
    final client = ApiClient(baseUrl: serverUrl, httpClient: httpClient);

    expect(await client.readAndroidRelease(), isNull);
  });

  test('gives the address of the apk', () {
    final client = ApiClient(
      baseUrl: Uri.parse('https://koko.example.org'),
      httpClient: MockClient((request) async {
        return http.Response('', 200);
      }),
    );

    expect(
      client.androidApkUrl(3).toString(),
      'https://koko.example.org/app/android/kokonotsu.apk?build=3',
    );
  });
}
