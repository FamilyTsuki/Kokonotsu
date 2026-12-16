import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/milestones/milestones_block_view.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

Block milestonesBlock(List<Map<String, Object?>> milestones) {
  return Block(
    id: 'block-1',
    projectId: 'project-1',
    type: 'milestones',
    position: 0,
    schemaVersion: 1,
    data: {'milestones': milestones},
    updatedAt: DateTime.utc(2026, 12, 13),
  );
}

Future<void> showMilestones(
  WidgetTester tester,
  List<Map<String, Object?>> milestones,
  Future<void> Function(Map<String, Object?> data) onDataChanged,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MilestonesBlockView(
          block: milestonesBlock(milestones),
          onDataChanged: onDataChanged,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('marks a milestone as reached', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await showMilestones(tester, [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ], saveData);

    await tester.tap(find.text('Prototype'));
    await tester.pumpAndSettle();

    expect(savedData, {
      'milestones': [
        {'id': '1', 'title': 'Prototype', 'reached': true},
      ],
    });
  });

  testWidgets('shows the target date and can remove it', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await showMilestones(tester, [
      {
        'id': '1',
        'title': 'Version 1',
        'reached': false,
        'target': '2026-12-31',
      },
    ], saveData);

    expect(find.text('Date cible : 31/12/2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Enlever la date cible'));
    await tester.pumpAndSettle();

    expect(savedData, {
      'milestones': [
        {'id': '1', 'title': 'Version 1', 'reached': false},
      ],
    });
  });

  testWidgets('adds a milestone from the text field', (tester) async {
    Map<String, Object?>? savedData;
    Future<void> saveData(Map<String, Object?> data) async {
      savedData = data;
    }

    await showMilestones(tester, [], saveData);

    await tester.enterText(find.byType(TextField), 'Bêta');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(savedData, {
      'milestones': [
        {'id': '1', 'title': 'Bêta', 'reached': false},
      ],
    });
  });
}
