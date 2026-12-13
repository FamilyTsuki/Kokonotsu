import 'json_dates.dart';

const _idKey = 'id';
const _projectIdKey = 'project_id';
const _typeKey = 'type';
const _positionKey = 'position';
const _schemaVersionKey = 'schema_version';
const _dataKey = 'data';
const _updatedAtKey = 'updated_at';
const _deletedAtKey = 'deleted_at';
const _positionUpdatedAtKey = 'position_updated_at';
const _dataUpdatedAtKey = 'data_updated_at';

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
    this._positionUpdatedAt,
    this._dataUpdatedAt,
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
      positionUpdatedAt: readOptionalDate(json[_positionUpdatedAtKey]),
      dataUpdatedAt: readOptionalDate(json[_dataUpdatedAtKey]),
    );
  }

  final String id;
  final String projectId;
  final String type;
  final int position;
  final int schemaVersion;
  final Map<String, Object?> data;

  /// Date du dernier changement, tous champs confondus.
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime? _positionUpdatedAt;
  final DateTime? _dataUpdatedAt;

  /// Date du dernier déplacement, [updatedAt] si elle n'est pas connue.
  DateTime get positionUpdatedAt {
    final date = _positionUpdatedAt;
    if (date == null) {
      return updatedAt;
    }
    return date;
  }

  /// Date du dernier changement des données, [updatedAt] si elle n'est pas connue.
  DateTime get dataUpdatedAt {
    final date = _dataUpdatedAt;
    if (date == null) {
      return updatedAt;
    }
    return date;
  }

  bool get isDeleted {
    return deletedAt != null;
  }

  Block withData(Map<String, Object?> newData, DateTime changedAt) {
    return Block(
      id: id,
      projectId: projectId,
      type: type,
      position: position,
      schemaVersion: schemaVersion,
      data: newData,
      updatedAt: changedAt,
      deletedAt: deletedAt,
      positionUpdatedAt: positionUpdatedAt,
      dataUpdatedAt: changedAt,
    );
  }

  Block withPosition(int newPosition, DateTime changedAt) {
    return Block(
      id: id,
      projectId: projectId,
      type: type,
      position: newPosition,
      schemaVersion: schemaVersion,
      data: data,
      updatedAt: changedAt,
      deletedAt: deletedAt,
      positionUpdatedAt: changedAt,
      dataUpdatedAt: dataUpdatedAt,
    );
  }

  Block delete(DateTime deletedAt) {
    return Block(
      id: id,
      projectId: projectId,
      type: type,
      position: position,
      schemaVersion: schemaVersion,
      data: data,
      updatedAt: deletedAt,
      deletedAt: deletedAt,
      positionUpdatedAt: positionUpdatedAt,
      dataUpdatedAt: dataUpdatedAt,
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
      _positionUpdatedAtKey: positionUpdatedAt.toIso8601String(),
      _dataUpdatedAtKey: dataUpdatedAt.toIso8601String(),
    };
  }
}
