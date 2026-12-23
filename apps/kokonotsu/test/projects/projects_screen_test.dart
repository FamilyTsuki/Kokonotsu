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

    expect(find.byType(ProjectScreen), findsNothing);

    await tester.tap(find.text('Jardin'));
    await tester.pumpAndSettle();

    expect(find.text('Mes projets'), findsOneWidget);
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

  testWidgets('adds a task from the list', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.byTooltip('Ajout rapide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter une tâche'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Écrire le README');
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    final block = server.blocksByProject[projectId]!.single;
    final tasks = (block['data']! as Map)['tasks']! as List;
    expect((tasks.single as Map)['title'], 'Écrire le README');
    expect(find.text('Tâche ajoutée à « Kokonotsu »'), findsOneWidget);
    expect(find.text('0 %'), findsOneWidget);
  });

  testWidgets('writes a note from the list', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.byTooltip('Ajout rapide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écrire une note'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Titre'),
      'Idée de widget',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId]!.single['type'], 'journal');
    expect(find.text('Note ajoutée à « Kokonotsu »'), findsOneWidget);
  });

  testWidgets('cancelling a quick task changes nothing', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.byTooltip('Ajout rapide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter une tâche'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(server.blocksByProject[projectId], isEmpty);
  });

  testWidgets('renames a project from the list', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.byTooltip('Options du projet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renommer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Suivi des projets');
    await tester.tap(find.widgetWithText(FilledButton, 'Renommer'));
    await tester.pumpAndSettle();

    expect(find.text('Suivi des projets'), findsOneWidget);
    expect(server.projects.single['name'], 'Suivi des projets');
  });

  testWidgets('describes a project from the list', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.byTooltip('Options du projet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier la description'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Suivre mes projets');
    await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Suivre mes projets'), findsOneWidget);
    expect(server.projects.single['description'], 'Suivre mes projets');
  });

  testWidgets('the tile shows at most two lines of description', (
    tester,
  ) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.projects.single['description'] = 'Suivre mes projets';
    await openProjectsScreen(tester, server, phoneSize);

    final description = tester.widget<Text>(find.text('Suivre mes projets'));
    expect(description.maxLines, 2);
    expect(description.overflow, TextOverflow.ellipsis);
  });

  testWidgets('deletes a project after confirmation', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, desktopSize);
    await tester.tap(find.text('Kokonotsu'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Options du projet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Aucun projet pour le moment.'), findsOneWidget);
    expect(find.byType(ProjectScreen), findsNothing);
    expect(server.projects.single['deleted_at'], isNotNull);
  });

  testWidgets('cancelling a deletion keeps the project', (tester) async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    await openProjectsScreen(tester, server, phoneSize);

    await tester.tap(find.byTooltip('Options du projet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Kokonotsu'), findsOneWidget);
    expect(server.projects.single['deleted_at'], isNull);
  });
}
