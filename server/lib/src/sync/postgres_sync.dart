import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:postgres/postgres.dart';

import '../blocks/postgres_block_repository.dart';
import '../postgres_note_repository.dart';
import '../postgres_project_repository.dart';
import 'incoming_changes.dart';
import 'sync_routes.dart';

/// Les trois lectures doivent couvrir les mêmes écritures avant d'avancer
/// le curseur commun, y compris si deux appareils se reconnectent ensemble.
SyncRoutes postgresSyncRoutes(Pool<void> pool, BlockRegistry registry) {
  return SyncRoutes((exchange) {
    return pool.runTx((tx) async {
      await tx.execute(
        'LOCK TABLE projects, blocks, notes IN SHARE ROW EXCLUSIVE MODE',
      );
      return exchange(
        IncomingChanges(
          projectRepository: PostgresProjectRepository(tx),
          blockRepository: PostgresBlockRepository(tx),
          noteRepository: PostgresNoteRepository(tx),
          registry: registry,
        ),
      );
    });
  });
}
