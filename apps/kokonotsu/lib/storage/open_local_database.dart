import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'local_database.dart';

const _databaseName = 'kokonotsu';
const _sqliteWasmFile = 'sqlite3.wasm';
const _driftWorkerFile = 'drift_worker.js';

/// Ouvre la base de l'appareil : un fichier SQLite dans le dossier de données
/// de l'app, ou une base du navigateur sur le web.
LocalDatabase openLocalDatabase() {
  return LocalDatabase(
    driftDatabase(
      name: _databaseName,
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse(_sqliteWasmFile),
        driftWorker: Uri.parse(_driftWorkerFile),
      ),
    ),
  );
}
