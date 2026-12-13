import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Ce que les commandes partagent : connexion au serveur, blocs connus, sortie.
class KokoContext {
  const KokoContext({
    required this.connect,
    required this.registry,
    required this.output,
  });

  final ApiClient Function() connect;
  final BlockRegistry registry;
  final StringSink output;
}
