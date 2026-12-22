import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

const inboxLabel = 'Boîte de réception';
const kindLabels = {
  NoteKind.note: 'Note',
  NoteKind.idea: 'Idée',
  NoteKind.task: 'Tâche',
};
const kindIcons = {
  NoteKind.note: Icons.sticky_note_2_outlined,
  NoteKind.idea: Icons.lightbulb_outline,
  NoteKind.task: Icons.check_box_outlined,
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

  void _chooseKind(Set<NoteKind> kinds) {
    setState(() {
      _kind = kinds.single;
    });
  }

  Widget _buildKindChoice() {
    final segments = <ButtonSegment<NoteKind>>[];
    for (final entry in kindLabels.entries) {
      segments.add(ButtonSegment(value: entry.key, label: Text(entry.value)));
    }
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<NoteKind>(
        segments: segments,
        selected: {_kind},
        showSelectedIcon: false,
        onSelectionChanged: _chooseKind,
      ),
    );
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
            _buildKindChoice(),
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
