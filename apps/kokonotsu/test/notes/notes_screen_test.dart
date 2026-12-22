import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/notes/notes_screen.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

void main() {
  testWidgets('une note peut être créée, rangée, convertie et restaurée', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeServer();
    final id = server.addProject('Jardin');
    final data = buildAppData(server);
    await tester.pumpWidget(MaterialApp(home: NotesScreen(data: data)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Nouvelle note'));
    await tester.enterText(find.byType(TextField), 'Planter des fraises');
    await tap(find.text('Enregistrer'));
    expect(
      (await data.store.listNotes()).single.status.value,
      NoteStatus.inbox,
    );
    await tap(find.text('Planter des fraises'));
    await tap(find.text('Note').last);
    await tap(find.text('Idée').last);
    await tap(find.text('Boîte de réception').last);
    await tap(find.text('Jardin').last);
    await tap(find.text('Enregistrer'));
    await tap(find.byTooltip('Transformer en tâche'));
    expect(await data.store.listBlocks(id), hasLength(1));
    await tap(find.text('Annuler'));
    expect(await data.store.listBlocks(id), isEmpty);
    await tap(find.byTooltip('Archiver'));
    await tap(find.byTooltip('Archives'));
    expect(find.text('Planter des fraises'), findsOneWidget);
    await tap(find.byTooltip('Restaurer'));
    expect(
      (await data.store.listNotes()).single.status.value,
      NoteStatus.filed,
    );
  });
}
