import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/journal/journal_block_view.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:material_ui/material_ui.dart';

final monday = DateTime.utc(2026, 12, 14, 9);
final tuesday = DateTime.utc(2026, 12, 15, 9);

Map<String, Object?> entryData(String id, String title, DateTime writtenAt) {
  return {
    'id': id,
    'title': title,
    'text': 'Text of $title',
    'written_at': writtenAt.toIso8601String(),
  };
}

Block journalBlock(List<Map<String, Object?>> entries) {
  return Block(
    id: 'block-1',
    projectId: 'project-1',
    type: 'journal',
    position: 0,
    schemaVersion: 1,
    data: {'entries': entries},
    updatedAt: DateTime.utc(2026, 12, 13),
  );
}

class SavedJournal {
  Journal? journal;

  Future<void> save(Map<String, Object?> data) async {
    journal = Journal.fromData(data);
  }
}

Future<SavedJournal> showJournal(
  WidgetTester tester,
  List<Map<String, Object?>> entries,
) async {
  final saved = SavedJournal();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: JournalBlockView(
            block: journalBlock(entries),
            onDataChanged: saved.save,
          ),
        ),
      ),
    ),
  );
  return saved;
}

Future<void> openEntryMenu(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('Options de la note'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the newest entries first', (tester) async {
    await showJournal(tester, [
      entryData('1', 'Début', monday),
      entryData('2', 'Suite', tuesday),
    ]);

    final newestTop = tester.getTopLeft(find.text('Suite')).dy;
    final oldestTop = tester.getTopLeft(find.text('Début')).dy;
    expect(newestTop, lessThan(oldestTop));
    expect(find.text('Text of Suite'), findsOneWidget);
  });

  testWidgets('writes a new entry', (tester) async {
    final saved = await showJournal(tester, []);

    await tester.tap(find.text('Écrire une note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Titre'), 'Serveur');
    await tester.enterText(
      find.widgetWithText(TextField, 'Texte'),
      'Route de synchro finie',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    final entry = saved.journal!.entries.single;
    expect(entry.title, 'Serveur');
    expect(entry.text, 'Route de synchro finie');
  });

  testWidgets('le titre reprend la première ligne sans perdre le texte', (
    tester,
  ) async {
    final saved = await showJournal(tester, []);
    await tester.tap(find.text('Écrire une note'));
    await tester.pumpAndSettle();
    const text = 'Première ligne\nLa suite';
    await tester.enterText(find.widgetWithText(TextField, 'Texte'), text);
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final entry = saved.journal!.entries.single;
    expect(entry.title, 'Première ligne');
    expect(entry.text, text);
  });

  testWidgets('an empty entry is not written', (tester) async {
    final saved = await showJournal(tester, []);

    await tester.tap(find.text('Écrire une note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(saved.journal, isNull);
  });

  testWidgets('edits an entry', (tester) async {
    final saved = await showJournal(tester, [entryData('1', 'Début', monday)]);

    await openEntryMenu(tester, 'Modifier');
    await tester.enterText(find.widgetWithText(TextField, 'Titre'), 'Départ');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    final entry = saved.journal!.entries.single;
    expect(entry.title, 'Départ');
    expect(entry.text, 'Text of Début');
    expect(entry.writtenAt, monday);
  });

  testWidgets('removes an entry after confirmation', (tester) async {
    final saved = await showJournal(tester, [entryData('1', 'Début', monday)]);

    await openEntryMenu(tester, 'Supprimer');
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(saved.journal!.entries, isEmpty);
  });
}
