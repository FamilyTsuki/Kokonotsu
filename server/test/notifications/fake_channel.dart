import 'package:kokonotsu_server/kokonotsu_server.dart';

/// Canal de test qui garde les notifications, ou échoue si demandé.
class FakeChannel implements NotificationChannel {
  FakeChannel(this.name, {this.fails = false});

  @override
  final String name;
  final bool fails;
  final List<Notification> sent = [];

  @override
  Future<void> send(Notification notification) async {
    if (fails) {
      throw NotificationException(name, 'unreachable');
    }
    sent.add(notification);
  }
}
