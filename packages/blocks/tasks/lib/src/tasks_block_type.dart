import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'task_list.dart';

/// Type de bloc « tâches ».
class TasksBlockType implements BlockType {
  const TasksBlockType();

  @override
  String get id {
    return 'tasks';
  }

  @override
  String get displayName {
    return 'Tâches';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return const TaskList([]).toData();
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    try {
      TaskList.fromData(data);
      return null;
    } on FormatException catch (error) {
      return error.message;
    }
  }

  @override
  double? computeProgress(Map<String, Object?> data) {
    return TaskList.fromData(data).progress;
  }
}
