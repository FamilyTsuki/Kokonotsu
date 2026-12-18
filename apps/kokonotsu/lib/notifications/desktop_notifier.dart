import 'dart:io';

const _notifySendCommand = 'notify-send';
const _appNameOption = '--app-name=Kokonotsu';

/// Affiche une notification sur le bureau.
abstract class DesktopNotifier {
  Future<void> show({required String title, required String message});
}

/// Notification impossible à afficher sur le bureau.
class DesktopNotificationException implements Exception {
  const DesktopNotificationException(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}

/// Affiche les notifications avec `notify-send`, présent sur la plupart des
/// bureaux Linux.
class NotifySendNotifier implements DesktopNotifier {
  const NotifySendNotifier();

  @override
  Future<void> show({required String title, required String message}) async {
    final ProcessResult result;
    try {
      result = await Process.run(_notifySendCommand, [
        _appNameOption,
        title,
        message,
      ]);
    } on ProcessException catch (error) {
      throw DesktopNotificationException(
        '$_notifySendCommand is not available: ${error.message}',
      );
    }
    if (result.exitCode != 0) {
      throw DesktopNotificationException(
        '$_notifySendCommand failed (${result.exitCode}): ${result.stderr}',
      );
    }
  }
}
