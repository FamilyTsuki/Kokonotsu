import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'koko_command.dart';

const _progressWidth = 5;

/// `koko projects` : liste les projets avec leur avancement.
class ProjectsCommand extends KokoCommand {
  ProjectsCommand(super.context);

  @override
  String get name {
    return 'projects';
  }

  @override
  String get description {
    return 'Liste les projets avec leur avancement.';
  }

  @override
  Future<void> run() async {
    final apiClient = context.connect();
    final projects = await apiClient.listProjects();
    if (projects.isEmpty) {
      context.output.writeln('Aucun projet.');
      return;
    }

    for (final project in projects) {
      final blocks = await apiClient.listBlocks(project.id);
      final progress = computeProjectProgress(blocks, context.registry);
      final progressLabel = formatProgress(progress).padLeft(_progressWidth);
      context.output.writeln(
        '$progressLabel  ${project.name}  (${project.id})',
      );
    }
  }
}
