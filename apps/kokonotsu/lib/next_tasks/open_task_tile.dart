import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import '../blocks/dates/date_label.dart';
import '../forest/forest_slip.dart';

/// Une tâche à faire : case à cocher, titre, projet et échéance, en rouge
/// quand elle est passée.
class OpenTaskTile extends StatelessWidget {
  const OpenTaskTile({
    super.key,
    required this.openTask,
    required this.today,
    required this.onDone,
    this.position = 0,
  });

  final OpenTask openTask;

  /// Place de la tâche dans la liste, pour alterner la forme des lignes.
  final int position;
  final DueDate today;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    void markDone(bool? checked) {
      onDone();
    }

    return ForestSlip(
      position: position,
      child: CheckboxListTile(
        value: false,
        title: Text(openTask.task.title),
        subtitle: Text(_subtitleText(), style: _subtitleStyle(context)),
        onChanged: markDone,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  String _subtitleText() {
    final projectName = openTask.project.name;
    final due = openTask.task.due;
    if (due == null) {
      return projectName;
    }
    return '$projectName · Échéance : ${formatDate(due)}';
  }

  TextStyle _subtitleStyle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (isLate(openTask.task.due, finished: false, today: today)) {
      return TextStyle(color: colorScheme.error);
    }
    return TextStyle(color: colorScheme.onSurfaceVariant);
  }
}
