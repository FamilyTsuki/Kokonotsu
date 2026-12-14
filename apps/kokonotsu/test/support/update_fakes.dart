import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu/updates/update_controller.dart';
import 'package:kokonotsu/updates/update_installer.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

const fakeApk = [0x50, 0x4b, 0x03, 0x04, 1, 2, 3];

class RecordingInstaller implements UpdateInstaller {
  final List<String> installedApks = [];
  bool refuses = false;

  @override
  Future<void> install(File apk) async {
    if (refuses) {
      throw PlatformException(code: 'install_failed', message: 'blocked');
    }
    installedApks.add(apk.path);
  }
}

/// Faux serveur : publie la version [buildNumber], ou rien si `null`.
MockClient buildServer({int? buildNumber, List<int> apk = fakeApk}) {
  Future<http.Response> handle(http.Request request) async {
    if (request.url.path == '/app/android/kokonotsu.apk') {
      return http.Response.bytes(apk, 200);
    }
    if (buildNumber == null) {
      return http.Response(
        jsonEncode({'error': 'No Android release yet.'}),
        404,
      );
    }
    return http.Response(
      jsonEncode({
        'version': '0.2.0',
        'build_number': buildNumber,
        'published_at': '2026-12-20T16:00:00.000Z',
        'size': fakeApk.length,
        'sha256': 'abcd',
      }),
      200,
    );
  }

  return MockClient(handle);
}

/// Contrôleur des mises à jour branché sur [server], avec la version 1
/// installée.
UpdateController buildUpdateController(
  MockClient server,
  RecordingInstaller installer,
  Directory directory,
) {
  Future<Directory> downloadDirectory() async {
    return directory;
  }

  return UpdateController(
    apiClient: ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: server,
    ),
    httpClient: server,
    installer: installer,
    downloadDirectory: downloadDirectory,
    installedBuildNumber: 1,
  );
}
