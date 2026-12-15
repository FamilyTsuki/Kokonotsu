import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Un projet et ses blocs, tels que renvoyés par le serveur.
class LoadedProject {
  const LoadedProject({required this.project, required this.blocks});

  final Project project;
  final List<Block> blocks;
}

/// Charge tous les projets avec leurs blocs.
Future<List<LoadedProject>> loadProjectsWithBlocks(ApiClient apiClient) async {
  final loadedProjects = <LoadedProject>[];
  for (final project in await apiClient.listProjects()) {
    final blocks = await apiClient.listBlocks(project.id);
    loadedProjects.add(LoadedProject(project: project, blocks: blocks));
  }
  return loadedProjects;
}
