import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

void main() {
  test('reads and writes the iso format', () {
    final date = DueDate.parse('2026-12-05');

    expect(date, const DueDate(2026, 12, 5));
    expect(date.toIso(), '2026-12-05');
  });

  test('rejects a badly written date', () {
    void parse() {
      DueDate.parse('05/12/2026');
    }

    expect(parse, throwsFormatException);
  });

  test('rejects a date that does not exist', () {
    void parse() {
      DueDate.parse('2026-02-30');
    }

    expect(parse, throwsFormatException);
  });

  test('adding days crosses months and years', () {
    expect(const DueDate(2026, 12, 31).addDays(1), const DueDate(2027, 1, 1));
  });

  test('keeps only the day of a date time', () {
    final date = DueDate.fromDateTime(DateTime(2026, 12, 13, 18, 30));

    expect(date, const DueDate(2026, 12, 13));
  });
}
