import 'dart:async';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../forest/forest_panel_page.dart';
import '../forest/forest_slip.dart';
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

  void _toggleArchives() {
    setState(() {
      _archives = !_archives;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: withSyncProblem(data.syncer.problem, _buildPage()));
  }

  Widget _buildPage() {
    var title = 'Notes';
    var archivesTooltip = 'Archives';
    var archivesIcon = Icons.archive_outlined;
    final actions = <Widget>[];
    if (_archives) {
      title = 'Archives';
      archivesTooltip = 'Notes actives';
      archivesIcon = Icons.sticky_note_2_outlined;
    } else {
      actions.add(
        IconButton(
          tooltip: 'Nouvelle note',
          icon: const Icon(Icons.add),
          onPressed: _edit,
        ),
      );
    }
    actions.add(
      IconButton(
        tooltip: archivesTooltip,
        icon: Icon(archivesIcon),
        onPressed: _toggleArchives,
      ),
    );
    return ForestPanelPage(
      title: title,
      actions: actions,
      onRefresh: _refresh,
      children: _buildRows(),
    );
  }

  List<Widget> _buildRows() {
    final notes = _notes;
    if (notes == null) {
      return const [Center(child: CircularProgressIndicator())];
    }
    final rows = <Widget>[];
    for (final note in notes) {
      final archived = note.status.value == NoteStatus.archived;
      if (archived == _archives) {
        rows.add(_tile(note, rows.length));
      }
    }
    if (rows.isNotEmpty) {
      return rows;
    }
    if (_archives) {
      return const [Text('Aucune note archivée.')];
    }
    return const [Text('Aucune note pour le moment.')];
  }

  Widget _tile(Note note, int position) {
    var project = inboxLabel;
    final projectName = _projects[note.projectId.value];
    if (projectName != null) {
      project = projectName;
    }
    final canConvert =
        note.kind.value == NoteKind.idea &&
        note.status.value == NoteStatus.filed;
    var archiveTooltip = 'Archiver';
    var archiveIcon = Icons.archive_outlined;
    VoidCallback? edit;
    if (_archives) {
      archiveTooltip = 'Restaurer';
      archiveIcon = Icons.unarchive_outlined;
    } else {
      edit = () => _edit(note);
    }
    final buttons = <Widget>[];
    if (canConvert) {
      buttons.add(
        IconButton(
          tooltip: 'Transformer en tâche',
          icon: const Icon(Icons.add_task),
          onPressed: () => _convert(note),
        ),
      );
    }
    buttons.add(
      IconButton(
        tooltip: archiveTooltip,
        icon: Icon(archiveIcon),
        onPressed: () => _toggleArchive(note),
      ),
    );
    return ForestSlip(
      position: position,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(kindIcons[note.kind.value]),
        title: Text(note.text.value),
        subtitle: Text('${kindLabels[note.kind.value]} · $project'),
        onTap: edit,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: buttons),
      ),
    );
  }
}
