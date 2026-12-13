import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import '../dates/date_buttons.dart';
import '../dates/date_label.dart';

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
      secondary: DateButtons(
        date: task.due,
        today: today,
        pickTooltip: 'Choisir une échéance',
        removeTooltip: 'Enlever l\'échéance',
        onDateChanged: onDueChanged,
      ),
    );
  }

  Widget? _buildDueLabel(BuildContext context) {
    final due = task.due;
    if (due == null) {
      return null;
    }
    final theme = Theme.of(context);
    var color = theme.colorScheme.onSurfaceVariant;
    if (isLate(due, finished: task.done, today: today)) {
      color = theme.colorScheme.error;
    }
    return Text(
      'Échéance : ${formatDate(due)}',
      style: TextStyle(color: color),
    );
  }
}
