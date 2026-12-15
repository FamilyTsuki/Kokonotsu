import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('sends a notification', () async {
    final fakeServer = FakeServer();
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'notify', {
      'title': 'Claude',
      'message': 'Serveur MCP fini',
    });

    expect(resultJson(result), {
      'sent': ['ntfy'],
    });
    expect(fakeServer.notifications.single, {
      'message': 'Serveur MCP fini',
      'title': 'Claude',
    });
  });
}
