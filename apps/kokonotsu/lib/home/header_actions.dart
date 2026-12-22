import 'package:material_ui/material_ui.dart';

import '../updates/update_controller.dart';
import 'round_sheet_button.dart';

const _gap = 12.0;

/// Boutons ronds à droite de l'en-tête : les réglages et le thème.
class HeaderActions extends StatelessWidget {
  const HeaderActions({
    super.key,
    required this.updates,
    required this.onOpenSettings,
    required this.onToggleTheme,
  });

  /// Mises à jour de l'app, pour marquer les réglages d'un point.
  final UpdateController? updates;
  final VoidCallback onOpenSettings;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        RoundSheetButton(
          tooltip: 'Réglages',
          icon: _buildSettingsIcon(),
          onPressed: onOpenSettings,
        ),
        _buildThemeButton(context),
      ],
    );
  }

  Widget _buildThemeButton(BuildContext context) {
    var tooltip = 'Thème sombre';
    var icon = Icons.dark_mode_outlined;
    if (Theme.of(context).brightness == Brightness.dark) {
      tooltip = 'Thème clair';
      icon = Icons.light_mode_outlined;
    }
    return RoundSheetButton(
      tooltip: tooltip,
      icon: Icon(icon),
      onPressed: onToggleTheme,
    );
  }

  /// Icône des réglages, marquée d'un point quand une mise à jour attend.
  Widget _buildSettingsIcon() {
    final updateController = updates;
    if (updateController == null) {
      return const Icon(Icons.settings_outlined);
    }

    Widget buildIcon(BuildContext context, Widget? child) {
      return Badge(
        isLabelVisible: updateController.hasUpdate,
        child: const Icon(Icons.settings_outlined),
      );
    }

    return ListenableBuilder(listenable: updateController, builder: buildIcon);
  }
}
