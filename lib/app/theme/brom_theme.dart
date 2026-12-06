import 'package:material_ui/material_ui.dart';

/// Typographic styles beyond the default Material [TextTheme].
class BromTypography {
  const BromTypography._();

  static const String displayFont = 'Cinzel';
  static const String bodyFont = 'Inter';
  static const String narrativeFont = 'Alegreya';

  static TextStyle narrative(BuildContext context) {
    final base = Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
    return base.copyWith(fontFamily: narrativeFont, fontSize: 17, height: 1.55);
  }

  static TextStyle tabular(TextStyle base) {
    return base.copyWith(
      fontFamily: bodyFont,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

/// Light ("Pergaminho") and Dark ("Noite") Material 3 themes for Brom.
class BromTheme {
  const BromTheme._();

  // Light tokens (docs/ux/02-identidade-visual.md)
  static const Color _lightPrimary = Color(0xFFA4452C);
  static const Color _lightSecondary = Color(0xFF9C7A1E);
  static const Color _lightTertiary = Color(0xFF4F6B3A);
  static const Color _lightError = Color(0xFFB3261E);
  static const Color _lightSurface = Color(0xFFF6EFDF);
  static const Color _lightSurfaceContainer = Color(0xFFEDE3CC);
  static const Color _lightOnSurface = Color(0xFF2B2118);
  static const Color _lightOutline = Color(0xFF8A7A63);

  // Dark tokens (docs/ux/02-identidade-visual.md)
  static const Color _darkPrimary = Color(0xFFE07A5A);
  static const Color _darkSecondary = Color(0xFFD9B44A);
  static const Color _darkTertiary = Color(0xFF8DB07A);
  static const Color _darkError = Color(0xFFF2B8B5);
  static const Color _darkSurface = Color(0xFF1C1A1F);
  static const Color _darkSurfaceContainer = Color(0xFF26232A);
  static const Color _darkOnSurface = Color(0xFFECE3D3);
  static const Color _darkOutline = Color(0xFF6E6577);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: _lightPrimary,
      brightness: brightness,
    );

    final colorScheme = baseScheme.copyWith(
      primary: isLight ? _lightPrimary : _darkPrimary,
      secondary: isLight ? _lightSecondary : _darkSecondary,
      tertiary: isLight ? _lightTertiary : _darkTertiary,
      error: isLight ? _lightError : _darkError,
      surface: isLight ? _lightSurface : _darkSurface,
      surfaceContainer: isLight
          ? _lightSurfaceContainer
          : _darkSurfaceContainer,
      surfaceContainerLow: isLight
          ? _lightSurfaceContainer
          : _darkSurfaceContainer,
      onSurface: isLight ? _lightOnSurface : _darkOnSurface,
      outline: isLight ? _lightOutline : _darkOutline,
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: BromTypography.bodyFont,
    );

    final textTheme = baseTheme.textTheme.copyWith(
      displayLarge: baseTheme.textTheme.displayLarge?.copyWith(
        fontFamily: BromTypography.displayFont,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: baseTheme.textTheme.displayMedium?.copyWith(
        fontFamily: BromTypography.displayFont,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: baseTheme.textTheme.headlineLarge?.copyWith(
        fontFamily: BromTypography.displayFont,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: baseTheme.textTheme.headlineMedium?.copyWith(
        fontFamily: BromTypography.displayFont,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: baseTheme.textTheme.headlineSmall?.copyWith(
        fontFamily: BromTypography.displayFont,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: baseTheme.textTheme.titleLarge?.copyWith(
        fontFamily: BromTypography.displayFont,
        fontWeight: FontWeight.w700,
      ),
    );

    return baseTheme.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.35)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
    );
  }
}
