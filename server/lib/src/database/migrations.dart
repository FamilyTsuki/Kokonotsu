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
  Migration(
    version: 2,
    sql: '''
      CREATE TABLE access_tokens (
        id text PRIMARY KEY,
        kind text NOT NULL,
        name text NOT NULL,
        secret_hash text NOT NULL UNIQUE,
        created_at timestamptz NOT NULL,
        revoked_at timestamptz
      )
    ''',
  ),
  Migration(
    version: 3,
    sql: '''
      CREATE TABLE blocks (
        id text PRIMARY KEY,
        project_id text NOT NULL REFERENCES projects (id),
        type text NOT NULL,
        position integer NOT NULL,
        schema_version integer NOT NULL,
        data jsonb NOT NULL,
        updated_at timestamptz NOT NULL,
        deleted_at timestamptz
      );
      CREATE INDEX blocks_project_id_index ON blocks (project_id);
    ''',
  ),
];
