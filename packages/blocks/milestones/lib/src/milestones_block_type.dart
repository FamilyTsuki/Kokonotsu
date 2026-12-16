import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'milestone_list.dart';

/// Type de bloc « étapes ».
class MilestonesBlockType implements BlockType {
  const MilestonesBlockType();

  @override
  String get id {
    return 'milestones';
  }

  @override
  String get displayName {
    return 'Étapes';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return const MilestoneList([]).toData();
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    try {
      MilestoneList.fromData(data);
      return null;
    } on FormatException catch (error) {
      return error.message;
    }
  }

  @override
  double? computeProgress(Map<String, Object?> data) {
    return MilestoneList.fromData(data).progress;
  }
}
