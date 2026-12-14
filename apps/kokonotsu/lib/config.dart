import 'package:flutter/foundation.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'blocks/app_blocks.dart';

/// Adresse proposée à la première connexion, changeable avec
/// `--dart-define=KOKONOTSU_SERVER_URL=...`.
const defaultServerUrl = String.fromEnvironment(
  'KOKONOTSU_SERVER_URL',
  defaultValue: 'http://localhost:8080',
);

/// Types de blocs que l'app sait lire.
BlockRegistry buildBlockRegistry() {
  return buildAppBlockRegistry(appBlocks);
}

/// Le widget d'écran d'accueil n'existe que sur Android.
bool get supportsHomeWidget {
  if (kIsWeb) {
    return false;
  }
  return defaultTargetPlatform == TargetPlatform.android;
}

/// L'app se met à jour toute seule depuis le serveur sur Android.
bool get supportsAppUpdates {
  if (kIsWeb) {
    return false;
  }
  return defaultTargetPlatform == TargetPlatform.android;
}

/// Les notifications de bureau passent par `notify-send`, sous Linux.
bool get supportsDesktopNotifications {
  if (kIsWeb) {
    return false;
  }
  return defaultTargetPlatform == TargetPlatform.linux;
}
