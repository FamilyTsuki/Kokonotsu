import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../tools/kokonotsu_tool.dart';
import '../../tools/project_tools.dart';
import 'journal_entry_json.dart';

const entryTitleArgument = 'title';
const entryTextArgument = 'text';

/// Outil pour écrire dans le journal d'un projet.
List<KokonotsuTool> buildJournalTools(ProjectActions actions) {
  Future<Object?> writeJournalEntry(ToolArguments arguments) async {
    final change = await actions.addJournalEntry(
      arguments.readString(projectArgument),
      arguments.readString(entryTitleArgument),
      text: arguments.readOptionalString(entryTextArgument) ?? '',
    );
    return journalEntryChangeJson(change);
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'write_journal_entry',
        description:
            'Écrit une note datée de maintenant dans le journal d\'un projet : '
            'ce qui a été fait, décidé ou découvert. Crée le journal si le '
            'projet n\'en a pas.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            entryTitleArgument: Schema.string(
              description: 'Titre court de la note.',
            ),
            entryTextArgument: Schema.string(
              description: 'Texte de la note, facultatif.',
            ),
          },
          required: [projectArgument, entryTitleArgument],
        ),
      ),
      action: writeJournalEntry,
    ),
  ];
}
