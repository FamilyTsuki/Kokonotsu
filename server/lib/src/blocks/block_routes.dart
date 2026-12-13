import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import '../project_repository.dart';
import 'block_repository.dart';

const _typeField = 'type';

/// Routes de l'API pour les blocs d'un projet.
class BlockRoutes {
  BlockRoutes({
    required this.projectRepository,
    required this.blockRepository,
    required this.registry,
    required this.generateId,
    required this.now,
  });

  final ProjectRepository projectRepository;
  final BlockRepository blockRepository;
  final BlockRegistry registry;
  final String Function() generateId;
  final DateTime Function() now;

  void register(Router router) {
    router.get('/projects/<projectId>/blocks', _listBlocks);
    router.post('/projects/<projectId>/blocks', _createBlock);
  }

  Future<Response> _listBlocks(Request request, String projectId) async {
    final projectExists = await _isActiveProject(projectId);
    if (!projectExists) {
      return _projectNotFound(projectId);
    }

    final blocksJson = <Map<String, Object?>>[];
    for (final block in await blockRepository.listActiveBlocks(projectId)) {
      blocksJson.add(block.toJson());
    }
    return jsonResponse(HttpStatus.ok, blocksJson);
  }

  Future<Response> _createBlock(Request request, String projectId) async {
    final projectExists = await _isActiveProject(projectId);
    if (!projectExists) {
      return _projectNotFound(projectId);
    }

    final body = await readJsonObject(request);
    if (body == null) {
      return _bodyMustBeObject();
    }

    final typeId = body[_typeField];
    if (typeId is! String) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_typeField" must be a string.',
      );
    }

    final blockType = registry.find(typeId);
    if (blockType == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Block type "$typeId" does not exist.',
      );
    }

    final block = await _buildNewBlock(projectId, blockType);
    await blockRepository.saveBlock(block);
    return jsonResponse(HttpStatus.created, block.toJson());
  }

  Future<Block> _buildNewBlock(String projectId, BlockType blockType) async {
    final existingBlocks = await blockRepository.listActiveBlocks(projectId);
    return Block(
      id: generateId(),
      projectId: projectId,
      type: blockType.id,
      position: existingBlocks.length,
      schemaVersion: blockType.schemaVersion,
      data: blockType.createInitialData(),
      updatedAt: now(),
    );
  }

  Future<bool> _isActiveProject(String projectId) async {
    final project = await projectRepository.findProject(projectId);
    if (project == null) {
      return false;
    }
    return !project.isDeleted;
  }

  Response _bodyMustBeObject() {
    return errorResponse(
      HttpStatus.badRequest,
      'Request body must be a JSON object.',
    );
  }

  Response _projectNotFound(String projectId) {
    return errorResponse(
      HttpStatus.notFound,
      'Project "$projectId" does not exist.',
    );
  }
}
