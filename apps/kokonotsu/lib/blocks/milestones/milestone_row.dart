import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:material_ui/material_ui.dart';

import '../dates/date_buttons.dart';
import '../dates/date_label.dart';

/// Une étape : case « atteinte », date cible et boutons pour la changer.
class MilestoneRow extends StatelessWidget {
  const MilestoneRow({
    super.key,
    required this.milestone,
    required this.today,
    required this.onToggle,
    required this.onTargetChanged,
  });

  final Milestone milestone;
  final DueDate today;
  final VoidCallback onToggle;
  final void Function(DueDate? target) onTargetChanged;

  @override
  Widget build(BuildContext context) {
    void toggle(bool? checked) {
      onToggle();
    }

    return CheckboxListTile(
      value: milestone.reached,
      title: Text(milestone.title),
      subtitle: _buildTargetLabel(context),
      onChanged: toggle,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      secondary: DateButtons(
        date: milestone.target,
        today: today,
        pickTooltip: 'Choisir une date cible',
        removeTooltip: 'Enlever la date cible',
        onDateChanged: onTargetChanged,
      ),
    );
  }

  Widget? _buildTargetLabel(BuildContext context) {
    final target = milestone.target;
    if (target == null) {
      return null;
    }
    final theme = Theme.of(context);
    var color = theme.colorScheme.onSurfaceVariant;
    if (isLate(target, finished: milestone.reached, today: today)) {
      color = theme.colorScheme.error;
    }
    return Text(
      'Date cible : ${formatDate(target)}',
      style: TextStyle(color: color),
    );
  }
}
