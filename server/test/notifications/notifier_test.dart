import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

import 'fake_channel.dart';

void main() {
  test('sends to every channel even when one fails', () async {
    final ntfy = FakeChannel('ntfy');
    final discord = FakeChannel('discord', fails: true);
    final telegram = FakeChannel('telegram');
    final notifier = Notifier([ntfy, discord, telegram]);

    final report = await notifier.send(
      const Notification(title: 'Kokonotsu', message: 'Salut'),
    );

    expect(report.sentChannels, ['ntfy', 'telegram']);
    expect(report.failures.single.channelName, 'discord');
    expect(telegram.sent.single.message, 'Salut');
  });
}
