import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import 'action_exception.dart';
import 'block_lookup.dart';

/// Premier bloc étapes parmi [blocks], ou `null` s'il n'y en a pas.
Block? findMilestonesBlock(List<Block> blocks) {
  return findBlockOfType(blocks, const MilestonesBlockType().id);
}

/// Premier bloc étapes de [project], ou une erreur s'il n'en a pas.
Block requireMilestonesBlock(List<Block> blocks, Project project) {
  final block = findMilestonesBlock(blocks);
  if (block == null) {
    throw ActionException('Le projet « ${project.name} » n\'a pas d\'étapes.');
  }
  return block;
}

/// Étapes du premier bloc étapes parmi [blocks], ou une liste vide.
List<Milestone> readMilestones(List<Block> blocks) {
  final block = findMilestonesBlock(blocks);
  if (block == null) {
    return [];
  }
  return MilestoneList.fromData(block.data).milestones;
}
