import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'test_database.dart';

final createdAt = DateTime.utc(2026, 12, 14, 9);

Webhook buildWebhook(String id) {
  return Webhook(
    id: id,
    name: 'CI',
    projectId: 'project-1',
    secret: 'koko_secret',
    notify: true,
    createdAt: createdAt,
  );
}

void main() {
  final config = readTestDatabaseConfig();

  group('PostgresWebhookRepository', () {
    late Pool<void> pool;
    late PostgresWebhookRepository repository;

    setUp(() async {
      pool = openDatabasePool(config!);
      await runMigrations(pool, migrations);
      await pool.execute('DELETE FROM webhooks');
      repository = PostgresWebhookRepository(pool);
    });

    tearDown(() async {
      await pool.close();
    });

    test('saves and finds a webhook', () async {
      await repository.saveWebhook(buildWebhook('hook-1'));

      final webhook = await repository.findWebhook('hook-1');

      expect(webhook!.name, 'CI');
      expect(webhook.projectId, 'project-1');
      expect(webhook.secret, 'koko_secret');
      expect(webhook.notify, isTrue);
      expect(webhook.format, WebhookFormat.plain);
      expect(webhook.createdAt, createdAt);
      expect(webhook.isDeleted, isFalse);
    });

    test('a deleted webhook is no longer listed', () async {
      await repository.saveWebhook(buildWebhook('hook-1'));
      await repository.saveWebhook(buildWebhook('hook-2'));

      await repository.saveWebhook(
        buildWebhook('hook-1').delete(createdAt.add(const Duration(days: 1))),
      );

      final webhooks = await repository.listActiveWebhooks();
      expect(webhooks.single.id, 'hook-2');
      expect((await repository.findWebhook('hook-1'))!.isDeleted, isTrue);
    });

    test('keeps the format of a webhook', () async {
      final webhook = Webhook(
        id: 'hook-1',
        name: 'GitHub',
        projectId: 'project-1',
        secret: 'koko_secret',
        notify: false,
        createdAt: createdAt,
        format: WebhookFormat.github,
      );
      await repository.saveWebhook(webhook);

      final found = await repository.findWebhook('hook-1');

      expect(found!.format, WebhookFormat.github);
    });

    test('an unknown webhook is not found', () async {
      expect(await repository.findWebhook('unknown'), isNull);
    });
  }, skip: databaseSkipReason(config));
}
