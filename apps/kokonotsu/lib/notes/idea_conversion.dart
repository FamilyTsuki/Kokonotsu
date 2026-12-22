import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../storage/local_changes.dart';

class IdeaConversion {
  const IdeaConversion(this.note, this.block, this.task, this.createdBlock);

  final Note note;
  final Block block;
  final Task task;
  final bool createdBlock;
}

extension IdeaChanges on LocalChanges {
  Future<IdeaConversion?> convertIdea(String id) async {
    IdeaConversion? result;
    await store.transaction(() async {
      final idea = await store.findNote(id);
      if (idea == null ||
          idea.isDeleted ||
          idea.kind.value != NoteKind.idea ||
          idea.status.value != NoteStatus.filed) {
        return;
      }
      final projectId = idea.projectId.value;
      if (projectId == null ||
          (await store.findProject(projectId))?.isDeleted != false) {
        return;
      }
      const type = TasksBlockType();
      final blocks = await store.listBlocks(projectId);
      Block? existing;
      for (final block in blocks) {
        if (block.type == type.id) {
          existing = block;
          break;
        }
      }
      final block = existing ?? await addBlock(projectId, type.id);
      final tasks = TaskList.fromData(block.data).withNewTask(idea.text.value);
      final updated = await updateBlockData(block, tasks.toData());
      final archived = idea.archive(now().toUtc());
      await store.saveNote(archived, pending: true);
      result = IdeaConversion(
        archived,
        updated,
        tasks.tasks.last,
        existing == null,
      );
    });
    return result;
  }

  Future<bool> undoConversion(IdeaConversion conversion) async {
    var undone = false;
    await store.transaction(() async {
      final note = await store.findNote(conversion.note.id);
      final block = await store.findBlock(conversion.block.id);
      if (note == null ||
          note.isDeleted ||
          block == null ||
          block.isDeleted ||
          note.projectId.value != block.projectId ||
          note.status.value != NoteStatus.archived ||
          note.status.updatedAt != conversion.note.status.updatedAt) {
        return;
      }
      final tasks = TaskList.fromData(block.data);
      final task = tasks.findTask(conversion.task.id);
      if (task == null ||
          task.title != conversion.task.title ||
          task.done ||
          task.due != null) {
        return;
      }
      final remaining = tasks.withoutTask(task.id);
      if (remaining.tasks.isEmpty && conversion.createdBlock) {
        await removeBlock(block);
      } else {
        await updateBlockData(block, remaining.toData());
      }
      await store.saveNote(
        note.file(block.projectId, now().toUtc()),
        pending: true,
      );
      undone = true;
    });
    return undone;
  }
}
