import 'json_dates.dart';

const _idKey = 'id';
const _nameKey = 'name';
const _createdAtKey = 'created_at';
const _updatedAtKey = 'updated_at';
const _nameUpdatedAtKey = 'name_updated_at';
const _deletedAtKey = 'deleted_at';

/// Projet suivi.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this._nameUpdatedAt,
  });

  factory Project.fromJson(Map<String, Object?> json) {
    return Project(
      id: json[_idKey] as String,
      name: json[_nameKey] as String,
      createdAt: readDate(json[_createdAtKey]),
      updatedAt: readDate(json[_updatedAtKey]),
      deletedAt: readOptionalDate(json[_deletedAtKey]),
      nameUpdatedAt: readOptionalDate(json[_nameUpdatedAtKey]),
    );
  }

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime? _nameUpdatedAt;

  /// Date du dernier changement du nom, [updatedAt] si elle n'est pas connue.
  DateTime get nameUpdatedAt {
    final date = _nameUpdatedAt;
    if (date == null) {
      return updatedAt;
    }
    return date;
  }

  bool get isDeleted {
    return deletedAt != null;
  }

  /// Même projet avec le nom [newName], changé à [changedAt].
  Project withName(String newName, DateTime changedAt) {
    return Project(
      id: id,
      name: newName,
      createdAt: createdAt,
      updatedAt: changedAt,
      deletedAt: deletedAt,
      nameUpdatedAt: changedAt,
    );
  }

  /// Même projet, supprimé à [deletedAt]. La date du nom est gardée.
  Project delete(DateTime deletedAt) {
    return Project(
      id: id,
      name: name,
      createdAt: createdAt,
      updatedAt: deletedAt,
      deletedAt: deletedAt,
      nameUpdatedAt: nameUpdatedAt,
    );
  }

  Map<String, Object?> toJson() {
    return {
      _idKey: id,
      _nameKey: name,
      _createdAtKey: createdAt.toIso8601String(),
      _updatedAtKey: updatedAt.toIso8601String(),
      _deletedAtKey: writeOptionalDate(deletedAt),
      _nameUpdatedAtKey: nameUpdatedAt.toIso8601String(),
    };
  }
}
