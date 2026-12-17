import 'package:material_ui/material_ui.dart';

import 'auth/login_screen.dart';
import 'auth/session.dart';
import 'projects/projects_controller.dart';
import 'projects/projects_screen.dart';
import 'storage/app_data.dart';
import 'theme.dart';
import 'widget/widget_publisher.dart';

/// Racine de l'app : connexion, puis liste des projets.
class KokonotsuApp extends StatefulWidget {
  const KokonotsuApp({
    super.key,
    required this.data,
    required this.widgetPublisher,
  });

  final AppData data;
  final WidgetPublisher widgetPublisher;

  Session get session {
    return data.session;
  }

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
      data: widget.data,
      widgetPublisher: widget.widgetPublisher,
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
