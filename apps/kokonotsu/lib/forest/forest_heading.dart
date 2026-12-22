import 'package:material_ui/material_ui.dart';

import 'forest_sheet.dart';

const _padding = EdgeInsets.fromLTRB(25, 9, 10, 9);
const _compactPadding = EdgeInsets.fromLTRB(19, 5, 8, 5);
const _minHeight = 62.0;

/// Titre d'une partie sur une feuille arrondie, avec son action principale à
/// droite.
class ForestHeading extends StatelessWidget {
  const ForestHeading({
    super.key,
    required this.title,
    this.actions = const [],
    this.compact = false,
  });

  final String title;
  final List<Widget> actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    var padding = _padding;
    var style = textTheme.headlineMedium;
    if (compact) {
      padding = _compactPadding;
      style = textTheme.headlineSmall;
    }
    return ForestSheet(
      shape: SheetShape.pill,
      padding: padding,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: Row(
          children: [
            Expanded(child: Text(title, style: style)),
            ...actions,
          ],
        ),
      ),
    );
  }
}
