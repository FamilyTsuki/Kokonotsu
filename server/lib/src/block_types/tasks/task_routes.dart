import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../json_http.dart';
import '../../progress/project_blocks.dart';
import '../../progress/request_errors.dart';
import '../../progress/request_fields.dart';
import 'task_json.dart';

const _titleField = 'title';
const _doneField = 'done';
const _dueField = 'due';
const _tasksType = TasksBlockType();

/// Tâches d'un projet, rangées dans son premier bloc tâches.
class TaskRoutes {
  TaskRoutes(this.projectBlocks);

  final ProjectBlocks projectBlocks;

  void register(Router router) {
    router.get('/projects/<projectId>/tasks', _listTasks);
    router.post('/projects/<projectId>/tasks', _addTask);
    router.get('/projects/<projectId>/tasks/<taskId>', _readTask);
    router.patch('/projects/<projectId>/tasks/<taskId>', _updateTask);
    router.delete('/projects/<projectId>/tasks/<taskId>', _deleteTask);
  }

  Future<Response> _listTasks(Request request, String projectId) {
    Future<Response> handle() async {
      final tasksJson = <Map<String, Object?>>[];
      for (final task in (await _readTaskList(projectId)).tasks) {
        tasksJson.add(taskJson(task));
      }
      return jsonResponse(HttpStatus.ok, {'tasks': tasksJson});
    }

    return respondWithErrors(handle);
  }

  Future<Response> _addTask(Request request, String projectId) {
    Future<Response> handle() async {
      await projectBlocks.requireProject(projectId);
      final body = await readRequestObject(request);
      final title = readRequiredText(body, _titleField);
      final due = readOptionalDate(body, _dueField);

      final block = await projectBlocks.findOrAddBlock(projectId, _tasksType);
      final updatedList = TaskList.fromData(block.data)
          .withNewTask(title, due: due);
      await projectBlocks.saveData(block, updatedList.toData());

      final newTask = updatedList.tasks.last;
      return createdResponse(
        '/projects/$projectId/tasks/${newTask.id}',
        taskJson(newTask),
      );
    }

    return respondWithErrors(handle);
  }

  Future<Response> _readTask(Request request, String projectId, String taskId) {
    Future<Response> handle() async {
      final task = _requireTask(await _readTaskList(projectId), taskId);
      return jsonResponse(HttpStatus.ok, taskJson(task));
    }

    return respondWithErrors(handle);
  }

  Future<Response> _updateTask(
    Request request,
    String projectId,
    String taskId,
  ) {
    Future<Response> handle() async {
      final block = await _requireTasksBlock(projectId);
      final taskList = TaskList.fromData(block.data);
      _requireTask(taskList, taskId);

      final body = await readRequestObject(request);
      requireOneOf(body, [_titleField, _doneField, _dueField]);
      final updatedList = _applyChanges(taskList, taskId, body);
      await projectBlocks.saveData(block, updatedList.toData());
      return jsonResponse(
        HttpStatus.ok,
        taskJson(updatedList.findTask(taskId)!),
      );
    }

    return respondWithErrors(handle);
  }

  Future<Response> _deleteTask(
    Request request,
    String projectId,
    String taskId,
  ) {
    Future<Response> handle() async {
      final block = await _requireTasksBlock(projectId);
      final taskList = TaskList.fromData(block.data);
      _requireTask(taskList, taskId);
      await projectBlocks.saveData(
        block,
        taskList.withoutTask(taskId).toData(),
      );
      return Response(HttpStatus.noContent);
    }

    return respondWithErrors(handle);
  }

  TaskList _applyChanges(
    TaskList taskList,
    String taskId,
    Map<String, Object?> body,
  ) {
    var updatedList = taskList;
    if (body.containsKey(_titleField)) {
      final title = readRequiredText(body, _titleField);
      updatedList = updatedList.withTaskTitle(taskId, title);
    }
    final done = readOptionalBool(body, _doneField);
    if (done != null) {
      updatedList = updatedList.withTaskDone(taskId, done: done);
    }
    if (body.containsKey(_dueField)) {
      final due = readOptionalDate(body, _dueField);
      updatedList = updatedList.withTaskDue(taskId, due);
    }
    return updatedList;
  }

  Future<TaskList> _readTaskList(String projectId) async {
    final block = await projectBlocks.findBlockOfType(projectId, _tasksType.id);
    if (block == null) {
      return const TaskList([]);
    }
    return TaskList.fromData(block.data);
  }

  Future<Block> _requireTasksBlock(String projectId) async {
    final block = await projectBlocks.findBlockOfType(projectId, _tasksType.id);
    if (block == null) {
      throw ResourceNotFoundException('Project "$projectId" has no tasks.');
    }
    return block;
  }

  Task _requireTask(TaskList taskList, String taskId) {
    final task = taskList.findTask(taskId);
    if (task == null) {
      throw ResourceNotFoundException('Task "$taskId" does not exist.');
    }
    return task;
  }
}
