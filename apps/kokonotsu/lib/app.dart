import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import 'auth/login_screen.dart';
import 'auth/session.dart';
import 'projects/projects_controller.dart';
import 'projects/projects_screen.dart';
import 'theme.dart';
import 'widget/widget_publisher.dart';

/// Racine de l'app : connexion, puis liste des projets.
class KokonotsuApp extends StatefulWidget {
  const KokonotsuApp({
    super.key,
    required this.session,
    required this.registry,
    required this.widgetPublisher,
  });

  final Session session;
  final BlockRegistry registry;
  final WidgetPublisher widgetPublisher;

  @override
  State<KokonotsuApp> createState() {
    return _KokonotsuAppState();
  }
}

class _KokonotsuAppState extends State<KokonotsuApp> {
  late final ProjectsController _projectsController;

  @override
  void initState() {
    super.initState();
    _projectsController = ProjectsController(
      apiClient: widget.session.apiClient,
      registry: widget.registry,
      widgetPublisher: widget.widgetPublisher,
      session: widget.session,
    );
    widget.session.restore();
  }

  @override
  void dispose() {
    _projectsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kokonotsu',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: ListenableBuilder(listenable: widget.session, builder: _buildHome),
    );
  }

  Widget _buildHome(BuildContext context, Widget? child) {
    switch (widget.session.status) {
      case SessionStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case SessionStatus.signedOut:
        return LoginScreen(session: widget.session);
      case SessionStatus.signedIn:
        return ProjectsScreen(controller: _projectsController);
    }
  }
}
