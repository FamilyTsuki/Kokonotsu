import 'dart:async';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../layout/screen_layout.dart';
import '../storage/app_data.dart';
import '../sync/sync_problem_banner.dart';
import 'idea_conversion.dart';
import 'note_dialog.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.data});

  final AppData data;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late final AppData data = widget.data;
  var _archives = false;
  Map<String, String> _projects = {};
  List<Note>? _notes;

  @override
  void initState() {
    super.initState();
    data.syncer.addListener(_load);
    _load();
    unawaited(data.syncer.sync());
  }

  @override
  void dispose() {
    data.syncer.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final projects = await data.store.listProjects();
    final notes = await data.store.listNotes();
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (mounted) {
      setState(() {
        _projects = {for (final project in projects) project.id: project.name};
        _notes = notes;
      });
    }
  }

  Future<void> _refresh() async {
    await _load();
    unawaited(data.syncer.sync());
  }

  Future<void> _edit([Note? note]) async {
    final draft = await showDialog<NoteDraft>(
      context: context,
      builder: (context) => NoteDialog(projects: _projects, note: note),
    );
    if (draft == null || !mounted) {
      return;
    }
    if (note == null) {
      await data.changes.createNote(
        draft.text,
        kind: draft.kind,
        projectId: draft.projectId,
      );
    } else {
      await _change(note, (current, date) {
        var edited = current;
        if (note.projectId.value != draft.projectId) {
          edited = edited.file(draft.projectId, date);
        }
        if (note.text.value != draft.text) {
          edited = edited.copyWith(text: NoteField(draft.text, date));
        }
        if (note.kind.value != draft.kind) {
          edited = edited.copyWith(kind: NoteField(draft.kind, date));
        }
        return edited;
      });
    }
    await _refresh();
  }

  Future<void> _change(Note note, Note Function(Note, DateTime) update) {
    return data.store.transaction(() async {
      final current = await data.store.findNote(note.id);
      if (current != null && !current.isDeleted) {
        await data.store.saveNote(
          update(current, data.changes.now()),
          pending: true,
        );
      }
    });
  }

  Future<void> _toggleArchive(Note note) async {
    await _change(note, (current, date) {
      if (note.status.value == NoteStatus.archived) {
        return current.file(current.projectId.value, date);
      }
      return current.archive(date);
    });
    await _refresh();
  }

  Future<void> _convert(Note note) async {
    final IdeaConversion? result;
    try {
      result = await data.changes.convertIdea(note.id);
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Conversion impossible. L’idée est conservée. $error',
            ),
          ),
        );
      }
      return;
    }
    final conversion = result;
    if (conversion == null) {
      return;
    }
    if (!mounted) {
      unawaited(data.syncer.sync());
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Tâche créée et idée archivée'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => _undo(conversion),
        ),
      ),
    );
    await _refresh();
  }

  Future<void> _undo(IdeaConversion conversion) async {
    final undone = await data.changes.undoConversion(conversion);
    if (!undone && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Annulation impossible, la tâche ou la note a changé.'),
        ),
      );
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_archives ? 'Archives' : 'Notes'),
        actions: [
          IconButton(
            tooltip: _archives ? 'Notes actives' : 'Archives',
            icon: Icon(
              _archives ? Icons.sticky_note_2_outlined : Icons.archive_outlined,
            ),
            onPressed: () => setState(() => _archives = !_archives),
          ),
        ],
      ),
      body: withSyncProblem(data.syncer.problem, _list()),
      floatingActionButton: _archives
          ? null
          : FloatingActionButton(
              tooltip: 'Nouvelle note',
              onPressed: _edit,
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _list() {
    final notes = _notes;
    if (notes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final rows = <Widget>[];
    for (final note in notes) {
      if ((note.status.value == NoteStatus.archived) == _archives) {
        rows.add(_tile(note));
      }
    }
    if (rows.isEmpty) {
      return Center(
        child: Text(
          _archives ? 'Aucune note archivée.' : 'Aucune note pour le moment.',
        ),
      );
    }
    return ListView(
      padding: readableListPadding(MediaQuery.sizeOf(context).width),
      children: [...rows, const SizedBox(height: 80)],
    );
  }

  Widget _tile(Note note) {
    final project = _projects[note.projectId.value] ?? inboxLabel;
    final canConvert =
        note.kind.value == NoteKind.idea &&
        note.status.value == NoteStatus.filed;
    return ListTile(
      title: Text(note.text.value),
      subtitle: Text('${kindLabels[note.kind.value]} · $project'),
      onTap: _archives ? null : () => _edit(note),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canConvert)
            IconButton(
              tooltip: 'Transformer en tâche',
              icon: const Icon(Icons.add_task),
              onPressed: () => _convert(note),
            ),
          IconButton(
            tooltip: _archives ? 'Restaurer' : 'Archiver',
            icon: Icon(
              _archives ? Icons.unarchive_outlined : Icons.archive_outlined,
            ),
            onPressed: () => _toggleArchive(note),
          ),
        ],
      ),
    );
  }
}
