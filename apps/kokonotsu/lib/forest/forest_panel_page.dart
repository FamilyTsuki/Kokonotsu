import 'package:material_ui/material_ui.dart';

import '../layout/screen_layout.dart';
import 'forest_sheet.dart';

const _maxWidth = 720.0;
const _widePadding = EdgeInsets.all(32);
const _compactPadding = EdgeInsets.all(20);
const _titleGap = 12.0;
const _bottomSpace = EdgeInsets.only(bottom: 24);

/// Page faite d'une seule feuille : un titre, ses actions à droite, puis
/// les lignes. La feuille défile si elle dépasse l'écran.
class ForestPanelPage extends StatelessWidget {
  const ForestPanelPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.onRefresh,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  /// Tirer la page vers le bas relance ce chargement.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _bottomSpace,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: ForestSheet(
            padding: _padding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_buildTitle(context), ...children],
            ),
          ),
        ),
      ),
    );
    final refresh = onRefresh;
    if (refresh == null) {
      return scrollView;
    }
    return RefreshIndicator(onRefresh: refresh, child: scrollView);
  }

  EdgeInsets _padding(BuildContext context) {
    if (isWideLayout(context)) {
      return _widePadding;
    }
    return _compactPadding;
  }

  Widget _buildTitle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _titleGap),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
