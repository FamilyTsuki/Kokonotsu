import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/home/home_shell.dart';
import 'package:kokonotsu/next_tasks/next_tasks_screen.dart';
import 'package:kokonotsu/projects/projects_controller.dart';
import 'package:kokonotsu/theme/theme_choice.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

Future<void> openNextTasks(WidgetTester tester, FakeServer server) async {
  final controller = ProjectsController(
    data: buildAppData(server),
    widgetPublisher: const NoWidgetPublisher(),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: HomeShell(
        projectsController: controller,
        themeChoice: ThemeChoice(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('À faire'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the open tasks with their project', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('GLaDOS');
    server.addTasksBlock(projectId, [
      {
        'id': '1',
        'title': 'Entraîner le 4B',
        'done': false,
        'due': '2026-12-20',
      },
    ]);

    await openNextTasks(tester, server);

    expect(find.byType(NextTasksScreen), findsOneWidget);
    expect(find.text('Entraîner le 4B'), findsOneWidget);
    expect(find.text('GLaDOS · Échéance : 20/12/2026'), findsOneWidget);
  });

  testWidgets('checking a task removes it and offers to undo', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Bloc métriques', 'done': false, 'due': null},
    ]);
    await openNextTasks(tester, server);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.text('Rien à faire.'), findsOneWidget);
    expect(find.text('« Bloc métriques » faite'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Bloc métriques'), findsOneWidget);
  });
}
