const _idKey = 'id';
const _titleKey = 'title';
const _textKey = 'text';
const _writtenAtKey = 'written_at';

/// Une note du journal, datée du moment où elle a été écrite.
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.text,
    required this.writtenAt,
  });

  factory JournalEntry.fromData(Object? data, int index) {
    if (data is! Map) {
      throw FormatException('Entry $index must be an object.');
    }
    return JournalEntry(
      id: _readString(data, _idKey, index),
      title: _readString(data, _titleKey, index),
      text: _readString(data, _textKey, index),
      writtenAt: _readWrittenAt(data, index),
    );
  }

  static String _readString(Map<Object?, Object?> data, String key, int index) {
    final value = data[key];
    if (value is! String) {
      throw FormatException('Entry $index: field "$key" must be a string.');
    }
    return value;
  }

  static DateTime _readWrittenAt(Map<Object?, Object?> data, int index) {
    final rawDate = _readString(data, _writtenAtKey, index);
    final writtenAt = DateTime.tryParse(rawDate);
    if (writtenAt == null) {
      throw FormatException(
        'Entry $index: field "$_writtenAtKey" must be an ISO 8601 date.',
      );
    }
    return writtenAt.toUtc();
  }

  final String id;
  final String title;
  final String text;
  final DateTime writtenAt;

  JournalEntry withContent({required String title, required String text}) {
    return JournalEntry(id: id, title: title, text: text, writtenAt: writtenAt);
  }

  Map<String, Object?> toData() {
    return {
      _idKey: id,
      _titleKey: title,
      _textKey: text,
      _writtenAtKey: writtenAt.toUtc().toIso8601String(),
    };
  }
}
