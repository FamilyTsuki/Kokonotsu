import 'package:material_ui/material_ui.dart';

import '../blocks/journal/journal_entry_dialog.dart';
import '../dialogs/text_dialog.dart';
import '../layout/screen_layout.dart';
import '../next_tasks/next_tasks_controller.dart';
import '../next_tasks/next_tasks_screen.dart';
import '../notes/notes_screen.dart';
import '../settings/settings_screen.dart';
import '../sync/sync_problem_banner.dart';
import 'new_project_dialog.dart';
import 'project_controller.dart';
import 'project_dialogs.dart';
import 'project_overview.dart';
import 'project_screen.dart';
import 'project_tile.dart';
import 'projects_controller.dart';

/// Écran principal : la liste des projets et leur avancement. Sur un grand
/// écran, le projet choisi s'ouvre à côté de la liste.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key, required this.controller});

  final ProjectsController controller;

  @override
  State<ProjectsScreen> createState() {
    return _ProjectsScreenState();
  }
}

const _listPaneWidth = 360.0;

class _ProjectsScreenState extends State<ProjectsScreen> {
  /// Projet ouvert à côté de la liste, sur un grand écran.
  ProjectController? _selectedProject;

  @override
  void initState() {
    super.initState();
    widget.controller.load();
    widget.controller.data.updates?.check();
  }

  @override
  void dispose() {
    _selectedProject?.dispose();
    super.dispose();
  }

  Future<void> _createProject() async {
    final name = await askNewProjectName(context);
    if (name == null) {
      return;
    }
    await widget.controller.createProject(name);
  }

  Future<void> _addTask(ProjectOverview overview) async {
    final title = await askText(
      context,
      dialogTitle: 'Nouvelle tâche',
      fieldLabel: 'Titre',
      confirmLabel: 'Ajouter',
    );
    if (title == null) {
      return;
    }
    await widget.controller.addTask(overview.project.id, title);
    _showMessage('Tâche ajoutée à « ${overview.project.name} »');
  }

  Future<void> _writeNote(ProjectOverview overview) async {
    final draft = await askJournalEntry(context, dialogTitle: 'Nouvelle note');
    if (draft == null) {
      return;
    }
    await widget.controller.writeJournalEntry(overview.project.id, draft);
    _showMessage('Note ajoutée à « ${overview.project.name} »');
  }

  Future<void> _renameProject(ProjectOverview overview) async {
    final newName = await askProjectNewName(context, overview.project.name);
    if (newName == null) {
      return;
    }
    await widget.controller.renameProject(overview.project, newName);
    _reopenRenamedProject(overview.project.id);
  }

  /// Rouvre le projet ouvert à côté de la liste s'il vient d'être renommé,
  /// pour que son écran montre le nouveau nom.
  void _reopenRenamedProject(String projectId) {
    final selectedProject = _selectedProject;
    if (!mounted || selectedProject == null) {
      return;
    }
    if (selectedProject.project.id != projectId) {
      return;
    }
    for (final overview in widget.controller.projects) {
      if (overview.project.id == projectId) {
        _selectProject(overview);
      }
    }
  }

  Future<void> _deleteProject(ProjectOverview overview) async {
    final confirmed = await confirmProjectDeletion(
      context,
      overview.project.name,
    );
    if (!confirmed) {
      return;
    }
    _closeProjectIfSelected(overview.project.id);
    await widget.controller.deleteProject(overview.project);
    _showMessage('Projet « ${overview.project.name} » supprimé');
  }

  void _closeProjectIfSelected(String projectId) {
    final selectedProject = _selectedProject;
    if (selectedProject == null) {
      return;
    }
    if (selectedProject.project.id != projectId) {
      return;
    }
    setState(() {
      _selectedProject = null;
    });
    selectedProject.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openProject(ProjectOverview overview) {
    if (isWideLayout(context)) {
      _selectProject(overview);
      return;
    }
    _pushProject(overview);
  }

  void _selectProject(ProjectOverview overview) {
    final previousProject = _selectedProject;
    setState(() {
      _selectedProject = _buildProjectController(overview);
    });
    previousProject?.dispose();
  }

  ProjectController _buildProjectController(ProjectOverview overview) {
    return ProjectController(
      data: widget.controller.data,
      project: overview.project,
    );
  }

  Widget _buildProjectScreen(ProjectController projectController) {
    return ProjectScreen(
      key: ValueKey(projectController.project.id),
      controller: projectController,
      registry: widget.controller.data.registry,
    );
  }

  Future<void> _pushProject(ProjectOverview overview) async {
    final projectController = ProjectController(
      data: widget.controller.data,
      project: overview.project,
    );

    Widget buildProjectScreen(BuildContext context) {
      return _buildProjectScreen(projectController);
    }

    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: buildProjectScreen));
    projectController.dispose();
    await widget.controller.load();
  }

  Future<void> _openNotes() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NotesScreen(data: widget.controller.data),
      ),
    );
  }

  Future<void> _openNextTasks() async {
    final nextTasksController = NextTasksController(
      data: widget.controller.data,
    );

    Widget buildNextTasksScreen(BuildContext context) {
      return NextTasksScreen(controller: nextTasksController);
    }

    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: buildNextTasksScreen));
    nextTasksController.dispose();
    await widget.controller.load();
  }

  Future<void> _openSettings() async {
    Widget buildSettingsScreen(BuildContext context) {
      return SettingsScreen(data: widget.controller.data);
    }

    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: buildSettingsScreen));
  }

  @override
  Widget build(BuildContext context) {
    if (!isWideLayout(context)) {
      return _buildListScaffold();
    }
    return Row(
      children: [
        SizedBox(width: _listPaneWidth, child: _buildListScaffold()),
        const VerticalDivider(width: 1),
        Expanded(child: _buildSelectedProject()),
      ],
    );
  }

  /// Icône des réglages, marquée d'un point quand une mise à jour attend.
  Widget _buildSettingsIcon() {
    final updates = widget.controller.data.updates;
    if (updates == null) {
      return const Icon(Icons.settings_outlined);
    }

    Widget buildIcon(BuildContext context, Widget? child) {
      return Badge(
        isLabelVisible: updates.hasUpdate,
        child: const Icon(Icons.settings_outlined),
      );
    }

    return ListenableBuilder(listenable: updates, builder: buildIcon);
  }

  Widget _buildSelectedProject() {
    final selectedProject = _selectedProject;
    if (selectedProject == null) {
      return const Scaffold(
        body: Center(child: Text('Choisis un projet dans la liste.')),
      );
    }
    return _buildProjectScreen(selectedProject);
  }

  Widget _buildListScaffold() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projets'),
        actions: [
          IconButton(
            tooltip: 'Notes',
            icon: const Icon(Icons.sticky_note_2_outlined),
            onPressed: _openNotes,
          ),
          IconButton(
            tooltip: 'À faire',
            icon: const Icon(Icons.checklist),
            onPressed: _openNextTasks,
          ),
          IconButton(
            tooltip: 'Réglages',
            icon: _buildSettingsIcon(),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: _buildBody,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nouveau projet',
        onPressed: _createProject,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Widget? child) {
    final controller = widget.controller;
    return withSyncProblem(controller.syncProblem, _buildProjects());
  }

  Widget _buildProjects() {
    final controller = widget.controller;
    if (!controller.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.projects.isEmpty) {
      return const Center(child: Text('Aucun projet pour le moment.'));
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(children: _buildTiles()),
    );
  }

  List<Widget> _buildTiles() {
    final tiles = <Widget>[];
    for (final overview in widget.controller.projects) {
      void open() {
        _openProject(overview);
      }

      void addTask() {
        _addTask(overview);
      }

      void writeNote() {
        _writeNote(overview);
      }

      void rename() {
        _renameProject(overview);
      }

      void delete() {
        _deleteProject(overview);
      }

      tiles.add(
        ProjectTile(
          overview: overview,
          onTap: open,
          onAddTask: addTask,
          onWriteNote: writeNote,
          onRename: rename,
          onDelete: delete,
          selected: _isSelected(overview),
        ),
      );
    }
    return tiles;
  }

  bool _isSelected(ProjectOverview overview) {
    final selectedProject = _selectedProject;
    if (selectedProject == null) {
      return false;
    }
    return selectedProject.project.id == overview.project.id;
  }
}
