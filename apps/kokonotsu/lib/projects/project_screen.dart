import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import '../blocks/block_body.dart';
import '../blocks/block_dialogs.dart';
import '../blocks/block_frame.dart';
import '../forest/forest_sheet.dart';
import '../layout/screen_layout.dart';
import '../sync/sync_problem_banner.dart';
import 'block_tabs.dart';
import 'project_controller.dart';
import 'project_description_dialog.dart';
import 'project_hero.dart';

const _panelGap = 24.0;
const _backButtonPadding = EdgeInsets.all(4);
const _backButtonRadius = 24.0;
const _widePanelPadding = EdgeInsets.all(32);
const _compactPanelPadding = EdgeInsets.all(20);
const _compactPagePadding = EdgeInsets.fromLTRB(16, 0, 16, 16);
const _widePagePadding = EdgeInsets.only(bottom: 24);

/// Écran d'un projet sur une feuille : son galet, son avancement et un
/// onglet par bloc.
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
  /// Bloc affiché. Par défaut, le premier.
  String? _selectedBlockId;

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

  Future<void> _editDescription() async {
    final newDescription = await askProjectDescription(
      context,
      initialDescription: widget.controller.project.description,
    );
    if (newDescription == null) {
      return;
    }
    await widget.controller.describeProject(newDescription);
  }

  void _selectBlock(Block block) {
    setState(() {
      _selectedBlockId = block.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: _buildBody,
      ),
    );
  }

  /// Barre avec le retour, seulement quand l'écran a été ouvert par-dessus
  /// la liste.
  PreferredSizeWidget? _buildAppBar(BuildContext context) {
    if (!Navigator.of(context).canPop()) {
      return null;
    }
    return AppBar(
      leading: const Padding(
        padding: _backButtonPadding,
        child: ForestSheet(
          shape: BorderRadius.all(Radius.circular(_backButtonRadius)),
          padding: EdgeInsets.zero,
          child: BackButton(),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Widget? child) {
    final controller = widget.controller;
    var pagePadding = _widePagePadding;
    var panelPadding = _widePanelPadding;
    if (!isWideLayout(context)) {
      pagePadding = _compactPagePadding;
      panelPadding = _compactPanelPadding;
    }
    return withSyncProblem(
      controller.syncProblem,
      SingleChildScrollView(
        padding: pagePadding,
        child: ForestSheet(padding: panelPadding, child: _buildPanel()),
      ),
    );
  }

  Widget _buildPanel() {
    final controller = widget.controller;
    if (!controller.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _panelGap,
      children: [
        ProjectHero(
          project: controller.project,
          progress: computeProjectProgress(controller.blocks, widget.registry),
          onEditDescription: _editDescription,
        ),
        BlockTabs(
          blocks: controller.blocks,
          registry: widget.registry,
          selectedBlockId: _selectedBlock()?.id,
          onSelect: _selectBlock,
          onAddBlock: _addBlock,
        ),
        _buildSelectedBlock(),
      ],
    );
  }

  Block? _selectedBlock() {
    final blocks = widget.controller.blocks;
    for (final block in blocks) {
      if (block.id == _selectedBlockId) {
        return block;
      }
    }
    if (blocks.isEmpty) {
      return null;
    }
    return blocks.first;
  }

  Widget _buildSelectedBlock() {
    final block = _selectedBlock();
    if (block == null) {
      return const Text('Aucun bloc dans ce projet.');
    }
    return _buildBlockView(block);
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
