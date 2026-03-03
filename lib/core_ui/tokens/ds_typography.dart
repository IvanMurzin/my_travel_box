import 'package:flutter/material.dart';

import 'ds_colors.dart';

class DSTypography {
  const DSTypography({
    required this.display,
    required this.h1,
    required this.h2,
    required this.body,
    required this.bodyMuted,
    required this.caption,
    required this.button,
  });

  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle body;
  final TextStyle bodyMuted;
  final TextStyle caption;
  final TextStyle button;

  factory DSTypography.fromColors(DSColors colors) {
    return DSTypography(
      display: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: colors.textPrimary,
      ),
      h1: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      h2: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      body: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ),
      bodyMuted: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
      caption: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
      button: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
    );
  }
}
