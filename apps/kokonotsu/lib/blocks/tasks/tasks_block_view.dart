import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import 'task_dialogs.dart';
import 'task_row.dart';

const _fieldGap = 12.0;

/// Contenu d'un bloc tâches : cases à cocher, ajout, renommage et
/// suppression de tâche.
class TasksBlockView extends StatefulWidget {
  const TasksBlockView({
    super.key,
    required this.block,
    required this.onDataChanged,
  });

  final Block block;
  final Future<void> Function(Map<String, Object?> data) onDataChanged;

  @override
  State<TasksBlockView> createState() {
    return _TasksBlockViewState();
  }
}

class _TasksBlockViewState extends State<TasksBlockView> {
  final _newTaskController = TextEditingController();

  @override
  void dispose() {
    _newTaskController.dispose();
    super.dispose();
  }

  TaskList get _taskList {
    return TaskList.fromData(widget.block.data);
  }

  Future<void> _toggleTask(String taskId) async {
    await widget.onDataChanged(_taskList.withTaskToggled(taskId).toData());
  }

  Future<void> _setTaskDue(String taskId, DueDate? due) async {
    await widget.onDataChanged(_taskList.withTaskDue(taskId, due).toData());
  }

  Future<void> _renameTask(Task task) async {
    final newTitle = await askTaskNewTitle(context, task.title);
    if (newTitle == null || newTitle == task.title) {
      return;
    }
    await widget.onDataChanged(
      _taskList.withTaskTitle(task.id, newTitle).toData(),
    );
  }

  Future<void> _removeTask(Task task) async {
    final confirmed = await confirmTaskRemoval(context, task.title);
    if (!confirmed) {
      return;
    }
    await widget.onDataChanged(_taskList.withoutTask(task.id).toData());
  }

  Future<void> _addTask() async {
    final title = _newTaskController.text.trim();
    if (title.isEmpty) {
      return;
    }
    _newTaskController.clear();
    await widget.onDataChanged(_taskList.withNewTask(title).toData());
  }

  void _addTaskFromKeyboard(String title) {
    _addTask();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._buildTaskRows(_taskList),
        const SizedBox(height: _fieldGap),
        TextField(
          controller: _newTaskController,
          decoration: const InputDecoration(hintText: 'Nouvelle tâche'),
          onSubmitted: _addTaskFromKeyboard,
        ),
      ],
    );
  }

  List<Widget> _buildTaskRows(TaskList taskList) {
    final today = DueDate.fromDateTime(DateTime.now());
    final rows = <Widget>[];
    final tasks = taskList.tasks;
    for (var position = 0; position < tasks.length; position++) {
      final task = tasks[position];

      void toggle() {
        _toggleTask(task.id);
      }

      void changeDue(DueDate? due) {
        _setTaskDue(task.id, due);
      }

      void rename() {
        _renameTask(task);
      }

      void remove() {
        _removeTask(task);
      }

      rows.add(
        TaskRow(
          task: task,
          position: position,
          today: today,
          onToggle: toggle,
          onDueChanged: changeDue,
          onRename: rename,
          onRemove: remove,
        ),
      );
    }
    return rows;
  }
}
