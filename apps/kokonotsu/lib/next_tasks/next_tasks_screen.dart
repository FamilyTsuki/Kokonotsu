import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import '../layout/screen_layout.dart';
import '../sync/sync_problem_banner.dart';
import 'next_tasks_controller.dart';
import 'open_task_tile.dart';

/// Écran « À faire » : les tâches pas encore faites de tous les projets, les
/// plus urgentes d'abord.
class NextTasksScreen extends StatefulWidget {
  const NextTasksScreen({super.key, required this.controller});

  final NextTasksController controller;

  @override
  State<NextTasksScreen> createState() {
    return _NextTasksScreenState();
  }
}

class _NextTasksScreenState extends State<NextTasksScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  Future<void> _markDone(OpenTask openTask) async {
    await widget.controller.setDone(openTask, done: true);
    if (!mounted) {
      return;
    }

    void undo() {
      widget.controller.setDone(openTask, done: false);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('« ${openTask.task.title} » faite'),
        action: SnackBarAction(label: 'Annuler', onPressed: undo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À faire')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: _buildBody,
      ),
    );
  }

  Widget _buildBody(BuildContext context, Widget? child) {
    final controller = widget.controller;
    return withSyncProblem(controller.syncProblem, _buildTasks());
  }

  Widget _buildTasks() {
    final controller = widget.controller;
    if (!controller.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.openTasks.isEmpty) {
      return const Center(child: Text('Rien à faire.'));
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        padding: readableListPadding(MediaQuery.sizeOf(context).width),
        children: _buildTiles(),
      ),
    );
  }

  List<Widget> _buildTiles() {
    final today = DueDate.fromDateTime(DateTime.now());
    final tiles = <Widget>[];
    for (final openTask in widget.controller.openTasks) {
      void markDone() {
        _markDone(openTask);
      }

      tiles.add(
        OpenTaskTile(
          key: ValueKey('${openTask.block.id}/${openTask.task.id}'),
          openTask: openTask,
          today: today,
          onDone: markDone,
        ),
      );
    }
    return tiles;
  }
}
