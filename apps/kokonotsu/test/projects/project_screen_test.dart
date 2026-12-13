import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/project_controller.dart';
import 'package:kokonotsu/projects/project_screen.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

Future<void> openProjectScreen(WidgetTester tester, FakeServer server) async {
  final session = buildSignedInSession(server);
  final projects = await session.apiClient.listProjects();
  final controller = ProjectController(
    apiClient: session.apiClient,
    project: projects.single,
    session: session,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: ProjectScreen(controller: controller, registry: buildRegistry()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds a block chosen from the registry', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    await openProjectScreen(tester, server);

    await tester.tap(find.text('Ajouter un bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tâches').last);
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId], hasLength(1));
    expect(find.text('Tâches · —'), findsOneWidget);
  });

  testWidgets('adds a milestones block and shows it', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    await openProjectScreen(tester, server);

    await tester.tap(find.text('Ajouter un bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Étapes').last);
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId]!.single['type'], 'milestones');
    expect(find.text('Étapes · —'), findsOneWidget);
    expect(find.text('Nouvelle étape'), findsOneWidget);
  });

  testWidgets('removes a block after confirmation', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    await openProjectScreen(tester, server);

    await tester.tap(find.byTooltip('Options du bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer le bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId], isEmpty);
    expect(find.text('Aucun bloc dans ce projet.'), findsOneWidget);
  });

  testWidgets('keeps the block when removal is cancelled', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    await openProjectScreen(tester, server);

    await tester.tap(find.byTooltip('Options du bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer le bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId], hasLength(1));
  });

  testWidgets('shows an unknown block type without crashing', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    server.blocksByProject[projectId]!.single['type'] = 'journal';
    await openProjectScreen(tester, server);

    expect(find.text('Bloc « journal »'), findsOneWidget);
    expect(
      find.text('L\'app ne sait pas encore afficher ce bloc.'),
      findsOneWidget,
    );
  });
}
