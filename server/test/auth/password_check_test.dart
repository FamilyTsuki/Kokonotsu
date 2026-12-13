import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

import 'fast_password_algorithm.dart';

void main() {
  test('accepts the right password', () async {
    final check = await PasswordCheck.fromPassword(
      'correct horse',
      algorithm: fastPasswordAlgorithm,
    );

    expect(await check.matches('correct horse'), isTrue);
  });

  test('rejects a wrong password', () async {
    final check = await PasswordCheck.fromPassword(
      'correct horse',
      algorithm: fastPasswordAlgorithm,
    );

    expect(await check.matches('battery staple'), isFalse);
  });
}
