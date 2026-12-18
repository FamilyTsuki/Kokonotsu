import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_entry_dialog.dart';
import 'journal_entry_draft.dart';
import 'journal_entry_tile.dart';

/// Contenu d'un bloc journal : notes de la plus récente à la plus ancienne,
/// et bouton pour en écrire une.
class JournalBlockView extends StatelessWidget {
  const JournalBlockView({
    super.key,
    required this.block,
    required this.onDataChanged,
  });

  final Block block;
  final Future<void> Function(Map<String, Object?> data) onDataChanged;

  Journal get _journal {
    return Journal.fromData(block.data);
  }

  Future<void> _writeEntry(BuildContext context) async {
    final draft = await askJournalEntry(context, dialogTitle: 'Nouvelle note');
    if (draft == null) {
      return;
    }
    final updatedJournal = _journal.withNewEntry(
      title: draft.title,
      text: draft.text,
      writtenAt: DateTime.now(),
    );
    await onDataChanged(updatedJournal.toData());
  }

  Future<void> _editEntry(BuildContext context, JournalEntry entry) async {
    final draft = await askJournalEntry(
      context,
      dialogTitle: 'Modifier la note',
      initialDraft: JournalEntryDraft(title: entry.title, text: entry.text),
    );
    if (draft == null) {
      return;
    }
    final updatedJournal = _journal.withEntryChanged(
      entry.id,
      title: draft.title,
      text: draft.text,
    );
    await onDataChanged(updatedJournal.toData());
  }

  Future<void> _removeEntry(BuildContext context, JournalEntry entry) async {
    final confirmed = await confirmEntryRemoval(context, entry.title);
    if (!confirmed) {
      return;
    }
    await onDataChanged(_journal.withoutEntry(entry.id).toData());
  }

  @override
  Widget build(BuildContext context) {
    void writeEntry() {
      _writeEntry(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._buildEntryTiles(context),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: writeEntry,
            icon: const Icon(Icons.edit_note),
            label: const Text('Écrire une note'),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildEntryTiles(BuildContext context) {
    final tiles = <Widget>[];
    for (final entry in _journal.newestFirst) {
      void handleAction(JournalEntryAction action) {
        _handleAction(context, entry, action);
      }

      tiles.add(JournalEntryTile(entry: entry, onAction: handleAction));
    }
    return tiles;
  }

  void _handleAction(
    BuildContext context,
    JournalEntry entry,
    JournalEntryAction action,
  ) {
    switch (action) {
      case JournalEntryAction.edit:
        _editEntry(context, entry);
      case JournalEntryAction.remove:
        _removeEntry(context, entry);
    }
  }
}
