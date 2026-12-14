import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../blocks/block_body.dart';
import '../blocks/block_dialogs.dart';
import '../blocks/block_frame.dart';
import '../layout/screen_layout.dart';
import '../sync/sync_problem_banner.dart';
import 'project_controller.dart';

/// Écran d'un projet : ses blocs, les uns sous les autres.
class ProjectScreen extends StatefulWidget {
  const ProjectScreen({
    super.key,
    required this.controller,
    required this.registry,
  });

  final ProjectController controller;

  /// Types de blocs que l'on peut ajouter.
  final BlockRegistry registry;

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

  Future<void> _addBlock() async {
    final type = await chooseBlockType(context, widget.registry);
    if (type == null) {
      return;
    }
    await widget.controller.addBlock(type.id);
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
        onPressed: _addBlock,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un bloc'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Widget? child) {
    final controller = widget.controller;
    return withSyncProblem(controller.syncProblem, _buildBlocks());
  }

  Widget _buildBlocks() {
    final controller = widget.controller;
    if (!controller.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.blocks.isEmpty) {
      return const Center(child: Text('Aucun bloc dans ce projet.'));
    }
    Widget buildList(BuildContext context, BoxConstraints constraints) {
      return ListView(
        padding: readableListPadding(constraints.maxWidth),
        children: _buildBlockViews(),
      );
    }

    return LayoutBuilder(builder: buildList);
  }

  List<Widget> _buildBlockViews() {
    final views = <Widget>[];
    for (final block in widget.controller.blocks) {
      views.add(_buildBlockView(block));
    }
    return views;
  }

  Widget _buildBlockView(Block block) {
    final blockType = widget.registry.find(block.type);

    Future<void> saveData(Map<String, Object?> data) {
      return widget.controller.updateBlockData(block, data);
    }

    Future<void> remove() async {
      var blockName = block.type;
      if (blockType != null) {
        blockName = blockType.displayName;
      }
      if (!await confirmBlockRemoval(context, blockName)) {
        return;
      }
      await widget.controller.removeBlock(block);
    }

    return BlockFrame(
      key: ValueKey(block.id),
      block: block,
      blockType: blockType,
      onRemove: remove,
      child: _buildBlockBody(block, saveData),
    );
  }

  Widget _buildBlockBody(
    Block block,
    Future<void> Function(Map<String, Object?> data) saveData,
  ) {
    final body = buildBlockBody(block, saveData);
    if (body != null) {
      return body;
    }
    return const Text('L\'app ne sait pas encore afficher ce bloc.');
  }
}
