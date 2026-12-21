import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import 'project_overview.dart';

const _progressBarSpacing = 8.0;

/// Ligne d'un projet dans la liste : son nom, son avancement, un menu pour
/// ajouter une tâche ou une note sans ouvrir le projet, et un menu pour le
/// renommer ou le supprimer.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.overview,
    required this.onTap,
    required this.onAddTask,
    required this.onWriteNote,
    required this.onRename,
    required this.onDelete,
    this.selected = false,
  });

  final ProjectOverview overview;
  final VoidCallback onTap;
  final VoidCallback onAddTask;
  final VoidCallback onWriteNote;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  /// Projet ouvert à côté de la liste, sur un grand écran.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(overview.project.name),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: _progressBarSpacing),
        child: LinearProgressIndicator(value: _progressBarValue()),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatProgress(overview.progress)),
          _buildQuickAddMenu(),
          _buildProjectMenu(),
        ],
      ),
      selected: selected,
      onTap: onTap,
    );
  }

  Widget _buildQuickAddMenu() {
    void handleChoice(_QuickAddChoice choice) {
      switch (choice) {
        case _QuickAddChoice.task:
          onAddTask();
        case _QuickAddChoice.note:
          onWriteNote();
      }
    }

    List<PopupMenuEntry<_QuickAddChoice>> buildMenu(BuildContext context) {
      return const [
        PopupMenuItem(
          value: _QuickAddChoice.task,
          child: ListTile(
            leading: Icon(Icons.check_box_outlined),
            title: Text('Ajouter une tâche'),
          ),
        ),
        PopupMenuItem(
          value: _QuickAddChoice.note,
          child: ListTile(
            leading: Icon(Icons.edit_note),
            title: Text('Écrire une note'),
          ),
        ),
      ];
    }

    return PopupMenuButton<_QuickAddChoice>(
      tooltip: 'Ajout rapide',
      icon: const Icon(Icons.add_circle_outline),
      onSelected: handleChoice,
      itemBuilder: buildMenu,
    );
  }

  Widget _buildProjectMenu() {
    void handleChoice(_ProjectChoice choice) {
      switch (choice) {
        case _ProjectChoice.rename:
          onRename();
        case _ProjectChoice.delete:
          onDelete();
      }
    }

    List<PopupMenuEntry<_ProjectChoice>> buildMenu(BuildContext context) {
      return const [
        PopupMenuItem(
          value: _ProjectChoice.rename,
          child: ListTile(
            leading: Icon(Icons.drive_file_rename_outline),
            title: Text('Renommer'),
          ),
        ),
        PopupMenuItem(
          value: _ProjectChoice.delete,
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Supprimer'),
          ),
        ),
      ];
    }

    return PopupMenuButton<_ProjectChoice>(
      tooltip: 'Options du projet',
      onSelected: handleChoice,
      itemBuilder: buildMenu,
    );
  }

  double _progressBarValue() {
    final progress = overview.progress;
    if (progress == null) {
      return 0;
    }
    return progress;
  }
}

enum _QuickAddChoice { task, note }

enum _ProjectChoice { rename, delete }
