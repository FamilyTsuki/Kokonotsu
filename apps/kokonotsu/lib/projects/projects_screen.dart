import 'package:material_ui/material_ui.dart';

import 'new_project_dialog.dart';
import 'project_controller.dart';
import 'project_overview.dart';
import 'project_screen.dart';
import 'project_tile.dart';
import 'projects_controller.dart';

/// Écran principal : la liste des projets et leur avancement.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key, required this.controller});

  final ProjectsController controller;

  @override
  State<ProjectsScreen> createState() {
    return _ProjectsScreenState();
  }
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  Future<void> _createProject() async {
    final name = await askNewProjectName(context);
    if (name == null) {
      return;
    }
    await widget.controller.createProject(name);
  }

  Future<void> _openProject(ProjectOverview overview) async {
    final projectController = ProjectController(
      apiClient: widget.controller.apiClient,
      project: overview.project,
      session: widget.controller.session,
    );

    Widget buildProjectScreen(BuildContext context) {
      return ProjectScreen(
        controller: projectController,
        registry: widget.controller.registry,
      );
    }

    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: buildProjectScreen));
    projectController.dispose();
    await widget.controller.load();
  }

  Future<void> _logout() async {
    await widget.controller.session.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projets'),
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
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
    final errorMessage = controller.errorMessage;
    if (errorMessage != null) {
      return Center(child: Text(errorMessage));
    }
    if (controller.projects.isEmpty && controller.isLoading) {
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

      tiles.add(ProjectTile(overview: overview, onTap: open));
    }
    return tiles;
  }
}
