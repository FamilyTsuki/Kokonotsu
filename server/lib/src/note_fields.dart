import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'progress/request_errors.dart';
import 'progress/request_fields.dart';

const projectField = 'project_id';
const statusField = 'status';
const textField = 'text';
const _kind = 'kind';
const _source = 'source';
const _fields = [textField, projectField, statusField, _kind, _source];

Note editNote(Note note, Map<String, Object?> body, DateTime date) {
  requireOneOf(body, _fields);
  for (final key in body.keys) {
    if (!_fields.contains(key)) {
      throw InvalidRequestException('Unknown field "$key".');
    }
  }

  T choice<T extends Enum>(String key, List<T> values) {
    for (final value in values) {
      if (body[key] == value.name) {
        return value;
      }
    }
    throw InvalidRequestException('Invalid field "$key".');
  }

  if (body.containsKey(textField)) {
    note = note.copyWith(
      text: NoteField(readRequiredText(body, textField), date),
    );
  }
  if (body.containsKey(_kind)) {
    note = note.copyWith(kind: NoteField(choice(_kind, NoteKind.values), date));
  }
  if (body.containsKey(_source)) {
    note = note.copyWith(
      source: NoteField(choice(_source, NoteSource.values), date),
    );
  }
  if (body.containsKey(projectField)) {
    String? project;
    if (body[projectField] != null) {
      project = readRequiredText(body, projectField);
    }
    note = note.file(project, date);
  }
  if (!body.containsKey(statusField)) {
    return note;
  }
  final status = choice(statusField, NoteStatus.values);
  if (status == NoteStatus.archived) {
    return note.archive(date);
  }
  if (status == NoteStatus.inbox) {
    if (body[projectField] != null) {
      throw const InvalidRequestException('Inbox notes cannot have a project.');
    }
    return note.file(null, date);
  }
  if (note.projectId.value == null) {
    throw const InvalidRequestException('A filed note needs a project.');
  }
  return note.file(note.projectId.value, date);
}
