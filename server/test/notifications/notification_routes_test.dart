import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

import 'fake_channel.dart';

Future<Response> postNotification(
  List<NotificationChannel> channels,
  Object? body,
) async {
  final router = Router();
  NotificationRoutes(
    Notifier(channels),
    inbox: InMemoryNotificationInbox(),
  ).register(router);
  return router.call(
    Request(
      'POST',
      Uri.parse('http://localhost/notifications'),
      body: jsonEncode(body),
    ),
  );
}

Future<Response> getNotifications(NotificationInbox inbox, String query) {
  final router = Router();
  NotificationRoutes(const Notifier([]), inbox: inbox).register(router);
  return router.call(
    Request('GET', Uri.parse('http://localhost/notifications$query')),
  );
}

Future<Object?> readBody(Response response) async {
  return jsonDecode(await response.readAsString());
}

void main() {
  test('sends the message with a default title', () async {
    final channel = FakeChannel('ntfy');

    final response = await postNotification([channel], {'message': 'Salut'});

    expect(response.statusCode, HttpStatus.ok);
    expect(await readBody(response), {
      'sent': ['ntfy'],
    });
    expect(channel.sent.single.title, 'Kokonotsu');
    expect(channel.sent.single.message, 'Salut');
  });

  test('uses the given title', () async {
    final channel = FakeChannel('ntfy');

    await postNotification([channel], {'title': 'Claude', 'message': 'Fini'});

    expect(channel.sent.single.title, 'Claude');
  });

  test('rejects a missing message', () async {
    final response = await postNotification(
      [FakeChannel('ntfy')],
      {'title': 'Claude'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('says when no channel is configured', () async {
    final response = await postNotification([], {'message': 'Salut'});

    expect(response.statusCode, HttpStatus.serviceUnavailable);
  });

  test('reports the channels that failed', () async {
    final response = await postNotification(
      [FakeChannel('ntfy'), FakeChannel('discord', fails: true)],
      {'message': 'Salut'},
    );

    final body = await readBody(response) as Map;
    expect(response.statusCode, HttpStatus.badGateway);
    expect(body['sent'], ['ntfy']);
    expect(body['failed'], [
      {'channel': 'discord', 'error': 'unreachable'},
    ]);
  });

  test('lists the kept notifications after a number', () async {
    final inbox = InMemoryNotificationInbox();
    final sentAt = DateTime.utc(2026, 12, 14, 9);
    await inbox.add(const Notification(title: 'A', message: '1'), sentAt);
    await inbox.add(const Notification(title: 'B', message: '2'), sentAt);

    final response = await getNotifications(inbox, '?after=1');

    expect(response.statusCode, HttpStatus.ok);
    expect(await readBody(response), {
      'notifications': [
        {
          'number': 2,
          'title': 'B',
          'message': '2',
          'sent_at': '2026-12-14T09:00:00.000Z',
        },
      ],
      'last_number': 2,
    });
  });

  test('lists every notification without a number', () async {
    final inbox = InMemoryNotificationInbox();
    await inbox.add(
      const Notification(title: 'A', message: '1'),
      DateTime.utc(2026, 12, 14),
    );

    final response = await getNotifications(inbox, '');

    final body = await readBody(response) as Map;
    expect(body['notifications'], hasLength(1));
  });

  test('refuses a number that is not one', () async {
    final response = await getNotifications(
      InMemoryNotificationInbox(),
      '?after=hier',
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });
}
