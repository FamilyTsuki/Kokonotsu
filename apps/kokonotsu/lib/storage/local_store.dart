import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Projets et blocs changés sur l'appareil et pas encore envoyés au serveur.
class PendingChanges {
  const PendingChanges({required this.projects, required this.blocks});

  final List<Project> projects;
  final List<Block> blocks;

  bool get isEmpty {
    return projects.isEmpty && blocks.isEmpty;
  }
}

/// Copie locale des projets et des blocs, lue et écrite par l'app.
///
/// Un élément « en attente » a été changé sur l'appareil et doit encore être
/// envoyé au serveur.
abstract class LocalStore {
  /// Projets non supprimés, du plus ancien au plus récent.
  Future<List<Project>> listProjects();

  /// Blocs non supprimés de [projectId], triés par position.
  Future<List<Block>> listBlocks(String projectId);

  Future<Project?> findProject(String id);

  Future<Block?> findBlock(String id);

  Future<bool> isProjectPending(String id);

  Future<bool> isBlockPending(String id);

  Future<void> saveProject(Project project, {required bool pending});

  Future<void> saveBlock(Block block, {required bool pending});

  Future<PendingChanges> listPendingChanges();

  /// N'est plus en attente : chaque élément de [sent] qui n'a pas changé depuis.
  Future<void> markSent(PendingChanges sent);

  /// Dernier numéro de changement reçu du serveur, 0 au départ.
  Future<int> readChangeNumber();

  Future<void> saveChangeNumber(int changeNumber);

  /// Numéro de la dernière notification déjà affichée, ou `null` si l'app
  /// n'en a encore jamais lu.
  Future<int?> readSeenNotificationNumber();

  Future<void> saveSeenNotificationNumber(int number);
}
