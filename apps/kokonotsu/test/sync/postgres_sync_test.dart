import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/notes/idea_conversion.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../support/sync_device.dart';

const _database = 'KOKONOTSU_TEST_DB_NAME';
const _perDevice = 50;
const _fullSync = SyncRequest(since: 0, projects: [], blocks: []);

void main() {
  group('SQLite et PostgreSQL', () {
    late SyncDevice phone;
    late SyncDevice desktop;
    late Project project;

    setUp(() async {
      final address = await startSyncServer();
      final previous = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(() {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = previous;
      });
      phone = SyncDevice(address);
      desktop = SyncDevice(address);
      project = await phone.changes.createProject('Kokonotsu');
      await phone.sync();
      await desktop.sync();
    });

    test(
      '50 notes hors ligne par appareil donnent 100 notes partout',
      () async {
        final expected = <String, String>{};
        for (final device in [phone, desktop]) {
          for (var index = 0; index < _perDevice; index++) {
            final note = await device.changes.createNote(
              'Idée ${expected.length}',
              projectId: project.id,
            );
            expected[note.id] = note.text.value;
          }
          expect(
            (await device.store.listPendingChanges()).notes,
            hasLength(_perDevice),
          );
        }
        expect(expected, hasLength(100));
        expect((await phone.api.sync(_fullSync)).notes, isEmpty);
        await Future.wait([phone.sync(), desktop.sync()]);
        await Future.wait([phone.sync(), desktop.sync()]);
        for (final device in [phone, desktop]) {
          _verify(await device.store.listNotes(), project.id, expected);
          expect((await device.store.listPendingChanges()).isEmpty, isTrue);
        }
        _verify((await phone.api.sync(_fullSync)).notes, project.id, expected);
      },
    );

    test(
      'une archive reste archivée après suppression, même hors ligne',
      () async {
        final original = await phone.changes.createNote(
          'Classée',
          projectId: project.id,
        );
        final archived = original.copyWith(
          status: NoteField(NoteStatus.archived, DateTime.now()),
        );
        await phone.store.saveNote(archived, pending: true);
        await phone.sync();
        await desktop.sync();
        final offline = await desktop.changes.createNote(
          'Locale',
          projectId: project.id,
        );
        await desktop.store.saveNote(
          offline.copyWith(
            status: NoteField(NoteStatus.archived, DateTime.now()),
          ),
          pending: true,
        );
        await phone.changes.deleteProject(project);
        expect(
          (await phone.store.listNotes()).single.status.value,
          NoteStatus.archived,
        );
        await phone.sync();
        await desktop.sync();
        await phone.sync();
        for (final notes in [
          await desktop.store.listNotes(),
          await phone.store.listNotes(),
          (await phone.api.sync(_fullSync)).notes,
        ]) {
          expect(notes, hasLength(2));
          for (final note in notes) {
            expect(note.projectId.value, isNull);
            expect(note.status.value, NoteStatus.archived);
          }
        }
      },
    );

    test(
      'la suppression ramène aussi une note créée hors ligne après coup',
      () async {
        await phone.changes.createNote(
          'Déjà synchronisée',
          projectId: project.id,
        );
        await phone.sync();
        await desktop.sync();
        await phone.changes.deleteProject(project);
        expect(
          (await phone.store.listNotes()).single.status.value,
          NoteStatus.inbox,
        );
        await phone.sync();
        await desktop.changes.createNote('Hors ligne', projectId: project.id);
        await desktop.sync();
        await phone.sync();
        for (final notes in [
          await desktop.store.listNotes(),
          await phone.store.listNotes(),
          (await phone.api.sync(_fullSync)).notes,
        ]) {
          expect(notes, hasLength(2));
          for (final note in notes) {
            expect(note.projectId.value, isNull);
            expect(note.status.value, NoteStatus.inbox);
            expect(note.isDeleted, isFalse);
          }
        }
      },
    );

    test(
      'deux éditions concurrentes puis une suppression convergent',
      () async {
        final original = await phone.changes.createNote('Avant');
        await phone.sync();
        await desktop.sync();
        final date = original.createdAt.add(const Duration(seconds: 1));
        final edited = original.copyWith(text: NoteField('Après', date));
        final filed = original.copyWith(
          projectId: NoteField(project.id, date),
          status: NoteField(NoteStatus.filed, date),
        );
        await phone.store.saveNote(edited, pending: true);
        await desktop.store.saveNote(filed, pending: true);
        await Future.wait([phone.sync(), desktop.sync()]);
        await Future.wait([phone.sync(), desktop.sync()]);
        for (final device in [phone, desktop]) {
          final merged = (await device.store.listNotes()).single;
          expect(merged.text.value, 'Après');
          expect(merged.projectId.value, project.id);
        }
        await phone.store.saveNote(
          edited.copyWith(deletedAt: date),
          pending: true,
        );
        await phone.sync();
        await desktop.sync();
        await desktop.store.saveNote(original, pending: true);
        await desktop.sync();
        expect(await desktop.store.listNotes(), isEmpty);
        expect(
          (await phone.api.sync(_fullSync)).notes.single.isDeleted,
          isTrue,
        );
      },
    );

    test(
      'la conversion puis son annulation se propagent aux deux appareils',
      () async {
        final idea = await phone.changes.createNote(
          'Acheter du pain',
          kind: NoteKind.idea,
          projectId: project.id,
        );
        final result = (await phone.changes.convertIdea(idea.id))!;
        await phone.sync();
        await desktop.sync();
        final block = (await desktop.store.listBlocks(project.id)).single;
        expect(
          TaskList.fromData(block.data).tasks.single.title,
          idea.text.value,
        );
        expect(
          (await desktop.store.listNotes()).single.status.value,
          NoteStatus.archived,
        );
        expect(await phone.changes.undoConversion(result), isTrue);
        await phone.sync();
        await desktop.sync();
        expect(await desktop.store.listBlocks(project.id), isEmpty);
        expect(
          (await desktop.store.listNotes()).single.status.value,
          NoteStatus.filed,
        );
      },
    );

    test(
      'limite actuelle du bloc tâches : le dernier ajout écrase le premier',
      () async {
        final block = await phone.changes.addBlock(project.id, 'tasks');
        await phone.sync();
        await desktop.sync();
        final other = (await desktop.store.findBlock(block.id))!;
        final first = TaskList.fromData(block.data).withNewTask('Téléphone');
        final second = TaskList.fromData(other.data).withNewTask('PC');
        expect(first.tasks.single.id, second.tasks.single.id);
        final date = block.updatedAt.add(const Duration(seconds: 1));
        await phone.store.saveBlock(
          block.withData(first.toData(), date),
          pending: true,
        );
        await desktop.store.saveBlock(
          other.withData(second.toData(), date.add(const Duration(seconds: 1))),
          pending: true,
        );
        await phone.sync();
        await desktop.sync();
        await phone.sync();
        for (final saved in [
          await phone.store.findBlock(block.id),
          await desktop.store.findBlock(block.id),
          (await phone.api.sync(_fullSync)).blocks.single,
        ]) {
          expect(TaskList.fromData(saved!.data).tasks.single.title, 'PC');
        }
      },
    );
  }, skip: !Platform.environment.containsKey(_database));
}

void _verify(List<Note> notes, String projectId, Map<String, String> expected) {
  expect(notes, hasLength(100));
  expect({for (final note in notes) note.id: note.text.value}, expected);
  for (final note in notes) {
    expect(note.projectId.value, projectId);
    expect(note.isDeleted, isFalse);
  }
}
