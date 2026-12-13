import 'dart:convert';

import 'package:http/http.dart' as http;

import 'notification.dart';

const _firstErrorStatus = 300;
const _jsonContentType = 'application/json';

/// Envoi impossible sur un canal.
class NotificationException implements Exception {
  const NotificationException(this.channelName, this.message);

  final String channelName;
  final String message;

  @override
  String toString() {
    return '$channelName: $message';
  }
}

/// Un endroit où envoyer les notifications (ntfy, Discord, Telegram...).
abstract class NotificationChannel {
  String get name;

  Future<void> send(Notification notification);
}

/// Envoie [body] en JSON à [url] et lève une [NotificationException] en cas d'échec.
Future<void> postJson(
  http.Client httpClient,
  Uri url,
  Map<String, Object?> body, {
  required String channelName,
  Map<String, String> headers = const {},
}) async {
  final http.Response response;
  try {
    response = await httpClient.post(
      url,
      headers: {'content-type': _jsonContentType, ...headers},
      body: jsonEncode(body),
    );
  } on http.ClientException catch (error) {
    throw NotificationException(channelName, error.message);
  }

  if (response.statusCode >= _firstErrorStatus) {
    throw NotificationException(
      channelName,
      'HTTP ${response.statusCode}: ${response.body}',
    );
  }
}
