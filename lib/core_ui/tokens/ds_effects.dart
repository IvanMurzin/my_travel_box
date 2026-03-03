import 'package:flutter/material.dart';

class DSEffects {
  const DSEffects({required this.primaryGlow, required this.chipGlow});

  final List<BoxShadow> primaryGlow;
  final List<BoxShadow> chipGlow;

  static const DSEffects dark = DSEffects(
    primaryGlow: [
      BoxShadow(color: Color(0x304DA3FF), blurRadius: 20, spreadRadius: 0),
      BoxShadow(color: Color(0x30B54DFF), blurRadius: 16, spreadRadius: 0),
    ],
    chipGlow: [
      BoxShadow(color: Color(0x284DA3FF), blurRadius: 16, spreadRadius: 0),
    ],
  );

  static const DSEffects light = DSEffects(
    primaryGlow: [
      BoxShadow(color: Color(0x1F4DA3FF), blurRadius: 16, spreadRadius: 0),
      BoxShadow(color: Color(0x1FB54DFF), blurRadius: 14, spreadRadius: 0),
    ],
    chipGlow: [
      BoxShadow(color: Color(0x184DA3FF), blurRadius: 14, spreadRadius: 0),
    ],
  );
}
