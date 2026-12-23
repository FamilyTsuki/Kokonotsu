import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/project_controller.dart';
import 'package:kokonotsu/projects/project_screen.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

Future<void> openProjectScreen(WidgetTester tester, FakeServer server) async {
  final data = buildAppData(server);
  await data.syncer.sync();
  final projects = await data.store.listProjects();
  final controller = ProjectController(data: data, project: projects.single);
  await tester.pumpWidget(
    MaterialApp(
      home: ProjectScreen(controller: controller, registry: data.registry),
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

  testWidgets('adds a journal block and shows it', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    await openProjectScreen(tester, server);

    await tester.tap(find.text('Ajouter un bloc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Journal').last);
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId]!.single['type'], 'journal');
    expect(find.text('Journal · —'), findsOneWidget);
    expect(find.text('Écrire une note'), findsOneWidget);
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

    final serverBlock = server.blocksByProject[projectId]!.single;
    expect(serverBlock['deleted_at'], isNotNull);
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
    server.blocksByProject[projectId]!.single['type'] = 'kanban';
    await openProjectScreen(tester, server);

    expect(find.text('Bloc « kanban »'), findsOneWidget);
    expect(
      find.text('L\'app ne sait pas encore afficher ce bloc.'),
      findsOneWidget,
    );
  });

  testWidgets('the hero shows the description under the name', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.projects.single['description'] = 'Suivre mes projets';
    await openProjectScreen(tester, server);

    expect(find.text('Suivre mes projets'), findsOneWidget);
    expect(find.text('Ajouter une description'), findsNothing);
  });

  testWidgets('the hero offers to add a description when there is none', (
    tester,
  ) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectScreen(tester, server);

    expect(find.text('Ajouter une description'), findsOneWidget);
  });

  testWidgets('writes the description from the sheet', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectScreen(tester, server);

    await tester.tap(find.text('Ajouter une description'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Suivre mes projets');
    await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Suivre mes projets'), findsOneWidget);
    expect(server.projects.single['description'], 'Suivre mes projets');
  });

  testWidgets('the description field stops at 2000 characters', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectScreen(tester, server);

    await tester.tap(find.text('Ajouter une description'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'a' * 2500);
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, hasLength(maxProjectDescriptionLength));
  });
}
