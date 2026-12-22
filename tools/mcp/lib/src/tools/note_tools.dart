import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'kokonotsu_tool.dart';

const _project = 'project';
const _text = 'text';
const _kind = 'kind';
const _status = 'status';
const _id = 'id';

List<KokonotsuTool> buildNoteTools(ProjectActions actions) {
  final project = Schema.string(description: 'Nom ou identifiant du projet.');
  return [
    KokonotsuTool(
      definition: Tool(
        name: 'add_note',
        description:
            'Ajouter une note, en boîte de réception si le projet est absent.',
        inputSchema: Schema.object(
          properties: {
            _text: Schema.string(description: 'Texte de la note.'),
            _project: project,
            _kind: Schema.string(description: 'note, idea ou task.'),
          },
          required: [_text],
        ),
      ),
      action: (args) async {
        final note = await actions.addNote(
          args.readString(_text),
          project: args.readOptionalString(_project),
          kind: args.readOptionalString(_kind),
        );
        return note.toJson();
      },
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'list_notes',
        description: 'Lister les notes, archives comprises par défaut.',
        inputSchema: Schema.object(
          properties: {
            _project: project,
            _status: Schema.string(description: 'inbox, filed ou archived.'),
          },
        ),
      ),
      action: (args) async {
        final notes = await actions.listNotes(
          project: args.readOptionalString(_project),
          status: args.readOptionalString(_status),
        );
        return [for (final note in notes) note.toJson()];
      },
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'file_note',
        description: 'Ranger une note dans un projet.',
        inputSchema: Schema.object(
          properties: {
            _id: Schema.string(description: 'UUID de la note.'),
            _project: project,
          },
          required: [_id, _project],
        ),
      ),
      action: (args) async {
        final note = await actions.fileNote(
          args.readString(_id),
          args.readString(_project),
        );
        return note.toJson();
      },
    ),
  ];
}
