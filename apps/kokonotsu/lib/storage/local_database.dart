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

/// Base SQLite de l'appareil.
@DriftDatabase(tables: [LocalProjects, LocalBlocks, SyncCursors])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion {
    return 1;
  }
}
