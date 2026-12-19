import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/auth/server_address.dart';

void main() {
  test('keeps a full address', () {
    final address = parseServerAddress('http://192.168.1.20:8080');

    expect(address.toString(), 'http://192.168.1.20:8080');
  });

  test('uses https when no scheme is given', () {
    expect(
      parseServerAddress('koko.example.org').toString(),
      'https://koko.example.org',
    );
  });

  test('removes spaces and the final slashes', () {
    expect(
      parseServerAddress('  https://koko.example.org//  ').toString(),
      'https://koko.example.org',
    );
  });

  test('refuses an empty address', () {
    expect(() => parseServerAddress('   '), throwsFormatException);
  });

  test('refuses another scheme', () {
    expect(
      () => parseServerAddress('ftp://koko.example.org'),
      throwsFormatException,
    );
  });
}
