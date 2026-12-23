import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'merge.dart';

/// Fusionne [incoming] dans [stored], champ par champ.
///
/// Le nom et la description les plus récents gagnent, chacun de son côté.
/// Une suppression gagne toujours.
Merge<Project> mergeProject(Project stored, Project incoming) {
  final incomingNameWins = incoming.nameUpdatedAt.isAfter(stored.nameUpdatedAt);
  final incomingDescriptionWins = incoming.descriptionUpdatedAt.isAfter(
    stored.descriptionUpdatedAt,
  );
  final incomingDeletionWins = !stored.isDeleted && incoming.isDeleted;
  if (!incomingNameWins && !incomingDescriptionWins && !incomingDeletionWins) {
    return Merge(stored, changed: false);
  }

  var name = stored.name;
  var nameUpdatedAt = stored.nameUpdatedAt;
  if (incomingNameWins) {
    name = incoming.name;
    nameUpdatedAt = incoming.nameUpdatedAt;
  }

  var description = stored.description;
  var descriptionUpdatedAt = stored.descriptionUpdatedAt;
  if (incomingDescriptionWins) {
    description = incoming.description;
    descriptionUpdatedAt = incoming.descriptionUpdatedAt;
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
    description: description,
    descriptionUpdatedAt: descriptionUpdatedAt,
  );
  return Merge(merged, changed: true);
}
