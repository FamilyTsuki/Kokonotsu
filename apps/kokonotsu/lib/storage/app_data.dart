import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../auth/session.dart';
import '../sync/syncer.dart';
import '../updates/update_controller.dart';
import 'local_changes.dart';
import 'local_store.dart';

/// Ce dont les écrans ont besoin pour lire, changer et synchroniser les projets.
class AppData {
  const AppData({
    required this.store,
    required this.changes,
    required this.syncer,
    required this.registry,
    this.updates,
  });

  final LocalStore store;
  final LocalChanges changes;
  final Syncer syncer;
  final BlockRegistry registry;

  /// Mises à jour de l'app, ou `null` sur les plateformes qui n'en ont pas.
  final UpdateController? updates;

  Session get session {
    return syncer.session;
  }
}
