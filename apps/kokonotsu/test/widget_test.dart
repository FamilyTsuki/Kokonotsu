import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/app.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu/projects/project_tile.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_session_store.dart';
import 'support/test_app.dart';

const leaveThenComeBack = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void main() {
  testWidgets('without a saved token the login screen is shown', (
    tester,
  ) async {
    final server = FakeServer();
    final session = Session(
      apiClient: ApiClient(
        baseUrl: Uri.parse('http://localhost:8080'),
        httpClient: server.client,
      ),
      store: MemorySessionStore(),
    );

    await tester.pumpWidget(
      KokonotsuApp(
        data: buildAppData(server, session: session),
        widgetPublisher: const NoWidgetPublisher(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('a signed in user sees projects with their progress', (
    tester,
  ) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'App', 'done': false},
    ]);
    final session = buildSignedInSession(server);

    await tester.pumpWidget(
      KokonotsuApp(
        data: buildAppData(server, session: session),
        widgetPublisher: const NoWidgetPublisher(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ProjectTile, 'Kokonotsu'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('checking a task updates the project', (tester) async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);
    final session = buildSignedInSession(server);
    await tester.pumpWidget(
      KokonotsuApp(
        data: buildAppData(server, session: session),
        widgetPublisher: const NoWidgetPublisher(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ProjectTile, 'Kokonotsu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.text('Tâches · 100 %'), findsOneWidget);
  });

  testWidgets('follows the dark mode of the system', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final server = FakeServer();
    final session = buildSignedInSession(server);

    await tester.pumpWidget(
      KokonotsuApp(
        data: buildAppData(server, session: session),
        widgetPublisher: const NoWidgetPublisher(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('syncs when the app comes back to the foreground', (
    tester,
  ) async {
    final server = FakeServer();
    final session = buildSignedInSession(server);
    await tester.pumpWidget(
      KokonotsuApp(
        data: buildAppData(server, session: session),
        widgetPublisher: const NoWidgetPublisher(),
      ),
    );
    await tester.pumpAndSettle();
    final requestsBeforeLeaving = server.syncRequests.length;

    for (final state in leaveThenComeBack) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(server.syncRequests.length, requestsBeforeLeaving + 1);
  });
}
