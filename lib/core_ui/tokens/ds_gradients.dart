import 'package:flutter/material.dart';

class DSGradients {
  const DSGradients({
    required this.primary,
    required this.primaryReversed,
    required this.hero,
  });

  final LinearGradient primary;
  final LinearGradient primaryReversed;
  final LinearGradient hero;

  static const DSGradients dark = DSGradients(
    primary: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF4DA3FF), Color(0xFFB54DFF)],
    ),
    primaryReversed: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFB54DFF), Color(0xFF4DA3FF)],
    ),
    hero: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x1F4DA3FF), Color(0x00121C38)],
    ),
  );

  static const DSGradients light = DSGradients(
    primary: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF4DA3FF), Color(0xFFB54DFF)],
    ),
    primaryReversed: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFB54DFF), Color(0xFF4DA3FF)],
    ),
    hero: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x144DA3FF), Color(0x00FFFFFF)],
    ),
  );
}
