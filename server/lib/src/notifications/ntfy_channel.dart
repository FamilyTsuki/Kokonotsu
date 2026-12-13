import 'package:http/http.dart' as http;

import 'notification.dart';
import 'notification_channel.dart';

/// Notifications push via ntfy (https://ntfy.sh ou un serveur à soi).
class NtfyChannel implements NotificationChannel {
  NtfyChannel({required this.httpClient, required this.topicUrl, this.token});

  final http.Client httpClient;

  /// Adresse du topic, par exemple `https://ntfy.sh/mon-topic`.
  final Uri topicUrl;
  final String? token;

  @override
  String get name {
    return 'ntfy';
  }

  @override
  Future<void> send(Notification notification) async {
    final headers = <String, String>{};
    final accessToken = token;
    if (accessToken != null) {
      headers['authorization'] = 'Bearer $accessToken';
    }

    await postJson(
      httpClient,
      topicUrl.replace(path: '/'),
      {
        'topic': topicUrl.pathSegments.last,
        'title': notification.title,
        'message': notification.message,
      },
      channelName: name,
      headers: headers,
    );
  }
}
