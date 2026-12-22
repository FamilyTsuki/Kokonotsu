import 'package:material_ui/material_ui.dart';

import '../forest/forest_sheet.dart';

const _diameter = 52.0;

/// Bouton rond posé sur la forêt, comme le bouton du thème.
class RoundSheetButton extends StatelessWidget {
  const RoundSheetButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _diameter,
      child: ForestSheet(
        shape: const BorderRadius.all(Radius.circular(_diameter / 2)),
        padding: EdgeInsets.zero,
        child: IconButton(tooltip: tooltip, icon: icon, onPressed: onPressed),
      ),
    );
  }
}
