import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

const inboxLabel = 'Boîte de réception';
const kindLabels = {
  NoteKind.note: 'Note',
  NoteKind.idea: 'Idée',
  NoteKind.task: 'Tâche',
};
const _inbox = '';
const _spacing = SizedBox(height: 16);

typedef NoteDraft = ({String text, NoteKind kind, String? projectId});

class NoteDialog extends StatefulWidget {
  const NoteDialog({super.key, required this.projects, this.note});

  final Map<String, String> projects;
  final Note? note;

  @override
  State<NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<NoteDialog> {
  late final _text = TextEditingController(text: widget.note?.text.value);
  late var _kind = widget.note?.kind.value ?? NoteKind.note;
  late var _project = widget.note?.projectId.value ?? _inbox;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Écris le texte de la note.');
      return;
    }
    String? project;
    if (_project != _inbox) {
      project = _project;
    }
    Navigator.of(context)
        .pop<NoteDraft>((text: text, kind: _kind, projectId: project));
  }

  @override
  Widget build(BuildContext context) {
    final projects = {_inbox: inboxLabel, ...widget.projects};
    return AlertDialog(
      scrollable: true,
      title: Text(widget.note == null ? 'Nouvelle note' : 'Modifier la note'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 7,
              decoration: InputDecoration(
                labelText: 'Texte',
                errorText: _error,
              ),
            ),
            _spacing,
            DropdownButtonFormField<NoteKind>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [
                for (final entry in kindLabels.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (value) => _kind = value!,
            ),
            _spacing,
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _project,
              decoration: const InputDecoration(labelText: 'Projet'),
              items: [
                for (final entry in projects.entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => _project = value!,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}
