import 'notification.dart';
import 'notification_channel.dart';

/// Résultat d'un envoi sur tous les canaux.
class NotificationReport {
  const NotificationReport({
    required this.sentChannels,
    required this.failures,
  });

  final List<String> sentChannels;
  final List<NotificationException> failures;

  bool get hasFailures {
    return failures.isNotEmpty;
  }
}

/// Envoie une notification sur tous les canaux configurés.
class Notifier {
  const Notifier(this.channels);

  final List<NotificationChannel> channels;

  bool get hasChannels {
    return channels.isNotEmpty;
  }

  /// Envoie sur chaque canal, même si l'un d'eux échoue.
  Future<NotificationReport> send(Notification notification) async {
    final sentChannels = <String>[];
    final failures = <NotificationException>[];
    for (final channel in channels) {
      try {
        await channel.send(notification);
        sentChannels.add(channel.name);
      } on NotificationException catch (error) {
        failures.add(error);
      }
    }
    return NotificationReport(sentChannels: sentChannels, failures: failures);
  }
}
