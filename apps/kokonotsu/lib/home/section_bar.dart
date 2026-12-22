import 'package:material_ui/material_ui.dart';

import '../forest/forest_sheet.dart';
import '../theme/forest_palette.dart';
import 'home_section.dart';

/// Libellé du bouton qui ouvre une nouvelle note.
const writeLabel = 'Écrire';

/// Info-bulle du bouton qui ouvre une nouvelle note.
const writeTooltip = 'Écrire une note';

const _barPadding = EdgeInsets.all(5);
const _barRadius = 50.0;
const _buttonGap = 3.0;
const _wideButtonPadding = EdgeInsets.symmetric(horizontal: 18);
const _compactButtonPadding = EdgeInsets.symmetric(vertical: 6);
const _buttonHeight = 44.0;
const _compactButtonHeight = 56.0;
const _iconGap = 8.0;
const _iconSize = 21.0;
const _compactIconGap = 2.0;

/// Barre de navigation : les trois parties de l'app et le bouton Écrire.
/// En haut sur un grand écran, en bas sur un téléphone, avec l'icône
/// au-dessus du libellé.
class SectionBar extends StatelessWidget {
  const SectionBar({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onWrite,
    required this.compact,
  });

  final HomeSection current;
  final ValueChanged<HomeSection> onSelect;
  final VoidCallback onWrite;

  /// Vrai sur un téléphone : la barre prend toute la largeur.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    final buttons = <Widget>[];
    for (final section in HomeSection.values) {
      void select() {
        onSelect(section);
      }

      buttons.add(
        _wrap(
          _SectionButton(
            label: section.label,
            tooltip: section.label,
            icon: section.icon,
            compact: compact,
            background: _sectionBackground(palette, section),
            foreground: _sectionForeground(palette, section),
            onPressed: select,
          ),
        ),
      );
    }
    buttons.add(
      _wrap(
        _SectionButton(
          label: writeLabel,
          tooltip: writeTooltip,
          icon: Icons.edit_outlined,
          compact: compact,
          background: palette.surface,
          foreground: palette.ink,
          onPressed: onWrite,
        ),
      ),
    );
    return ForestSheet(
      shape: const BorderRadius.all(Radius.circular(_barRadius)),
      padding: _barPadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _buttonGap,
        children: buttons,
      ),
    );
  }

  Widget _wrap(Widget button) {
    if (compact) {
      return Expanded(child: button);
    }
    return button;
  }

  Color _sectionBackground(ForestPalette palette, HomeSection section) {
    if (section == current) {
      return palette.accent;
    }
    return Colors.transparent;
  }

  Color _sectionForeground(ForestPalette palette, HomeSection section) {
    if (section == current) {
      return palette.onAccent;
    }
    return palette.ink;
  }
}

class _SectionButton extends StatelessWidget {
  const _SectionButton({
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.compact,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final String tooltip;
  final IconData icon;
  final bool compact;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          padding: _padding(),
          minimumSize: Size(0, _height()),
        ),
        child: _content(),
      ),
    );
  }

  Widget _content() {
    final children = [Icon(icon, size: _iconSize), Text(label)];
    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _compactIconGap,
        children: children,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _iconGap,
      children: children,
    );
  }

  EdgeInsets _padding() {
    if (compact) {
      return _compactButtonPadding;
    }
    return _wideButtonPadding;
  }

  double _height() {
    if (compact) {
      return _compactButtonHeight;
    }
    return _buttonHeight;
  }
}
