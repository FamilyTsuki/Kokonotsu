import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../cli_block.dart';
import 'koko_command.dart';

/// `koko show <projet>` : affiche l'avancement d'un projet, puis le contenu
/// de chacun de ses [blocks].
class ShowCommand extends KokoCommand {
  ShowCommand(super.context, this.blocks);

  final List<CliBlock> blocks;

  @override
  String get name {
    return 'show';
  }

  @override
  String get description {
    return 'Affiche l\'avancement, les tâches, les étapes, les liens et le '
        'journal d\'un projet.';
  }

  @override
  String get invocation {
    return 'koko show <projet>';
  }

  @override
  Future<void> run() async {
    final details = await context.connect().getProject(
      readArgument(0, 'projet'),
    );
    final progressLabel = formatProgress(details.progress);
    context.output.writeln('${details.project.name} : $progressLabel');

    for (final block in blocks) {
      block.writeDetails(context.output, details.blocks);
    }
  }
}
