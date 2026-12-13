import 'package:http/http.dart' as http;

import 'notification.dart';
import 'notification_channel.dart';

/// Messages dans un salon Discord, via un webhook.
class DiscordChannel implements NotificationChannel {
  DiscordChannel({required this.httpClient, required this.webhookUrl});

  final http.Client httpClient;
  final Uri webhookUrl;

  @override
  String get name {
    return 'discord';
  }

  @override
  Future<void> send(Notification notification) async {
    await postJson(httpClient, webhookUrl, {
      'content': '**${notification.title}**\n${notification.message}',
    }, channelName: name);
  }
}
