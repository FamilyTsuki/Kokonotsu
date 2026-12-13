import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'merge.dart';

/// Fusionne [incoming] dans [stored], champ par champ.
///
/// Le nom le plus récent gagne. Une suppression gagne toujours.
Merge<Project> mergeProject(Project stored, Project incoming) {
  final incomingNameWins = incoming.nameUpdatedAt.isAfter(stored.nameUpdatedAt);
  final incomingDeletionWins = !stored.isDeleted && incoming.isDeleted;
  if (!incomingNameWins && !incomingDeletionWins) {
    return Merge(stored, changed: false);
  }

  var name = stored.name;
  var nameUpdatedAt = stored.nameUpdatedAt;
  if (incomingNameWins) {
    name = incoming.name;
    nameUpdatedAt = incoming.nameUpdatedAt;
  }

  var deletedAt = stored.deletedAt;
  if (incomingDeletionWins) {
    deletedAt = incoming.deletedAt;
  }

  final merged = Project(
    id: stored.id,
    name: name,
    createdAt: stored.createdAt,
    updatedAt: latestOf(stored.updatedAt, incoming.updatedAt),
    deletedAt: deletedAt,
    nameUpdatedAt: nameUpdatedAt,
  );
  return Merge(merged, changed: true);
}
