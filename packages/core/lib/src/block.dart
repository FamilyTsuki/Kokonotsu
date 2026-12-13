import 'json_dates.dart';

const _idKey = 'id';
const _projectIdKey = 'project_id';
const _typeKey = 'type';
const _positionKey = 'position';
const _schemaVersionKey = 'schema_version';
const _dataKey = 'data';
const _updatedAtKey = 'updated_at';
const _deletedAtKey = 'deleted_at';

/// Bloc d'un projet, avec des données propres à son type.
class Block {
  const Block({
    required this.id,
    required this.projectId,
    required this.type,
    required this.position,
    required this.schemaVersion,
    required this.data,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Block.fromJson(Map<String, Object?> json) {
    return Block(
      id: json[_idKey] as String,
      projectId: json[_projectIdKey] as String,
      type: json[_typeKey] as String,
      position: json[_positionKey] as int,
      schemaVersion: json[_schemaVersionKey] as int,
      data: Map<String, Object?>.from(json[_dataKey] as Map),
      updatedAt: readDate(json[_updatedAtKey]),
      deletedAt: readOptionalDate(json[_deletedAtKey]),
    );
  }

  final String id;
  final String projectId;
  final String type;
  final int position;
  final int schemaVersion;
  final Map<String, Object?> data;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted {
    return deletedAt != null;
  }

  Block withData(Map<String, Object?> newData, DateTime changedAt) {
    return _copy(newData, position, changedAt, deletedAt);
  }

  Block withPosition(int newPosition, DateTime changedAt) {
    return _copy(data, newPosition, changedAt, deletedAt);
  }

  Block delete(DateTime deletedAt) {
    return _copy(data, position, deletedAt, deletedAt);
  }

  Block _copy(
    Map<String, Object?> newData,
    int newPosition,
    DateTime newUpdatedAt,
    DateTime? newDeletedAt,
  ) {
    return Block(
      id: id,
      projectId: projectId,
      type: type,
      position: newPosition,
      schemaVersion: schemaVersion,
      data: newData,
      updatedAt: newUpdatedAt,
      deletedAt: newDeletedAt,
    );
  }

  Map<String, Object?> toJson() {
    return {
      _idKey: id,
      _projectIdKey: projectId,
      _typeKey: type,
      _positionKey: position,
      _schemaVersionKey: schemaVersion,
      _dataKey: data,
      _updatedAtKey: updatedAt.toIso8601String(),
      _deletedAtKey: writeOptionalDate(deletedAt),
    };
  }
}
