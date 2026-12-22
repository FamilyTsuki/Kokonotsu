import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../layout/screen_layout.dart';
import '../theme/forest_palette.dart';

const _barRadius = 28.0;
const _barPadding = EdgeInsets.all(4);
const _tabHeight = 44.0;
const _underlineHeight = 3.0;
const _labelPadding = EdgeInsets.symmetric(vertical: 6);

/// Onglets d'un projet : un par bloc, suivis du bouton pour ajouter un bloc.
class BlockTabs extends StatelessWidget {
  const BlockTabs({
    super.key,
    required this.blocks,
    required this.registry,
    required this.selectedBlockId,
    required this.onSelect,
    required this.onAddBlock,
  });

  final List<Block> blocks;
  final BlockRegistry registry;
  final String? selectedBlockId;
  final ValueChanged<Block> onSelect;
  final VoidCallback onAddBlock;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    final wide = isWideLayout(context);
    final tabs = <Widget>[];
    for (final block in blocks) {
      void select() {
        onSelect(block);
      }

      final tab = _BlockTab(
        label: _label(block),
        selected: block.id == selectedBlockId,
        onPressed: select,
      );
      if (wide) {
        tabs.add(Expanded(child: tab));
      } else {
        tabs.add(tab);
      }
    }
    tabs.add(
      TextButton.icon(
        onPressed: onAddBlock,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un bloc'),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(_barRadius),
      ),
      child: Padding(padding: _barPadding, child: _arrange(tabs, wide)),
    );
  }

  /// Sur un grand écran, les onglets se partagent la largeur. Sur un
  /// téléphone, ils défilent.
  Widget _arrange(List<Widget> tabs, bool wide) {
    if (wide) {
      return Row(children: tabs);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: tabs),
    );
  }

  String _label(Block block) {
    final type = registry.find(block.type);
    if (type == null) {
      return block.type;
    }
    return type.displayName;
  }
}

class _BlockTab extends StatelessWidget {
  const _BlockTab({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = ForestPalette.of(context);
    var underline = Colors.transparent;
    if (selected) {
      underline = palette.accent;
    }
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, _tabHeight),
        shape: const RoundedRectangleBorder(),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: underline, width: _underlineHeight),
          ),
        ),
        child: Padding(
          padding: _labelPadding,
          child: Text(label, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
