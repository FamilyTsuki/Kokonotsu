import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/dates/date_label.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

const today = DueDate(2026, 12, 13);

void main() {
  test('shows the date the french way', () {
    expect(formatDate(const DueDate(2026, 1, 5)), '05/01/2026');
  });

  test('shows a moment with its local time', () {
    final moment = DateTime(2026, 12, 20, 9, 5);

    expect(formatMoment(moment.toUtc()), '20/12/2026 à 09:05');
  });

  test('something not finished after its date is late', () {
    final late = isLate(
      const DueDate(2026, 12, 12),
      finished: false,
      today: today,
    );

    expect(late, isTrue);
  });

  test('something finished or due today is not late', () {
    final finished = isLate(
      const DueDate(2026, 12, 12),
      finished: true,
      today: today,
    );
    final dueToday = isLate(today, finished: false, today: today);

    expect(finished, isFalse);
    expect(dueToday, isFalse);
  });

  test('something without date is never late', () {
    expect(isLate(null, finished: false, today: today), isFalse);
  });
}
