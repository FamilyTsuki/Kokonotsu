import 'webhook.dart';
import 'webhook_repository.dart';

/// Webhooks gardés en mémoire, pour les tests.
class InMemoryWebhookRepository implements WebhookRepository {
  final Map<String, Webhook> _webhooksById = {};

  @override
  Future<Webhook?> findWebhook(String id) async {
    return _webhooksById[id];
  }

  @override
  Future<List<Webhook>> listActiveWebhooks() async {
    final activeWebhooks = <Webhook>[];
    for (final webhook in _webhooksById.values) {
      if (!webhook.isDeleted) {
        activeWebhooks.add(webhook);
      }
    }
    return activeWebhooks;
  }

  @override
  Future<void> saveWebhook(Webhook webhook) async {
    _webhooksById[webhook.id] = webhook;
  }
}
