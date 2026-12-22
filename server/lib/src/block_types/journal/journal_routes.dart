import 'dart:io';

import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../json_http.dart';
import '../../progress/project_blocks.dart';
import '../../progress/request_errors.dart';
import '../../progress/request_fields.dart';
import 'journal_entry_json.dart';

const _titleField = 'title';
const _textField = 'text';
const _journalType = JournalBlockType();

/// Journal d'un projet, rangé dans son premier bloc journal.
class JournalRoutes {
  JournalRoutes(this.projectBlocks);

  final ProjectBlocks projectBlocks;

  void register(Router router) {
    router.get('/projects/<projectId>/journal', _listEntries);
    router.post('/projects/<projectId>/journal', _addEntry);
    router.get('/projects/<projectId>/journal/<entryId>', _readEntry);
  }

  Future<Response> _listEntries(Request request, String projectId) {
    Future<Response> handle() async {
      final entriesJson = <Map<String, Object?>>[];
      final journal = await _readJournal(projectId);
      for (final entry in journal.newestFirst) {
        entriesJson.add(journalEntryJson(entry));
      }
      return jsonResponse(HttpStatus.ok, {'entries': entriesJson});
    }

    return respondWithErrors(handle);
  }

  Future<Response> _addEntry(Request request, String projectId) {
    Future<Response> handle() async {
      await projectBlocks.requireProject(projectId);
      final body = await readRequestObject(request);
      final title = readRequiredText(body, _titleField);
      final text = readOptionalText(body, _textField);

      final block = await projectBlocks.findOrAddBlock(projectId, _journalType);
      final updatedJournal = Journal.fromData(
        block.data,
      ).withNewEntry(title: title, text: text, writtenAt: projectBlocks.now());
      await projectBlocks.saveData(block, updatedJournal.toData());

      final newEntry = updatedJournal.entries.last;
      return createdResponse(
        '/projects/$projectId/journal/${newEntry.id}',
        journalEntryJson(newEntry),
      );
    }

    return respondWithErrors(handle);
  }

  Future<Response> _readEntry(
    Request request,
    String projectId,
    String entryId,
  ) {
    Future<Response> handle() async {
      final entry = (await _readJournal(projectId)).findEntry(entryId);
      if (entry == null) {
        throw ResourceNotFoundException(
          'Journal entry "$entryId" does not exist.',
        );
      }
      return jsonResponse(HttpStatus.ok, journalEntryJson(entry));
    }

    return respondWithErrors(handle);
  }

  Future<Journal> _readJournal(String projectId) async {
    final block = await projectBlocks.findBlockOfType(
      projectId,
      _journalType.id,
    );
    if (block == null) {
      return const Journal([]);
    }
    return Journal.fromData(block.data);
  }
}
