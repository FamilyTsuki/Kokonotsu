import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:test/test.dart';

void main() {
  test('reads the token and uses the local server by default', () {
    final config = ClientConfig.fromEnvironment({tokenVariable: 'koko_abc'});

    expect(config.token, 'koko_abc');
    expect(config.serverUrl, Uri.parse('http://localhost:8080'));
  });

  test('reads the server url from the environment', () {
    final config = ClientConfig.fromEnvironment({
      tokenVariable: 'koko_abc',
      serverUrlVariable: 'https://koko.example.org',
    });

    expect(config.serverUrl, Uri.parse('https://koko.example.org'));
  });

  test('refuses to run without a token', () {
    void read() {
      ClientConfig.fromEnvironment({});
    }

    expect(read, throwsA(isA<ClientConfigException>()));
  });
}
