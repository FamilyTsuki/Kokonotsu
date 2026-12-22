import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_error_message.dart';
import '../app_version.dart';
import '../blocks/dates/date_label.dart';
import '../forest/forest_panel_page.dart';
import '../storage/app_data.dart';
import '../sync/syncer.dart';
import '../updates/update_tile.dart';

/// Réglages : le serveur, la synchronisation, la déconnexion et la version.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.data});

  final AppData data;

  @override
  State<SettingsScreen> createState() {
    return _SettingsScreenState();
  }
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSyncing = false;

  Syncer get _syncer {
    return widget.data.syncer;
  }

  Future<void> _syncNow() async {
    setState(() {
      _isSyncing = true;
    });
    await _syncer.sync();
    if (!mounted) {
      return;
    }
    setState(() {
      _isSyncing = false;
    });
  }

  Future<void> _logout() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.data.session.logout();
    } on ApiException catch (error) {
      _showLogoutProblem(messenger, error.message);
      return;
    } on http.ClientException {
      _showLogoutProblem(messenger, unreachableServerMessage);
      return;
    }
    navigator.popUntil(_isFirstRoute);
  }

  void _showLogoutProblem(ScaffoldMessengerState messenger, String problem) {
    messenger.showSnackBar(
      SnackBar(content: Text('Déconnexion impossible : $problem')),
    );
  }

  bool _isFirstRoute(Route<Object?> route) {
    return route.isFirst;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: _pagePadding,
        child: ListenableBuilder(listenable: _syncer, builder: _buildSettings),
      ),
    );
  }

  Widget _buildSettings(BuildContext context, Widget? child) {
    final tiles = <Widget>[
      const _SectionTitle('Serveur'),
      ListTile(
        leading: const Icon(Icons.dns_outlined),
        title: const Text('Adresse'),
        subtitle: Text(widget.data.session.serverAddress),
      ),
      ListTile(
        leading: const Icon(Icons.sync),
        title: const Text('Synchroniser maintenant'),
        subtitle: Text(_syncStatus()),
        trailing: _buildSyncIndicator(),
        enabled: !_isSyncing,
        onTap: _syncNow,
      ),
      ListTile(
        leading: const Icon(Icons.logout),
        title: const Text('Se déconnecter'),
        subtitle: const Text('Pour changer de serveur ou de mot de passe'),
        onTap: _logout,
      ),
      const _SectionTitle('Application'),
      ListTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('Version'),
        subtitle: Text('Kokonotsu ${appVersion.label}'),
      ),
    ];
    final updates = widget.data.updates;
    if (updates != null) {
      tiles.add(UpdateTile(controller: updates));
    }
    return ForestPanelPage(title: 'Réglages', children: tiles);
  }

  Widget? _buildSyncIndicator() {
    if (!_isSyncing) {
      return null;
    }
    return const SizedBox.square(
      dimension: _indicatorSize,
      child: CircularProgressIndicator(strokeWidth: _indicatorStroke),
    );
  }

  String _syncStatus() {
    final problem = _syncer.problem;
    if (problem != null) {
      return problem;
    }
    final lastSuccessfulSync = _syncer.lastSuccessfulSync;
    if (lastSuccessfulSync == null) {
      return 'Pas encore synchronisé depuis le lancement';
    }
    return 'Dernière synchronisation le ${formatMoment(lastSuccessfulSync)}';
  }
}

const _indicatorSize = 20.0;
const _indicatorStroke = 2.0;
const _sectionPadding = EdgeInsets.fromLTRB(0, 16, 0, 4);
const _pagePadding = EdgeInsets.symmetric(horizontal: 16);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: _sectionPadding,
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
