import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

const _twoDigits = 2;
const _textIndent = '    ';

/// Écrit les notes du journal dans [output], une par ligne, avec leur texte
/// en retrait en dessous.
void writeJournal(StringSink output, List<JournalEntry> entries) {
  if (entries.isEmpty) {
    return;
  }
  output.writeln('Journal :');
  for (final entry in entries) {
    output.writeln('${formatMoment(entry.writtenAt)}  ${entry.title}');
    if (entry.text.isNotEmpty) {
      output.writeln('$_textIndent${entry.text}');
    }
  }
}

/// Moment dans l'heure locale, au format `AAAA-MM-JJ HH:MM`.
String formatMoment(DateTime moment) {
  final local = moment.toLocal();
  final month = _pad(local.month);
  final day = _pad(local.day);
  return '${local.year}-$month-$day ${_pad(local.hour)}:${_pad(local.minute)}';
}

String _pad(int number) {
  return '$number'.padLeft(_twoDigits, '0');
}
