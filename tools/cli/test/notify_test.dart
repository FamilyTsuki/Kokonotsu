import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('sends a notification with a title', () async {
    final server = FakeServer();

    final run = await runAgainst(server, [
      'notify',
      '--title',
      'Claude',
      'Serveur',
      'MCP',
      'fini',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Notification envoyée : ntfy\n');
    expect(server.notifications.single, {
      'message': 'Serveur MCP fini',
      'title': 'Claude',
    });
  });

  test('sends a notification without a title', () async {
    final server = FakeServer();

    await runAgainst(server, ['notify', 'Salut']);

    expect(server.notifications.single, {'message': 'Salut'});
  });
}
