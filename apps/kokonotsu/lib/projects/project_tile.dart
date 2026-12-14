import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import 'project_overview.dart';

const _progressBarSpacing = 8.0;

/// Ligne d'un projet dans la liste : son nom et son avancement.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.overview,
    required this.onTap,
    this.selected = false,
  });

  final ProjectOverview overview;
  final VoidCallback onTap;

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
      trailing: Text(formatProgress(overview.progress)),
      selected: selected,
      onTap: onTap,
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
