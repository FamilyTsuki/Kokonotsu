import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../storage/app_data.dart';
import 'note_dialog.dart';

/// Demande une nouvelle note et l'enregistre. Renvoie `false` si
/// l'utilisateur annule.
Future<bool> writeNote(BuildContext context, AppData data) async {
  final projects = await listProjectNames(data);
  if (!context.mounted) {
    return false;
  }

  Widget buildDialog(BuildContext context) {
    return NoteDialog(projects: projects);
  }

  final draft = await showDialog<NoteDraft>(
    context: context,
    builder: buildDialog,
  );
  if (draft == null) {
    return false;
  }
  await data.changes.createNote(
    draft.text,
    kind: draft.kind,
    projectId: draft.projectId,
  );
  unawaited(data.syncer.sync());
  return true;
}

/// Nom de chaque projet, rangé par identifiant.
Future<Map<String, String>> listProjectNames(AppData data) async {
  final names = <String, String>{};
  for (final project in await data.store.listProjects()) {
    names[project.id] = project.name;
  }
  return names;
}
