import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/app.dart';
import 'package:kokonotsu/app_version.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/settings/settings_screen.dart';
import 'package:kokonotsu/storage/app_data.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

Future<AppData> openSettings(WidgetTester tester, FakeServer server) async {
  final data = buildAppData(server);
  await tester.pumpWidget(MaterialApp(home: SettingsScreen(data: data)));
  return data;
}

void main() {
  testWidgets('shows the server address and the version', (tester) async {
    await openSettings(tester, FakeServer());

    expect(find.text('http://localhost:8080'), findsOneWidget);
    expect(find.textContaining('Kokonotsu ${appVersion.name}'), findsOneWidget);
  });

  testWidgets('syncs when asked', (tester) async {
    final server = FakeServer();
    final data = await openSettings(tester, server);
    expect(
      find.text('Pas encore synchronisé depuis le lancement'),
      findsOneWidget,
    );

    await tester.tap(find.text('Synchroniser maintenant'));
    await tester.pumpAndSettle();

    expect(data.syncer.lastSuccessfulSync, isNotNull);
    expect(find.textContaining('Dernière synchronisation le'), findsOneWidget);
  });

  testWidgets('shows why the last sync failed', (tester) async {
    final server = FakeServer();
    server.offline = true;
    await openSettings(tester, server);

    await tester.tap(find.text('Synchroniser maintenant'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hors ligne'), findsOneWidget);
  });

  testWidgets('logging out goes back to the login screen', (tester) async {
    final server = FakeServer();
    final data = buildAppData(server);
    await tester.pumpWidget(
      KokonotsuApp(data: data, widgetPublisher: const NoWidgetPublisher()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();

    expect(data.session.status, SessionStatus.signedOut);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Réglages'), findsNothing);
  });

  testWidgets('stays signed in when the server cannot be reached', (
    tester,
  ) async {
    final server = FakeServer();
    final data = await openSettings(tester, server);
    server.offline = true;

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();

    expect(data.session.status, SessionStatus.signedIn);
    expect(find.textContaining('Déconnexion impossible'), findsOneWidget);
  });
}
