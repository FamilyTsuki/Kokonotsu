import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'milestone.dart';

const _milestonesKey = 'milestones';

/// Les étapes d'un bloc, dans l'ordre.
class MilestoneList {
  const MilestoneList(this.milestones);

  factory MilestoneList.fromData(Map<String, Object?> data) {
    final rawMilestones = data[_milestonesKey];
    if (rawMilestones is! List) {
      throw const FormatException('Field "$_milestonesKey" must be a list.');
    }

    final milestones = <Milestone>[];
    for (var index = 0; index < rawMilestones.length; index++) {
      milestones.add(Milestone.fromData(rawMilestones[index], index));
    }
    return MilestoneList(milestones);
  }

  final List<Milestone> milestones;

  int get reachedCount {
    var count = 0;
    for (final milestone in milestones) {
      if (milestone.reached) {
        count += 1;
      }
    }
    return count;
  }

  /// Part des étapes atteintes, ou `null` s'il n'y a aucune étape.
  double? get progress {
    if (milestones.isEmpty) {
      return null;
    }
    return reachedCount / milestones.length;
  }

  /// L'étape [milestoneId], ou `null` si elle n'existe pas.
  Milestone? findMilestone(String milestoneId) {
    for (final milestone in milestones) {
      if (milestone.id == milestoneId) {
        return milestone;
      }
    }
    return null;
  }

  /// Nouvelle liste avec une étape ajoutée à la fin.
  MilestoneList withNewMilestone(String title, {DueDate? target}) {
    final newMilestone = Milestone(
      id: '${_highestNumericId() + 1}',
      title: title,
      reached: false,
      target: target,
    );
    return MilestoneList([...milestones, newMilestone]);
  }

  /// Nouvelle liste où l'étape [milestoneId] est atteinte ou non selon [reached].
  MilestoneList withMilestoneReached(
    String milestoneId, {
    required bool reached,
  }) {
    final updatedMilestones = <Milestone>[];
    for (final milestone in milestones) {
      if (milestone.id == milestoneId) {
        updatedMilestones.add(milestone.withReached(reached));
      } else {
        updatedMilestones.add(milestone);
      }
    }
    return MilestoneList(updatedMilestones);
  }

  /// Nouvelle liste où l'étape [milestoneId] a la date cible [target] (ou aucune).
  MilestoneList withMilestoneTarget(String milestoneId, DueDate? target) {
    final updatedMilestones = <Milestone>[];
    for (final milestone in milestones) {
      if (milestone.id == milestoneId) {
        updatedMilestones.add(milestone.withTarget(target));
      } else {
        updatedMilestones.add(milestone);
      }
    }
    return MilestoneList(updatedMilestones);
  }

  int _highestNumericId() {
    var highestId = 0;
    for (final milestone in milestones) {
      final numericId = int.tryParse(milestone.id);
      if (numericId != null && numericId > highestId) {
        highestId = numericId;
      }
    }
    return highestId;
  }

  Map<String, Object?> toData() {
    final rawMilestones = <Map<String, Object?>>[];
    for (final milestone in milestones) {
      rawMilestones.add(milestone.toData());
    }
    return {_milestonesKey: rawMilestones};
  }
}
