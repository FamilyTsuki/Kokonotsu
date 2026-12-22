import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'action_exception.dart';
import 'project_actions.dart';
import 'project_lookup.dart';

extension NoteActions on ProjectActions {
  Future<String?> _projectId(String? project) async {
    if (project == null) {
      return null;
    }
    return (await findProject(apiClient, project)).id;
  }

  Future<Note> addNote(String text, {String? project, String? kind}) async {
    if (text.trim().isEmpty) {
      throw const ActionException('Le texte de la note est vide.');
    }
    for (final type in NoteKind.values) {
      if (type.name == (kind ?? NoteKind.note.name)) {
        return apiClient.addNote(
          text,
          projectId: await _projectId(project),
          kind: type,
        );
      }
    }
    throw const ActionException('Type attendu : note, idea ou task.');
  }

  Future<List<Note>> listNotes({String? project, String? status}) async {
    if (status != null && !NoteStatus.values.asNameMap().containsKey(status)) {
      throw const ActionException('État attendu : inbox, filed ou archived.');
    }
    return apiClient.listNotes(
      projectId: await _projectId(project),
      status: status,
    );
  }

  Future<Note> fileNote(String id, String project) async {
    if (!isNoteId(id)) {
      throw const ActionException('Identifiant de note invalide.');
    }
    final target = await findProject(apiClient, project);
    return apiClient.fileNote(id, target.id);
  }
}
