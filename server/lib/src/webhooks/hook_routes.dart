import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../auth/constant_time.dart';
import '../json_http.dart';
import '../notifications/notification.dart';
import '../notifications/notifier.dart';
import '../progress/progress_json.dart';
import '../progress/project_blocks.dart';
import '../progress/request_errors.dart';
import '../progress/request_fields.dart';
import 'webhook.dart';
import 'webhook_repository.dart';

const webhookSecretHeader = 'x-webhook-secret';
const _jsonMimeType = 'application/json';
const _titleField = 'title';
const _textField = 'text';
const _journalType = JournalBlockType();

/// Adresse publique appelée par les autres services : chaque appel ajoute une
/// note au journal du projet du webhook.
class HookRoutes {
  HookRoutes({
    required this.repository,
    required this.projectBlocks,
    required this.notifier,
  });

  final WebhookRepository repository;
  final ProjectBlocks projectBlocks;
  final Notifier notifier;

  void register(Router router) {
    router.post('/hooks/<id>', _receive);
  }

  Future<Response> _receive(Request request, String id) {
    Future<Response> handle() async {
      final webhook = await repository.findWebhook(id);
      if (webhook == null || webhook.isDeleted) {
        throw ResourceNotFoundException('Webhook "$id" does not exist.');
      }
      if (!_hasValidSecret(request, webhook)) {
        return errorResponse(
          HttpStatus.unauthorized,
          'Missing or wrong $webhookSecretHeader header.',
        );
      }

      final message = await _readMessage(request, webhook);
      final entry = await _writeInJournal(webhook.projectId, message);
      if (webhook.notify) {
        await _notify(webhook.projectId, entry);
      }
      return createdResponse(
        '/projects/${webhook.projectId}/journal/${entry.id}',
        journalEntryJson(entry),
      );
    }

    return respondWithErrors(handle);
  }

  bool _hasValidSecret(Request request, Webhook webhook) {
    final givenSecret = request.headers[webhookSecretHeader];
    if (givenSecret == null) {
      return false;
    }
    return constantTimeEquals(
      utf8.encode(givenSecret),
      utf8.encode(webhook.secret),
    );
  }

  /// Titre et texte de la note : un objet JSON `{title, text}`, ou le corps
  /// brut comme texte. Le titre par défaut est le nom du webhook.
  Future<_HookMessage> _readMessage(Request request, Webhook webhook) async {
    if (request.mimeType != _jsonMimeType) {
      final text = (await request.readAsString()).trim();
      return _HookMessage(title: webhook.name, text: text);
    }

    final body = await readRequestObject(request);
    var title = readOptionalText(body, _titleField);
    if (title.isEmpty) {
      title = webhook.name;
    }
    return _HookMessage(title: title, text: readOptionalText(body, _textField));
  }

  Future<JournalEntry> _writeInJournal(
    String projectId,
    _HookMessage message,
  ) async {
    final block = await projectBlocks.findOrAddBlock(projectId, _journalType);
    final updatedJournal = Journal.fromData(block.data).withNewEntry(
      title: message.title,
      text: message.text,
      writtenAt: projectBlocks.now(),
    );
    await projectBlocks.saveData(block, updatedJournal.toData());
    return updatedJournal.entries.last;
  }

  Future<void> _notify(String projectId, JournalEntry entry) async {
    final project = await projectBlocks.requireProject(projectId);
    final report = await notifier.send(
      Notification(title: project.name, message: entry.title),
    );
    for (final failure in report.failures) {
      stderr.writeln('Webhook notification failed: $failure');
    }
  }
}

class _HookMessage {
  const _HookMessage({required this.title, required this.text});

  final String title;
  final String text;
}
