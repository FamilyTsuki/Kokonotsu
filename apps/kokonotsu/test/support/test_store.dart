import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/storage/drift_local_store.dart';
import 'package:kokonotsu/storage/local_database.dart';

/// Copie locale vide, en mémoire, fermée à la fin du test.
DriftLocalStore openTestStore() {
  final database = LocalDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return DriftLocalStore(database);
}
