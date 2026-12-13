import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

void main() {
  test('a secret starts with the koko prefix', () {
    expect(generateTokenSecret(), startsWith('koko_'));
  });

  test('two secrets are different', () {
    expect(generateTokenSecret(), isNot(generateTokenSecret()));
  });

  test('hashing the same secret gives the same hash', () async {
    final secret = generateTokenSecret();

    expect(await hashTokenSecret(secret), await hashTokenSecret(secret));
  });

  test('the hash is a sha-256 in hexadecimal', () async {
    final hash = await hashTokenSecret('koko_test');

    expect(hash, matches(RegExp(r'^[0-9a-f]{64}$')));
  });
}
