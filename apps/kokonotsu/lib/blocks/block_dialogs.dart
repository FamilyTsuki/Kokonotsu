import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

/// Demande quel type de bloc ajouter, parmi ceux du registre.
Future<BlockType?> chooseBlockType(
  BuildContext context,
  BlockRegistry registry,
) {
  Widget buildSheet(BuildContext context) {
    final tiles = <Widget>[];
    for (final type in registry.types) {
      void choose() {
        Navigator.of(context).pop(type);
      }

      tiles.add(ListTile(title: Text(type.displayName), onTap: choose));
    }
    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: tiles),
    );
  }

  return showModalBottomSheet<BlockType>(context: context, builder: buildSheet);
}

/// Demande confirmation avant de retirer un bloc et ses données.
Future<bool> confirmBlockRemoval(BuildContext context, String blockName) async {
  Widget buildDialog(BuildContext context) {
    void cancel() {
      Navigator.of(context).pop(false);
    }

    void confirm() {
      Navigator.of(context).pop(true);
    }

    return AlertDialog(
      title: Text('Retirer le bloc $blockName ?'),
      content: const Text('Ses données seront supprimées.'),
      actions: [
        TextButton(onPressed: cancel, child: const Text('Annuler')),
        FilledButton(onPressed: confirm, child: const Text('Retirer')),
      ],
    );
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: buildDialog,
  );
  return confirmed == true;
}
