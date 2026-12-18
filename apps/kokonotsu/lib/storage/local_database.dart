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

/// Dernier numéro de changement reçu du serveur, sur une seule ligne.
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

const _firstSchemaVersion = 1;
const _seenNotificationsSchemaVersion = 2;

/// Base SQLite de l'appareil.
@DriftDatabase(
  tables: [LocalProjects, LocalBlocks, SyncCursors, SeenNotifications],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion {
    return _seenNotificationsSchemaVersion;
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(onUpgrade: _upgrade);
  }

  Future<void> _upgrade(Migrator migrator, int from, int to) async {
    if (from == _firstSchemaVersion) {
      await migrator.createTable(seenNotifications);
    }
  }
}
