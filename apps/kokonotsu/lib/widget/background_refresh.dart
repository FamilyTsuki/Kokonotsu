import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:workmanager/workmanager.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../auth/secure_token_store.dart';
import '../config.dart';
import '../projects/loaded_project.dart';
import 'home_widget_publisher.dart';
import 'widget_summary.dart';

const _refreshTaskName = 'kokonotsu_widget_refresh';
const _refreshFrequency = Duration(minutes: 15);

/// Planifie la mise à jour du widget en arrière-plan.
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

  final token = await const SecureTokenStore(FlutterSecureStorage())
      .readToken();
  if (token == null) {
    return true;
  }

  final apiClient = ApiClient(
    baseUrl: Uri.parse(serverUrl),
    httpClient: http.Client(),
  );
  apiClient.token = token;

  try {
    final loadedProjects = await loadProjectsWithBlocks(apiClient);
    final widgetProjects = summarizeProjects(
      loadedProjects,
      buildBlockRegistry(),
    );
    await const HomeWidgetPublisher().publish(widgetProjects);
  } on ApiException catch (error) {
    debugPrint('Widget refresh failed: ${error.message}');
  } on http.ClientException catch (error) {
    debugPrint('Widget refresh failed, server unreachable: ${error.message}');
  }
  return true;
}
