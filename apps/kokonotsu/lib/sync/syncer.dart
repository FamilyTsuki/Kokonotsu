import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import '../auth/session.dart';
import '../storage/local_store.dart';
import 'server_changes.dart';

const _offlineMessage =
    'Hors ligne : les changements seront envoyés au retour du réseau.';

/// Échange les changements entre la copie locale et le serveur.
///
/// Prévient ses auditeurs après chaque synchronisation, réussie ou non.
class Syncer extends ChangeNotifier {
  Syncer({required this.store, required this.session});

  final LocalStore store;
  final Session session;

  /// Pourquoi la dernière synchronisation a échoué, ou `null`.
  String? problem;

  /// Fin de la dernière synchronisation réussie, ou `null` s'il n'y en a pas
  /// encore eu depuis le lancement.
  DateTime? lastSuccessfulSync;

  Future<void>? _currentRun;
  bool _runAgain = false;

  /// Lance une synchronisation. Si une est déjà en cours, en relance une
  /// juste après pour envoyer les derniers changements.
  Future<void> sync() {
    final currentRun = _currentRun;
    if (currentRun != null) {
      _runAgain = true;
      return currentRun;
    }
    final run = _runUntilUpToDate();
    _currentRun = run;
    return run;
  }

  Future<void> _runUntilUpToDate() async {
    do {
      _runAgain = false;
      await _syncOnce();
    } while (_runAgain);
    _currentRun = null;
    notifyListeners();
  }

  Future<void> _syncOnce() async {
    try {
      await _exchangeChanges();
      problem = null;
      lastSuccessfulSync = DateTime.now();
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await session.expire();
        return;
      }
      problem = error.message;
    } on http.ClientException {
      problem = _offlineMessage;
    }
  }

  Future<void> _exchangeChanges() async {
    final pending = await store.listPendingChanges();
    final request = SyncRequest(
      since: await store.readChangeNumber(),
      projects: pending.projects,
      blocks: pending.blocks,
      notes: pending.notes,
      notesSince: await store.readNotesChangeNumber(),
    );
    final response = await session.apiClient.sync(request);
    await store.transaction(() async {
      if (response.supportsNotes) {
        await store.markSent(pending);
        await store.saveNotesChangeNumber(response.changeNumber);
      } else {
        await store.markSent(
          PendingChanges(projects: pending.projects, blocks: pending.blocks),
        );
      }
      await applyServerChanges(store, response);
      await store.saveChangeNumber(response.changeNumber);
    });
  }
}
