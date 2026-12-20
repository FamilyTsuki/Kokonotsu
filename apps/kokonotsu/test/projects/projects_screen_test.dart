import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/project_screen.dart';
import 'package:kokonotsu/projects/projects_controller.dart';
import 'package:kokonotsu/projects/projects_screen.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

const phoneSize = Size(400, 800);
const desktopSize = Size(1200, 800);

Future<void> openProjectsScreen(
  WidgetTester tester,
  FakeServer server,
  Size screenSize,
) async {
  tester.view.physicalSize = screenSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final controller = ProjectsController(
    data: buildAppData(server),
    widgetPublisher: const NoWidgetPublisher(),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(home: ProjectsScreen(controller: controller)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a phone opens a project on its own screen', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.text('Kokonotsu'));
    await tester.pumpAndSettle();

    expect(find.byType(ProjectScreen), findsOneWidget);
    expect(find.text('Projets'), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('a wide screen opens a project beside the list', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.addProject('Jardin');
    await openProjectsScreen(tester, server, desktopSize);

    expect(find.text('Choisis un projet dans la liste.'), findsOneWidget);

    await tester.tap(find.text('Jardin'));
    await tester.pumpAndSettle();

    expect(find.text('Projets'), findsOneWidget);
    expect(find.byType(ProjectScreen), findsOneWidget);
    expect(find.text('Jardin'), findsNWidgets(2));
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('a wide screen switches to another project', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.addProject('Jardin');
    await openProjectsScreen(tester, server, desktopSize);

    await tester.tap(find.text('Jardin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kokonotsu'));
    await tester.pumpAndSettle();

    expect(find.text('Kokonotsu'), findsNWidgets(2));
    expect(find.text('Jardin'), findsOneWidget);
  });
}
