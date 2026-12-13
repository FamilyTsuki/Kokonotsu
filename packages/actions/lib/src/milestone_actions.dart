import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import 'action_exception.dart';
import 'milestones_block_lookup.dart';
import 'project_actions.dart';
import 'project_details.dart';
import 'project_lookup.dart';

/// Ajout et suivi des étapes d'un projet.
extension MilestoneActions on ProjectActions {
  /// Ajoute une étape, en créant le bloc étapes si le projet n'en a pas.
  Future<MilestoneChange> addMilestone(
    String projectReference,
    String title, {
    DueDate? target,
  }) async {
    final project = await findProject(apiClient, projectReference);
    final milestonesBlock = await _findOrAddMilestonesBlock(project);

    final updatedList = MilestoneList.fromData(milestonesBlock.data)
        .withNewMilestone(title, target: target);
    await apiClient.updateBlockData(milestonesBlock.id, updatedList.toData());
    return MilestoneChange(
      project: project,
      milestone: updatedList.milestones.last,
    );
  }

  /// Marque l'étape [milestoneId] comme atteinte ou non.
  Future<MilestoneChange> setMilestoneReached(
    String projectReference,
    String milestoneId, {
    required bool reached,
  }) async {
    MilestoneList change(MilestoneList milestoneList) {
      return milestoneList.withMilestoneReached(milestoneId, reached: reached);
    }

    return _changeMilestone(projectReference, milestoneId, change);
  }

  /// Donne à l'étape [milestoneId] la date cible [target], ou l'enlève si `null`.
  Future<MilestoneChange> setMilestoneTarget(
    String projectReference,
    String milestoneId,
    DueDate? target,
  ) async {
    MilestoneList change(MilestoneList milestoneList) {
      return milestoneList.withMilestoneTarget(milestoneId, target);
    }

    return _changeMilestone(projectReference, milestoneId, change);
  }

  Future<MilestoneChange> _changeMilestone(
    String projectReference,
    String milestoneId,
    MilestoneList Function(MilestoneList milestoneList) change,
  ) async {
    final project = await findProject(apiClient, projectReference);
    final blocks = await apiClient.listBlocks(project.id);
    final milestonesBlock = requireMilestonesBlock(blocks, project);

    final milestoneList = MilestoneList.fromData(milestonesBlock.data);
    if (milestoneList.findMilestone(milestoneId) == null) {
      throw ActionException('Aucune étape $milestoneId dans ${project.name}.');
    }

    final updatedList = change(milestoneList);
    await apiClient.updateBlockData(milestonesBlock.id, updatedList.toData());
    return MilestoneChange(
      project: project,
      milestone: updatedList.findMilestone(milestoneId)!,
    );
  }

  Future<Block> _findOrAddMilestonesBlock(Project project) async {
    final blocks = await apiClient.listBlocks(project.id);
    final existingBlock = findMilestonesBlock(blocks);
    if (existingBlock != null) {
      return existingBlock;
    }
    return apiClient.addBlock(project.id, const MilestonesBlockType().id);
  }
}
