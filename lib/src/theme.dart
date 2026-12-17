import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'config.dart';

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.surface,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
  );

  final body = GoogleFonts.spaceGroteskTextTheme(
    base.textTheme,
  ).apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary);
  final display = GoogleFonts.orbitronTextTheme(base.textTheme);

  return base.copyWith(
    textTheme: body.copyWith(
      headlineLarge: display.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
        color: AppColors.textPrimary,
      ),
      headlineSmall: body.headlineSmall?.copyWith(
        color: AppColors.textMuted,
        letterSpacing: 1,
      ),
      titleLarge: display.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 3,
        color: AppColors.textPrimary,
      ),
    ),
  );
}
