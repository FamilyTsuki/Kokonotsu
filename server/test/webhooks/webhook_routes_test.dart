import 'dart:io';

import 'package:test/test.dart';

import 'webhook_test_server.dart';

void main() {
  test('creates a webhook and shows its secret once', () async {
    final server = WebhookTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/webhooks',
      body: {'name': 'CI', 'project_id': projectId, 'notify': true},
    );

    expect(response.statusCode, HttpStatus.created);
    expect(response.headers[HttpHeaders.locationHeader], '/webhooks/id-1');
    expect(await readJson(response), {
      'id': 'id-1',
      'name': 'CI',
      'project_id': projectId,
      'notify': true,
      'format': 'plain',
      'created_at': '2026-12-14T09:00:00.000Z',
      'path': '/hooks/id-1',
      'secret': webhookSecret,
    });

    final listResponse = await server.send('GET', '/webhooks');
    final listed = (await readJson(listResponse) as List).single as Map;
    expect(listed.containsKey('secret'), isFalse);
  });

  test('a webhook does not notify unless asked', () async {
    final server = WebhookTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/webhooks',
      body: {'name': 'CI', 'project_id': projectId},
    );

    expect((await readJson(response) as Map)['notify'], isFalse);
  });

  test('creates a github webhook', () async {
    final server = WebhookTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/webhooks',
      body: {'name': 'GitHub', 'project_id': projectId, 'format': 'github'},
    );

    expect((await readJson(response) as Map)['format'], 'github');
  });

  test('refuses an unknown format', () async {
    final server = WebhookTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/webhooks',
      body: {'name': 'GitLab', 'project_id': projectId, 'format': 'gitlab'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
    expect(await readJson(response), {
      'error': 'Field "format" must be one of: plain, github.',
    });
  });

  test('refuses a webhook for an unknown project', () async {
    final server = WebhookTestServer();

    final response = await server.send(
      'POST',
      '/webhooks',
      body: {'name': 'CI', 'project_id': 'unknown'},
    );

    expect(response.statusCode, HttpStatus.notFound);
  });

  test('deletes a webhook', () async {
    final server = WebhookTestServer();
    await server.addProject();
    await server.send(
      'POST',
      '/webhooks',
      body: {'name': 'CI', 'project_id': projectId},
    );

    final response = await server.send('DELETE', '/webhooks/id-1');

    expect(response.statusCode, HttpStatus.noContent);
    expect(await readJson(await server.send('GET', '/webhooks')), isEmpty);
    final readResponse = await server.send('GET', '/webhooks/id-1');
    expect(readResponse.statusCode, HttpStatus.notFound);
  });
}
