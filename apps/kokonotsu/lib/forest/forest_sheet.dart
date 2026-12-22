import 'package:material_ui/material_ui.dart';

import '../theme/forest_palette.dart';

/// Formes un peu irrégulières, comme des feuilles découpées à la main.
abstract final class SheetShape {
  static const pill = BorderRadius.only(
    topLeft: Radius.circular(50),
    topRight: Radius.circular(35),
    bottomRight: Radius.circular(52),
    bottomLeft: Radius.circular(25),
  );

  static const card = BorderRadius.only(
    topLeft: Radius.elliptical(45, 68),
    topRight: Radius.elliptical(70, 52),
    bottomRight: Radius.elliptical(52, 63),
    bottomLeft: Radius.elliptical(62, 46),
  );

  static const otherCard = BorderRadius.only(
    topLeft: Radius.elliptical(55, 40),
    topRight: Radius.elliptical(37, 58),
    bottomRight: Radius.elliptical(60, 46),
    bottomLeft: Radius.elliptical(48, 38),
  );

  static const panel = BorderRadius.only(
    topLeft: Radius.elliptical(55, 32),
    topRight: Radius.elliptical(30, 56),
    bottomRight: Radius.elliptical(60, 33),
    bottomLeft: Radius.elliptical(34, 52),
  );

  static const slip = BorderRadius.only(
    topLeft: Radius.circular(36),
    topRight: Radius.circular(8),
    bottomRight: Radius.circular(36),
    bottomLeft: Radius.circular(10),
  );

  static const otherSlip = BorderRadius.only(
    topLeft: Radius.circular(8),
    topRight: Radius.circular(36),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(36),
  );

  /// Alterne deux formes pour que les cartes d'une liste ne se ressemblent
  /// pas toutes.
  static BorderRadius cardAt(int index) {
    if (index.isEven) {
      return card;
    }
    return otherCard;
  }

  /// Alterne deux formes pour les lignes d'une liste.
  static BorderRadius slipAt(int index) {
    if (index.isEven) {
      return slip;
    }
    return otherSlip;
  }
}

const _defaultPadding = EdgeInsets.all(32);

/// Feuille crème posée sur la forêt, avec son relief.
class ForestSheet extends StatelessWidget {
  const ForestSheet({
    super.key,
    required this.child,
    this.shape = SheetShape.panel,
    this.padding = _defaultPadding,
    this.onTap,
    this.color,
  });

  final Widget child;
  final BorderRadius shape;
  final EdgeInsetsGeometry padding;

  /// Rend toute la feuille touchable.
  final VoidCallback? onTap;

  /// Fond de la feuille, crème par défaut.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: shape, boxShadow: palette.lift),
      child: Material(
        color: color ?? palette.sheet,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
