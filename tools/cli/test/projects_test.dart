import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('lists projects with their progress', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'CLI', 'done': false},
    ]);

    final run = await runAgainst(server, ['projects']);

    expect(run.exitCode, successExitCode);
    expect(run.output, ' 50 %  Kokonotsu  ($projectId)\n');
  });

  test('says when there is no project', () async {
    final run = await runAgainst(FakeServer(), ['projects']);

    expect(run.output, 'Aucun projet.\n');
  });
}
