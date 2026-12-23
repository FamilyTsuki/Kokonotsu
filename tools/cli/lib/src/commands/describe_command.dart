import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'koko_command.dart';

const _clearMarker = '-';

/// `koko describe <projet> <texte>` : donne une description à un projet.
/// Le texte `-` efface la description.
class DescribeCommand extends KokoCommand {
  DescribeCommand(super.context);

  @override
  String get name {
    return 'describe';
  }

  @override
  String get description {
    return 'Donne une description à un projet (- pour l\'effacer).';
  }

  @override
  String get invocation {
    return 'koko describe <projet> <texte>';
  }

  @override
  Future<void> run() async {
    var text = readRemainingArguments(1, 'texte');
    if (text == _clearMarker) {
      text = '';
    }
    final project = await context.connect().describeProject(
      readArgument(0, 'projet'),
      text,
    );
    if (project.description.isEmpty) {
      context.output.writeln('Description de ${project.name} vidée.');
      return;
    }
    context.output.writeln('Description de ${project.name} mise à jour.');
  }
}
