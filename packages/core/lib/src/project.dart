import 'json_dates.dart';

const _idKey = 'id';
const _nameKey = 'name';
const _createdAtKey = 'created_at';
const _updatedAtKey = 'updated_at';
const _deletedAtKey = 'deleted_at';

/// Projet suivi.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Project.fromJson(Map<String, Object?> json) {
    return Project(
      id: json[_idKey] as String,
      name: json[_nameKey] as String,
      createdAt: readDate(json[_createdAtKey]),
      updatedAt: readDate(json[_updatedAtKey]),
      deletedAt: readOptionalDate(json[_deletedAtKey]),
    );
  }

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted {
    return deletedAt != null;
  }

  Map<String, Object?> toJson() {
    return {
      _idKey: id,
      _nameKey: name,
      _createdAtKey: createdAt.toIso8601String(),
      _updatedAtKey: updatedAt.toIso8601String(),
      _deletedAtKey: writeOptionalDate(deletedAt),
    };
  }
}
