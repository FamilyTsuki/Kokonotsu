import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/storage/drift_local_store.dart';
import 'package:kokonotsu/storage/local_database.dart';

const firstSchemaVersion = 1;

/// Prépare une base comme l'écrivait la première version de l'app.
/// [rawDatabase] est la base `sqlite3` que drift donne avant de l'ouvrir.
void createFirstSchema(dynamic rawDatabase) {
  rawDatabase.execute(
    'CREATE TABLE sync_cursors (id INTEGER NOT NULL PRIMARY KEY, '
    'change_number INTEGER NOT NULL)',
  );
  rawDatabase.execute('INSERT INTO sync_cursors VALUES (0, 7)');
  rawDatabase.userVersion = firstSchemaVersion;
}

void main() {
  test(
    'a database of the first version gains the seen notifications',
    () async {
      final database = LocalDatabase(
        NativeDatabase.memory(setup: createFirstSchema),
      );
      addTearDown(database.close);
      final store = DriftLocalStore(database);

      expect(await store.readChangeNumber(), 7);
      expect(await store.readSeenNotificationNumber(), isNull);
      await store.saveSeenNotificationNumber(2);
      expect(await store.readSeenNotificationNumber(), 2);
    },
  );
}
