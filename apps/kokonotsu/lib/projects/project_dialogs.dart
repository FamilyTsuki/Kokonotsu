import 'package:material_ui/material_ui.dart';

import '../dialogs/text_dialog.dart';

/// Demande le nouveau nom d'un projet, prérempli avec [currentName].
/// Renvoie `null` si l'utilisateur annule.
Future<String?> askProjectNewName(BuildContext context, String currentName) {
  return askText(
    context,
    dialogTitle: 'Renommer le projet',
    fieldLabel: 'Nom',
    confirmLabel: 'Renommer',
    initialText: currentName,
  );
}

/// Demande confirmation avant de supprimer le projet [projectName].
Future<bool> confirmProjectDeletion(
  BuildContext context,
  String projectName,
) async {
  Widget buildDialog(BuildContext context) {
    void cancel() {
      Navigator.of(context).pop(false);
    }

    void confirm() {
      Navigator.of(context).pop(true);
    }

    return AlertDialog(
      title: Text('Supprimer « $projectName » ?'),
      content: const Text(
        'Ses tâches, étapes, liens et son journal seront supprimés. '
        'Les notes reviendront dans la boîte de réception. Les archives resteront archivées.',
      ),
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
