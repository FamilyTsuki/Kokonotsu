import 'package:material_ui/material_ui.dart';

import 'auth/login_screen.dart';
import 'auth/session.dart';
import 'home/home_shell.dart';
import 'projects/projects_controller.dart';
import 'storage/app_data.dart';
import 'sync/sync_timer.dart';
import 'theme/forest_background.dart';
import 'theme/forest_theme.dart';
import 'theme/theme_choice.dart';
import 'theme/theme_choice_store.dart';
import 'widget/widget_publisher.dart';

/// Racine de l'app : connexion, puis liste des projets.
class KokonotsuApp extends StatefulWidget {
  const KokonotsuApp({
    super.key,
    required this.data,
    required this.widgetPublisher,
    this.themeChoiceStore,
  });

  final AppData data;
  final WidgetPublisher widgetPublisher;

  /// Où garder le thème choisi. Sans magasin, l'app suit le système à
  /// chaque lancement.
  final ThemeChoiceStore? themeChoiceStore;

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
  late final SyncTimer _syncTimer;
  late final AppLifecycleListener _lifecycleListener;
  late final ThemeChoice _themeChoice;

  @override
  void initState() {
    super.initState();
    _projectsController = ProjectsController(
      data: widget.data,
      widgetPublisher: widget.widgetPublisher,
    );
    _syncTimer = SyncTimer(syncer: widget.data.syncer);
    _syncTimer.start();
    _lifecycleListener = AppLifecycleListener(onResume: _syncOnResume);
    _themeChoice = ThemeChoice(store: widget.themeChoiceStore);
    _themeChoice.restore();
    widget.session.restore();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _syncTimer.stop();
    _projectsController.dispose();
    _themeChoice.dispose();
    super.dispose();
  }

  void _syncOnResume() {
    if (widget.session.status != SessionStatus.signedIn) {
      return;
    }
    widget.data.syncer.sync();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: _themeChoice, builder: _buildApp);
  }

  Widget _buildApp(BuildContext context, Widget? child) {
    return MaterialApp(
      title: 'Kokonotsu',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: _themeChoice.mode,
      builder: _paintForest,
      home: ListenableBuilder(listenable: widget.session, builder: _buildHome),
    );
  }

  Widget _paintForest(BuildContext context, Widget? child) {
    return ForestBackground(child: child ?? const SizedBox.shrink());
  }

  Widget _buildHome(BuildContext context, Widget? child) {
    switch (widget.session.status) {
      case SessionStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case SessionStatus.signedOut:
        return LoginScreen(session: widget.session);
      case SessionStatus.signedIn:
        return HomeShell(
          projectsController: _projectsController,
          themeChoice: _themeChoice,
        );
    }
  }
}
