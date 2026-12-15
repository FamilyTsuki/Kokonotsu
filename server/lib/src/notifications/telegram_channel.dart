import 'package:http/http.dart' as http;

import 'notification.dart';
import 'notification_channel.dart';

const _telegramApiUrl = 'https://api.telegram.org';

/// Messages envoyés par un bot Telegram dans une conversation.
class TelegramChannel implements NotificationChannel {
  TelegramChannel({
    required this.httpClient,
    required this.botToken,
    required this.chatId,
  });

  final http.Client httpClient;
  final String botToken;
  final String chatId;

  @override
  String get name {
    return 'telegram';
  }

  @override
  Future<void> send(Notification notification) async {
    await postJson(
      httpClient,
      Uri.parse('$_telegramApiUrl/bot$botToken/sendMessage'),
      {
        'chat_id': chatId,
        'text': '${notification.title}\n${notification.message}',
      },
      channelName: name,
    );
  }
}
