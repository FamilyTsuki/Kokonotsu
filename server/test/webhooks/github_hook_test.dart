import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

import 'webhook_test_server.dart';

const _pushBody =
    '{"ref": "refs/heads/main", '
    '"commits": [{"message": "feat: add webhooks"}], '
    '"repository": {"full_name": "familytsuki/kokonotsu"}}';

Future<String> githubSignature(String body) async {
  final mac = await Hmac.sha256().calculateMac(
    utf8.encode(body),
    secretKey: SecretKey(utf8.encode(webhookSecret)),
  );
  return 'sha256=${toHex(mac.bytes)}';
}

Future<Map<String, String>> githubHeaders(String event, String body) async {
  return {
    githubEventHeader: event,
    githubSignatureHeader: await githubSignature(body),
    'content-type': 'application/json',
  };
}

void main() {
  test('writes a signed push in the project journal', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook(format: 'github');

    final response = await server.send(
      'POST',
      hookPath,
      body: _pushBody,
      headers: await githubHeaders('push', _pushBody),
    );

    expect(response.statusCode, HttpStatus.created);
    final entry = (await server.journalEntries()).single;
    expect(entry.title, 'familytsuki/kokonotsu : 1 commit sur main');
    expect(entry.text, 'feat: add webhooks');
  });

  test('answers a ping without writing anything', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook(format: 'github', notify: true);
    const pingBody = '{"zen": "Keep it simple."}';

    final response = await server.send(
      'POST',
      hookPath,
      body: pingBody,
      headers: await githubHeaders('ping', pingBody),
    );

    expect(response.statusCode, HttpStatus.noContent);
    expect(await server.journalEntries(), isEmpty);
    expect(server.channel.sent, isEmpty);
  });

  test('refuses a push signed with another body', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook(format: 'github');

    final response = await server.send(
      'POST',
      hookPath,
      body: _pushBody,
      headers: await githubHeaders('push', '{}'),
    );

    expect(response.statusCode, HttpStatus.unauthorized);
    expect(await server.journalEntries(), isEmpty);
  });

  test('a github webhook does not accept the plain secret header', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook(format: 'github');

    final response = await server.send(
      'POST',
      hookPath,
      body: _pushBody,
      headers: {webhookSecretHeader: webhookSecret, githubEventHeader: 'push'},
    );

    expect(response.statusCode, HttpStatus.unauthorized);
  });

  test('asks for json when github sends a form', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook(format: 'github');
    const formBody = 'payload=%7B%7D';

    final response = await server.send(
      'POST',
      hookPath,
      body: formBody,
      headers: await githubHeaders('push', formBody),
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });
}
