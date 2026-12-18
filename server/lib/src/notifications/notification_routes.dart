import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json_http.dart';
import 'notification.dart';
import 'notification_inbox.dart';
import 'notifier.dart';

const _titleField = 'title';
const _messageField = 'message';
const _defaultTitle = 'Kokonotsu';
const _afterParameter = 'after';
const _firstNumber = 0;
const _pageSize = 50;

/// Routes pour envoyer une notification (script, IA) et pour que les
/// appareils récupèrent celles qu'ils n'ont pas encore affichées.
class NotificationRoutes {
  NotificationRoutes(this.notifier, {required this.inbox});

  final Notifier notifier;
  final NotificationInbox inbox;

  void register(Router router) {
    router.post('/notifications', _sendNotification);
    router.get('/notifications', _listNotifications);
  }

  Future<Response> _listNotifications(Request request) async {
    final afterNumber = _readAfterNumber(request);
    if (afterNumber == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Query parameter "$_afterParameter" must be a number of 0 or more.',
      );
    }

    final page = await inbox.listAfter(afterNumber, limit: _pageSize);
    final notifications = <Map<String, Object?>>[];
    for (final notification in page.notifications) {
      notifications.add(notification.toJson());
    }
    return jsonResponse(HttpStatus.ok, {
      'notifications': notifications,
      'last_number': page.lastNumber,
    });
  }

  int? _readAfterNumber(Request request) {
    final text = request.url.queryParameters[_afterParameter];
    if (text == null) {
      return _firstNumber;
    }
    final number = int.tryParse(text);
    if (number == null || number < _firstNumber) {
      return null;
    }
    return number;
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
