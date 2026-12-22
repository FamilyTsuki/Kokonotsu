part of 'note.dart';

const _project = 'project_id';
const _text = 'text';
const _kind = 'kind';
const _source = 'source';
const _status = 'status';
const _suggestion = 'suggested_project_id';
const _confidence = 'confidence';
const _created = 'created_at';
const _deleted = 'deleted_at';
const _id = 'id';
final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

bool isNoteId(String value) => _uuid.hasMatch(value);

Note _readNote(Map<String, Object?> json) {
  final id = json[_id] as String;
  if (!isNoteId(id)) {
    throw const FormatException('Invalid note UUID.');
  }
  DateTime date(String key) => readDate(json['${key}_updated_at']).toUtc();

  NoteField<T> choice<T extends Enum>(String key, List<T> values) {
    final name = json[key];
    for (final value in values) {
      if (value.name == name) {
        return NoteField(value, date(key));
      }
    }
    throw FormatException('Invalid note field "$key".');
  }

  return Note(
    id: id,
    createdAt: readDate(json[_created]).toUtc(),
    deletedAt: readOptionalDate(json[_deleted])?.toUtc(),
    text: NoteField(json[_text] as String, date(_text)),
    projectId: NoteField(json[_project] as String?, date(_project)),
    kind: choice(_kind, NoteKind.values),
    source: choice(_source, NoteSource.values),
    status: choice(_status, NoteStatus.values),
    suggestedProjectId: NoteField(
      json[_suggestion] as String?,
      date(_suggestion),
    ),
    confidence: NoteField(
      (json[_confidence] as num?)?.toDouble(),
      date(_confidence),
    ),
  );
}

Map<String, Object?> _writeNote(Note note) {
  final json = <String, Object?>{
    _id: note.id,
    _created: note.createdAt.toUtc().toIso8601String(),
    _deleted: writeOptionalDate(note.deletedAt?.toUtc()),
  };
  void write(String key, NoteField<Object?> field) {
    final value = field.value;
    json[key] = value is Enum ? value.name : value;
    json['${key}_updated_at'] = field.updatedAt.toUtc().toIso8601String();
  }

  write(_text, note.text);
  write(_project, note.projectId);
  write(_kind, note.kind);
  write(_source, note.source);
  write(_status, note.status);
  write(_suggestion, note.suggestedProjectId);
  write(_confidence, note.confidence);
  return json;
}
