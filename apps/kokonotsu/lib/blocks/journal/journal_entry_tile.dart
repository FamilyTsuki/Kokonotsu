import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:material_ui/material_ui.dart';

import '../dates/date_label.dart';

enum JournalEntryAction { edit, remove }

/// Une note : titre, moment où elle a été écrite, texte et menu d'options.
class JournalEntryTile extends StatelessWidget {
  const JournalEntryTile({
    super.key,
    required this.entry,
    required this.onAction,
  });

  final JournalEntry entry;
  final void Function(JournalEntryAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(entry.title),
      subtitle: _buildSubtitle(context),
      isThreeLine: entry.text.isNotEmpty,
      trailing: PopupMenuButton<JournalEntryAction>(
        tooltip: 'Options de la note',
        onSelected: onAction,
        itemBuilder: _buildMenuItems,
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    final momentLabel = Text(
      formatMoment(entry.writtenAt),
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
    if (entry.text.isEmpty) {
      return momentLabel;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [momentLabel, Text(entry.text)],
    );
  }

  List<PopupMenuEntry<JournalEntryAction>> _buildMenuItems(
    BuildContext context,
  ) {
    return const [
      PopupMenuItem(value: JournalEntryAction.edit, child: Text('Modifier')),
      PopupMenuItem(value: JournalEntryAction.remove, child: Text('Supprimer')),
    ];
  }
}
