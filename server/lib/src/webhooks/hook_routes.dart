import 'dart:io';

import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../block_types/journal/journal_entry_json.dart';
import '../json_http.dart';
import '../notifications/notification.dart';
import '../notifications/notifier.dart';
import '../progress/project_blocks.dart';
import '../progress/request_errors.dart';
import 'github_hook_reader.dart';
import 'hook_message.dart';
import 'hook_reader.dart';
import 'plain_hook_reader.dart';
import 'webhook.dart';
import 'webhook_format.dart';
import 'webhook_repository.dart';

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

      final HookMessage? message;
      try {
        message = await _readerFor(webhook).read(request, webhook);
      } on InvalidHookSecretException catch (error) {
        return errorResponse(HttpStatus.unauthorized, error.message);
      }
      if (message == null) {
        return Response(HttpStatus.noContent);
      }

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

  HookReader _readerFor(Webhook webhook) {
    switch (webhook.format) {
      case WebhookFormat.plain:
        return const PlainHookReader();
      case WebhookFormat.github:
        return const GithubHookReader();
    }
  }

  Future<JournalEntry> _writeInJournal(
    String projectId,
    HookMessage message,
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
