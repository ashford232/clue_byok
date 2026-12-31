import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:material_ui/material_ui.dart';

class AppColorScheme {
  final ColorScheme scheme;
  final Color? scaffoldBackground;
  final Color? appBarBackground;

  const AppColorScheme({
    required this.scheme,
    this.scaffoldBackground,
    this.appBarBackground,
  });

  /// Generates a color scheme using a custom primary color.
  static AppColorScheme generate({
    required Color primary,
    required Brightness brightness,
    Color? scaffoldBackground,
    Color? appBarBackground,
  }) {
    final isLight = brightness == Brightness.light;

    final scheme = ColorScheme(
      brightness: brightness,

      // Primary
      primary: primary,
      onPrimary: primary.onColor,

      // Secondary
      secondary: isLight ? const Color(0xFF595959) : const Color(0xFFBDBDBD),
      onSecondary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF000000),

      // Tertiary
      tertiary: isLight ? const Color(0xFF666666) : const Color(0xFFB0B0B0),
      onTertiary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF000000),

      // Error
      error: const Color(0xFFBA1A1A),
      onError: const Color(0xFFFFFFFF),

      // Surfaces
      surface: isLight ? const Color(0xFFFAFAFA) : const Color(0xFF0A0A0A),
      onSurface: isLight ? const Color(0xFF171717) : const Color(0xFFFAFAFA),

      surfaceDim: isLight ? const Color(0xFFF5F5F5) : const Color(0xFF050505),
      surfaceBright: isLight
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF262626),

      surfaceContainerLowest: isLight
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF050505),
      surfaceContainerLow: isLight
          ? const Color(0xFFF5F5F5)
          : const Color(0xFF121212),
      surfaceContainer: isLight
          ? const Color(0xFFF0F0F0)
          : const Color(0xFF1A1A1A),
      surfaceContainerHigh: isLight
          ? const Color(0xFFEAEAEA)
          : const Color(0xFF222222),
      surfaceContainerHighest: isLight
          ? const Color(0xFFE2E2E2)
          : const Color(0xFF2A2A2A),

      // Outlines
      outline: isLight ? const Color(0xFFD4D4D4) : const Color(0xFF525252),
      outlineVariant: isLight
          ? const Color(0xFFE5E5E5)
          : const Color(0xFF404040),

      // Inverse
      inverseSurface: isLight
          ? const Color(0xFF303030)
          : const Color(0xFFE5E5E5),
      onInverseSurface: isLight
          ? const Color(0xFFFAFAFA)
          : const Color(0xFF171717),
      inversePrimary: isLight
          ? const Color(0xFFBBA8E8)
          : const Color(0xFF7655B8),

      // Fixed
      primaryFixed: const Color(0xFFEADDFF),
      primaryFixedDim: const Color(0xFFD0BCFF),
      onPrimaryFixed: const Color(0xFF21005D),
      onPrimaryFixedVariant: const Color(0xFF4F378B),

      secondaryFixed: const Color(0xFFE4E4E4),
      secondaryFixedDim: const Color(0xFFC6C6C6),
      onSecondaryFixed: const Color(0xFF1B1B1B),
      onSecondaryFixedVariant: const Color(0xFF454545),

      tertiaryFixed: const Color(0xFFE4E4E4),
      tertiaryFixedDim: const Color(0xFFC6C6C6),
      onTertiaryFixed: const Color(0xFF1B1B1B),
      onTertiaryFixedVariant: const Color(0xFF454545),

      // Scrim
      scrim: const Color(0xFF000000),
      shadow: const Color(0xFF000000),
    );

    return AppColorScheme(
      scheme: scheme,
      scaffoldBackground:
          scaffoldBackground ??
          (isLight ? const Color(0xFFFAFAFA) : const Color(0xFF0A0A0A)),
      appBarBackground:
          appBarBackground ??
          (isLight ? const Color(0xFFFAFAFA) : const Color(0xFF0A0A0A)),
    );
  }

  AppColorScheme copyWith({
    ColorScheme? scheme,
    Color? scaffoldBackground,
    Color? appBarBackground,
  }) {
    return AppColorScheme(
      scheme: scheme ?? this.scheme,
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      appBarBackground: appBarBackground ?? this.appBarBackground,
    );
  }
}
