import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:postgres/postgres.dart';

import 'postgres_note_repository.dart';
import 'project_repository.dart';
import 'sync/changes.dart';

const _idColumn = 'id';
const _nameColumn = 'name';
const _createdAtColumn = 'created_at';
const _updatedAtColumn = 'updated_at';
const _deletedAtColumn = 'deleted_at';
const _nameUpdatedAtColumn = 'name_updated_at';
const _descriptionColumn = 'description';
const _descriptionUpdatedAtColumn = 'description_updated_at';
const _changeNumberColumn = 'change_number';
const _sinceParameter = 'since';

const _selectAllProjects = '''
  SELECT id, name, created_at, updated_at, deleted_at, name_updated_at,
    description, description_updated_at
  FROM projects
  ORDER BY created_at
''';
const _selectProjectById = '''
  SELECT id, name, created_at, updated_at, deleted_at, name_updated_at,
    description, description_updated_at
  FROM projects
  WHERE id = @id
''';
const _selectProjectsChangedSince = '''
  SELECT id, name, created_at, updated_at, deleted_at, name_updated_at,
    description, description_updated_at, change_number
  FROM projects
  WHERE change_number > @since
  ORDER BY change_number
''';
const _upsertProject = '''
  INSERT INTO projects (id, name, created_at, updated_at, deleted_at,
    name_updated_at, description, description_updated_at)
  VALUES (@id, @name, @created_at, @updated_at, @deleted_at,
    @name_updated_at, @description, @description_updated_at)
  ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    updated_at = EXCLUDED.updated_at,
    deleted_at = EXCLUDED.deleted_at,
    name_updated_at = EXCLUDED.name_updated_at,
    description = EXCLUDED.description,
    description_updated_at = EXCLUDED.description_updated_at,
    change_number = nextval('change_numbers')
''';

/// Stockage des projets dans PostgreSQL.
class PostgresProjectRepository implements ProjectRepository {
  PostgresProjectRepository(this._session);

  final Session _session;

  @override
  Future<List<Project>> listProjects() async {
    final result = await _session.execute(_selectAllProjects);
    final projects = <Project>[];
    for (final row in result) {
      projects.add(_projectFromRow(row));
    }
    return projects;
  }

  @override
  Future<Project?> findProject(String id) async {
    final result = await _session.execute(
      Sql.named(_selectProjectById),
      parameters: {_idColumn: id},
    );
    if (result.isEmpty) {
      return null;
    }
    return _projectFromRow(result.first);
  }

  @override
  Future<void> saveProject(Project project) async {
    final session = _session;
    if (project.isDeleted && session is Pool<void>) {
      await session.runTx(
        (tx) => PostgresProjectRepository(tx).saveProject(project),
      );
      return;
    }
    await session.execute(
      Sql.named(_upsertProject),
      parameters: {
        _idColumn: project.id,
        _nameColumn: project.name,
        _createdAtColumn: TypedValue(Type.timestampTz, project.createdAt),
        _updatedAtColumn: TypedValue(Type.timestampTz, project.updatedAt),
        _deletedAtColumn: TypedValue(Type.timestampTz, project.deletedAt),
        _nameUpdatedAtColumn: TypedValue(
          Type.timestampTz,
          project.nameUpdatedAt,
        ),
        _descriptionColumn: project.description,
        _descriptionUpdatedAtColumn: TypedValue(
          Type.timestampTz,
          project.descriptionUpdatedAt,
        ),
      },
    );
    final deletedAt = project.deletedAt;
    if (deletedAt != null) {
      await PostgresNoteRepository(session)
          .detachFromProject(project.id, deletedAt);
    }
  }

  @override
  Future<Changes<Project>> listProjectsChangedSince(int changeNumber) async {
    final result = await _session.execute(
      Sql.named(_selectProjectsChangedSince),
      parameters: {_sinceParameter: changeNumber},
    );
    final projects = <Project>[];
    var lastChangeNumber = changeNumber;
    for (final row in result) {
      projects.add(_projectFromRow(row));
      lastChangeNumber = row.toColumnMap()[_changeNumberColumn] as int;
    }
    return Changes(projects, lastChangeNumber);
  }

  Project _projectFromRow(ResultRow row) {
    final columns = row.toColumnMap();
    return Project(
      id: columns[_idColumn] as String,
      name: columns[_nameColumn] as String,
      createdAt: columns[_createdAtColumn] as DateTime,
      updatedAt: columns[_updatedAtColumn] as DateTime,
      deletedAt: columns[_deletedAtColumn] as DateTime?,
      nameUpdatedAt: columns[_nameUpdatedAtColumn] as DateTime,
      description: columns[_descriptionColumn] as String,
      descriptionUpdatedAt: columns[_descriptionUpdatedAtColumn] as DateTime,
    );
  }
}
