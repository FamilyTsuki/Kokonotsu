import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../blocks/tasks/tasks_block_view.dart';
import 'project_controller.dart';

const _padding = 16.0;
const _tasksBlockType = 'tasks';

/// Écran d'un projet : ses blocs, les uns sous les autres.
class ProjectScreen extends StatefulWidget {
  const ProjectScreen({super.key, required this.controller});

  final ProjectController controller;

  @override
  State<ProjectScreen> createState() {
    return _ProjectScreenState();
  }
}

class _ProjectScreenState extends State<ProjectScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  Future<void> _addTasksBlock() async {
    await widget.controller.addBlock(_tasksBlockType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.controller.project.name)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: _buildBody,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTasksBlock,
        icon: const Icon(Icons.checklist),
        label: const Text('Bloc tâches'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Widget? child) {
    final controller = widget.controller;
    final errorMessage = controller.errorMessage;
    if (errorMessage != null) {
      return Center(child: Text(errorMessage));
    }
    if (controller.blocks.isEmpty && controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.blocks.isEmpty) {
      return const Center(child: Text('Aucun bloc dans ce projet.'));
    }
    return ListView(
      padding: const EdgeInsets.all(_padding),
      children: _buildBlockViews(),
    );
  }

  List<Widget> _buildBlockViews() {
    final views = <Widget>[];
    for (final block in widget.controller.blocks) {
      views.add(_buildBlockView(block));
    }
    return views;
  }

  Widget _buildBlockView(Block block) {
    if (block.type != _tasksBlockType) {
      return Card(
        child: ListTile(
          title: Text('Bloc « ${block.type} » non pris en charge'),
        ),
      );
    }

    Future<void> saveData(Map<String, Object?> data) {
      return widget.controller.updateBlockData(block, data);
    }

    return TasksBlockView(
      key: ValueKey(block.id),
      block: block,
      onDataChanged: saveData,
    );
  }
}
