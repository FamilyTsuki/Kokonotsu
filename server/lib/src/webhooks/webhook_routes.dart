import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import '../progress/project_blocks.dart';
import '../progress/request_errors.dart';
import '../progress/request_fields.dart';
import 'webhook.dart';
import 'webhook_format.dart';
import 'webhook_repository.dart';

const _nameField = 'name';
const _projectIdField = 'project_id';
const _notifyField = 'notify';
const _formatField = 'format';
const _secretField = 'secret';
const _pathField = 'path';

/// Routes pour créer, lister et supprimer les webhooks.
class WebhookRoutes {
  WebhookRoutes({
    required this.repository,
    required this.projectBlocks,
    required this.generateId,
    required this.generateSecret,
    required this.now,
  });

  final WebhookRepository repository;
  final ProjectBlocks projectBlocks;
  final String Function() generateId;
  final String Function() generateSecret;
  final DateTime Function() now;

  void register(Router router) {
    router.get('/webhooks', _listWebhooks);
    router.post('/webhooks', _createWebhook);
    router.get('/webhooks/<id>', _readWebhook);
    router.delete('/webhooks/<id>', _deleteWebhook);
  }

  Future<Response> _listWebhooks(Request request) async {
    final webhooksJson = <Map<String, Object?>>[];
    for (final webhook in await repository.listActiveWebhooks()) {
      webhooksJson.add(_webhookJson(webhook));
    }
    return jsonResponse(HttpStatus.ok, webhooksJson);
  }

  Future<Response> _createWebhook(Request request) {
    Future<Response> handle() async {
      final body = await readRequestObject(request);
      final name = readRequiredText(body, _nameField);
      final projectId = readRequiredText(body, _projectIdField);
      final notify = readOptionalBool(body, _notifyField) ?? false;
      final format = _readFormat(body);
      await projectBlocks.requireProject(projectId);

      final webhook = Webhook(
        id: generateId(),
        name: name,
        projectId: projectId,
        secret: generateSecret(),
        notify: notify,
        createdAt: now(),
        format: format,
      );
      await repository.saveWebhook(webhook);

      final webhookJson = _webhookJson(webhook);
      webhookJson[_secretField] = webhook.secret;
      return createdResponse('/webhooks/${webhook.id}', webhookJson);
    }

    return respondWithErrors(handle);
  }

  Future<Response> _readWebhook(Request request, String id) {
    Future<Response> handle() async {
      final webhook = await _requireActiveWebhook(id);
      return jsonResponse(HttpStatus.ok, _webhookJson(webhook));
    }

    return respondWithErrors(handle);
  }

  Future<Response> _deleteWebhook(Request request, String id) {
    Future<Response> handle() async {
      final webhook = await _requireActiveWebhook(id);
      await repository.saveWebhook(webhook.delete(now()));
      return Response(HttpStatus.noContent);
    }

    return respondWithErrors(handle);
  }

  /// Format demandé, `plain` par défaut.
  WebhookFormat _readFormat(Map<String, Object?> body) {
    if (body[_formatField] == null) {
      return WebhookFormat.plain;
    }
    final format = WebhookFormat.fromName(readRequiredText(body, _formatField));
    if (format == null) {
      final names = <String>[];
      for (final knownFormat in WebhookFormat.values) {
        names.add(knownFormat.name);
      }
      throw InvalidRequestException(
        'Field "$_formatField" must be one of: ${names.join(', ')}.',
      );
    }
    return format;
  }

  Future<Webhook> _requireActiveWebhook(String id) async {
    final webhook = await repository.findWebhook(id);
    if (webhook == null || webhook.isDeleted) {
      throw ResourceNotFoundException('Webhook "$id" does not exist.');
    }
    return webhook;
  }

  /// Données publiques du webhook, avec l'adresse que le service doit appeler.
  Map<String, Object?> _webhookJson(Webhook webhook) {
    final webhookJson = webhook.toPublicJson();
    webhookJson[_pathField] = '/hooks/${webhook.id}';
    return webhookJson;
  }
}
