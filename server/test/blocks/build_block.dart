import 'package:kokonotsu_core/kokonotsu_core.dart';

final blockUpdatedAt = DateTime.utc(2026, 12, 2, 18, 30);

Block buildBlock(String id, String projectId, int position) {
  return Block(
    id: id,
    projectId: projectId,
    type: 'tasks',
    position: position,
    schemaVersion: 1,
    data: {'done': position},
    updatedAt: blockUpdatedAt,
  );
}
