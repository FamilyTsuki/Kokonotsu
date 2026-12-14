import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Un projet et son avancement calculé à partir de ses blocs.
class ProjectOverview {
  const ProjectOverview({required this.project, required this.progress});

  final Project project;
  final double? progress;
}
