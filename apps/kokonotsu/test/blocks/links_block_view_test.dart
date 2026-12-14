import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/links/link_opener.dart';
import 'package:kokonotsu/blocks/links/links_block_view.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:material_ui/material_ui.dart';

Block linksBlock(List<Map<String, Object?>> links) {
  return Block(
    id: 'block-1',
    projectId: 'project-1',
    type: 'links',
    position: 0,
    schemaVersion: 1,
    data: {'links': links},
    updatedAt: DateTime.utc(2026, 12, 13),
  );
}

const repositoryLink = {
  'id': '1',
  'title': 'Dépôt',
  'url': 'https://github.com/moi/kokonotsu',
};

class SavedLinks {
  LinkList? links;

  Future<void> save(Map<String, Object?> data) async {
    links = LinkList.fromData(data);
  }
}

class RecordingLinkOpener implements LinkOpener {
  RecordingLinkOpener({this.failure});

  final LinkOpeningException? failure;
  final openedUrls = <String>[];

  @override
  Future<void> open(String url) async {
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    openedUrls.add(url);
  }
}

Future<SavedLinks> showLinks(
  WidgetTester tester,
  List<Map<String, Object?>> links, {
  LinkOpener? linkOpener,
}) async {
  final saved = SavedLinks();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: LinksBlockView(
            block: linksBlock(links),
            onDataChanged: saved.save,
            linkOpener: linkOpener ?? RecordingLinkOpener(),
          ),
        ),
      ),
    ),
  );
  return saved;
}

Future<void> fillLinkDialog(
  WidgetTester tester, {
  required String title,
  required String url,
}) async {
  await tester.enterText(find.widgetWithText(TextField, 'Titre'), title);
  await tester.enterText(find.widgetWithText(TextField, 'Adresse'), url);
  await tester.tap(find.text('Enregistrer'));
  await tester.pumpAndSettle();
}

Future<void> openLinkMenu(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('Options du lien'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens a link when it is tapped', (tester) async {
    final opener = RecordingLinkOpener();
    await showLinks(tester, [repositoryLink], linkOpener: opener);

    await tester.tap(find.text('Dépôt'));
    await tester.pumpAndSettle();

    expect(opener.openedUrls, ['https://github.com/moi/kokonotsu']);
  });

  testWidgets('explains why a link could not be opened', (tester) async {
    final opener = RecordingLinkOpener(
      failure: const LinkOpeningException('xdg-open is not available'),
    );
    await showLinks(tester, [repositoryLink], linkOpener: opener);

    await tester.tap(find.text('Dépôt'));
    await tester.pumpAndSettle();

    expect(
      find.text("Impossible d'ouvrir le lien : xdg-open is not available"),
      findsOneWidget,
    );
  });

  testWidgets('adds a link and completes its address', (tester) async {
    final saved = await showLinks(tester, []);

    await tester.tap(find.text('Ajouter un lien'));
    await tester.pumpAndSettle();
    await fillLinkDialog(tester, title: 'Doc', url: 'dart.dev');

    final link = saved.links!.links.single;
    expect(link.title, 'Doc');
    expect(link.url, 'https://dart.dev');
  });

  testWidgets('keeps the dialog open on an invalid address', (tester) async {
    final saved = await showLinks(tester, []);

    await tester.tap(find.text('Ajouter un lien'));
    await tester.pumpAndSettle();
    await fillLinkDialog(tester, title: 'Rien', url: 'https://');

    expect(find.text('Adresse invalide.'), findsOneWidget);
    expect(saved.links, isNull);
  });

  testWidgets('edits a link', (tester) async {
    final saved = await showLinks(tester, [repositoryLink]);

    await openLinkMenu(tester, 'Modifier');
    await fillLinkDialog(tester, title: 'Code', url: 'gitlab.com/moi');

    final link = saved.links!.links.single;
    expect(link.title, 'Code');
    expect(link.url, 'https://gitlab.com/moi');
  });

  testWidgets('removes a link after confirmation', (tester) async {
    final saved = await showLinks(tester, [repositoryLink]);

    await openLinkMenu(tester, 'Supprimer');
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(saved.links!.links, isEmpty);
  });
}
