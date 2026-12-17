import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../projects/loaded_project.dart';
import '../sync/syncer.dart';
import 'widget_publisher.dart';
import 'widget_summary.dart';

/// Synchronise la copie locale, puis envoie au widget les projets qu'elle
/// contient. Sans réseau, le widget montre la dernière copie connue.
Future<void> syncThenRefreshWidget({
  required Syncer syncer,
  required BlockRegistry registry,
  required WidgetPublisher publisher,
}) async {
  await syncer.sync();
  final loadedProjects = await loadLocalProjects(syncer.store);
  await publisher.publish(summarizeProjects(loadedProjects, registry));
}
