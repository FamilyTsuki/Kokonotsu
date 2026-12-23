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
  Migration(
    version: 4,
    sql: '''
      CREATE TABLE sent_reminders (
        block_id text NOT NULL,
        task_id text NOT NULL,
        due_date text NOT NULL,
        kind text NOT NULL,
        sent_at timestamptz NOT NULL,
        PRIMARY KEY (block_id, task_id, due_date, kind)
      )
    ''',
  ),
  Migration(
    version: 5,
    sql: '''
      CREATE SEQUENCE change_numbers;

      ALTER TABLE projects ADD COLUMN name_updated_at timestamptz;
      UPDATE projects SET name_updated_at = updated_at;
      ALTER TABLE projects ALTER COLUMN name_updated_at SET NOT NULL;
      ALTER TABLE projects
        ADD COLUMN change_number bigint NOT NULL DEFAULT nextval('change_numbers');
      CREATE INDEX projects_change_number_index ON projects (change_number);

      ALTER TABLE blocks ADD COLUMN position_updated_at timestamptz;
      ALTER TABLE blocks ADD COLUMN data_updated_at timestamptz;
      UPDATE blocks SET position_updated_at = updated_at, data_updated_at = updated_at;
      ALTER TABLE blocks ALTER COLUMN position_updated_at SET NOT NULL;
      ALTER TABLE blocks ALTER COLUMN data_updated_at SET NOT NULL;
      ALTER TABLE blocks
        ADD COLUMN change_number bigint NOT NULL DEFAULT nextval('change_numbers');
      CREATE INDEX blocks_change_number_index ON blocks (change_number);
    ''',
  ),
  Migration(
    version: 6,
    sql: '''
      CREATE TABLE notifications (
        number bigserial PRIMARY KEY,
        title text NOT NULL,
        message text NOT NULL,
        sent_at timestamptz NOT NULL
      )
    ''',
  ),
  Migration(
    version: 7,
    sql: '''
      CREATE TABLE webhooks (
        id text PRIMARY KEY,
        name text NOT NULL,
        project_id text NOT NULL,
        secret text NOT NULL,
        notify boolean NOT NULL,
        created_at timestamptz NOT NULL,
        deleted_at timestamptz
      )
    ''',
  ),
  Migration(
    version: 8,
    sql: "ALTER TABLE webhooks ADD COLUMN format text NOT NULL DEFAULT 'plain'",
  ),
  Migration(
    version: 9,
    sql: '''
      CREATE TABLE notes (
        id uuid PRIMARY KEY,
        content jsonb NOT NULL,
        change_number bigint NOT NULL DEFAULT nextval('change_numbers')
      );
      CREATE INDEX notes_change_number_index ON notes (change_number);
      CREATE INDEX notes_project_index ON notes ((content->>'project_id'));
    ''',
  ),
  Migration(
    version: 10,
    sql: '''
      ALTER TABLE projects ADD COLUMN description text NOT NULL DEFAULT '';
      ALTER TABLE projects ADD COLUMN description_updated_at timestamptz;
      UPDATE projects SET description_updated_at = created_at;
      ALTER TABLE projects ALTER COLUMN description_updated_at SET NOT NULL;
    ''',
  ),
];
