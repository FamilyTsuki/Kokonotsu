import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

Map<String, Object?> journalEntryJson(JournalEntry entry) {
  return {
    'id': entry.id,
    'title': entry.title,
    'text': entry.text,
    'written_at': entry.writtenAt.toUtc().toIso8601String(),
  };
}

Map<String, Object?> journalEntryChangeJson(JournalEntryChange change) {
  return {
    'project': change.project.name,
    'entry': journalEntryJson(change.entry),
  };
}
