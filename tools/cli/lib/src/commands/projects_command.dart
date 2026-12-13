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
    final summaries = await context.connect().listProjects();
    if (summaries.isEmpty) {
      context.output.writeln('Aucun projet.');
      return;
    }

    for (final summary in summaries) {
      final progressLabel = formatProgress(summary.progress)
          .padLeft(_progressWidth);
      final project = summary.project;
      context.output.writeln(
        '$progressLabel  ${project.name}  (${project.id})',
      );
    }
  }
}
