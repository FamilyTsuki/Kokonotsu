import 'package:material_ui/material_ui.dart';

import 'update_controller.dart';

const _bytesPerMegabyte = 1024 * 1024;
const _percent = 100;
const _indicatorSize = 20.0;
const _indicatorStroke = 2.0;

/// Ligne des réglages pour chercher et installer une nouvelle version.
class UpdateTile extends StatelessWidget {
  const UpdateTile({super.key, required this.controller});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: controller, builder: _buildTile);
  }

  Widget _buildTile(BuildContext context, Widget? child) {
    switch (controller.status) {
      case UpdateStatus.unknown:
        return _buildCheckTile(null);
      case UpdateStatus.upToDate:
        return _buildCheckTile('Kokonotsu est à jour.');
      case UpdateStatus.failed:
        return _buildCheckTile(controller.problem);
      case UpdateStatus.checking:
        return const ListTile(
          leading: Icon(Icons.system_update_outlined),
          title: Text('Recherche d\'une mise à jour…'),
          trailing: _SmallProgressIndicator(),
        );
      case UpdateStatus.available:
        return _buildAvailableTile();
      case UpdateStatus.downloading:
        return _buildDownloadingTile();
      case UpdateStatus.installing:
        return const ListTile(
          leading: Icon(Icons.system_update_outlined),
          title: Text('Installation'),
          subtitle: Text(
            'Confirme l\'installation dans la fenêtre d\'Android.',
          ),
        );
    }
  }

  Widget _buildCheckTile(String? subtitle) {
    Widget? subtitleText;
    if (subtitle != null) {
      subtitleText = Text(subtitle);
    }
    return ListTile(
      leading: const Icon(Icons.system_update_outlined),
      title: const Text('Rechercher une mise à jour'),
      subtitle: subtitleText,
      onTap: controller.check,
    );
  }

  Widget _buildAvailableTile() {
    final release = controller.availableRelease!;
    final megabytes = (release.size / _bytesPerMegabyte).toStringAsFixed(1);
    return ListTile(
      leading: const Icon(Icons.system_update),
      title: Text('Installer la version ${release.versionName}'),
      subtitle: Text('Téléchargement de $megabytes Mo'),
      onTap: controller.install,
    );
  }

  Widget _buildDownloadingTile() {
    final percent = (controller.downloadProgress * _percent).round();
    return ListTile(
      leading: const Icon(Icons.downloading),
      title: Text('Téléchargement : $percent %'),
      subtitle: LinearProgressIndicator(value: controller.downloadProgress),
    );
  }
}

class _SmallProgressIndicator extends StatelessWidget {
  const _SmallProgressIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: _indicatorSize,
      child: CircularProgressIndicator(strokeWidth: _indicatorStroke),
    );
  }
}
