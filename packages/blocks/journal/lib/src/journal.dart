import 'journal_entry.dart';

const _entriesKey = 'entries';

/// Les notes d'un bloc journal, dans l'ordre où elles ont été écrites.
class Journal {
  const Journal(this.entries);

  factory Journal.fromData(Map<String, Object?> data) {
    final rawEntries = data[_entriesKey];
    if (rawEntries is! List) {
      throw const FormatException('Field "$_entriesKey" must be a list.');
    }

    final entries = <JournalEntry>[];
    for (var index = 0; index < rawEntries.length; index++) {
      entries.add(JournalEntry.fromData(rawEntries[index], index));
    }
    return Journal(entries);
  }

  final List<JournalEntry> entries;

  /// Les notes, de la plus récente à la plus ancienne.
  List<JournalEntry> get newestFirst {
    final sortedEntries = [...entries];
    sortedEntries.sort(_compareNewestFirst);
    return sortedEntries;
  }

  static int _compareNewestFirst(JournalEntry first, JournalEntry second) {
    return second.writtenAt.compareTo(first.writtenAt);
  }

  /// La note [entryId], ou `null` si elle n'existe pas.
  JournalEntry? findEntry(String entryId) {
    for (final entry in entries) {
      if (entry.id == entryId) {
        return entry;
      }
    }
    return null;
  }

  /// Nouveau journal avec une note écrite à [writtenAt].
  Journal withNewEntry({
    required String title,
    required String text,
    required DateTime writtenAt,
  }) {
    final newEntry = JournalEntry(
      id: '${_highestNumericId() + 1}',
      title: title,
      text: text,
      writtenAt: writtenAt.toUtc(),
    );
    return Journal([...entries, newEntry]);
  }

  /// Nouveau journal où la note [entryId] a un nouveau titre et un nouveau texte.
  Journal withEntryChanged(
    String entryId, {
    required String title,
    required String text,
  }) {
    final updatedEntries = <JournalEntry>[];
    for (final entry in entries) {
      if (entry.id == entryId) {
        updatedEntries.add(entry.withContent(title: title, text: text));
      } else {
        updatedEntries.add(entry);
      }
    }
    return Journal(updatedEntries);
  }

  /// Nouveau journal sans la note [entryId].
  Journal withoutEntry(String entryId) {
    final remainingEntries = <JournalEntry>[];
    for (final entry in entries) {
      if (entry.id != entryId) {
        remainingEntries.add(entry);
      }
    }
    return Journal(remainingEntries);
  }

  int _highestNumericId() {
    var highestId = 0;
    for (final entry in entries) {
      final numericId = int.tryParse(entry.id);
      if (numericId != null && numericId > highestId) {
        highestId = numericId;
      }
    }
    return highestId;
  }

  Map<String, Object?> toData() {
    final rawEntries = <Map<String, Object?>>[];
    for (final entry in entries) {
      rawEntries.add(entry.toData());
    }
    return {_entriesKey: rawEntries};
  }
}
