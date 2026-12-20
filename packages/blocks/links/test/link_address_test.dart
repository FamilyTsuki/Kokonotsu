import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:test/test.dart';

void main() {
  test('adds https to an address without a scheme', () {
    expect(
      normalizeLinkAddress(' github.com/familytsuki '),
      'https://github.com/familytsuki',
    );
  });

  test('keeps an address with a scheme', () {
    expect(
      normalizeLinkAddress('http://192.168.1.20:8080'),
      'http://192.168.1.20:8080',
    );
  });

  test('rejects an empty or invalid address', () {
    expect(() => normalizeLinkAddress('  '), throwsFormatException);
    expect(() => normalizeLinkAddress('https://'), throwsFormatException);
  });
}
