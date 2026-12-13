import 'package:kokonotsu_core/kokonotsu_core.dart';

const progressKey = 'progress';

class FakeBlockType implements BlockType {
  FakeBlockType(this.id, {this.measuresProgress = true});

  @override
  final String id;

  final bool measuresProgress;

  @override
  String get displayName {
    return 'Fake $id';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return {progressKey: 0.0};
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    if (data[progressKey] is! double) {
      return 'Field "$progressKey" must be a number.';
    }
    return null;
  }

  @override
  double? computeProgress(Map<String, Object?> data) {
    if (!measuresProgress) {
      return null;
    }
    return data[progressKey] as double;
  }
}
