import 'package:material_ui/material_ui.dart';

/// Les trois parties de l'app entre lesquelles on navigue.
enum HomeSection {
  projects('Projets', Icons.folder_outlined),
  nextTasks('À faire', Icons.checklist),
  notes('Notes', Icons.sticky_note_2_outlined);

  const HomeSection(this.label, this.icon);

  final String label;
  final IconData icon;
}
