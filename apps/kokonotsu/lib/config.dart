import 'package:flutter/foundation.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

/// Adresse proposée à la première connexion, changeable avec
/// `--dart-define=KOKONOTSU_SERVER_URL=...`.
const defaultServerUrl = String.fromEnvironment(
  'KOKONOTSU_SERVER_URL',
  defaultValue: 'http://localhost:8080',
);

/// Types de blocs que l'app sait lire.
BlockRegistry buildBlockRegistry() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());
  registry.register(const MilestonesBlockType());
  registry.register(const JournalBlockType());
  registry.register(const LinksBlockType());
  return registry;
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
