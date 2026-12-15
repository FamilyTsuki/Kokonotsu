import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import 'notification.dart';
import 'notifier.dart';

const _titleField = 'title';
const _messageField = 'message';
const _defaultTitle = 'Kokonotsu';

/// Route qui permet à un script ou une IA d'envoyer une notification.
class NotificationRoutes {
  NotificationRoutes(this.notifier);

  final Notifier notifier;

  void register(Router router) {
    router.post('/notifications', _sendNotification);
  }

  Future<Response> _sendNotification(Request request) async {
    if (!notifier.hasChannels) {
      return errorResponse(
        HttpStatus.serviceUnavailable,
        'No notification channel is configured.',
      );
    }

    final body = await readJsonObject(request);
    if (body == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Request body must be a JSON object.',
      );
    }
    final message = body[_messageField];
    if (message is! String || message.trim().isEmpty) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_messageField" must be a non-empty string.',
      );
    }
    final title = body[_titleField];
    if (title != null && title is! String) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_titleField" must be a string.',
      );
    }

    final report = await notifier.send(
      Notification(title: _titleOrDefault(title), message: message.trim()),
    );
    return _reportResponse(report);
  }

  String _titleOrDefault(Object? title) {
    if (title is String && title.trim().isNotEmpty) {
      return title.trim();
    }
    return _defaultTitle;
  }

  Response _reportResponse(NotificationReport report) {
    if (!report.hasFailures) {
      return jsonResponse(HttpStatus.ok, {'sent': report.sentChannels});
    }

    final failures = <Map<String, String>>[];
    for (final failure in report.failures) {
      failures.add({'channel': failure.channelName, 'error': failure.message});
    }
    return jsonResponse(HttpStatus.badGateway, {
      'error': 'Some channels failed: ${report.failures.join(', ')}',
      'sent': report.sentChannels,
      'failed': failures,
    });
  }
}
