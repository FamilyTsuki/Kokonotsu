import 'package:material_ui/material_ui.dart';

import 'forest_palette.dart';
import 'forest_text.dart';

const _fieldRadius = 16.0;
const _dialogRadius = 30.0;
const _checkboxRadius = 5.0;
const _progressHeight = 8.0;
const _buttonMinHeight = 44.0;
const _buttonPadding = EdgeInsets.symmetric(horizontal: 20);
const _buttonText = TextStyle(
  fontFamily: bodyFontFamily,
  fontWeight: FontWeight.w700,
  fontSize: 15,
);

/// Thème clair : la clairière au soleil.
ThemeData buildLightTheme() {
  return _buildTheme(ForestPalette.day, Brightness.light);
}

/// Thème sombre : la grotte au clair de lune.
ThemeData buildDarkTheme() {
  return _buildTheme(ForestPalette.night, Brightness.dark);
}

ThemeData _buildTheme(ForestPalette palette, Brightness brightness) {
  final colors = _buildColorScheme(palette, brightness);
  const buttonShape = StadiumBorder();
  return ThemeData(
    colorScheme: colors,
    fontFamily: bodyFontFamily,
    textTheme: buildForestTextTheme(palette),
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: palette.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: palette.sheet,
      surfaceTintColor: palette.sheet,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.sheet,
      surfaceTintColor: palette.sheet,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_dialogRadius),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.sheet,
      surfaceTintColor: palette.sheet,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        minimumSize: const Size(0, _buttonMinHeight),
        padding: _buttonPadding,
        shape: buttonShape,
        textStyle: _buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.ink,
        minimumSize: const Size(0, _buttonMinHeight),
        shape: buttonShape,
        textStyle: _buttonText,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: palette.accent,
      foregroundColor: palette.onAccent,
      shape: buttonShape,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: palette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: palette.accent, width: 2),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_checkboxRadius),
      ),
      side: BorderSide(color: palette.muted, width: 1.5),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.accent,
      linearTrackColor: palette.line,
      linearMinHeight: _progressHeight,
      borderRadius: BorderRadius.circular(_progressHeight),
    ),
    listTileTheme: ListTileThemeData(
      textColor: palette.ink,
      iconColor: palette.muted,
    ),
    dividerTheme: DividerThemeData(color: palette.line),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: palette.surface,
        foregroundColor: palette.ink,
        selectedBackgroundColor: palette.accent,
        selectedForegroundColor: palette.onAccent,
        side: BorderSide.none,
        minimumSize: const Size(0, _buttonMinHeight),
        textStyle: _buttonText,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.ink,
      contentTextStyle: TextStyle(
        color: palette.sheet,
        fontFamily: bodyFontFamily,
        fontWeight: FontWeight.w700,
      ),
      actionTextColor: palette.surface,
    ),
  );
}

ColorScheme _buildColorScheme(ForestPalette palette, Brightness brightness) {
  final seeded = ColorScheme.fromSeed(
    seedColor: palette.accent,
    brightness: brightness,
  );
  return seeded.copyWith(
    primary: palette.accent,
    onPrimary: palette.onAccent,
    secondaryContainer: palette.surface,
    onSecondaryContainer: palette.ink,
    surface: palette.sheet,
    onSurface: palette.ink,
    onSurfaceVariant: palette.muted,
    surfaceContainerLowest: palette.sheet,
    surfaceContainerLow: palette.sheet,
    surfaceContainer: palette.surface,
    surfaceContainerHigh: palette.surface,
    surfaceContainerHighest: palette.surface,
    outline: palette.line,
    outlineVariant: palette.line,
  );
}
