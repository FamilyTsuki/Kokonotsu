import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/home/home_shell.dart';
import 'package:kokonotsu/next_tasks/next_tasks_screen.dart';
import 'package:kokonotsu/notes/notes_screen.dart';
import 'package:kokonotsu/projects/projects_controller.dart';
import 'package:kokonotsu/projects/projects_screen.dart';
import 'package:kokonotsu/storage/app_data.dart';
import 'package:kokonotsu/theme/theme_choice.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

const phoneSize = Size(400, 800);
const desktopSize = Size(1366, 856);

Future<AppData> openShell(WidgetTester tester, Size screenSize) async {
  tester.view.physicalSize = screenSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = buildAppData(FakeServer());
  final controller = ProjectsController(
    data: data,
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
  return data;
}

void main() {
  for (final screenSize in [phoneSize, desktopSize]) {
    testWidgets('moves between projects, to do and notes at $screenSize', (
      tester,
    ) async {
      await openShell(tester, screenSize);
      expect(find.byType(ProjectsScreen), findsOneWidget);

      await tester.tap(find.byTooltip('À faire'));
      await tester.pumpAndSettle();
      expect(find.byType(NextTasksScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Notes'));
      await tester.pumpAndSettle();
      expect(find.byType(NotesScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Projets'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectsScreen), findsOneWidget);
    });
  }

  testWidgets('writes a note from any part of the app', (tester) async {
    final data = await openShell(tester, phoneSize);

    await tester.tap(find.byTooltip('Écrire une note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Planter de la menthe');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    final notes = await data.store.listNotes();
    expect(notes.single.text.value, 'Planter de la menthe');
    expect(find.text('Note enregistrée'), findsOneWidget);
  });

  testWidgets('switches the theme from the header', (tester) async {
    final choice = ThemeChoice();
    final data = buildAppData(FakeServer());
    final controller = ProjectsController(
      data: data,
      widgetPublisher: const NoWidgetPublisher(),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeShell(projectsController: controller, themeChoice: choice),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thème sombre'));
    await tester.pumpAndSettle();

    expect(choice.mode, ThemeMode.dark);
  });
}
