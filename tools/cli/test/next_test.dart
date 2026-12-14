import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

FakeServer serverWithTasks() {
  final server = FakeServer();
  final kokonotsuId = server.addProject('Kokonotsu');
  server.addTasksBlock(kokonotsuId, [
    {'id': '1', 'title': 'Bloc métriques', 'done': false, 'due': null},
  ]);
  final gladosId = server.addProject('GLaDOS');
  server.addTasksBlock(gladosId, [
    {'id': '3', 'title': 'Entraîner le 4B', 'done': false, 'due': '2026-12-20'},
  ]);
  return server;
}

void main() {
  test('lists the next tasks, the urgent ones first', () async {
    final run = await runAgainst(serverWithTasks(), ['next']);

    expect(run.exitCode, successExitCode);
    expect(
      run.output,
      '2026-12-20  GLaDOS #3  Entraîner le 4B\n'
      'sans date   Kokonotsu #1  Bloc métriques\n',
    );
  });

  test('shows only the first tasks with a limit', () async {
    final run = await runAgainst(serverWithTasks(), ['next', '-n', '1']);

    expect(run.output, '2026-12-20  GLaDOS #3  Entraîner le 4B\n');
  });

  test('refuses a limit that is not a positive number', () async {
    final run = await runAgainst(serverWithTasks(), ['next', '-n', '0']);

    expect(run.exitCode, usageExitCode);
  });

  test('says when there is nothing to do', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['next']);

    expect(run.output, 'Rien à faire.\n');
  });
}
