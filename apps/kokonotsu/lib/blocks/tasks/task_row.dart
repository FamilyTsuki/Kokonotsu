import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import '../../forest/forest_slip.dart';
import '../dates/date_buttons.dart';
import '../dates/date_label.dart';

/// Une tâche : case à cocher, échéance, boutons pour la changer et menu pour
/// renommer ou supprimer la tâche.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.today,
    required this.onToggle,
    required this.onDueChanged,
    required this.onRename,
    required this.onRemove,
    this.position = 0,
  });

  final Task task;

  /// Place de la tâche dans sa liste, pour alterner la forme des lignes.
  final int position;
  final DueDate today;
  final VoidCallback onToggle;
  final void Function(DueDate? due) onDueChanged;
  final VoidCallback onRename;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    void toggle(bool? checked) {
      onToggle();
    }

    return ForestSlip(
      position: position,
      child: CheckboxListTile(
        value: task.done,
        title: Text(task.title),
        subtitle: _buildDueLabel(context),
        onChanged: toggle,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        secondary: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DateButtons(
              date: task.due,
              today: today,
              pickTooltip: 'Choisir une échéance',
              removeTooltip: 'Enlever l\'échéance',
              onDateChanged: onDueChanged,
            ),
            _buildTaskMenu(),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskMenu() {
    void handleChoice(_TaskChoice choice) {
      switch (choice) {
        case _TaskChoice.rename:
          onRename();
        case _TaskChoice.remove:
          onRemove();
      }
    }

    List<PopupMenuEntry<_TaskChoice>> buildMenu(BuildContext context) {
      return const [
        PopupMenuItem(
          value: _TaskChoice.rename,
          child: ListTile(
            leading: Icon(Icons.drive_file_rename_outline),
            title: Text('Renommer'),
          ),
        ),
        PopupMenuItem(
          value: _TaskChoice.remove,
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Supprimer'),
          ),
        ),
      ];
    }

    return PopupMenuButton<_TaskChoice>(
      tooltip: 'Options de la tâche',
      onSelected: handleChoice,
      itemBuilder: buildMenu,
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

enum _TaskChoice { rename, remove }
