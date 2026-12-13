import 'package:kokonotsu_actions/kokonotsu_actions.dart';

/// Ce que les commandes partagent : accès aux projets et sortie.
class KokoContext {
  const KokoContext({required this.connect, required this.output});

  final ProjectActions Function() connect;
  final StringSink output;
}
