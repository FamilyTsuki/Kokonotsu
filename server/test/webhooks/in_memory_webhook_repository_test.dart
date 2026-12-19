import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

final createdAt = DateTime.utc(2026, 12, 14, 9);

Webhook buildWebhook(String id) {
  return Webhook(
    id: id,
    name: 'CI',
    projectId: 'project-1',
    secret: 'koko_secret',
    notify: false,
    createdAt: createdAt,
  );
}

void main() {
  test('lists only the webhooks that are not deleted', () async {
    final repository = InMemoryWebhookRepository();
    await repository.saveWebhook(buildWebhook('hook-1'));
    await repository.saveWebhook(buildWebhook('hook-2').delete(createdAt));

    final webhooks = await repository.listActiveWebhooks();

    expect(webhooks.single.id, 'hook-1');
  });

  test('public data does not show the secret', () {
    final json = buildWebhook('hook-1').toPublicJson();

    expect(json, {
      'id': 'hook-1',
      'name': 'CI',
      'project_id': 'project-1',
      'notify': false,
      'format': 'plain',
      'created_at': '2026-12-14T09:00:00.000Z',
    });
  });

  test('finds a format by its name', () {
    expect(WebhookFormat.fromName('github'), WebhookFormat.github);
    expect(WebhookFormat.fromName('gitlab'), isNull);
  });
}
