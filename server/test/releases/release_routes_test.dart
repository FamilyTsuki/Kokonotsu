import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

const fakeApk = [0x50, 0x4b, 0x03, 0x04, 1, 2, 3];
final publishedAt = DateTime.utc(2026, 12, 20, 16);

Handler buildHandler(ReleaseStore store) {
  DateTime now() {
    return publishedAt;
  }

  final router = Router();
  ReleaseRoutes(store: store, now: now).register(router);
  return router.call;
}

Future<Response> publish(
  Handler handler, {
  String query = 'version=0.2.0&build=2',
  List<int> apk = fakeApk,
}) async {
  return await handler(
    Request('PUT', Uri.parse('http://localhost/app/android?$query'), body: apk),
  );
}

Future<Response> get(Handler handler, String path) async {
  return await handler(Request('GET', Uri.parse('http://localhost$path')));
}

void main() {
  test('there is no release at first', () async {
    final handler = buildHandler(InMemoryReleaseStore());

    expect((await get(handler, '/app/android')).statusCode, 404);
    expect((await get(handler, '/app/android/kokonotsu.apk')).statusCode, 404);
  });

  test('publishes an apk and describes it', () async {
    final handler = buildHandler(InMemoryReleaseStore());

    final response = await publish(handler);

    expect(response.statusCode, HttpStatus.created);
    final release = jsonDecode(
      await (await get(handler, '/app/android')).readAsString(),
    );
    expect(release, {
      'version': '0.2.0',
      'build_number': 2,
      'published_at': '2026-12-20T16:00:00.000Z',
      'size': 7,
      'sha256':
          'e8b35476d2bd55232509d060f0e3b56737376d1848289eea711e974396ef2311',
    });
  });

  test('downloads the published apk', () async {
    final handler = buildHandler(InMemoryReleaseStore());
    await publish(handler);

    final response = await get(handler, '/app/android/kokonotsu.apk');

    expect(response.statusCode, HttpStatus.ok);
    expect(
      response.headers[HttpHeaders.contentTypeHeader],
      'application/vnd.android.package-archive',
    );
    expect(
      response.headers['content-disposition'],
      'attachment; filename="kokonotsu-0.2.0.apk"',
    );
    expect(await response.read().expand((chunk) => chunk).toList(), fakeApk);
  });

  test('forbids caches to keep the apk', () async {
    final handler = buildHandler(InMemoryReleaseStore());
    await publish(handler);

    final response = await get(handler, '/app/android/kokonotsu.apk?build=2');

    expect(response.statusCode, HttpStatus.ok);
    expect(response.headers[HttpHeaders.cacheControlHeader], 'no-store');
  });

  test('refuses a build that is not newer', () async {
    final handler = buildHandler(InMemoryReleaseStore());
    await publish(handler);

    final response = await publish(handler, query: 'version=0.2.0&build=2');

    expect(response.statusCode, HttpStatus.conflict);
  });

  test('refuses a file that is not an apk', () async {
    final handler = buildHandler(InMemoryReleaseStore());

    final response = await publish(handler, apk: utf8.encode('hello'));

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('refuses a release without version or build', () async {
    final handler = buildHandler(InMemoryReleaseStore());

    expect((await publish(handler, query: 'build=2')).statusCode, 400);
    expect(
      (await publish(handler, query: 'version=1&build=0')).statusCode,
      400,
    );
  });
}
