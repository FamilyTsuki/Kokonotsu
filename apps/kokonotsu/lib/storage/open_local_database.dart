import 'package:drift_flutter/drift_flutter.dart';

import 'local_database.dart';

const _databaseName = 'kokonotsu';
const _sqliteWasmFile = 'sqlite3.wasm';
const _driftWorkerFile = 'drift_worker.js';

/// Ouvre la base de l'appareil, dans un fichier SQLite ou dans le navigateur.
LocalDatabase openLocalDatabase() {
  return LocalDatabase(
    driftDatabase(
      name: _databaseName,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse(_sqliteWasmFile),
        driftWorker: Uri.parse(_driftWorkerFile),
      ),
    ),
  );
}
