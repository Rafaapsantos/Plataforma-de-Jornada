import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';

abstract final class DsTheme {
  static ThemeData build(Brightness brightness) {
    final colors = brightness == Brightness.light
        ? DsColors.light
        : DsColors.dark;
    final textTheme = DsType.textTheme.apply(
      bodyColor: colors.text,
      displayColor: colors.text,
    );

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(DsRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: colors.primary,
            brightness: brightness,
          ).copyWith(
            primary: colors.primary,
            onPrimary: colors.onPrimary,
            surface: colors.surface,
            onSurface: colors.text,
            error: colors.danger,
            outline: colors.border,
            secondaryContainer: colors.primarySoft,
            onSecondaryContainer: colors.onPrimarySoft,
          ),
      textTheme: textTheme,
      extensions: [colors],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.lg,
          vertical: DsSpacing.lg,
        ),
        enabledBorder: border(colors.border),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.danger, 2),
        focusedErrorBorder: border(colors.danger, 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primarySoft,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primarySoft,
      ),
    );
  }
}
