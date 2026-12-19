import 'webhook_format.dart';

const _idField = 'id';
const _nameField = 'name';
const _projectIdField = 'project_id';
const _notifyField = 'notify';
const _formatField = 'format';
const _createdAtField = 'created_at';

/// Adresse qu'un service extérieur appelle pour écrire dans le journal d'un
/// projet. Le secret est gardé tel quel : certains services signent leurs
/// appels avec lui.
class Webhook {
  const Webhook({
    required this.id,
    required this.name,
    required this.projectId,
    required this.secret,
    required this.notify,
    required this.createdAt,
    this.format = WebhookFormat.plain,
    this.deletedAt,
  });

  final String id;
  final String name;
  final String projectId;
  final String secret;

  /// Envoie aussi une notification à chaque appel.
  final bool notify;
  final WebhookFormat format;
  final DateTime createdAt;
  final DateTime? deletedAt;

  bool get isDeleted {
    return deletedAt != null;
  }

  Webhook delete(DateTime deletedAt) {
    return Webhook(
      id: id,
      name: name,
      projectId: projectId,
      secret: secret,
      notify: notify,
      createdAt: createdAt,
      format: format,
      deletedAt: deletedAt,
    );
  }

  /// Données affichables, sans le secret.
  Map<String, Object?> toPublicJson() {
    return {
      _idField: id,
      _nameField: name,
      _projectIdField: projectId,
      _notifyField: notify,
      _formatField: format.name,
      _createdAtField: createdAt.toUtc().toIso8601String(),
    };
  }
}
