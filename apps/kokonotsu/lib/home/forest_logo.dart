import 'package:material_ui/material_ui.dart';

import '../forest/forest_sheet.dart';
import '../theme/forest_palette.dart';

const _logoPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 10);
const _compactLogoPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
const _iconSize = 32.0;
const _compactIconSize = 26.0;
const _gap = 10.0;

/// Nom de l'app avec sa pousse, sur une petite feuille.
class ForestLogo extends StatelessWidget {
  const ForestLogo({super.key, required this.compact, required this.onTap});

  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    var padding = _logoPadding;
    var iconSize = _iconSize;
    var style = textTheme.headlineSmall;
    if (compact) {
      padding = _compactLogoPadding;
      iconSize = _compactIconSize;
      style = textTheme.titleLarge;
    }
    return ForestSheet(
      shape: SheetShape.pill,
      padding: padding,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          Icon(Icons.spa_outlined, size: iconSize, color: palette.ink),
          Flexible(
            child: Text(
              'Kokonotsu',
              style: style,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
