import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'journal.dart';

/// Type de bloc « journal ».
class JournalBlockType implements BlockType {
  const JournalBlockType();

  @override
  String get id {
    return 'journal';
  }

  @override
  String get displayName {
    return 'Journal';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return const Journal([]).toData();
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    try {
      Journal.fromData(data);
      return null;
    } on FormatException catch (error) {
      return error.message;
    }
  }

  /// Un journal ne mesure pas l'avancement : il n'en a jamais.
  @override
  double? computeProgress(Map<String, Object?> data) {
    return null;
  }
}
