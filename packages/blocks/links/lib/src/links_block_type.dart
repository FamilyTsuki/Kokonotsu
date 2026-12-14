import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'link_list.dart';

/// Type de bloc « liens ».
class LinksBlockType implements BlockType {
  const LinksBlockType();

  @override
  String get id {
    return 'links';
  }

  @override
  String get displayName {
    return 'Liens';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return const LinkList([]).toData();
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    try {
      LinkList.fromData(data);
      return null;
    } on FormatException catch (error) {
      return error.message;
    }
  }

  /// Des liens ne mesurent pas l'avancement : ils n'en ont jamais.
  @override
  double? computeProgress(Map<String, Object?> data) {
    return null;
  }
}
