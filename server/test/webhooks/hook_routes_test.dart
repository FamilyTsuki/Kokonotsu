import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

import 'webhook_test_server.dart';

const _secretHeaders = {webhookSecretHeader: webhookSecret};
const _jsonHeaders = {
  webhookSecretHeader: webhookSecret,
  'content-type': 'application/json',
};

void main() {
  test('writes a json message in the project journal', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    final response = await server.send(
      'POST',
      hookPath,
      body: {'title': 'Build passed', 'text': 'main · 3 min'},
      headers: _jsonHeaders,
    );

    expect(response.statusCode, HttpStatus.created);
    final entry = (await server.journalEntries()).single;
    expect(entry.title, 'Build passed');
    expect(entry.text, 'main · 3 min');
    expect(
      response.headers[HttpHeaders.locationHeader],
      '/projects/$projectId/journal/${entry.id}',
    );
  });

  test('uses the webhook name when the message has no title', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    await server.send(
      'POST',
      hookPath,
      body: {'text': 'Deployed'},
      headers: _jsonHeaders,
    );

    final entry = (await server.journalEntries()).single;
    expect(entry.title, 'CI');
    expect(entry.text, 'Deployed');
  });

  test('keeps a plain text body as the note text', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    final response = await server.send(
      'POST',
      hookPath,
      body: '  Backup done\n',
      headers: _secretHeaders,
    );

    expect(response.statusCode, HttpStatus.created);
    final entry = (await server.journalEntries()).single;
    expect(entry.title, 'CI');
    expect(entry.text, 'Backup done');
  });

  test('refuses a call without the secret', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    final response = await server.send('POST', hookPath, body: 'hello');

    expect(response.statusCode, HttpStatus.unauthorized);
    expect(await server.journalEntries(), isEmpty);
  });

  test('refuses a call with a wrong secret', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    final response = await server.send(
      'POST',
      hookPath,
      body: 'hello',
      headers: {webhookSecretHeader: 'wrong'},
    );

    expect(response.statusCode, HttpStatus.unauthorized);
  });

  test('a deleted webhook no longer answers', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();
    await server.send('DELETE', '/webhooks/id-1');

    final response = await server.send(
      'POST',
      hookPath,
      body: 'hello',
      headers: _secretHeaders,
    );

    expect(response.statusCode, HttpStatus.notFound);
  });

  test('sends a notification when the webhook asks for it', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook(notify: true);

    await server.send(
      'POST',
      hookPath,
      body: {'title': 'Build failed'},
      headers: _jsonHeaders,
    );

    final notification = server.channel.sent.single;
    expect(notification.title, 'Kokonotsu');
    expect(notification.message, 'Build failed');
  });

  test('stays quiet when the webhook does not notify', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    await server.send('POST', hookPath, body: 'hello', headers: _secretHeaders);

    expect(server.channel.sent, isEmpty);
  });

  test('refuses invalid json', () async {
    final server = WebhookTestServer();
    final hookPath = await server.addWebhook();

    final response = await server.send(
      'POST',
      hookPath,
      body: '{oops',
      headers: _jsonHeaders,
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });
}
