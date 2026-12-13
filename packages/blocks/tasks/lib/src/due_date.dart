const _isoDatePattern = r'^(\d{4})-(\d{2})-(\d{2})$';
const _yearGroup = 1;
const _monthGroup = 2;
const _dayGroup = 3;
const _monthWidth = 2;
const _yearWidth = 4;

/// Jour d'échéance d'une tâche, sans heure.
class DueDate implements Comparable<DueDate> {
  const DueDate(this.year, this.month, this.day);

  factory DueDate.fromDateTime(DateTime dateTime) {
    return DueDate(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Lit une date au format `AAAA-MM-JJ`.
  factory DueDate.parse(String text) {
    final match = RegExp(_isoDatePattern).firstMatch(text);
    if (match == null) {
      throw FormatException('Date "$text" must look like 2026-12-31.');
    }
    final year = int.parse(match.group(_yearGroup)!);
    final month = int.parse(match.group(_monthGroup)!);
    final day = int.parse(match.group(_dayGroup)!);

    final checked = DateTime.utc(year, month, day);
    if (checked.month != month || checked.day != day) {
      throw FormatException('Date "$text" does not exist.');
    }
    return DueDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  DueDate addDays(int days) {
    return DueDate.fromDateTime(DateTime.utc(year, month, day + days));
  }

  /// La date au format `AAAA-MM-JJ`.
  String toIso() {
    final yearText = '$year'.padLeft(_yearWidth, '0');
    final monthText = '$month'.padLeft(_monthWidth, '0');
    final dayText = '$day'.padLeft(_monthWidth, '0');
    return '$yearText-$monthText-$dayText';
  }

  @override
  int compareTo(DueDate other) {
    return toIso().compareTo(other.toIso());
  }

  @override
  bool operator ==(Object other) {
    return other is DueDate && other.toIso() == toIso();
  }

  @override
  int get hashCode {
    return toIso().hashCode;
  }

  @override
  String toString() {
    return toIso();
  }
}
