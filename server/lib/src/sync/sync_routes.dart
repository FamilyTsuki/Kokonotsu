import 'dart:io';

import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../blocks/block_repository.dart';
import '../json_http.dart';
import '../project_repository.dart';
import 'incoming_changes.dart';

/// Route de synchronisation : reçoit les changements d'un appareil et lui
/// renvoie ceux qu'il n'a pas encore.
class SyncRoutes {
  SyncRoutes({
    required this.projectRepository,
    required this.blockRepository,
    required this.incomingChanges,
  });

  final ProjectRepository projectRepository;
  final BlockRepository blockRepository;
  final IncomingChanges incomingChanges;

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

    final changeError = await incomingChanges.findError(syncRequest);
    if (changeError != null) {
      return errorResponse(HttpStatus.badRequest, changeError);
    }

    await incomingChanges.apply(syncRequest);
    final response = await _buildResponse(syncRequest.since);
    return jsonResponse(HttpStatus.ok, response.toJson());
  }

  Future<SyncResponse> _buildResponse(int since) async {
    final projects = await projectRepository.listProjectsChangedSince(since);
    final blocks = await blockRepository.listBlocksChangedSince(since);

    var changeNumber = projects.lastChangeNumber;
    if (blocks.lastChangeNumber > changeNumber) {
      changeNumber = blocks.lastChangeNumber;
    }
    return SyncResponse(
      changeNumber: changeNumber,
      projects: projects.items,
      blocks: blocks.items,
    );
  }
}
