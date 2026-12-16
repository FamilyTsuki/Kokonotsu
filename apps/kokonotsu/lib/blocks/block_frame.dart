import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

const _padding = 16.0;

/// Cadre commun à tous les blocs : nom, avancement et menu pour le retirer.
class BlockFrame extends StatelessWidget {
  const BlockFrame({
    super.key,
    required this.block,
    required this.blockType,
    required this.onRemove,
    required this.child,
  });

  final Block block;

  /// Type du bloc, ou `null` si l'app ne le connaît pas.
  final BlockType? blockType;
  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_buildHeader(context), child],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    void handleMenuChoice(_BlockMenuChoice choice) {
      onRemove();
    }

    List<PopupMenuEntry<_BlockMenuChoice>> buildMenu(BuildContext context) {
      return const [
        PopupMenuItem(
          value: _BlockMenuChoice.remove,
          child: Text('Retirer le bloc'),
        ),
      ];
    }

    return Row(
      children: [
        Expanded(
          child: Text(_title(), style: Theme.of(context).textTheme.titleMedium),
        ),
        PopupMenuButton<_BlockMenuChoice>(
          tooltip: 'Options du bloc',
          onSelected: handleMenuChoice,
          itemBuilder: buildMenu,
        ),
      ],
    );
  }

  String _title() {
    final type = blockType;
    if (type == null) {
      return 'Bloc « ${block.type} »';
    }
    return '${type.displayName} · ${formatProgress(type.computeProgress(block.data))}';
  }
}

enum _BlockMenuChoice { remove }
