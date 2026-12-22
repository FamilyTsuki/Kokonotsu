import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'app_version.dart';
import 'auth/secure_session_store.dart';
import 'auth/session.dart';
import 'config.dart';
import 'notifications/desktop_notifier.dart';
import 'notifications/notification_watcher.dart';
import 'storage/app_data.dart';
import 'storage/drift_local_store.dart';
import 'storage/local_changes.dart';
import 'storage/open_local_database.dart';
import 'sync/syncer.dart';
import 'theme/theme_choice_store.dart';
import 'updates/update_controller.dart';
import 'updates/update_installer.dart';
import 'widget/background_refresh.dart';
import 'widget/home_widget_publisher.dart';
import 'widget/widget_publisher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse(defaultServerUrl),
      httpClient: http.Client(),
    ),
    store: const SecureSessionStore(FlutterSecureStorage()),
  );

  WidgetPublisher widgetPublisher = const NoWidgetPublisher();
  if (supportsHomeWidget) {
    widgetPublisher = const HomeWidgetPublisher();
    await scheduleWidgetRefresh();
  }

  final data = buildAppData(session);
  if (supportsDesktopNotifications) {
    watchDesktopNotifications(data);
  }

  runApp(
    KokonotsuApp(
      data: data,
      widgetPublisher: widgetPublisher,
      themeChoiceStore: const SecureThemeChoiceStore(FlutterSecureStorage()),
    ),
  );
}

/// Affiche sur le bureau les notifications du serveur, après chaque synchro.
void watchDesktopNotifications(AppData data) {
  final watcher = NotificationWatcher(
    syncer: data.syncer,
    store: data.store,
    desktopNotifier: const NotifySendNotifier(),
  );
  watcher.start();
}

AppData buildAppData(Session session) {
  final store = DriftLocalStore(openLocalDatabase());
  UpdateController? updates;
  if (supportsAppUpdates) {
    updates = UpdateController(
      apiClient: session.apiClient,
      httpClient: http.Client(),
      installer: const AndroidUpdateInstaller(),
      downloadDirectory: getTemporaryDirectory,
      installedBuildNumber: appVersion.buildNumber,
    );
  }
  final registry = buildBlockRegistry();
  return AppData(
    store: store,
    changes: LocalChanges(
      store: store,
      registry: registry,
      generateId: generateUuidV4,
      now: currentUtcTime,
    ),
    syncer: Syncer(store: store, session: session),
    registry: registry,
    updates: updates,
  );
}

DateTime currentUtcTime() {
  return DateTime.now().toUtc();
}
