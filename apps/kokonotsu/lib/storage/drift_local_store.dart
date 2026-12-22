import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'drift_notes.dart';
import 'local_database.dart';
import 'local_store.dart';

const _notesCursorRowId = 1;
const _cursorRowId = 0;
const _initialChangeNumber = 0;

/// Copie locale enregistrée dans la base SQLite de l'appareil.
class DriftLocalStore implements LocalStore {
  DriftLocalStore(this._database);

  final LocalDatabase _database;
  late final _notes = DriftNotes(_database);

  @override
  Future<void> transaction(Future<void> Function() action) =>
      _database.transaction(action);

  @override
  Future<List<Note>> listNotes() => _notes.list();

  @override
  Future<Note?> findNote(String id) => _notes.find(id);

  @override
  Future<bool> isNotePending(String id) async =>
      (await _notes.row(id))?.pending ?? false;

  @override
  Future<void> saveNote(Note note, {required bool pending}) {
    return transaction(() async {
      final id = note.projectId.value;
      if (id != null) {
        final deletedAt = (await findProject(id))?.deletedAt;
        if (deletedAt != null) {
          note = note.detachFromProject(deletedAt);
        }
      }
      await _notes.save(note, pending: pending);
    });
  }

  @override
  Future<List<Project>> listProjects() async {
    final rows = await _database.select(_database.localProjects).get();
    final projects = <Project>[];
    for (final row in rows) {
      final project = _readProject(row.content);
      if (!project.isDeleted) {
        projects.add(project);
      }
    }
    projects.sort(_compareByCreation);
    return projects;
  }

  @override
  Future<List<Block>> listBlocks(String projectId) async {
    final query = _database.select(_database.localBlocks);
    query.where(_belongsToProject(projectId));
    final blocks = <Block>[];
    for (final row in await query.get()) {
      final block = _readBlock(row.content);
      if (!block.isDeleted) {
        blocks.add(block);
      }
    }
    blocks.sort(_compareByPosition);
    return blocks;
  }

  @override
  Future<Project?> findProject(String id) async {
    final row = await _findProjectRow(id);
    if (row == null) {
      return null;
    }
    return _readProject(row.content);
  }

  @override
  Future<Block?> findBlock(String id) async {
    final row = await _findBlockRow(id);
    if (row == null) {
      return null;
    }
    return _readBlock(row.content);
  }

  @override
  Future<bool> isProjectPending(String id) async {
    final row = await _findProjectRow(id);
    if (row == null) {
      return false;
    }
    return row.pending;
  }

  @override
  Future<bool> isBlockPending(String id) async {
    final row = await _findBlockRow(id);
    if (row == null) {
      return false;
    }
    return row.pending;
  }

  @override
  Future<void> saveProject(Project project, {required bool pending}) {
    return transaction(() async {
      await _database
          .into(_database.localProjects)
          .insertOnConflictUpdate(
            LocalProjectsCompanion.insert(
              id: project.id,
              content: jsonEncode(project.toJson()),
              pending: pending,
            ),
          );
      final deletedAt = project.deletedAt;
      if (deletedAt != null) {
        await _notes.detachFromProject(project.id, deletedAt);
      }
    });
  }

  @override
  Future<void> saveBlock(Block block, {required bool pending}) async {
    await _database
        .into(_database.localBlocks)
        .insertOnConflictUpdate(
          LocalBlocksCompanion.insert(
            id: block.id,
            projectId: block.projectId,
            content: jsonEncode(block.toJson()),
            pending: pending,
          ),
        );
  }

  @override
  Future<PendingChanges> listPendingChanges() =>
      _database.transaction(_readPending);

  Future<PendingChanges> _readPending() async {
    final projectQuery = _database.select(_database.localProjects);
    projectQuery.where(_isPendingProject);
    final projects = <Project>[];
    for (final row in await projectQuery.get()) {
      projects.add(_readProject(row.content));
    }

    final blockQuery = _database.select(_database.localBlocks);
    blockQuery.where(_isPendingBlock);
    final blocks = <Block>[];
    for (final row in await blockQuery.get()) {
      blocks.add(_readBlock(row.content));
    }
    return PendingChanges(
      projects: projects,
      blocks: blocks,
      notes: await _notes.list(pendingOnly: true),
    );
  }

  @override
  Future<void> markSent(PendingChanges sent) async {
    await _notes.markSent(sent.notes);
    for (final project in sent.projects) {
      final update = _database.update(_database.localProjects);
      update.where(_hasProjectContent(project));
      await update.write(const LocalProjectsCompanion(pending: Value(false)));
    }
    for (final block in sent.blocks) {
      final update = _database.update(_database.localBlocks);
      update.where(_hasBlockContent(block));
      await update.write(const LocalBlocksCompanion(pending: Value(false)));
    }
  }

  @override
  Future<int> readChangeNumber() => _readCursor(_cursorRowId);

  @override
  Future<int> readNotesChangeNumber() => _readCursor(_notesCursorRowId);

  Future<int> _readCursor(int id) async {
    final query = _database.select(_database.syncCursors);
    query.where((table) => table.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) {
      return _initialChangeNumber;
    }
    return row.changeNumber;
  }

  @override
  Future<void> saveChangeNumber(int changeNumber) =>
      _saveCursor(_cursorRowId, changeNumber);

  @override
  Future<void> saveNotesChangeNumber(int changeNumber) =>
      _saveCursor(_notesCursorRowId, changeNumber);

  Future<void> _saveCursor(int id, int changeNumber) async {
    await _database
        .into(_database.syncCursors)
        .insertOnConflictUpdate(
          SyncCursorsCompanion.insert(
            id: Value(id),
            changeNumber: changeNumber,
          ),
        );
  }

  @override
  Future<int?> readSeenNotificationNumber() async {
    final query = _database.select(_database.seenNotifications);
    final row = await query.getSingleOrNull();
    return row?.lastNumber;
  }

  @override
  Future<void> saveSeenNotificationNumber(int number) async {
    await _database
        .into(_database.seenNotifications)
        .insertOnConflictUpdate(
          SeenNotificationsCompanion.insert(
            id: const Value(_cursorRowId),
            lastNumber: number,
          ),
        );
  }

  Future<LocalProject?> _findProjectRow(String id) {
    final query = _database.select(_database.localProjects);
    query.where(_hasProjectId(id));
    return query.getSingleOrNull();
  }

  Future<LocalBlock?> _findBlockRow(String id) {
    final query = _database.select(_database.localBlocks);
    query.where(_hasBlockId(id));
    return query.getSingleOrNull();
  }

  Expression<bool> Function($LocalProjectsTable table) _hasProjectId(
    String id,
  ) {
    Expression<bool> matches($LocalProjectsTable table) {
      return table.id.equals(id);
    }

    return matches;
  }

  Expression<bool> Function($LocalBlocksTable table) _hasBlockId(String id) {
    Expression<bool> matches($LocalBlocksTable table) {
      return table.id.equals(id);
    }

    return matches;
  }

  Expression<bool> Function($LocalBlocksTable table) _belongsToProject(
    String projectId,
  ) {
    Expression<bool> matches($LocalBlocksTable table) {
      return table.projectId.equals(projectId);
    }

    return matches;
  }

  Expression<bool> Function($LocalProjectsTable table) _hasProjectContent(
    Project project,
  ) {
    Expression<bool> matches($LocalProjectsTable table) {
      return table.id.equals(project.id) &
          table.content.equals(jsonEncode(project.toJson()));
    }

    return matches;
  }

  Expression<bool> Function($LocalBlocksTable table) _hasBlockContent(
    Block block,
  ) {
    Expression<bool> matches($LocalBlocksTable table) {
      return table.id.equals(block.id) &
          table.content.equals(jsonEncode(block.toJson()));
    }

    return matches;
  }

  Expression<bool> _isPendingProject($LocalProjectsTable table) {
    return table.pending.equals(true);
  }

  Expression<bool> _isPendingBlock($LocalBlocksTable table) {
    return table.pending.equals(true);
  }

  Project _readProject(String content) {
    return Project.fromJson(jsonDecode(content) as Map<String, Object?>);
  }

  Block _readBlock(String content) {
    return Block.fromJson(jsonDecode(content) as Map<String, Object?>);
  }
}

int _compareByCreation(Project first, Project second) {
  return first.createdAt.compareTo(second.createdAt);
}

int _compareByPosition(Block first, Block second) {
  return first.position.compareTo(second.position);
}
