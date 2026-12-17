import 'dart:async';

import '../auth/session.dart';
import 'syncer.dart';

const defaultSyncInterval = Duration(minutes: 5);
const defaultRetryDelay = Duration(seconds: 30);

/// Relance la synchronisation tant que l'app est ouverte : à intervalle
/// régulier, et plus souvent après un échec pour rattraper le retour du réseau.
class SyncTimer {
  SyncTimer({
    required this.syncer,
    this.syncInterval = defaultSyncInterval,
    this.retryDelay = defaultRetryDelay,
  });

  final Syncer syncer;
  final Duration syncInterval;
  final Duration retryDelay;

  Timer? _timer;

  void start() {
    syncer.addListener(_scheduleNextSync);
    _scheduleNextSync();
  }

  void stop() {
    syncer.removeListener(_scheduleNextSync);
    _timer?.cancel();
    _timer = null;
  }

  void _scheduleNextSync() {
    _timer?.cancel();
    _timer = Timer(_nextDelay(), _syncIfSignedIn);
  }

  Duration _nextDelay() {
    if (syncer.problem != null) {
      return retryDelay;
    }
    return syncInterval;
  }

  void _syncIfSignedIn() {
    if (syncer.session.status != SessionStatus.signedIn) {
      _scheduleNextSync();
      return;
    }
    syncer.sync();
  }
}
