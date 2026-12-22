import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../forest/forest_progress.dart';
import '../forest/pebble.dart';
import '../layout/screen_layout.dart';

const _pebbleSize = 116.0;
const _compactPebbleSize = 88.0;
const _gap = 18.0;
const _titleGap = 12.0;

/// Haut de l'écran d'un projet : son galet, son nom et son avancement.
class ProjectHero extends StatelessWidget {
  const ProjectHero({super.key, required this.project, required this.progress});

  final Project project;

  /// Avancement entre 0 et 1, ou `null` si le projet n'en a pas.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    var pebbleSize = _pebbleSize;
    var titleStyle = textTheme.headlineLarge;
    if (!isWideLayout(context)) {
      pebbleSize = _compactPebbleSize;
      titleStyle = textTheme.headlineSmall;
    }
    return Row(
      spacing: _gap,
      children: [
        Pebble(
          garden: PebbleGarden.forProject(project.id, progress),
          progress: progress,
          size: pebbleSize,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _titleGap,
            children: [
              Text(project.name, style: titleStyle),
              ForestProgress(progress: progress),
            ],
          ),
        ),
      ],
    );
  }
}
