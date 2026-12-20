import 'package:material_ui/material_ui.dart';

import '../dialogs/text_dialog.dart';

/// Demande le nom d'un nouveau projet. Renvoie `null` si l'utilisateur annule.
Future<String?> askNewProjectName(BuildContext context) {
  return askText(
    context,
    dialogTitle: 'Nouveau projet',
    fieldLabel: 'Nom',
    confirmLabel: 'Créer',
  );
}
