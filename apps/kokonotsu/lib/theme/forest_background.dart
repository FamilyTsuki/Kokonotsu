import 'package:material_ui/material_ui.dart';

import '../layout/screen_layout.dart';
import 'forest_palette.dart';

/// Cadrage de la peinture sur un téléphone, pour garder l'eau et la lumière.
const _narrowAlignment = Alignment(0.38, 0);

/// Peint la forêt derrière [child] : au soleil en thème clair, au clair de
/// lune en thème sombre.
class ForestBackground extends StatelessWidget {
  const ForestBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: palette.accent),
        Image.asset(
          palette.backgroundAsset,
          fit: BoxFit.cover,
          alignment: _alignment(context),
          gaplessPlayback: true,
        ),
        child,
      ],
    );
  }

  Alignment _alignment(BuildContext context) {
    if (isWideLayout(context)) {
      return Alignment.center;
    }
    return _narrowAlignment;
  }
}
