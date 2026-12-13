import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import '../project_repository.dart';
import 'block_repository.dart';

const _typeField = 'type';
const _dataField = 'data';
const _positionField = 'position';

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
    router.patch('/blocks/<id>', _updateBlock);
    router.delete('/blocks/<id>', _deleteBlock);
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

  Future<Response> _updateBlock(Request request, String id) async {
    final block = await _findActiveBlock(id);
    if (block == null) {
      return _blockNotFound(id);
    }

    final body = await readJsonObject(request);
    if (body == null) {
      return _bodyMustBeObject();
    }

    final validationError = _validateUpdate(body);
    if (validationError != null) {
      return validationError;
    }

    final dataError = _findDataError(block, body);
    if (dataError != null) {
      return errorResponse(HttpStatus.badRequest, dataError);
    }

    final updatedBlock = _applyUpdate(block, body, now());
    await blockRepository.saveBlock(updatedBlock);
    return jsonResponse(HttpStatus.ok, updatedBlock.toJson());
  }

  Response? _validateUpdate(Map<String, Object?> body) {
    final data = body[_dataField];
    if (body.containsKey(_dataField) && data is! Map<String, Object?>) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_dataField" must be a JSON object.',
      );
    }

    final position = body[_positionField];
    if (body.containsKey(_positionField) && !_isValidPosition(position)) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_positionField" must be a positive integer.',
      );
    }
    return null;
  }

  String? _findDataError(Block block, Map<String, Object?> body) {
    final data = body[_dataField];
    if (data is! Map<String, Object?>) {
      return null;
    }
    final blockType = registry.find(block.type);
    if (blockType == null) {
      return 'Block type "${block.type}" is not available on this server.';
    }
    return blockType.findDataError(data);
  }

  bool _isValidPosition(Object? position) {
    if (position is! int) {
      return false;
    }
    return position >= 0;
  }

  Block _applyUpdate(
    Block block,
    Map<String, Object?> body,
    DateTime changedAt,
  ) {
    var updatedBlock = block;

    final data = body[_dataField];
    if (data is Map<String, Object?>) {
      updatedBlock = updatedBlock.withData(data, changedAt);
    }

    final position = body[_positionField];
    if (position is int) {
      updatedBlock = updatedBlock.withPosition(position, changedAt);
    }
    return updatedBlock;
  }

  Future<Response> _deleteBlock(Request request, String id) async {
    final block = await _findActiveBlock(id);
    if (block == null) {
      return _blockNotFound(id);
    }
    await blockRepository.saveBlock(block.delete(now()));
    return Response(HttpStatus.noContent);
  }

  Future<bool> _isActiveProject(String projectId) async {
    final project = await projectRepository.findProject(projectId);
    if (project == null) {
      return false;
    }
    return !project.isDeleted;
  }

  Future<Block?> _findActiveBlock(String id) async {
    final block = await blockRepository.findBlock(id);
    if (block == null) {
      return null;
    }
    if (block.isDeleted) {
      return null;
    }
    return block;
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

  Response _blockNotFound(String id) {
    return errorResponse(HttpStatus.notFound, 'Block "$id" does not exist.');
  }
}
