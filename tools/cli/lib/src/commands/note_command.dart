import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'koko_command.dart';

const _project = 'project';
const _kind = 'kind';
const _status = 'status';
const _list = 'list';
const _file = 'file';

class NoteCommand extends KokoCommand {
  NoteCommand(super.context) {
    argParser.addOption(
      _project,
      abbr: 'p',
      help: 'Nom ou identifiant du projet.',
    );
    argParser.addOption(
      _kind,
      allowed: ['note', 'idea', 'task'],
      help: 'Type de la nouvelle note.',
    );
    argParser.addFlag(_list, negatable: false, help: 'Lister les notes.');
    argParser.addOption(
      _status,
      allowed: ['inbox', 'filed', 'archived'],
      help: 'Filtrer la liste par état.',
    );
    argParser.addOption(_file, help: 'Ranger la note indiquée dans le projet.');
  }

  @override
  String get name => 'note';

  @override
  String get description => 'Ajouter, lister ou ranger des notes.';

  @override
  String get invocation =>
      'koko note [--project <projet>] [--kind <type>] <texte>\n'
      'koko note --list [--project <projet>] [--status <état>]\n'
      'koko note --file <id> --project <projet>';

  @override
  Future<void> run() async {
    final args = argResults!;
    final project = args.option(_project);
    final id = args.option(_file);
    final list = args.flag(_list);
    if ((list || id != null) &&
        (args.rest.isNotEmpty || args.wasParsed(_kind))) {
      usageException(
        'Le texte et le type servent uniquement à créer une note.',
      );
    }
    if (list && id != null || !list && args.wasParsed(_status)) {
      usageException('Options incompatibles.');
    }
    if (list) {
      final notes = await context.connect().listNotes(
        project: project,
        status: args.option(_status),
      );
      for (final note in notes) {
        context.output.writeln(
          '${note.id} [${note.status.value.name}] ${note.text.value}',
        );
      }
      return;
    }
    if (id != null) {
      if (project == null) {
        usageException('Indique le projet avec --project.');
      }
      await context.connect().fileNote(id, project);
      context.output.writeln('Note rangée dans « $project ».');
      return;
    }
    final text = readRemainingArguments(0, 'texte');
    final note = await context.connect().addNote(
      text,
      project: project,
      kind: args.option(_kind),
    );
    context.output.writeln('Note ajoutée (${note.id}).');
  }
}
