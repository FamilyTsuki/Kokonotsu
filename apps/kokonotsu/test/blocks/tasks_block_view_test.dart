import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/tasks/tasks_block_view.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

Block tasksBlock(List<Map<String, Object?>> tasks) {
  return Block(
    id: 'block-1',
    projectId: 'project-1',
    type: 'tasks',
    position: 0,
    schemaVersion: 1,
    data: {'tasks': tasks},
    updatedAt: DateTime.utc(2026, 12, 13),
  );
}

void main() {
  testWidgets('shows the due date and can remove it', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TasksBlockView(
            block: tasksBlock([
              {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
            ]),
            onDataChanged: saveData,
          ),
        ),
      ),
    );

    expect(find.text('Échéance : 20/12/2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Enlever l\'échéance'));
    await tester.pumpAndSettle();

    expect(savedData, {
      'tasks': [
        {'id': '1', 'title': 'CLI', 'done': false},
      ],
    });
  });

  testWidgets('a task without due date has no remove button', (tester) async {
    Future<void> saveData(Map<String, Object?> data) async {}

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TasksBlockView(
            block: tasksBlock([
              {'id': '1', 'title': 'CLI', 'done': false},
            ]),
            onDataChanged: saveData,
          ),
        ),
      ),
    );

    expect(find.byTooltip('Choisir une échéance'), findsOneWidget);
    expect(find.byTooltip('Enlever l\'échéance'), findsNothing);
  });
  testWidgets('renames a task from its menu', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TasksBlockView(
            block: tasksBlock([
              {'id': '1', 'title': 'CLI', 'done': false},
            ]),
            onDataChanged: saveData,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Options de la tâche'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renommer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'CLI en Dart');
    await tester.tap(find.widgetWithText(FilledButton, 'Renommer'));
    await tester.pumpAndSettle();

    expect(savedData, {
      'tasks': [
        {'id': '1', 'title': 'CLI en Dart', 'done': false},
      ],
    });
  });

  testWidgets('removes a task after confirmation', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TasksBlockView(
            block: tasksBlock([
              {'id': '1', 'title': 'CLI', 'done': false},
              {'id': '2', 'title': 'MCP', 'done': true},
            ]),
            onDataChanged: saveData,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Options de la tâche').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer la tâche « CLI » ?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(savedData, {
      'tasks': [
        {'id': '2', 'title': 'MCP', 'done': true},
      ],
    });
  });

  testWidgets('keeps the task when the removal is cancelled', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TasksBlockView(
            block: tasksBlock([
              {'id': '1', 'title': 'CLI', 'done': false},
            ]),
            onDataChanged: saveData,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Options de la tâche'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(savedData, isNull);
  });
}
