import 'package:material_ui/material_ui.dart';

import '../forest/forest_sheet.dart';

const _padding = 12.0;

/// Bandeau discret au-dessus du contenu quand la synchronisation a échoué.
class SyncProblemBanner extends StatelessWidget {
  const SyncProblemBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: _padding),
      child: ForestSheet(
        shape: SheetShape.slip,
        padding: const EdgeInsets.all(_padding),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: _padding),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [content] sous un [SyncProblemBanner] si [problem] n'est pas `null`.
Widget withSyncProblem(String? problem, Widget content) {
  if (problem == null) {
    return content;
  }
  return Column(
    children: [
      SyncProblemBanner(message: problem),
      Expanded(child: content),
    ],
  );
}
