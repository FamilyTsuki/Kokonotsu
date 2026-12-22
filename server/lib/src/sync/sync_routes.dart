import 'dart:io';

import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import 'incoming_changes.dart';

typedef SyncTransaction = Future<Response> Function(
  Future<Response> Function(IncomingChanges changes) exchange,
);

/// Route de synchronisation : reçoit les changements d'un appareil et lui
/// renvoie ceux qu'il n'a pas encore.
class SyncRoutes {
  SyncRoutes(this.transaction);

  final SyncTransaction transaction;

  void register(Router router) {
    router.post('/sync', _sync);
  }

  Future<Response> _sync(Request request) async {
    final body = await readJsonObject(request);
    if (body == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Request body must be a JSON object.',
      );
    }

    final SyncRequest syncRequest;
    try {
      syncRequest = SyncRequest.fromJson(body);
    } on FormatException catch (error) {
      return errorResponse(HttpStatus.badRequest, error.message);
    }

    return transaction((changes) => _exchange(syncRequest, changes));
  }

  Future<Response> _exchange(
    SyncRequest syncRequest,
    IncomingChanges incomingChanges,
  ) async {
    final changeError = await incomingChanges.findError(syncRequest);
    if (changeError != null) {
      return errorResponse(HttpStatus.badRequest, changeError);
    }

    await incomingChanges.apply(syncRequest);
    final response = await _buildResponse(syncRequest, incomingChanges);
    return jsonResponse(HttpStatus.ok, response.toJson());
  }

  Future<SyncResponse> _buildResponse(
    SyncRequest request,
    IncomingChanges changes,
  ) async {
    final since = request.since;
    final projects = await changes.projectRepository.listProjectsChangedSince(
      since,
    );
    final blocks = await changes.blockRepository.listBlocksChangedSince(since);

    var changeNumber = projects.lastChangeNumber;
    if (blocks.lastChangeNumber > changeNumber) {
      changeNumber = blocks.lastChangeNumber;
    }
    if (!request.supportsNotes) {
      return SyncResponse(
        changeNumber: changeNumber,
        projects: projects.items,
        blocks: blocks.items,
        supportsNotes: false,
      );
    }
    final notes = await changes.noteRepository.listNotesChangedSince(
      request.notesSince ?? since,
    );
    if (notes.lastChangeNumber > changeNumber) {
      changeNumber = notes.lastChangeNumber;
    }
    final byId = {for (final note in notes.items) note.id: note};
    for (final sent in request.notes) {
      if (!byId.containsKey(sent.id)) {
        final stored = await changes.noteRepository.findNote(sent.id);
        if (stored != null) {
          byId[sent.id] = stored;
        }
      }
    }
    return SyncResponse(
      notes: byId.values.toList(),
      changeNumber: changeNumber,
      projects: projects.items,
      blocks: blocks.items,
    );
  }
}
