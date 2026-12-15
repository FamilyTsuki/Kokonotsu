import 'package:http/http.dart' as http;

import 'discord_channel.dart';
import 'notification_channel.dart';
import 'ntfy_channel.dart';
import 'telegram_channel.dart';

const ntfyUrlVariable = 'KOKONOTSU_NTFY_URL';
const ntfyTokenVariable = 'KOKONOTSU_NTFY_TOKEN';
const discordWebhookVariable = 'KOKONOTSU_DISCORD_WEBHOOK_URL';
const telegramBotTokenVariable = 'KOKONOTSU_TELEGRAM_BOT_TOKEN';
const telegramChatIdVariable = 'KOKONOTSU_TELEGRAM_CHAT_ID';

/// Canaux activés par l'environnement : un canal sans variable est désactivé.
List<NotificationChannel> buildNotificationChannels(
  Map<String, String> environment,
  http.Client httpClient,
) {
  final channels = <NotificationChannel>[];

  final ntfyUrl = _read(environment, ntfyUrlVariable);
  if (ntfyUrl != null) {
    channels.add(
      NtfyChannel(
        httpClient: httpClient,
        topicUrl: _parseNtfyTopicUrl(ntfyUrl),
        token: _read(environment, ntfyTokenVariable),
      ),
    );
  }

  final discordWebhook = _read(environment, discordWebhookVariable);
  if (discordWebhook != null) {
    channels.add(
      DiscordChannel(
        httpClient: httpClient,
        webhookUrl: Uri.parse(discordWebhook),
      ),
    );
  }

  final telegramChannel = _buildTelegramChannel(environment, httpClient);
  if (telegramChannel != null) {
    channels.add(telegramChannel);
  }
  return channels;
}

TelegramChannel? _buildTelegramChannel(
  Map<String, String> environment,
  http.Client httpClient,
) {
  final botToken = _read(environment, telegramBotTokenVariable);
  final chatId = _read(environment, telegramChatIdVariable);
  if (botToken == null && chatId == null) {
    return null;
  }
  if (botToken == null || chatId == null) {
    throw StateError(
      'Telegram needs both $telegramBotTokenVariable '
      'and $telegramChatIdVariable.',
    );
  }
  return TelegramChannel(
    httpClient: httpClient,
    botToken: botToken,
    chatId: chatId,
  );
}

Uri _parseNtfyTopicUrl(String value) {
  final url = Uri.parse(value);
  if (url.pathSegments.isEmpty || url.pathSegments.last.isEmpty) {
    throw StateError(
      '$ntfyUrlVariable must end with the topic, '
      'for example https://ntfy.sh/my-topic.',
    );
  }
  return url;
}

String? _read(Map<String, String> environment, String name) {
  final value = environment[name];
  if (value == null || value.isEmpty) {
    return null;
  }
  return value;
}
