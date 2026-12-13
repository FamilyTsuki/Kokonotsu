import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:material_ui/material_ui.dart';

import 'milestone_row.dart';

/// Contenu d'un bloc étapes : étapes à valider et ajout d'étape.
class MilestonesBlockView extends StatefulWidget {
  const MilestonesBlockView({
    super.key,
    required this.block,
    required this.onDataChanged,
  });

  final Block block;
  final Future<void> Function(Map<String, Object?> data) onDataChanged;

  @override
  State<MilestonesBlockView> createState() {
    return _MilestonesBlockViewState();
  }
}

class _MilestonesBlockViewState extends State<MilestonesBlockView> {
  final _newMilestoneController = TextEditingController();

  @override
  void dispose() {
    _newMilestoneController.dispose();
    super.dispose();
  }

  MilestoneList get _milestoneList {
    return MilestoneList.fromData(widget.block.data);
  }

  Future<void> _toggleMilestone(Milestone milestone) async {
    final updatedList = _milestoneList.withMilestoneReached(
      milestone.id,
      reached: !milestone.reached,
    );
    await widget.onDataChanged(updatedList.toData());
  }

  Future<void> _setMilestoneTarget(String milestoneId, DueDate? target) async {
    final updatedList = _milestoneList.withMilestoneTarget(milestoneId, target);
    await widget.onDataChanged(updatedList.toData());
  }

  Future<void> _addMilestone() async {
    final title = _newMilestoneController.text.trim();
    if (title.isEmpty) {
      return;
    }
    _newMilestoneController.clear();
    await widget.onDataChanged(_milestoneList.withNewMilestone(title).toData());
  }

  void _addMilestoneFromKeyboard(String title) {
    _addMilestone();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._buildMilestoneRows(_milestoneList),
        TextField(
          controller: _newMilestoneController,
          decoration: const InputDecoration(hintText: 'Nouvelle étape'),
          onSubmitted: _addMilestoneFromKeyboard,
        ),
      ],
    );
  }

  List<Widget> _buildMilestoneRows(MilestoneList milestoneList) {
    final today = DueDate.fromDateTime(DateTime.now());
    final rows = <Widget>[];
    for (final milestone in milestoneList.milestones) {
      void toggle() {
        _toggleMilestone(milestone);
      }

      void changeTarget(DueDate? target) {
        _setMilestoneTarget(milestone.id, target);
      }

      rows.add(
        MilestoneRow(
          milestone: milestone,
          today: today,
          onToggle: toggle,
          onTargetChanged: changeTarget,
        ),
      );
    }
    return rows;
  }
}
