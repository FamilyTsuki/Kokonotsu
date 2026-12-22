import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

Map<String, Object?> journalEntryJson(JournalEntry entry) {
  return entry.toData();
}
