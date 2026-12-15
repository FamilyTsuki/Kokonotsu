import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

void main() {
  test('formats progress as a rounded percentage', () {
    expect(formatProgress(0.425), '43 %');
  });

  test('shows a dash when there is no progress', () {
    expect(formatProgress(null), '—');
  });
}
