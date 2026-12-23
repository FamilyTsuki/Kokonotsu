import 'package:material_ui/material_ui.dart';

import '../forest/forest_progress.dart';
import '../forest/forest_sheet.dart';
import '../layout/screen_layout.dart';
import '../theme/forest_palette.dart';
import 'project_overview.dart';

const _cardPadding = EdgeInsets.fromLTRB(25, 15, 12, 15);
const _compactCardPadding = EdgeInsets.fromLTRB(19, 12, 6, 12);
const _nameGap = 6.0;
const _descriptionMaxLines = 2;
const _tallyGap = 12.0;
const _tallyWidth = 112.0;
const _quickAddSize = 46.0;

/// Carte d'un projet dans la liste : son nom, le début de sa description,
/// ses tâches faites, son avancement, un bouton pour ajouter une tâche ou une
/// note sans ouvrir le projet, et un menu pour le renommer, le décrire ou le
/// supprimer.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.overview,
    required this.position,
    required this.onTap,
    required this.onAddTask,
    required this.onWriteNote,
    required this.onRename,
    required this.onDescribe,
    required this.onDelete,
    this.selected = false,
  });

  final ProjectOverview overview;

  /// Place du projet dans la liste, pour varier la forme des cartes.
  final int position;
  final VoidCallback onTap;
  final VoidCallback onAddTask;
  final VoidCallback onWriteNote;
  final VoidCallback onRename;
  final VoidCallback onDescribe;
  final VoidCallback onDelete;

  /// Projet ouvert à côté de la liste, sur un grand écran.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    var padding = _cardPadding;
    if (!isWideLayout(context)) {
      padding = _compactCardPadding;
    }
    return ForestSheet(
      shape: SheetShape.cardAt(position),
      padding: padding,
      color: _cardColor(context),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(child: _buildSummary(context)),
          _buildQuickAddMenu(context),
          _buildProjectMenu(),
        ],
      ),
    );
  }

  Color? _cardColor(BuildContext context) {
    if (!selected) {
      return null;
    }
    return ForestPalette.of(context).surface;
  }

  Widget _buildSummary(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    var nameStyle = textTheme.headlineSmall;
    if (!isWideLayout(context)) {
      nameStyle = textTheme.titleLarge;
    }
    final children = <Widget>[Text(overview.project.name, style: nameStyle)];
    final description = overview.project.description;
    if (description.isNotEmpty) {
      children.add(
        Text(
          description,
          style: textTheme.bodyMedium,
          maxLines: _descriptionMaxLines,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    children.add(_buildTally(textTheme));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _nameGap,
      children: children,
    );
  }

  Widget _buildTally(TextTheme textTheme) {
    return Row(
      spacing: _tallyGap,
      children: [
        SizedBox(
          width: _tallyWidth,
          child: Text(overview.tasks.label, style: textTheme.labelMedium),
        ),
        Expanded(child: ForestProgress(progress: overview.progress)),
      ],
    );
  }

  Widget _buildQuickAddMenu(BuildContext context) {
    final palette = ForestPalette.of(context);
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
      onSelected: handleChoice,
      itemBuilder: buildMenu,
      child: Container(
        width: _quickAddSize,
        height: _quickAddSize,
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          border: Border.all(color: palette.line),
        ),
        child: Icon(Icons.add, color: palette.accent),
      ),
    );
  }

  Widget _buildProjectMenu() {
    void handleChoice(_ProjectChoice choice) {
      switch (choice) {
        case _ProjectChoice.rename:
          onRename();
        case _ProjectChoice.describe:
          onDescribe();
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
          value: _ProjectChoice.describe,
          child: ListTile(
            leading: Icon(Icons.notes),
            title: Text('Modifier la description'),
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
}

enum _QuickAddChoice { task, note }

enum _ProjectChoice { rename, describe, delete }
