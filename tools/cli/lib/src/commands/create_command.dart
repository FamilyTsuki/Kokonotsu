import 'koko_command.dart';

/// `koko create <nom>` : crée un projet.
class CreateCommand extends KokoCommand {
  CreateCommand(super.context);

  @override
  String get name {
    return 'create';
  }

  @override
  String get description {
    return 'Crée un projet.';
  }

  @override
  String get invocation {
    return 'koko create <nom>';
  }

  @override
  Future<void> run() async {
    final projectName = readRemainingArguments(0, 'nom');
    final project = await context.connect().createProject(projectName);
    context.output.writeln('Projet créé : ${project.name} (${project.id})');
  }
}
