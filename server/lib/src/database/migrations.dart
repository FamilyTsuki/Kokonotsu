import 'migration.dart';

/// Toutes les migrations du schéma, dans l'ordre.
const migrations = [
  Migration(
    version: 1,
    sql: '''
      CREATE TABLE projects (
        id text PRIMARY KEY,
        name text NOT NULL,
        created_at timestamptz NOT NULL,
        updated_at timestamptz NOT NULL,
        deleted_at timestamptz
      )
    ''',
  ),
];
