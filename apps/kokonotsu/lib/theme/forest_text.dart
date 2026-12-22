import 'package:material_ui/material_ui.dart';

import 'forest_palette.dart';

/// Police du texte courant.
const bodyFontFamily = 'Nunito';

/// Police des titres.
const titleFontFamily = 'Fraunces';

const _titleLetterSpacing = -0.6;
const _titleHeight = 1.13;

/// Styles de texte : Fraunces pour les titres, Nunito gras pour le reste.
TextTheme buildForestTextTheme(ForestPalette palette) {
  return TextTheme(
    displaySmall: _title(palette, 40),
    headlineLarge: _title(palette, 36),
    headlineMedium: _title(palette, 32),
    headlineSmall: _title(palette, 26),
    titleLarge: _title(palette, 21),
    titleMedium: _body(palette.ink, 16),
    titleSmall: _body(palette.ink, 14),
    bodyLarge: _body(palette.ink, 16),
    bodyMedium: _body(palette.ink, 15),
    bodySmall: _body(palette.muted, 13),
    labelLarge: _body(palette.ink, 15),
    labelMedium: _body(palette.muted, 13),
    labelSmall: _body(palette.muted, 12),
  );
}

TextStyle _title(ForestPalette palette, double size) {
  return TextStyle(
    fontFamily: titleFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: _titleHeight,
    letterSpacing: _titleLetterSpacing,
    color: palette.ink,
  );
}

TextStyle _body(Color color, double size) {
  return TextStyle(
    fontFamily: bodyFontFamily,
    fontWeight: FontWeight.w700,
    fontSize: size,
    color: color,
  );
}
