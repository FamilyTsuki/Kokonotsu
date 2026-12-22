import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/theme/theme_choice.dart';
import 'package:kokonotsu/theme/theme_choice_store.dart';
import 'package:material_ui/material_ui.dart';

class MemoryThemeChoiceStore implements ThemeChoiceStore {
  ThemeMode? saved;

  @override
  Future<ThemeMode?> read() async {
    return saved;
  }

  @override
  Future<void> save(ThemeMode mode) async {
    saved = mode;
  }
}

void main() {
  test('follows the system until a theme is chosen', () async {
    final choice = ThemeChoice(store: MemoryThemeChoiceStore());
    await choice.restore();

    expect(choice.mode, ThemeMode.system);
  });

  test('switches to the opposite of the shown theme and keeps it', () async {
    final store = MemoryThemeChoiceStore();
    final choice = ThemeChoice(store: store);

    await choice.toggle(Brightness.light);
    expect(choice.mode, ThemeMode.dark);
    expect(store.saved, ThemeMode.dark);

    await choice.toggle(Brightness.dark);
    expect(choice.mode, ThemeMode.light);
  });

  test('restores the saved theme', () async {
    final store = MemoryThemeChoiceStore()..saved = ThemeMode.dark;
    final choice = ThemeChoice(store: store);

    await choice.restore();

    expect(choice.mode, ThemeMode.dark);
  });
}
