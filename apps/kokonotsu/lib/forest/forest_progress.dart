import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/forest_palette.dart';

const _gap = 14.0;
const _percentWidth = 48.0;
const _percentFontSize = 14.0;

/// Barre d'avancement suivie du pourcentage, par exemple « 63 % ».
class ForestProgress extends StatelessWidget {
  const ForestProgress({super.key, required this.progress});

  /// Avancement entre 0 et 1, ou `null` si le projet n'en a pas.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: LinearProgressIndicator(value: _barValue())),
        const SizedBox(width: _gap),
        SizedBox(
          width: _percentWidth,
          child: Text(
            formatProgress(progress),
            textAlign: TextAlign.right,
            style: textTheme.labelLarge?.copyWith(
              color: palette.accent,
              fontWeight: FontWeight.w900,
              fontSize: _percentFontSize,
            ),
          ),
        ),
      ],
    );
  }

  double _barValue() {
    final value = progress;
    if (value == null) {
      return 0;
    }
    return value;
  }
}
