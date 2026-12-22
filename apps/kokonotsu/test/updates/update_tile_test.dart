import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/home/home_shell.dart';
import 'package:kokonotsu/projects/projects_controller.dart';
import 'package:kokonotsu/settings/settings_screen.dart';
import 'package:kokonotsu/theme/theme_choice.dart';
import 'package:kokonotsu/updates/update_controller.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';
import '../support/update_fakes.dart';

void main() {
  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('kokonotsu_update');
  });

  tearDown(() {
    directory.deleteSync(recursive: true);
  });

  Future<void> openSettings(
    WidgetTester tester,
    UpdateController updates,
  ) async {
    final data = buildAppData(FakeServer(), updates: updates);
    await tester.pumpWidget(MaterialApp(home: SettingsScreen(data: data)));
  }

  testWidgets('settings say when the app is up to date', (tester) async {
    final updates = buildUpdateController(
      buildServer(buildNumber: 1),
      RecordingInstaller(),
      directory,
    );
    await openSettings(tester, updates);

    await tester.tap(find.text('Rechercher une mise à jour'));
    await tester.pumpAndSettle();

    expect(find.text('Kokonotsu est à jour.'), findsOneWidget);
  });

  testWidgets('settings install a newer version', (tester) async {
    final installer = RecordingInstaller();
    final updates = buildUpdateController(
      buildServer(buildNumber: 2),
      installer,
      directory,
    );
    await tester.runAsync(updates.check);
    await openSettings(tester, updates);

    expect(find.text('Installer la version 0.2.0'), findsOneWidget);

    await tester.runAsync(updates.install);
    await tester.pump();

    expect(
      find.text('Confirme l\'installation dans la fenêtre d\'Android.'),
      findsOneWidget,
    );
    expect(installer.installedApks, hasLength(1));
  });

  testWidgets('settings without updates show no update line', (tester) async {
    final data = buildAppData(FakeServer());
    await tester.pumpWidget(MaterialApp(home: SettingsScreen(data: data)));

    expect(find.text('Rechercher une mise à jour'), findsNothing);
  });

  testWidgets('the settings icon is marked when an update waits', (
    tester,
  ) async {
    final updates = buildUpdateController(
      buildServer(buildNumber: 2),
      RecordingInstaller(),
      directory,
    );
    final controller = ProjectsController(
      data: buildAppData(FakeServer(), updates: updates),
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

    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.isLabelVisible, isTrue);
  });
}
