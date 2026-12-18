import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import 'progress_percent.dart';
import 'project_blocks.dart';
import 'request_errors.dart';

/// `GET /projects/<id>/progress` : avancement d'un projet et de chaque bloc.
class ProgressRoutes {
  ProgressRoutes({required this.projectBlocks, required this.registry});

  final ProjectBlocks projectBlocks;
  final BlockRegistry registry;

  void register(Router router) {
    router.get('/projects/<projectId>/progress', _readProgress);
  }

  Future<Response> _readProgress(Request request, String projectId) {
    Future<Response> handle() async {
      final blocks = await projectBlocks.listBlocks(projectId);
      final blocksProgress = <Map<String, Object?>>[];
      for (final block in blocks) {
        blocksProgress.add(_blockProgressJson(block));
      }
      final progress = computeProjectProgress(blocks, registry);
      return jsonResponse(HttpStatus.ok, {
        'project_id': projectId,
        'progress_percent': progressPercent(progress),
        'blocks': blocksProgress,
      });
    }

    return respondWithErrors(handle);
  }

  Map<String, Object?> _blockProgressJson(Block block) {
    return {
      'id': block.id,
      'type': block.type,
      'progress_percent': progressPercent(_blockProgress(block)),
    };
  }

  double? _blockProgress(Block block) {
    final blockType = registry.find(block.type);
    if (blockType == null) {
      return null;
    }
    return blockType.computeProgress(block.data);
  }
}
