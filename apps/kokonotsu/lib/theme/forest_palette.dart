import 'package:material_ui/material_ui.dart';

/// Couleurs de la clairière, de jour ou de nuit, et le relief des feuilles
/// posées sur la forêt.
@immutable
class ForestPalette extends ThemeExtension<ForestPalette> {
  const ForestPalette({
    required this.ink,
    required this.muted,
    required this.sheet,
    required this.surface,
    required this.accent,
    required this.onAccent,
    required this.line,
    required this.rust,
    required this.lift,
    required this.backgroundAsset,
  });

  /// Texte principal.
  final Color ink;

  /// Texte secondaire.
  final Color muted;

  /// Fond des feuilles posées sur la forêt.
  final Color sheet;

  /// Fond des lignes et des champs à l'intérieur d'une feuille.
  final Color surface;

  /// Boutons principaux, barres d'avancement et élément choisi.
  final Color accent;

  /// Texte posé sur [accent].
  final Color onAccent;

  /// Traits fins et fond des barres d'avancement.
  final Color line;

  /// Échéances et contour du focus.
  final Color rust;

  /// Ombres qui font ressortir une feuille.
  final List<BoxShadow> lift;

  /// Peinture de fond.
  final String backgroundAsset;

  static const day = ForestPalette(
    ink: Color(0xFF1D382B),
    muted: Color(0xFF41593F),
    sheet: Color(0xFFFFF9E6),
    surface: Color(0xFFF1EFD5),
    accent: Color(0xFF265538),
    onAccent: Color(0xFFFFFBE6),
    line: Color(0xFFB7C3A4),
    rust: Color(0xFF8C3D20),
    lift: [
      BoxShadow(color: Color(0xFFB19D69), offset: Offset(0, 4)),
      BoxShadow(color: Color(0x44453B29), offset: Offset(0, 7)),
      BoxShadow(
        color: Color(0x40172B25),
        offset: Offset(0, 14),
        blurRadius: 24,
      ),
    ],
    backgroundAsset: 'assets/forest/soleil.webp',
  );

  static const night = ForestPalette(
    ink: Color(0xFFFFF8DA),
    muted: Color(0xFFC0DACE),
    sheet: Color(0xFF142E36),
    surface: Color(0xFF203F46),
    accent: Color(0xFFEFDC92),
    onAccent: Color(0xFF103034),
    line: Color(0xFF507273),
    rust: Color(0xFFFFCA83),
    lift: [
      BoxShadow(color: Color(0xFF0E2225), offset: Offset(0, 4)),
      BoxShadow(color: Color(0x55000000), offset: Offset(0, 6), blurRadius: 1),
      BoxShadow(
        color: Color(0x55000000),
        offset: Offset(0, 13),
        blurRadius: 20,
      ),
    ],
    backgroundAsset: 'assets/forest/nuit.webp',
  );

  /// Palette du thème courant.
  static ForestPalette of(BuildContext context) {
    final palette = Theme.of(context).extension<ForestPalette>();
    if (palette == null) {
      return day;
    }
    return palette;
  }

  @override
  ForestPalette copyWith() {
    return this;
  }

  @override
  ForestPalette lerp(ForestPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return ForestPalette(
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      sheet: Color.lerp(sheet, other.sheet, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      line: Color.lerp(line, other.line, t)!,
      rust: Color.lerp(rust, other.rust, t)!,
      lift: BoxShadow.lerpList(lift, other.lift, t)!,
      backgroundAsset: _closest(backgroundAsset, other.backgroundAsset, t),
    );
  }

  String _closest(String start, String end, double t) {
    const halfway = 0.5;
    if (t < halfway) {
      return start;
    }
    return end;
  }
}
