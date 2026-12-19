import 'webhook.dart';

/// Stockage des webhooks.
abstract class WebhookRepository {
  Future<Webhook?> findWebhook(String id);

  /// Webhooks non supprimés, du plus ancien au plus récent.
  Future<List<Webhook>> listActiveWebhooks();

  Future<void> saveWebhook(Webhook webhook);
}
