import 'package:drift/drift.dart';

part 'local_database.g.dart';

/// Projets tels que l'app les connaît, en JSON.
class LocalProjects extends Table {
  TextColumn get id => text()();
  TextColumn get content => text()();
  BoolColumn get pending => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Blocs tels que l'app les connaît, en JSON.
class LocalBlocks extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get content => text()();
  BoolColumn get pending => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalNotes extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().nullable()();
  TextColumn get content => text()();
  BoolColumn get pending => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Dernier numéro reçu pour les projets et blocs, puis pour les notes.
class SyncCursors extends Table {
  IntColumn get id => integer()();
  IntColumn get changeNumber => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Numéro de la dernière notification du serveur déjà affichée, sur une
/// seule ligne.
class SeenNotifications extends Table {
  IntColumn get id => integer()();
  IntColumn get lastNumber => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

const _notesSchemaVersion = 3;
const _seenNotificationsSchemaVersion = 2;

/// Base SQLite de l'appareil.
@DriftDatabase(
  tables: [
    LocalProjects,
    LocalBlocks,
    SyncCursors,
    SeenNotifications,
    LocalNotes,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion {
    return _notesSchemaVersion;
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(onUpgrade: _upgrade);
  }

  Future<void> _upgrade(Migrator migrator, int from, int to) async {
    if (from < _seenNotificationsSchemaVersion) {
      await migrator.createTable(seenNotifications);
    }
    if (from < _notesSchemaVersion) {
      await migrator.createTable(localNotes);
    }
  }
}
