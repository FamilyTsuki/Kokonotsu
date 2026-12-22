import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:postgres/postgres.dart';

import '../sync/changes.dart';
import 'block_repository.dart';

const _idColumn = 'id';
const _projectIdColumn = 'project_id';
const _typeColumn = 'type';
const _positionColumn = 'position';
const _schemaVersionColumn = 'schema_version';
const _dataColumn = 'data';
const _updatedAtColumn = 'updated_at';
const _deletedAtColumn = 'deleted_at';
const _positionUpdatedAtColumn = 'position_updated_at';
const _dataUpdatedAtColumn = 'data_updated_at';
const _changeNumberColumn = 'change_number';
const _sinceParameter = 'since';

const _selectColumns = '''
  SELECT id, project_id, type, position, schema_version, data, updated_at,
    deleted_at, position_updated_at, data_updated_at
  FROM blocks
''';
const _selectBlockById = '$_selectColumns WHERE id = @id';
const _selectActiveBlocks =
    '''
  $_selectColumns
  WHERE project_id = @project_id AND deleted_at IS NULL
  ORDER BY position
''';
const _selectBlocksChangedSince = '''
  SELECT id, project_id, type, position, schema_version, data, updated_at,
    deleted_at, position_updated_at, data_updated_at, change_number
  FROM blocks
  WHERE change_number > @since
  ORDER BY change_number
''';
const _upsertBlock = '''
  INSERT INTO blocks (id, project_id, type, position, schema_version, data,
    updated_at, deleted_at, position_updated_at, data_updated_at)
  VALUES (@id, @project_id, @type, @position, @schema_version, @data,
    @updated_at, @deleted_at, @position_updated_at, @data_updated_at)
  ON CONFLICT (id) DO UPDATE SET
    position = EXCLUDED.position,
    schema_version = EXCLUDED.schema_version,
    data = EXCLUDED.data,
    updated_at = EXCLUDED.updated_at,
    deleted_at = EXCLUDED.deleted_at,
    position_updated_at = EXCLUDED.position_updated_at,
    data_updated_at = EXCLUDED.data_updated_at,
    change_number = nextval('change_numbers')
''';

/// Stockage des blocs dans PostgreSQL.
class PostgresBlockRepository implements BlockRepository {
  PostgresBlockRepository(this._session);

  final Session _session;

  @override
  Future<Block?> findBlock(String id) async {
    final result = await _session.execute(
      Sql.named(_selectBlockById),
      parameters: {_idColumn: id},
    );
    if (result.isEmpty) {
      return null;
    }
    return _blockFromRow(result.first);
  }

  @override
  Future<List<Block>> listActiveBlocks(String projectId) async {
    final result = await _session.execute(
      Sql.named(_selectActiveBlocks),
      parameters: {_projectIdColumn: projectId},
    );
    final blocks = <Block>[];
    for (final row in result) {
      blocks.add(_blockFromRow(row));
    }
    return blocks;
  }

  @override
  Future<void> saveBlock(Block block) async {
    await _session.execute(
      Sql.named(_upsertBlock),
      parameters: {
        _idColumn: block.id,
        _projectIdColumn: block.projectId,
        _typeColumn: block.type,
        _positionColumn: block.position,
        _schemaVersionColumn: block.schemaVersion,
        _dataColumn: TypedValue(Type.jsonb, block.data),
        _updatedAtColumn: TypedValue(Type.timestampTz, block.updatedAt),
        _deletedAtColumn: TypedValue(Type.timestampTz, block.deletedAt),
        _positionUpdatedAtColumn: TypedValue(
          Type.timestampTz,
          block.positionUpdatedAt,
        ),
        _dataUpdatedAtColumn: TypedValue(Type.timestampTz, block.dataUpdatedAt),
      },
    );
  }

  @override
  Future<Changes<Block>> listBlocksChangedSince(int changeNumber) async {
    final result = await _session.execute(
      Sql.named(_selectBlocksChangedSince),
      parameters: {_sinceParameter: changeNumber},
    );
    final blocks = <Block>[];
    var lastChangeNumber = changeNumber;
    for (final row in result) {
      blocks.add(_blockFromRow(row));
      lastChangeNumber = row.toColumnMap()[_changeNumberColumn] as int;
    }
    return Changes(blocks, lastChangeNumber);
  }

  Block _blockFromRow(ResultRow row) {
    final columns = row.toColumnMap();
    return Block(
      id: columns[_idColumn] as String,
      projectId: columns[_projectIdColumn] as String,
      type: columns[_typeColumn] as String,
      position: columns[_positionColumn] as int,
      schemaVersion: columns[_schemaVersionColumn] as int,
      data: Map<String, Object?>.from(columns[_dataColumn] as Map),
      updatedAt: columns[_updatedAtColumn] as DateTime,
      deletedAt: columns[_deletedAtColumn] as DateTime?,
      positionUpdatedAt: columns[_positionUpdatedAtColumn] as DateTime,
      dataUpdatedAt: columns[_dataUpdatedAtColumn] as DateTime,
    );
  }
}
