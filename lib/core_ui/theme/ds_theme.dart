import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

class DSTheme {
  static final ThemeData darkTheme = _buildTheme(
    brightness: Brightness.dark,
    tokens: DSTokens.dark,
  );

  static final ThemeData lightTheme = _buildTheme(
    brightness: Brightness.light,
    tokens: DSTokens.light,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required DSTokens tokens,
  }) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: tokens.colors.accentA,
          brightness: brightness,
        ).copyWith(
          primary: tokens.colors.accentA,
          onPrimary: tokens.colors.textOnAccent,
          secondary: tokens.colors.accentB,
          onSecondary: tokens.colors.textOnAccent,
          surface: tokens.colors.surface,
          onSurface: tokens.colors.textPrimary,
          error: tokens.colors.error,
          onError: tokens.colors.textOnAccent,
          outlineVariant: tokens.colors.borderSubtle,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.colors.bgBase,
      textTheme: TextTheme(
        displayLarge: tokens.typography.display,
        headlineLarge: tokens.typography.h1,
        headlineMedium: tokens.typography.h2,
        bodyLarge: tokens.typography.body,
        bodyMedium: tokens.typography.bodyMuted,
        bodySmall: tokens.typography.caption,
        labelLarge: tokens.typography.button,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.colors.bgBase,
        foregroundColor: tokens.colors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: tokens.colors.divider,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.colors.surface,
        hintStyle: tokens.typography.body.copyWith(
          color: tokens.colors.textTertiary,
        ),
        border: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.accentMuted, width: 1.2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.colors.surfaceAlt,
        contentTextStyle: tokens.typography.body,
        shape: RoundedRectangleBorder(
          borderRadius: tokens.radii.m,
          side: BorderSide(color: tokens.colors.borderSubtle),
        ),
      ),
      extensions: [tokens],
    );
  }
}
