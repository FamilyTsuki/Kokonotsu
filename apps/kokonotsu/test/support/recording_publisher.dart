import 'package:kokonotsu/widget/widget_project.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';

/// Garde les derniers projets envoyés au widget.
class RecordingPublisher implements WidgetPublisher {
  List<WidgetProject> published = [];

  @override
  Future<void> publish(List<WidgetProject> projects) async {
    published = projects;
  }
}
