import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:test/test.dart';

final monday = DateTime.utc(2026, 12, 14);
final tuesday = DateTime.utc(2026, 12, 15);
final wednesday = DateTime.utc(2026, 12, 16);

void main() {
  final note = Note.create(text: 'Idée', now: monday);

  test('le texte suffit pour créer une note et doit contenir du texte', () {
    expect(note.status.value, NoteStatus.inbox);
    expect(note.projectId.value, isNull);
    expect(note.source.value, NoteSource.typed);
    expect(() => Note.create(text: '  '), throwsFormatException);
  });

  test(
    'les sept champs gardent chacun leur date après fusion et échange JSON',
    () {
      final first = note.copyWith(
        text: NoteField('Nouvelle', wednesday),
        status: NoteField(NoteStatus.archived, tuesday),
        source: NoteField(NoteSource.dictated, tuesday),
        confidence: NoteField(0.9, wednesday),
      );
      final second = note.copyWith(
        text: NoteField('Ancienne', tuesday),
        projectId: NoteField('p', tuesday),
        kind: NoteField(NoteKind.idea, tuesday),
        suggestedProjectId: NoteField('s', wednesday),
      );
      final merged = mergeNote(first, second);
      expect(merged.changed, isTrue);
      final saved = Note.fromJson(merged.value.toJson());
      expect(saved.text.value, 'Nouvelle');
      expect(saved.text.updatedAt, wednesday);
      expect(saved.projectId.value, 'p');
      expect(saved.kind.value, NoteKind.idea);
      expect(saved.source.value, NoteSource.dictated);
      expect(saved.status.value, NoteStatus.archived);
      expect(saved.suggestedProjectId.value, 's');
      expect(saved.confidence.value, 0.9);
      expect(saved.toJson(), mergeNote(second, first).value.toJson());
      expect(mergeNote(saved, first).changed, isFalse);
      expect(mergeNote(saved, second).changed, isFalse);
    },
  );

  test('la suppression gagne dans les deux sens même face à une édition ultérieure', () {
    final deleted = note.copyWith(deletedAt: tuesday);
    final edited = note.copyWith(text: NoteField('Texte', wednesday));
    expect(mergeNote(deleted, edited).value.deletedAt, tuesday);
    expect(mergeNote(edited, deleted).value.deletedAt, tuesday);
  });
}
