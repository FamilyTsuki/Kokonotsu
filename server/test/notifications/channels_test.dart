import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

const notification = Notification(title: 'Kokonotsu', message: 'Tâche faite');

/// Client HTTP qui garde la dernière requête et répond [statusCode].
class RecordingClient {
  RecordingClient({this.statusCode = 200});

  final int statusCode;
  http.Request? lastRequest;

  MockClient get client {
    Future<http.Response> handle(http.Request request) async {
      lastRequest = request;
      return http.Response('{}', statusCode);
    }

    return MockClient(handle);
  }

  Object? get lastBody {
    return jsonDecode(lastRequest!.body);
  }
}

void main() {
  test('ntfy publishes the topic as json to the server root', () async {
    final recorder = RecordingClient();
    final channel = NtfyChannel(
      httpClient: recorder.client,
      topicUrl: Uri.parse('https://ntfy.sh/kokonotsu-test'),
      token: 'tk_abc',
    );

    await channel.send(notification);

    expect(recorder.lastRequest!.url, Uri.parse('https://ntfy.sh/'));
    expect(recorder.lastRequest!.headers['authorization'], 'Bearer tk_abc');
    expect(recorder.lastBody, {
      'topic': 'kokonotsu-test',
      'title': 'Kokonotsu',
      'message': 'Tâche faite',
    });
  });

  test('discord posts the message to the webhook', () async {
    final recorder = RecordingClient();
    final webhookUrl = Uri.parse('https://discord.com/api/webhooks/1/abc');
    final channel = DiscordChannel(
      httpClient: recorder.client,
      webhookUrl: webhookUrl,
    );

    await channel.send(notification);

    expect(recorder.lastRequest!.url, webhookUrl);
    expect(recorder.lastBody, {'content': '**Kokonotsu**\nTâche faite'});
  });

  test('telegram sends the message to the chat', () async {
    final recorder = RecordingClient();
    final channel = TelegramChannel(
      httpClient: recorder.client,
      botToken: '123:abc',
      chatId: '42',
    );

    await channel.send(notification);

    expect(
      recorder.lastRequest!.url,
      Uri.parse('https://api.telegram.org/bot123:abc/sendMessage'),
    );
    expect(recorder.lastBody, {
      'chat_id': '42',
      'text': 'Kokonotsu\nTâche faite',
    });
  });

  test('an error response becomes a notification exception', () async {
    final recorder = RecordingClient(statusCode: 404);
    final channel = DiscordChannel(
      httpClient: recorder.client,
      webhookUrl: Uri.parse('https://discord.com/api/webhooks/1/abc'),
    );

    await expectLater(
      channel.send(notification),
      throwsA(isA<NotificationException>()),
    );
  });
}
