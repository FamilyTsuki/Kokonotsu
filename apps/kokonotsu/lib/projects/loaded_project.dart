import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../storage/local_store.dart';

/// Un projet et ses blocs.
class LoadedProject {
  const LoadedProject({required this.project, required this.blocks});

  final Project project;
  final List<Block> blocks;
}

/// Charge tous les projets avec leurs blocs depuis la copie locale.
Future<List<LoadedProject>> loadLocalProjects(LocalStore store) async {
  final loadedProjects = <LoadedProject>[];
  for (final project in await store.listProjects()) {
    final blocks = await store.listBlocks(project.id);
    loadedProjects.add(LoadedProject(project: project, blocks: blocks));
  }
  return loadedProjects;
}
