import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/storage/drift_local_store.dart';
import 'package:kokonotsu/storage/local_database.dart';

const firstSchemaVersion = 1;
const savedChangeNumber = 7;

/// Base telle que l'écrivait la première version de l'app.
class FirstVersionDatabase extends GeneratedDatabase {
  FirstVersionDatabase(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables {
    return const [];
  }

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities {
    return const [];
  }

  @override
  int get schemaVersion {
    return firstSchemaVersion;
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(onCreate: _createFirstSchema);
  }

  Future<void> _createFirstSchema(Migrator migrator) async {
    await customStatement(
      'CREATE TABLE sync_cursors (id INTEGER NOT NULL PRIMARY KEY, '
      'change_number INTEGER NOT NULL)',
    );
    await customStatement(
      'INSERT INTO sync_cursors VALUES (0, $savedChangeNumber)',
    );
  }
}

Future<File> writeFirstVersionFile() async {
  final directory = await Directory.systemTemp.createTemp('kokonotsu_test');
  Future<void> deleteDirectory() async {
    await directory.delete(recursive: true);
  }

  addTearDown(deleteDirectory);
  final file = File('${directory.path}/kokonotsu.sqlite');
  final firstVersion = FirstVersionDatabase(NativeDatabase(file));
  await firstVersion.customSelect('SELECT 1').get();
  await firstVersion.close();
  return file;
}

void main() {
  test(
    'a database of the first version gains the seen notifications',
    () async {
      final file = await writeFirstVersionFile();
      final database = LocalDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final store = DriftLocalStore(database);

      expect(await store.readChangeNumber(), savedChangeNumber);
      expect(await store.readSeenNotificationNumber(), isNull);
      await store.saveSeenNotificationNumber(2);
      expect(await store.readSeenNotificationNumber(), 2);
    },
  );
}
