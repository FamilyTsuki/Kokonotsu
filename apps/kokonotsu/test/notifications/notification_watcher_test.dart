import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/notifications/desktop_notifier.dart';
import 'package:kokonotsu/notifications/notification_watcher.dart';
import 'package:kokonotsu/storage/local_store.dart';
import 'package:kokonotsu/sync/syncer.dart';
import 'package:kokonotsu_client/testing.dart';

import '../support/test_app.dart';
import '../support/test_store.dart';

class RecordingDesktopNotifier implements DesktopNotifier {
  final List<String> shownMessages = [];

  @override
  Future<void> show({required String title, required String message}) async {
    shownMessages.add('$title: $message');
  }
}

class Watched {
  Watched(this.server) {
    store = openTestStore();
    syncer = Syncer(store: store, session: buildSignedInSession(server));
    watcher = NotificationWatcher(
      syncer: syncer,
      store: store,
      desktopNotifier: notifier,
    );
  }

  final FakeServer server;
  final notifier = RecordingDesktopNotifier();
  late final LocalStore store;
  late final Syncer syncer;
  late final NotificationWatcher watcher;
}

void sendNotification(FakeServer server, String message) {
  server.notifications.add({'title': 'Kokonotsu', 'message': message});
}

void main() {
  test('the first check only remembers the existing notifications', () async {
    final server = FakeServer();
    sendNotification(server, 'Ancienne');
    final watched = Watched(server);

    await watched.watcher.checkNow();

    expect(watched.notifier.shownMessages, isEmpty);
    expect(await watched.store.readSeenNotificationNumber(), 1);
  });

  test('shows each new notification once, in order', () async {
    final server = FakeServer();
    final watched = Watched(server);
    await watched.watcher.checkNow();

    sendNotification(server, 'Rappel : CLI');
    sendNotification(server, 'Build fini');
    await watched.watcher.checkNow();
    await watched.watcher.checkNow();

    expect(watched.notifier.shownMessages, [
      'Kokonotsu: Rappel : CLI',
      'Kokonotsu: Build fini',
    ]);
  });

  test('checks after each successful sync', () async {
    final server = FakeServer();
    final watched = Watched(server);
    await watched.watcher.checkNow();
    watched.watcher.start();

    sendNotification(server, 'Salut');
    await watched.syncer.sync();
    await watched.watcher.checkNow();
    watched.watcher.stop();

    expect(watched.notifier.shownMessages, ['Kokonotsu: Salut']);
  });

  test('keeps the notifications for later when offline', () async {
    final server = FakeServer();
    final watched = Watched(server);
    await watched.watcher.checkNow();
    sendNotification(server, 'Salut');
    server.offline = true;

    await watched.watcher.checkNow();
    server.offline = false;
    await watched.watcher.checkNow();

    expect(watched.notifier.shownMessages, ['Kokonotsu: Salut']);
  });
}
