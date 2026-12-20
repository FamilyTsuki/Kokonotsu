import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/updates/update_controller.dart';

import '../support/update_fakes.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kokonotsu_update');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('is up to date when nothing is published', () async {
    final controller = buildUpdateController(
      buildServer(),
      RecordingInstaller(),
      directory,
    );

    await controller.check();

    expect(controller.status, UpdateStatus.upToDate);
    expect(controller.hasUpdate, isFalse);
  });

  test('is up to date when the published build is the installed one', () async {
    final controller = buildUpdateController(
      buildServer(buildNumber: 1),
      RecordingInstaller(),
      directory,
    );

    await controller.check();

    expect(controller.status, UpdateStatus.upToDate);
  });

  test('finds a newer build', () async {
    final controller = buildUpdateController(
      buildServer(buildNumber: 2),
      RecordingInstaller(),
      directory,
    );

    await controller.check();

    expect(controller.status, UpdateStatus.available);
    expect(controller.availableRelease!.versionName, '0.2.0');
  });

  test('downloads the apk then asks android to install it', () async {
    final installer = RecordingInstaller();
    final controller = buildUpdateController(
      buildServer(buildNumber: 2),
      installer,
      directory,
    );
    await controller.check();

    await controller.install();

    expect(controller.status, UpdateStatus.installing);
    expect(controller.downloadProgress, 1);
    final apk = File(installer.installedApks.single);
    expect(apk.readAsBytesSync(), fakeApk);
  });

  test('refuses an incomplete download', () async {
    final installer = RecordingInstaller();
    final controller = buildUpdateController(
      buildServer(buildNumber: 2, apk: [0x50, 0x4b]),
      installer,
      directory,
    );
    await controller.check();

    await controller.install();

    expect(controller.status, UpdateStatus.failed);
    expect(controller.problem, contains('incomplet'));
    expect(installer.installedApks, isEmpty);
  });

  test('explains when android refuses the installation', () async {
    final installer = RecordingInstaller()..refuses = true;
    final controller = buildUpdateController(
      buildServer(buildNumber: 2),
      installer,
      directory,
    );
    await controller.check();

    await controller.install();

    expect(controller.status, UpdateStatus.failed);
    expect(controller.problem, contains('blocked'));
  });
}
