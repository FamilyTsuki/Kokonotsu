import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import 'project_overview.dart';

const _progressBarSpacing = 8.0;

/// Ligne d'un projet dans la liste : son nom et son avancement.
class ProjectTile extends StatelessWidget {
  const ProjectTile({super.key, required this.overview, required this.onTap});

  final ProjectOverview overview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(overview.project.name),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: _progressBarSpacing),
        child: LinearProgressIndicator(value: _progressBarValue()),
      ),
      trailing: Text(formatProgress(overview.progress)),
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
