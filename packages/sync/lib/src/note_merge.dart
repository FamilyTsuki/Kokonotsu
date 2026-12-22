import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'merge.dart';

Merge<Note> mergeNote(Note stored, Note incoming) {
  var changed = !stored.isDeleted && incoming.isDeleted;

  NoteField<T> newest<T>(NoteField<T> first, NoteField<T> second) {
    if (second.updatedAt.isAfter(first.updatedAt)) {
      changed = true;
      return second;
    }
    return first;
  }

  final merged = stored.copyWith(
    text: newest(stored.text, incoming.text),
    projectId: newest(stored.projectId, incoming.projectId),
    kind: newest(stored.kind, incoming.kind),
    source: newest(stored.source, incoming.source),
    status: newest(stored.status, incoming.status),
    suggestedProjectId: newest(
      stored.suggestedProjectId,
      incoming.suggestedProjectId,
    ),
    confidence: newest(stored.confidence, incoming.confidence),
    deletedAt: incoming.deletedAt,
  );
  return Merge(merged, changed: changed);
}
