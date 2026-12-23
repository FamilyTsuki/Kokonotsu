import 'package:material_ui/material_ui.dart';

import '../blocks/journal/journal_entry_dialog.dart';
import '../dialogs/text_dialog.dart';
import '../forest/forest_heading.dart';
import '../layout/screen_layout.dart';
import '../sync/sync_problem_banner.dart';
import 'new_project_dialog.dart';
import 'project_controller.dart';
import 'project_description_dialog.dart';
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

const _listWidth = 590.0;
const _listWidthBesideProject = 440.0;
const _paneGap = 48.0;
const _headingGap = 22.0;
const _cardGap = 16.0;
const _listBottomSpace = 24.0;

class _ProjectsScreenState extends State<ProjectsScreen> {
  /// Projet ouvert à côté de la liste, sur un grand écran.
  ProjectController? _selectedProject;

  @override
  void initState() {
    super.initState();
    widget.controller.load();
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
    _reopenChangedProject(overview.project.id);
  }

  Future<void> _describeProject(ProjectOverview overview) async {
    final newDescription = await askProjectDescription(
      context,
      initialDescription: overview.project.description,
    );
    if (newDescription == null) {
      return;
    }
    await widget.controller.describeProject(overview.project, newDescription);
    _reopenChangedProject(overview.project.id);
  }

  /// Rouvre le projet ouvert à côté de la liste s'il vient d'être modifié,
  /// pour que son écran montre le changement.
  void _reopenChangedProject(String projectId) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildLayout());
  }

  Widget _buildLayout() {
    if (!isWideLayout(context)) {
      return _buildList(compact: true);
    }
    final selectedProject = _selectedProject;
    if (selectedProject == null) {
      return Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: _listWidth, child: _buildList(compact: false)),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _paneGap,
      children: [
        SizedBox(
          width: _listWidthBesideProject,
          child: _buildList(compact: false),
        ),
        Expanded(child: _buildProjectScreen(selectedProject)),
      ],
    );
  }

  Widget _buildList({required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ForestHeading(
          title: 'Mes projets',
          compact: compact,
          actions: [
            Tooltip(
              message: 'Nouveau projet',
              child: FilledButton.icon(
                onPressed: _createProject,
                icon: const Icon(Icons.add),
                label: const Text('Projet'),
              ),
            ),
          ],
        ),
        const SizedBox(height: _headingGap),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: _buildBody,
          ),
        ),
      ],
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
      child: ListView(
        padding: const EdgeInsets.only(bottom: _listBottomSpace),
        children: _buildTiles(),
      ),
    );
  }

  List<Widget> _buildTiles() {
    final tiles = <Widget>[];
    final projects = widget.controller.projects;
    for (var position = 0; position < projects.length; position++) {
      final overview = projects[position];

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

      void describe() {
        _describeProject(overview);
      }

      void delete() {
        _deleteProject(overview);
      }

      if (position > 0) {
        tiles.add(const SizedBox(height: _cardGap));
      }
      tiles.add(
        ProjectTile(
          overview: overview,
          position: position,
          onTap: open,
          onAddTask: addTask,
          onWriteNote: writeNote,
          onRename: rename,
          onDescribe: describe,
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
