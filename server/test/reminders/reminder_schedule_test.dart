import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

void main() {
  test('reminds at 8 by default', () {
    expect(readReminderHour({}), 8);
  });

  test('reads the reminder hour from the environment', () {
    expect(readReminderHour({reminderHourVariable: '19'}), 19);
  });

  test('rejects an hour that does not exist', () {
    void read() {
      readReminderHour({reminderHourVariable: '25'});
    }

    expect(read, throwsArgumentError);
  });
}
