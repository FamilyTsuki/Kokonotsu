import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/app_version.dart';

const _versionPrefix = 'version: ';

void main() {
  test('the app version matches pubspec.yaml', () {
    final lines = File('pubspec.yaml').readAsLinesSync();
    String? pubspecVersion;
    for (final line in lines) {
      if (line.startsWith(_versionPrefix)) {
        pubspecVersion = line.substring(_versionPrefix.length).trim();
      }
    }

    expect(pubspecVersion, '${appVersion.name}+${appVersion.buildNumber}');
  });

  test('the label shows the name and the build number', () {
    const version = AppVersion(name: '0.2.0', buildNumber: 4);

    expect(version.label, '0.2.0 (4)');
  });
}
