import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/storage/local_changes.dart';
import 'package:kokonotsu/sync/syncer.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'memory_session_store.dart';
import 'test_app.dart';
import 'test_store.dart';

Future<Uri> startSyncServer() async {
  final process = await Process.start('dart', [
    'test/sync/test_server.dart',
  ], workingDirectory: '../../server');
  final errors = process.stderr.transform(utf8.decoder).join();
  addTearDown(() async {
    await process.stdin.close();
    final code = await process.exitCode;
    expect(code, 0, reason: await errors);
  });
  final address = await process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .first;
  return Uri.parse(address);
}

class SyncDevice {
  SyncDevice(Uri address) {
    final client = http.Client();
    addTearDown(client.close);
    api = ApiClient(baseUrl: address, httpClient: client);
    syncer = Syncer(
      store: store,
      session: Session(apiClient: api, store: MemorySessionStore()),
    );
  }

  final store = openTestStore();
  late final ApiClient api;
  late final Syncer syncer;
  late final changes = LocalChanges(
    store: store,
    registry: buildRegistry(),
    generateId: generateUuidV4,
    now: DateTime.now,
  );

  Future<void> sync() async {
    await syncer.sync();
    expect(syncer.problem, isNull);
  }
}
