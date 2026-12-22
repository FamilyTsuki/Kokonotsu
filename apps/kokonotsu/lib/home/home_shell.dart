import 'package:material_ui/material_ui.dart';

import '../layout/screen_layout.dart';
import '../next_tasks/next_tasks_controller.dart';
import '../next_tasks/next_tasks_screen.dart';
import '../notes/notes_screen.dart';
import '../notes/write_note.dart';
import '../projects/projects_controller.dart';
import '../projects/projects_screen.dart';
import '../settings/settings_screen.dart';
import '../theme/theme_choice.dart';
import 'forest_logo.dart';
import 'header_actions.dart';
import 'home_section.dart';
import 'section_bar.dart';

const _maxContentWidth = 1320.0;
const _wideMargin = EdgeInsets.fromLTRB(32, 32, 32, 0);
const _compactMargin = EdgeInsets.fromLTRB(16, 12, 16, 0);
const _compactSectionPadding = EdgeInsets.fromLTRB(16, 20, 16, 0);
const _compactBarMargin = EdgeInsets.fromLTRB(12, 8, 12, 12);
const _headerGap = 24.0;

/// Écran une fois connecté : l'en-tête avec la navigation, puis la partie
/// choisie (projets, à faire ou notes).
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.projectsController,
    required this.themeChoice,
  });

  final ProjectsController projectsController;
  final ThemeChoice themeChoice;

  @override
  State<HomeShell> createState() {
    return _HomeShellState();
  }
}

class _HomeShellState extends State<HomeShell> {
  late final NextTasksController _nextTasksController;
  var _section = HomeSection.projects;

  @override
  void initState() {
    super.initState();
    _nextTasksController = NextTasksController(
      data: widget.projectsController.data,
    );
    widget.projectsController.data.updates?.check();
  }

  @override
  void dispose() {
    _nextTasksController.dispose();
    super.dispose();
  }

  void _select(HomeSection section) {
    setState(() {
      _section = section;
    });
  }

  Future<void> _write() async {
    final written = await writeNote(context, widget.projectsController.data);
    if (!written || !mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Note enregistrée')));
  }

  Future<void> _openSettings() async {
    Widget buildSettingsScreen(BuildContext context) {
      return SettingsScreen(data: widget.projectsController.data);
    }

    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: buildSettingsScreen));
  }

  void _toggleTheme() {
    widget.themeChoice.toggle(Theme.of(context).brightness);
  }

  void _showProjects() {
    _select(HomeSection.projects);
  }

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      return Scaffold(body: SafeArea(child: _buildWide()));
    }
    return Scaffold(body: SafeArea(child: _buildCompact()));
  }

  Widget _buildWide() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: Padding(
          padding: _wideMargin,
          child: Column(
            spacing: _headerGap,
            children: [
              Row(
                children: [
                  ForestLogo(compact: false, onTap: _showProjects),
                  const Spacer(),
                  _buildSectionBar(compact: false),
                  const Spacer(),
                  _buildHeaderActions(),
                ],
              ),
              Expanded(child: _buildSection()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompact() {
    return Column(
      children: [
        Padding(
          padding: _compactMargin,
          child: Row(
            children: [
              Flexible(child: ForestLogo(compact: true, onTap: _showProjects)),
              const Spacer(),
              _buildHeaderActions(),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: _compactSectionPadding,
            child: _buildSection(),
          ),
        ),
        Padding(
          padding: _compactBarMargin,
          child: _buildSectionBar(compact: true),
        ),
      ],
    );
  }

  Widget _buildSectionBar({required bool compact}) {
    return SectionBar(
      current: _section,
      onSelect: _select,
      onWrite: _write,
      compact: compact,
    );
  }

  Widget _buildHeaderActions() {
    return HeaderActions(
      updates: widget.projectsController.data.updates,
      onOpenSettings: _openSettings,
      onToggleTheme: _toggleTheme,
    );
  }

  Widget _buildSection() {
    switch (_section) {
      case HomeSection.projects:
        return ProjectsScreen(controller: widget.projectsController);
      case HomeSection.nextTasks:
        return NextTasksScreen(controller: _nextTasksController);
      case HomeSection.notes:
        return NotesScreen(data: widget.projectsController.data);
    }
  }
}
