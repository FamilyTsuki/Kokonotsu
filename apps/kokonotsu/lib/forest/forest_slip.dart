import 'package:material_ui/material_ui.dart';

import '../theme/forest_palette.dart';
import 'forest_sheet.dart';

const _gap = 9.0;
const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 2);

/// Ligne posée sur une feuille, comme une tâche ou une note : un fond un peu
/// plus foncé et une forme qui alterne d'une ligne à l'autre.
class ForestSlip extends StatelessWidget {
  const ForestSlip({super.key, required this.position, required this.child});

  /// Place de la ligne dans sa liste, pour alterner la forme.
  final int position;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: _gap),
      child: Material(
        color: palette.surface,
        borderRadius: SheetShape.slipAt(position),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: _padding, child: child),
      ),
    );
  }
}
