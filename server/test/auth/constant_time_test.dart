import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

void main() {
  test('equal bytes are equal', () {
    expect(constantTimeEquals([1, 2, 3], [1, 2, 3]), isTrue);
  });

  test('different bytes are not equal', () {
    expect(constantTimeEquals([1, 2, 3], [1, 2, 4]), isFalse);
  });

  test('bytes of different lengths are not equal', () {
    expect(constantTimeEquals([1, 2], [1, 2, 3]), isFalse);
  });
}
