import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

const _themeModeKey = 'kokonotsu_theme_mode';

/// Garde le thème choisi entre deux lancements.
abstract interface class ThemeChoiceStore {
  Future<ThemeMode?> read();

  Future<void> save(ThemeMode mode);
}

/// Garde le thème choisi dans le trousseau du système, à côté de la session.
class SecureThemeChoiceStore implements ThemeChoiceStore {
  const SecureThemeChoiceStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<ThemeMode?> read() async {
    final saved = await _storage.read(key: _themeModeKey);
    for (final mode in ThemeMode.values) {
      if (mode.name == saved) {
        return mode;
      }
    }
    return null;
  }

  @override
  Future<void> save(ThemeMode mode) {
    return _storage.write(key: _themeModeKey, value: mode.name);
  }
}
