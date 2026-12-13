import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'merge.dart';

/// Fusionne [incoming] dans [stored], champ par champ.
///
/// La position et les données les plus récentes gagnent chacune de leur côté.
/// Une suppression gagne toujours.
Merge<Block> mergeBlock(Block stored, Block incoming) {
  final incomingPositionWins = incoming.positionUpdatedAt.isAfter(
    stored.positionUpdatedAt,
  );
  final incomingDataWins = incoming.dataUpdatedAt.isAfter(stored.dataUpdatedAt);
  final incomingDeletionWins = !stored.isDeleted && incoming.isDeleted;
  if (!incomingPositionWins && !incomingDataWins && !incomingDeletionWins) {
    return Merge(stored, changed: false);
  }

  var positionSource = stored;
  if (incomingPositionWins) {
    positionSource = incoming;
  }

  var dataSource = stored;
  if (incomingDataWins) {
    dataSource = incoming;
  }

  var deletedAt = stored.deletedAt;
  if (incomingDeletionWins) {
    deletedAt = incoming.deletedAt;
  }

  final merged = Block(
    id: stored.id,
    projectId: stored.projectId,
    type: stored.type,
    position: positionSource.position,
    schemaVersion: dataSource.schemaVersion,
    data: dataSource.data,
    updatedAt: latestOf(stored.updatedAt, incoming.updatedAt),
    deletedAt: deletedAt,
    positionUpdatedAt: positionSource.positionUpdatedAt,
    dataUpdatedAt: dataSource.dataUpdatedAt,
  );
  return Merge(merged, changed: true);
}
