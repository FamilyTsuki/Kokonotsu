import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu/auth/login_screen.dart';
import 'package:kokonotsu/auth/session.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_session_store.dart';

Future<http.Response> acceptLogin(http.Request request) async {
  return http.Response(jsonEncode({'token': 'koko_abc'}), 201);
}

Future<Session> openLoginScreen(
  WidgetTester tester,
  MemorySessionStore store,
) async {
  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient(acceptLogin),
    ),
    store: store,
  );
  await tester.pumpWidget(MaterialApp(home: LoginScreen(session: session)));
  return session;
}

Future<void> fillAndSubmit(
  WidgetTester tester, {
  required String serverAddress,
}) async {
  await tester.enterText(
    find.widgetWithText(TextField, 'Adresse du serveur'),
    serverAddress,
  );
  await tester.enterText(
    find.widgetWithText(TextField, 'Mot de passe'),
    'secret',
  );
  await tester.tap(find.text('Se connecter'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the current server address', (tester) async {
    await openLoginScreen(tester, MemorySessionStore());

    expect(find.text('http://localhost:8080'), findsOneWidget);
  });

  testWidgets('signs in to the server that was typed', (tester) async {
    final store = MemorySessionStore();
    final session = await openLoginScreen(tester, store);

    await fillAndSubmit(tester, serverAddress: 'koko.example.org');

    expect(session.status, SessionStatus.signedIn);
    expect(store.serverAddress, 'https://koko.example.org');
  });

  testWidgets('explains an invalid address', (tester) async {
    final store = MemorySessionStore();
    await openLoginScreen(tester, store);

    await fillAndSubmit(tester, serverAddress: ' ');

    expect(find.text('Indique l\'adresse du serveur.'), findsOneWidget);
    expect(store.token, isNull);
  });
}
