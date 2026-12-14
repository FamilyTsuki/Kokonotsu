import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

List<String> channelNames(Map<String, String> environment) {
  Future<http.Response> neverCalled(http.Request request) async {
    throw StateError('No request expected.');
  }

  final names = <String>[];
  for (final channel in buildNotificationChannels(
    environment,
    MockClient(neverCalled),
  )) {
    names.add(channel.name);
  }
  return names;
}

void main() {
  test('no variable means no channel', () {
    expect(channelNames({}), isEmpty);
  });

  test('each variable turns its channel on', () {
    final names = channelNames({
      ntfyUrlVariable: 'https://ntfy.sh/kokonotsu',
      discordWebhookVariable: 'https://discord.com/api/webhooks/1/abc',
      telegramBotTokenVariable: '123:abc',
      telegramChatIdVariable: '42',
    });

    expect(names, ['ntfy', 'discord', 'telegram']);
  });

  test('telegram needs both its token and its chat id', () {
    void build() {
      channelNames({telegramBotTokenVariable: '123:abc'});
    }

    expect(build, throwsStateError);
  });

  test('the ntfy url must name a topic', () {
    void build() {
      channelNames({ntfyUrlVariable: 'https://ntfy.sh/'});
    }

    expect(build, throwsStateError);
  });
}
