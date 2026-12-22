import 'package:material_ui/material_ui.dart';

import '../../dialogs/text_dialog.dart';

/// Demande le nouveau titre d'une tâche, prérempli avec [currentTitle].
/// Renvoie `null` si l'utilisateur annule.
Future<String?> askTaskNewTitle(BuildContext context, String currentTitle) {
  return askText(
    context,
    dialogTitle: 'Renommer la tâche',
    fieldLabel: 'Titre',
    confirmLabel: 'Renommer',
    initialText: currentTitle,
  );
}

/// Demande confirmation avant de supprimer la tâche [taskTitle].
Future<bool> confirmTaskRemoval(BuildContext context, String taskTitle) async {
  Widget buildDialog(BuildContext context) {
    void cancel() {
      Navigator.of(context).pop(false);
    }

    void confirm() {
      Navigator.of(context).pop(true);
    }

    return AlertDialog(
      title: Text('Supprimer la tâche « $taskTitle » ?'),
      actions: [
        TextButton(onPressed: cancel, child: const Text('Annuler')),
        FilledButton(onPressed: confirm, child: const Text('Supprimer')),
      ],
    );
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: buildDialog,
  );
  return confirmed == true;
}
