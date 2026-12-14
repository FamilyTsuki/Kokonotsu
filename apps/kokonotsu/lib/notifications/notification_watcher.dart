import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';

import '../storage/local_store.dart';
import '../sync/syncer.dart';
import 'desktop_notifier.dart';

/// Affiche sur le bureau les notifications du serveur pas encore vues, après
/// chaque synchronisation réussie.
///
/// Au tout premier passage, retient seulement la dernière notification pour
/// ne pas afficher d'un coup tout l'historique.
class NotificationWatcher {
  NotificationWatcher({
    required this.syncer,
    required this.store,
    required this.desktopNotifier,
  });

  final Syncer syncer;
  final LocalStore store;
  final DesktopNotifier desktopNotifier;

  Future<void>? _currentCheck;

  void start() {
    syncer.addListener(_checkAfterSync);
  }

  void stop() {
    syncer.removeListener(_checkAfterSync);
  }

  void _checkAfterSync() {
    if (syncer.problem != null) {
      return;
    }
    checkNow();
  }

  /// Va chercher les nouvelles notifications. Une seule recherche à la fois.
  Future<void> checkNow() {
    final currentCheck = _currentCheck;
    if (currentCheck != null) {
      return currentCheck;
    }
    final check = _checkReportingErrors();
    _currentCheck = check;
    return check;
  }

  Future<void> _checkReportingErrors() async {
    try {
      await _showNewNotifications();
    } on ApiException catch (error) {
      debugPrint('Could not read notifications: ${error.message}');
    } on http.ClientException catch (error) {
      debugPrint('Could not read notifications: ${error.message}');
    } on DesktopNotificationException catch (error) {
      debugPrint('Could not show a notification: $error');
    } finally {
      _currentCheck = null;
    }
  }

  Future<void> _showNewNotifications() async {
    final seenNumber = await store.readSeenNotificationNumber();
    final apiClient = syncer.session.apiClient;
    if (seenNumber == null) {
      final feed = await apiClient.listNotifications(afterNumber: 0);
      await store.saveSeenNotificationNumber(feed.lastNumber);
      return;
    }

    var feed = await apiClient.listNotifications(afterNumber: seenNumber);
    while (feed.notifications.isNotEmpty) {
      final lastShownNumber = await _showAll(feed.notifications);
      feed = await apiClient.listNotifications(afterNumber: lastShownNumber);
    }
  }

  /// Affiche [notifications] dans l'ordre et renvoie le numéro de la dernière.
  Future<int> _showAll(List<ReceivedNotification> notifications) async {
    var lastShownNumber = 0;
    for (final notification in notifications) {
      await desktopNotifier.show(
        title: notification.title,
        message: notification.message,
      );
      await store.saveSeenNotificationNumber(notification.number);
      lastShownNumber = notification.number;
    }
    return lastShownNumber;
  }
}
