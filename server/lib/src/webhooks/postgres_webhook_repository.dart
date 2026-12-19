import 'package:postgres/postgres.dart';

import 'webhook.dart';
import 'webhook_format.dart';
import 'webhook_repository.dart';

const _idColumn = 'id';
const _nameColumn = 'name';
const _projectIdColumn = 'project_id';
const _secretColumn = 'secret';
const _notifyColumn = 'notify';
const _formatColumn = 'format';
const _createdAtColumn = 'created_at';
const _deletedAtColumn = 'deleted_at';

const _selectColumns =
    'SELECT id, name, project_id, secret, notify, format, created_at, deleted_at '
    'FROM webhooks';
const _selectWebhookById = '$_selectColumns WHERE id = @id';
const _selectActiveWebhooks =
    '$_selectColumns WHERE deleted_at IS NULL ORDER BY created_at';
const _upsertWebhook = '''
  INSERT INTO webhooks
    (id, name, project_id, secret, notify, format, created_at, deleted_at)
  VALUES
    (@id, @name, @project_id, @secret, @notify, @format, @created_at, @deleted_at)
  ON CONFLICT (id) DO UPDATE SET deleted_at = EXCLUDED.deleted_at
''';

/// Webhooks gardés dans PostgreSQL.
class PostgresWebhookRepository implements WebhookRepository {
  PostgresWebhookRepository(this._pool);

  final Pool<void> _pool;

  @override
  Future<Webhook?> findWebhook(String id) async {
    final result = await _pool.execute(
      Sql.named(_selectWebhookById),
      parameters: {_idColumn: id},
    );
    if (result.isEmpty) {
      return null;
    }
    return _webhookFromRow(result.first);
  }

  @override
  Future<List<Webhook>> listActiveWebhooks() async {
    final result = await _pool.execute(_selectActiveWebhooks);
    final webhooks = <Webhook>[];
    for (final row in result) {
      webhooks.add(_webhookFromRow(row));
    }
    return webhooks;
  }

  @override
  Future<void> saveWebhook(Webhook webhook) async {
    await _pool.execute(
      Sql.named(_upsertWebhook),
      parameters: {
        _idColumn: webhook.id,
        _nameColumn: webhook.name,
        _projectIdColumn: webhook.projectId,
        _secretColumn: webhook.secret,
        _notifyColumn: webhook.notify,
        _formatColumn: webhook.format.name,
        _createdAtColumn: TypedValue(Type.timestampTz, webhook.createdAt),
        _deletedAtColumn: TypedValue(Type.timestampTz, webhook.deletedAt),
      },
    );
  }

  Webhook _webhookFromRow(ResultRow row) {
    final columns = row.toColumnMap();
    final deletedAt = columns[_deletedAtColumn] as DateTime?;
    return Webhook(
      id: columns[_idColumn] as String,
      name: columns[_nameColumn] as String,
      projectId: columns[_projectIdColumn] as String,
      secret: columns[_secretColumn] as String,
      notify: columns[_notifyColumn] as bool,
      format: _readFormat(columns[_formatColumn] as String),
      createdAt: (columns[_createdAtColumn] as DateTime).toUtc(),
      deletedAt: deletedAt?.toUtc(),
    );
  }

  WebhookFormat _readFormat(String name) {
    final format = WebhookFormat.fromName(name);
    if (format == null) {
      throw StateError('Unknown webhook format "$name" in the database.');
    }
    return format;
  }
}
