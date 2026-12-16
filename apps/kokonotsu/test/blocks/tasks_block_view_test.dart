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
}
