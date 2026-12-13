import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import 'due_label.dart';

const _yearsBefore = 1;
const _yearsAfter = 5;

/// Une tâche : case à cocher, échéance et boutons pour la changer.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.today,
    required this.onToggle,
    required this.onDueChanged,
  });

  final Task task;
  final DueDate today;
  final VoidCallback onToggle;
  final void Function(DueDate? due) onDueChanged;

  @override
  Widget build(BuildContext context) {
    void toggle(bool? checked) {
      onToggle();
    }

    return CheckboxListTile(
      value: task.done,
      title: Text(task.title),
      subtitle: _buildDueLabel(context),
      onChanged: toggle,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      secondary: _buildDueButtons(context),
    );
  }

  Widget? _buildDueLabel(BuildContext context) {
    final due = task.due;
    if (due == null) {
      return null;
    }
    final theme = Theme.of(context);
    var color = theme.colorScheme.onSurfaceVariant;
    if (isOverdue(task, today)) {
      color = theme.colorScheme.error;
    }
    return Text(
      'Échéance : ${formatDueDate(due)}',
      style: TextStyle(color: color),
    );
  }

  Widget _buildDueButtons(BuildContext context) {
    void pickDueDate() {
      _pickDueDate(context);
    }

    void removeDueDate() {
      onDueChanged(null);
    }

    final buttons = <Widget>[
      IconButton(
        icon: const Icon(Icons.event_outlined),
        tooltip: 'Choisir une échéance',
        onPressed: pickDueDate,
      ),
    ];
    if (task.due != null) {
      buttons.add(
        IconButton(
          icon: const Icon(Icons.event_busy_outlined),
          tooltip: 'Enlever l\'échéance',
          onPressed: removeDueDate,
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: buttons);
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final todayDate = DateTime(today.year, today.month, today.day);
    var initialDate = todayDate;
    final due = task.due;
    if (due != null) {
      initialDate = DateTime(due.year, due.month, due.day);
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(today.year - _yearsBefore),
      lastDate: DateTime(today.year + _yearsAfter),
    );
    if (picked == null) {
      return;
    }
    onDueChanged(DueDate.fromDateTime(picked));
  }
}
