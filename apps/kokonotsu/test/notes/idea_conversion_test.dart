import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/notes/idea_conversion.dart';
import 'package:kokonotsu/storage/drift_local_store.dart';
import 'package:kokonotsu/storage/local_changes.dart';
import 'package:kokonotsu/storage/local_database.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../support/test_app.dart';

void main() {
  late LocalDatabase database;
  late DriftLocalStore store;
  late LocalChanges changes;
  late Note idea;
  late Project project;

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    store = DriftLocalStore(database);
    changes = LocalChanges(
      store: store,
      registry: buildRegistry(),
      generateId: generateUuidV4,
      now: DateTime.now,
    );
    project = await changes.createProject('Cuisine');
    idea = await changes.createNote(
      'Acheter du pain',
      projectId: project.id,
      kind: NoteKind.idea,
    );
  });

  test('deux appuis simultanés créent une seule tâche, puis Annuler restaure l’idée', () async {
    final results = await Future.wait([
      changes.convertIdea(idea.id),
      changes.convertIdea(idea.id),
    ]);
    final conversion = results.whereType<IdeaConversion>().single;
    final block = (await store.listBlocks(project.id)).single;
    expect(TaskList.fromData(block.data).tasks.single.title, idea.text.value);
    expect((await store.listNotes()).single.status.value, NoteStatus.archived);
    expect(await changes.undoConversion(conversion), isTrue);
    expect(await store.listBlocks(project.id), isEmpty);
    expect((await store.listNotes()).single.status.value, NoteStatus.filed);
    expect(await changes.undoConversion(conversion), isFalse);
  });

  test(
    'une erreur lors de l’archivage annule aussi la création du bloc',
    () async {
      await database.customStatement("""
      CREATE TRIGGER reject_archive BEFORE UPDATE ON local_notes
      BEGIN SELECT RAISE(ABORT, 'archive refused'); END
    """);
      await expectLater(
        changes.convertIdea(idea.id),
        throwsA(
          predicate<Object>((e) => e.toString().contains('archive refused')),
        ),
      );
      expect(await store.listBlocks(project.id), isEmpty);
      expect((await store.listNotes()).single.status.value, NoteStatus.filed);
    },
  );

  test('Annuler conserve les autres tâches du bloc', () async {
    final block = await changes.addBlock(project.id, 'tasks');
    await changes.updateBlockData(
      block,
      const TaskList([]).withNewTask('Avant').toData(),
    );
    final conversion = (await changes.convertIdea(idea.id))!;
    final tasks = TaskList.fromData(conversion.block.data).withNewTask('Après');
    await changes.updateBlockData(conversion.block, tasks.toData());
    expect(await changes.undoConversion(conversion), isTrue);
    final remaining = TaskList.fromData(
      (await store.findBlock(block.id))!.data,
    );
    expect(
      [for (final task in remaining.tasks) task.title],
      ['Avant', 'Après'],
    );
  });
}
