import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/storage/drift_local_store.dart';
import 'package:kokonotsu/storage/local_database.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

class _VersionTwo extends LocalDatabase {
  _VersionTwo(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(localProjects);
      await migrator.createTable(localBlocks);
      await migrator.createTable(syncCursors);
      await migrator.createTable(seenNotifications);
    },
  );
}

void main() {
  test(
    'SQLite conserve les données et les envois en attente de la version 2',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'kokonotsu_notes',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/local.sqlite');
      final before = _VersionTwo(NativeDatabase(file));
      final oldStore = DriftLocalStore(before);
      final date = DateTime.utc(2026, 12, 14);
      final project = Project(
        id: 'p',
        name: 'Ancien',
        createdAt: date,
        updatedAt: date,
      );
      final block = Block(
        id: 'b',
        projectId: 'p',
        type: 'tasks',
        position: 0,
        schemaVersion: 1,
        data: {'tasks': []},
        updatedAt: date,
      );
      await oldStore.saveProject(project, pending: true);
      await oldStore.saveBlock(block, pending: true);
      await oldStore.saveChangeNumber(42);
      await oldStore.saveSeenNotificationNumber(9);
      await before.close();

      final after = LocalDatabase(NativeDatabase(file));
      addTearDown(after.close);
      final store = DriftLocalStore(after);
      final pending = await store.listPendingChanges();
      expect(pending.projects.single.toJson(), project.toJson());
      expect(pending.blocks.single.toJson(), block.toJson());
      expect(await store.readSeenNotificationNumber(), 9);
      expect(await store.readChangeNumber(), 42);
      expect(await store.readNotesChangeNumber(), 0);
      expect(await store.listNotes(), isEmpty);
    },
  );
}
