import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Largeur à partir de laquelle la liste et le projet s'affichent côte à côte.
const wideLayoutMinWidth = 840.0;

/// Largeur maximale du contenu, pour que les lignes restent lisibles.
const readableMaxWidth = 720.0;

const _minimumSidePadding = 16.0;

/// Vrai sur un écran assez large pour deux colonnes (PC, tablette, web).
bool isWideLayout(BuildContext context) {
  return MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;
}

/// Marges d'une liste qui centrent son contenu sur [availableWidth] sans
/// dépasser [readableMaxWidth].
EdgeInsets readableListPadding(double availableWidth) {
  final sidePadding = max(
    _minimumSidePadding,
    (availableWidth - readableMaxWidth) / 2,
  );
  return EdgeInsets.symmetric(
    horizontal: sidePadding,
    vertical: _minimumSidePadding,
  );
}
