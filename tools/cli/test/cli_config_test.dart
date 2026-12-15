import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:test/test.dart';

void main() {
  test('reads the token and uses the local server by default', () {
    final config = CliConfig.fromEnvironment({tokenVariable: 'koko_abc'});

    expect(config.token, 'koko_abc');
    expect(config.serverUrl, Uri.parse('http://localhost:8080'));
  });

  test('reads the server url from the environment', () {
    final config = CliConfig.fromEnvironment({
      tokenVariable: 'koko_abc',
      serverUrlVariable: 'https://koko.example.org',
    });

    expect(config.serverUrl, Uri.parse('https://koko.example.org'));
  });

  test('refuses to run without a token', () {
    void read() {
      CliConfig.fromEnvironment({});
    }

    expect(read, throwsA(isA<Exception>()));
  });
}
