import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import 'task_row.dart';

const _padding = 16.0;

/// Affichage d'un bloc tâches : cases à cocher et ajout de tâche.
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
    final taskList = _taskList;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tâches · ${formatProgress(taskList.progress)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ..._buildTaskRows(taskList),
            TextField(
              controller: _newTaskController,
              decoration: const InputDecoration(hintText: 'Nouvelle tâche'),
              onSubmitted: _addTaskFromKeyboard,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTaskRows(TaskList taskList) {
    final today = DueDate.fromDateTime(DateTime.now());
    final rows = <Widget>[];
    for (final task in taskList.tasks) {
      void toggle() {
        _toggleTask(task.id);
      }

      void changeDue(DueDate? due) {
        _setTaskDue(task.id, due);
      }

      rows.add(
        TaskRow(
          task: task,
          today: today,
          onToggle: toggle,
          onDueChanged: changeDue,
        ),
      );
    }
    return rows;
  }
}
