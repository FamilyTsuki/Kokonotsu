import 'package:material_ui/material_ui.dart';

import 'theme_choice_store.dart';

/// Thème choisi depuis l'app. Suit le système tant que rien n'a été choisi.
class ThemeChoice extends ChangeNotifier {
  ThemeChoice({this.store});

  /// Où garder le choix entre deux lancements. Sans magasin, le choix est
  /// oublié à la fermeture.
  final ThemeChoiceStore? store;

  ThemeMode mode = ThemeMode.system;

  /// Relit le choix gardé.
  Future<void> restore() async {
    final themeStore = store;
    if (themeStore == null) {
      return;
    }
    final saved = await themeStore.read();
    if (saved == null) {
      return;
    }
    mode = saved;
    notifyListeners();
  }

  /// Passe au thème opposé de celui affiché, [shown].
  Future<void> toggle(Brightness shown) async {
    mode = ThemeMode.dark;
    if (shown == Brightness.dark) {
      mode = ThemeMode.light;
    }
    notifyListeners();
    await store?.save(mode);
  }
}
