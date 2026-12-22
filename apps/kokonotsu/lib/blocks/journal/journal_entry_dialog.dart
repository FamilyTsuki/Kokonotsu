import 'package:material_ui/material_ui.dart';

import 'journal_entry_draft.dart';

const _textLines = 5;

/// Demande le titre et le texte d'une note. Renvoie `null` si l'utilisateur
/// annule ou laisse les deux champs vides.
Future<JournalEntryDraft?> askJournalEntry(
  BuildContext context, {
  required String dialogTitle,
  JournalEntryDraft initialDraft = const JournalEntryDraft(title: '', text: ''),
}) {
  Widget buildDialog(BuildContext context) {
    return _JournalEntryDialog(
      dialogTitle: dialogTitle,
      initialDraft: initialDraft,
    );
  }

  return showDialog<JournalEntryDraft>(context: context, builder: buildDialog);
}

class _JournalEntryDialog extends StatefulWidget {
  const _JournalEntryDialog({
    required this.dialogTitle,
    required this.initialDraft,
  });

  final String dialogTitle;
  final JournalEntryDraft initialDraft;

  @override
  State<_JournalEntryDialog> createState() {
    return _JournalEntryDialogState();
  }
}

class _JournalEntryDialogState extends State<_JournalEntryDialog> {
  late final _titleController = TextEditingController(
    text: widget.initialDraft.title,
  );
  late final _textController = TextEditingController(
    text: widget.initialDraft.text,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  void _save() {
    final text = _textController.text.trim();
    var title = _titleController.text.trim();
    if (title.isEmpty && text.isNotEmpty) {
      title = text.split('\n').first.trim();
    }
    if (title.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(JournalEntryDraft(title: title, text: text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Titre'),
          ),
          TextField(
            controller: _textController,
            minLines: _textLines,
            maxLines: _textLines,
            decoration: const InputDecoration(labelText: 'Texte'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Annuler')),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}

/// Demande confirmation avant de supprimer la note [entryTitle].
Future<bool> confirmEntryRemoval(
  BuildContext context,
  String entryTitle,
) async {
  Widget buildDialog(BuildContext context) {
    void cancel() {
      Navigator.of(context).pop(false);
    }

    void confirm() {
      Navigator.of(context).pop(true);
    }

    return AlertDialog(
      title: Text('Supprimer la note « $entryTitle » ?'),
      actions: [
        TextButton(onPressed: cancel, child: const Text('Annuler')),
        FilledButton(onPressed: confirm, child: const Text('Supprimer')),
      ],
    );
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: buildDialog,
  );
  return confirmed == true;
}
