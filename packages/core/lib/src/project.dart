import 'json_dates.dart';

const _idKey = 'id';
const _nameKey = 'name';
const _createdAtKey = 'created_at';
const _updatedAtKey = 'updated_at';
const _nameUpdatedAtKey = 'name_updated_at';
const _deletedAtKey = 'deleted_at';
const _descriptionKey = 'description';
const _descriptionUpdatedAtKey = 'description_updated_at';

/// Projet suivi.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this._nameUpdatedAt,
    this.description = '',
    this._descriptionUpdatedAt,
  });

  factory Project.fromJson(Map<String, Object?> json) {
    return Project(
      id: json[_idKey] as String,
      name: json[_nameKey] as String,
      createdAt: readDate(json[_createdAtKey]),
      updatedAt: readDate(json[_updatedAtKey]),
      deletedAt: readOptionalDate(json[_deletedAtKey]),
      nameUpdatedAt: readOptionalDate(json[_nameUpdatedAtKey]),
      description: _readDescription(json),
      descriptionUpdatedAt: readOptionalDate(json[_descriptionUpdatedAtKey]),
    );
  }

  static String _readDescription(Map<String, Object?> json) {
    final description = json[_descriptionKey];
    if (description is String) {
      return description;
    }
    return '';
  }

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime? _nameUpdatedAt;

  /// Texte libre qui dit ce qu'est le projet, vide s'il n'y en a pas.
  final String description;
  final DateTime? _descriptionUpdatedAt;

  /// Date du dernier changement du nom, [updatedAt] si elle n'est pas connue.
  DateTime get nameUpdatedAt {
    final date = _nameUpdatedAt;
    if (date == null) {
      return updatedAt;
    }
    return date;
  }

  /// Date du dernier changement de la description, [createdAt] si elle n'est
  /// pas connue : un ancien appareil ne peut pas effacer une description.
  DateTime get descriptionUpdatedAt {
    final date = _descriptionUpdatedAt;
    if (date == null) {
      return createdAt;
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
      description: description,
      descriptionUpdatedAt: descriptionUpdatedAt,
    );
  }

  /// Même projet avec la description [newDescription], sans espaces autour,
  /// changée à [changedAt].
  Project withDescription(String newDescription, DateTime changedAt) {
    return Project(
      id: id,
      name: name,
      createdAt: createdAt,
      updatedAt: changedAt,
      deletedAt: deletedAt,
      nameUpdatedAt: nameUpdatedAt,
      description: newDescription.trim(),
      descriptionUpdatedAt: changedAt,
    );
  }

  /// Même projet, supprimé à [deletedAt]. Le nom, la description et leurs
  /// dates sont gardés.
  Project delete(DateTime deletedAt) {
    return Project(
      id: id,
      name: name,
      createdAt: createdAt,
      updatedAt: deletedAt,
      deletedAt: deletedAt,
      nameUpdatedAt: nameUpdatedAt,
      description: description,
      descriptionUpdatedAt: descriptionUpdatedAt,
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
      _descriptionKey: description,
      _descriptionUpdatedAtKey: descriptionUpdatedAt.toIso8601String(),
    };
  }
}
