import 'package:flutter/material.dart';

class DSColors {
  const DSColors({
    required this.bgBase,
    required this.bgElevated,
    required this.surface,
    required this.surfaceAlt,
    required this.borderSubtle,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnAccent,
    required this.accentA,
    required this.accentB,
    required this.accentMuted,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.navActive,
    required this.navInactive,
  });

  final Color bgBase;
  final Color bgElevated;
  final Color surface;
  final Color surfaceAlt;
  final Color borderSubtle;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnAccent;
  final Color accentA;
  final Color accentB;
  final Color accentMuted;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color navActive;
  final Color navInactive;

  static const DSColors dark = DSColors(
    bgBase: Color(0xFF070B14),
    bgElevated: Color(0xFF0B1020),
    surface: Color(0xFF0F1730),
    surfaceAlt: Color(0xFF121C38),
    borderSubtle: Color(0x1AFFFFFF),
    divider: Color(0x14FFFFFF),
    textPrimary: Color(0xFFEAF0FF),
    textSecondary: Color(0xFFB9C4E2),
    textTertiary: Color(0xFF7E8AB0),
    textOnAccent: Color(0xFF0A0E1A),
    accentA: Color(0xFF4DA3FF),
    accentB: Color(0xFFB54DFF),
    accentMuted: Color(0x1F4DA3FF),
    success: Color(0xFF3DDB8B),
    warning: Color(0xFFFFB020),
    error: Color(0xFFFF4D6D),
    info: Color(0xFF3DA7FF),
    navActive: Color(0xFFEAF0FF),
    navInactive: Color(0xFF7E8AB0),
  );

  static const DSColors light = DSColors(
    bgBase: Color(0xFFF5F8FF),
    bgElevated: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF0F4FF),
    borderSubtle: Color(0x1A0C1B40),
    divider: Color(0x140C1B40),
    textPrimary: Color(0xFF091127),
    textSecondary: Color(0xFF3B4C73),
    textTertiary: Color(0xFF64739A),
    textOnAccent: Color(0xFFFFFFFF),
    accentA: Color(0xFF4DA3FF),
    accentB: Color(0xFFB54DFF),
    accentMuted: Color(0x1F4DA3FF),
    success: Color(0xFF20965A),
    warning: Color(0xFFB26D00),
    error: Color(0xFFC72F4B),
    info: Color(0xFF186FCB),
    navActive: Color(0xFF091127),
    navInactive: Color(0xFF64739A),
  );
}
