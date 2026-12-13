import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'auth/secure_token_store.dart';
import 'auth/session.dart';
import 'config.dart';
import 'widget/background_refresh.dart';
import 'widget/home_widget_publisher.dart';
import 'widget/widget_publisher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = Session(
    apiClient: ApiClient(
      baseUrl: Uri.parse(serverUrl),
      httpClient: http.Client(),
    ),
    tokenStore: const SecureTokenStore(FlutterSecureStorage()),
  );

  WidgetPublisher widgetPublisher = const NoWidgetPublisher();
  if (supportsHomeWidget) {
    widgetPublisher = const HomeWidgetPublisher();
    await scheduleWidgetRefresh();
  }

  runApp(
    KokonotsuApp(
      session: session,
      registry: buildBlockRegistry(),
      widgetPublisher: widgetPublisher,
    ),
  );
}
