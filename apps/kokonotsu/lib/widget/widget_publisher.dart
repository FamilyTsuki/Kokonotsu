import 'widget_project.dart';

/// Envoie les projets au widget de l'écran d'accueil.
abstract class WidgetPublisher {
  Future<void> publish(List<WidgetProject> projects);
}

/// Pour les plateformes sans widget : ne fait rien.
class NoWidgetPublisher implements WidgetPublisher {
  const NoWidgetPublisher();

  @override
  Future<void> publish(List<WidgetProject> projects) async {}
}
