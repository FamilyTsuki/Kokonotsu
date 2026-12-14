import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:workmanager/workmanager.dart';

import '../auth/secure_session_store.dart';
import '../auth/session.dart';
import '../config.dart';
import '../storage/drift_local_store.dart';
import '../storage/open_local_database.dart';
import '../sync/syncer.dart';
import 'home_widget_publisher.dart';
import 'widget_refresh.dart';

const _refreshTaskName = 'kokonotsu_widget_refresh';
const _refreshFrequency = Duration(minutes: 15);

/// Planifie la synchronisation en arrière-plan, suivie de la mise à jour du
/// widget.
Future<void> scheduleWidgetRefresh() async {
  await Workmanager().initialize(widgetRefreshDispatcher);
  await Workmanager().registerPeriodicTask(
    _refreshTaskName,
    _refreshTaskName,
    frequency: _refreshFrequency,
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    constraints: Constraints(networkType: NetworkType.connected),
  );
}

/// Point d'entrée lancé par Android, hors de l'app.
@pragma('vm:entry-point')
void widgetRefreshDispatcher() {
  Workmanager().executeTask(_refreshWidget);
}

Future<bool> _refreshWidget(
  String taskName,
  Map<String, dynamic>? inputData,
) async {
  DartPluginRegistrant.ensureInitialized();

  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse(defaultServerUrl),
      httpClient: http.Client(),
    ),
    store: const SecureSessionStore(FlutterSecureStorage()),
  );
  await session.restore();
  if (session.status != SessionStatus.signedIn) {
    return true;
  }

  final database = openLocalDatabase();
  final syncer = Syncer(store: DriftLocalStore(database), session: session);
  try {
    await syncThenRefreshWidget(
      syncer: syncer,
      registry: buildBlockRegistry(),
      publisher: const HomeWidgetPublisher(),
    );
  } finally {
    await database.close();
  }
  final problem = syncer.problem;
  if (problem != null) {
    debugPrint('Background sync failed: $problem');
  }
  return true;
}
