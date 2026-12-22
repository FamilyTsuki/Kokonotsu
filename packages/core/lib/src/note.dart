import 'json_dates.dart';
import 'uuid_generator.dart';

part 'note_json.dart';

enum NoteKind { note, idea, task }

enum NoteSource { typed, dictated, heard }

enum NoteStatus { inbox, filed, archived }

class NoteField<T> {
  const NoteField(this.value, this.updatedAt);

  final T value;
  final DateTime updatedAt;
}

class Note {
  Note({
    required this.id,
    required this.createdAt,
    required this.text,
    required this.projectId,
    required this.kind,
    required this.source,
    required this.status,
    required this.suggestedProjectId,
    required this.confidence,
    this.deletedAt,
  }) {
    if (text.value.trim().isEmpty) {
      throw const FormatException('A note must have text.');
    }
  }

  factory Note.create({
    required String text,
    String? projectId,
    NoteKind kind = NoteKind.note,
    NoteSource source = NoteSource.typed,
    DateTime? now,
  }) {
    final date = (now ?? DateTime.now()).toUtc();
    var status = NoteStatus.inbox;
    if (projectId != null) {
      status = NoteStatus.filed;
    }
    return Note(
      id: generateUuidV4(),
      createdAt: date,
      text: NoteField(text, date),
      projectId: NoteField(projectId, date),
      kind: NoteField(kind, date),
      source: NoteField(source, date),
      status: NoteField(status, date),
      suggestedProjectId: NoteField(null, date),
      confidence: NoteField(null, date),
    );
  }

  factory Note.fromJson(Map<String, Object?> json) => _readNote(json);

  final String id;
  final DateTime createdAt;
  final DateTime? deletedAt;
  final NoteField<String> text;
  final NoteField<String?> projectId;
  final NoteField<NoteKind> kind;
  final NoteField<NoteSource> source;
  final NoteField<NoteStatus> status;
  final NoteField<String?> suggestedProjectId;
  final NoteField<double?> confidence;

  bool get isDeleted => deletedAt != null;

  Note copyWith({
    NoteField<String>? text,
    NoteField<String?>? projectId,
    NoteField<NoteKind>? kind,
    NoteField<NoteSource>? source,
    NoteField<NoteStatus>? status,
    NoteField<String?>? suggestedProjectId,
    NoteField<double?>? confidence,
    DateTime? deletedAt,
  }) {
    return Note(
      id: id,
      createdAt: createdAt,
      text: text ?? this.text,
      projectId: projectId ?? this.projectId,
      kind: kind ?? this.kind,
      source: source ?? this.source,
      status: status ?? this.status,
      suggestedProjectId: suggestedProjectId ?? this.suggestedProjectId,
      confidence: confidence ?? this.confidence,
      deletedAt: this.deletedAt ?? deletedAt,
    );
  }

  Note file(String? project, DateTime date) {
    var target = NoteStatus.inbox;
    if (project != null) {
      target = NoteStatus.filed;
    }
    return copyWith(
      projectId: NoteField(project, date),
      status: NoteField(target, date),
    );
  }

  Note archive(DateTime date) =>
      copyWith(status: NoteField(NoteStatus.archived, date));

  Note detachFromProject(DateTime deletedAt) {
    DateTime latest(DateTime date) {
      if (date.isAfter(deletedAt)) {
        return date;
      }
      return deletedAt;
    }

    var detachedStatus = status;
    if (status.value != NoteStatus.archived) {
      detachedStatus = NoteField(NoteStatus.inbox, status.updatedAt);
    }
    return copyWith(
      projectId: NoteField(null, latest(projectId.updatedAt)),
      status: detachedStatus,
    );
  }

  Map<String, Object?> toJson() => _writeNote(this);
}
