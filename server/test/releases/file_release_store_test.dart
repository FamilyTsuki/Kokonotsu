import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

final release = AndroidRelease(
  versionName: '0.2.0',
  buildNumber: 2,
  publishedAt: DateTime.utc(2026, 12, 20, 16),
  size: 4,
  sha256: 'abcd',
);

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kokonotsu_releases');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('has no release at first', () async {
    final store = FileReleaseStore(directory);

    expect(await store.readAndroidRelease(), isNull);
  });

  test('keeps the release and its apk', () async {
    final store = FileReleaseStore(Directory('${directory.path}/new'));

    await store.saveAndroidRelease(release, [80, 75, 3, 4]);

    final saved = await store.readAndroidRelease();
    expect(saved!.versionName, '0.2.0');
    expect(saved.buildNumber, 2);
    expect(saved.publishedAt, release.publishedAt);
    expect(await store.readAndroidApk().expand((chunk) => chunk).toList(), [
      80,
      75,
      3,
      4,
    ]);
  });

  test('a new release replaces the old one', () async {
    final store = FileReleaseStore(directory);
    await store.saveAndroidRelease(release, [1]);

    final newRelease = AndroidRelease(
      versionName: '0.3.0',
      buildNumber: 3,
      publishedAt: release.publishedAt,
      size: 1,
      sha256: 'ef',
    );
    await store.saveAndroidRelease(newRelease, [2]);

    expect((await store.readAndroidRelease())!.buildNumber, 3);
    expect(directory.listSync(), hasLength(2));
  });
}
