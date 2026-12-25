import 'package:material_ui/material_ui.dart';

/// Distances in steps of 8 pixels.
class Spacing {
  static const small = 8.0;
  static const medium = 16.0;
  static const large = 24.0;
}

const cornerRadius = 16.0;
const iconSize = 24.0;
const resultCardHeight = 200.0;

const motionTime = Duration(milliseconds: 250);

/// On narrower screens, or with larger text, the price moves under the name.
const narrowScreenWidth = 300.0;

/// About the width of a large iPhone.
const maxScreenWidth = 430.0;

// Green (primary) is only for the result and the selected appliance.
// Every text colour has a contrast of at least 4.5:1 on its background.
const _lightColors = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF1B6E3C),
  onPrimary: Color(0xFFFFFFFF),
  secondary: Color(0xFF1C1C1C),
  onSecondary: Color(0xFFFAFAFA),
  error: Color(0xFF1C1C1C),
  onError: Color(0xFFFAFAFA),
  surface: Color(0xFFFAFAFA),
  onSurface: Color(0xFF1C1C1C),
  onSurfaceVariant: Color(0xFF5F5F5F),
  surfaceContainerHighest: Color(0xFFE6E6E6),
);

const _darkColors = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF7BD79A),
  onPrimary: Color(0xFF0B2A16),
  secondary: Color(0xFFEDEDED),
  onSecondary: Color(0xFF121212),
  error: Color(0xFFEDEDED),
  onError: Color(0xFF121212),
  surface: Color(0xFF121212),
  onSurface: Color(0xFFEDEDED),
  onSurfaceVariant: Color(0xFFABABAB),
  surfaceContainerHighest: Color(0xFF2A2A2A),
);

// Every digit gets the same width, so numbers don't jump when they change.
const _tabular = [FontFeature.tabularFigures()];

const _textTheme = TextTheme(
  displayLarge: TextStyle(
    fontSize: 72,
    height: 1.1,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  ),
  titleLarge: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  ),
  titleMedium: TextStyle(
    fontSize: 17,
    height: 1.4,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  ),
  bodyLarge: TextStyle(
    fontSize: 17,
    height: 1.4,
    letterSpacing: 0,
    fontFeatures: _tabular,
  ),
  bodyMedium: TextStyle(
    fontSize: 15,
    height: 1.4,
    letterSpacing: 0,
    fontFeatures: _tabular,
  ),
  bodySmall: TextStyle(fontSize: 13, height: 1.4, letterSpacing: 0),
);

final lightTheme = _buildTheme(_lightColors);
final darkTheme = _buildTheme(_darkColors);

ThemeData _buildTheme(ColorScheme colors) {
  return ThemeData(
    colorScheme: colors,
    textTheme: _textTheme,
    // No ripple on tap, so only the two planned animations move.
    splashFactory: NoSplash.splashFactory,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.onSurface,
        foregroundColor: colors.surface,
      ),
    ),
  );
}
