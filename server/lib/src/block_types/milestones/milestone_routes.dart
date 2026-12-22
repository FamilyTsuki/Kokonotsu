import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../json_http.dart';
import '../../progress/project_blocks.dart';
import '../../progress/request_errors.dart';
import '../../progress/request_fields.dart';
import 'milestone_json.dart';

const _titleField = 'title';
const _reachedField = 'reached';
const _targetField = 'target';
const _milestonesType = MilestonesBlockType();

/// Étapes d'un projet, rangées dans son premier bloc étapes.
class MilestoneRoutes {
  MilestoneRoutes(this.projectBlocks);

  final ProjectBlocks projectBlocks;

  void register(Router router) {
    router.get('/projects/<projectId>/milestones', _listMilestones);
    router.post('/projects/<projectId>/milestones', _addMilestone);
    router.get(
      '/projects/<projectId>/milestones/<milestoneId>',
      _readMilestone,
    );
    router.patch(
      '/projects/<projectId>/milestones/<milestoneId>',
      _updateMilestone,
    );
  }

  Future<Response> _listMilestones(Request request, String projectId) {
    Future<Response> handle() async {
      final milestonesJson = <Map<String, Object?>>[];
      final milestoneList = await _readMilestoneList(projectId);
      for (final milestone in milestoneList.milestones) {
        milestonesJson.add(milestoneJson(milestone));
      }
      return jsonResponse(HttpStatus.ok, {'milestones': milestonesJson});
    }

    return respondWithErrors(handle);
  }

  Future<Response> _addMilestone(Request request, String projectId) {
    Future<Response> handle() async {
      await projectBlocks.requireProject(projectId);
      final body = await readRequestObject(request);
      final title = readRequiredText(body, _titleField);
      final target = readOptionalDate(body, _targetField);

      final block = await projectBlocks.findOrAddBlock(
        projectId,
        _milestonesType,
      );
      final updatedList = MilestoneList.fromData(block.data)
          .withNewMilestone(title, target: target);
      await projectBlocks.saveData(block, updatedList.toData());

      final newMilestone = updatedList.milestones.last;
      return createdResponse(
        '/projects/$projectId/milestones/${newMilestone.id}',
        milestoneJson(newMilestone),
      );
    }

    return respondWithErrors(handle);
  }

  Future<Response> _readMilestone(
    Request request,
    String projectId,
    String milestoneId,
  ) {
    Future<Response> handle() async {
      final milestoneList = await _readMilestoneList(projectId);
      final milestone = _requireMilestone(milestoneList, milestoneId);
      return jsonResponse(HttpStatus.ok, milestoneJson(milestone));
    }

    return respondWithErrors(handle);
  }

  Future<Response> _updateMilestone(
    Request request,
    String projectId,
    String milestoneId,
  ) {
    Future<Response> handle() async {
      final block = await _requireMilestonesBlock(projectId);
      final milestoneList = MilestoneList.fromData(block.data);
      _requireMilestone(milestoneList, milestoneId);

      final body = await readRequestObject(request);
      requireOneOf(body, [_reachedField, _targetField]);
      final updatedList = _applyChanges(milestoneList, milestoneId, body);
      await projectBlocks.saveData(block, updatedList.toData());
      final updatedMilestone = updatedList.findMilestone(milestoneId)!;
      return jsonResponse(HttpStatus.ok, milestoneJson(updatedMilestone));
    }

    return respondWithErrors(handle);
  }

  MilestoneList _applyChanges(
    MilestoneList milestoneList,
    String milestoneId,
    Map<String, Object?> body,
  ) {
    var updatedList = milestoneList;
    final reached = readOptionalBool(body, _reachedField);
    if (reached != null) {
      updatedList = updatedList.withMilestoneReached(
        milestoneId,
        reached: reached,
      );
    }
    if (body.containsKey(_targetField)) {
      final target = readOptionalDate(body, _targetField);
      updatedList = updatedList.withMilestoneTarget(milestoneId, target);
    }
    return updatedList;
  }

  Future<MilestoneList> _readMilestoneList(String projectId) async {
    final block = await projectBlocks.findBlockOfType(
      projectId,
      _milestonesType.id,
    );
    if (block == null) {
      return const MilestoneList([]);
    }
    return MilestoneList.fromData(block.data);
  }

  Future<Block> _requireMilestonesBlock(String projectId) async {
    final block = await projectBlocks.findBlockOfType(
      projectId,
      _milestonesType.id,
    );
    if (block == null) {
      throw ResourceNotFoundException(
        'Project "$projectId" has no milestones.',
      );
    }
    return block;
  }

  Milestone _requireMilestone(MilestoneList milestoneList, String milestoneId) {
    final milestone = milestoneList.findMilestone(milestoneId);
    if (milestone == null) {
      throw ResourceNotFoundException(
        'Milestone "$milestoneId" does not exist.',
      );
    }
    return milestone;
  }
}
