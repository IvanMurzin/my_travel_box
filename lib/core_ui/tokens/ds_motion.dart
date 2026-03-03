import 'package:flutter/animation.dart';

class DSMotion {
  const DSMotion({
    required this.fast,
    required this.base,
    required this.slow,
    required this.standard,
    required this.emphasized,
  });

  final Duration fast;
  final Duration base;
  final Duration slow;
  final Curve standard;
  final Curve emphasized;

  static const DSMotion baseTokens = DSMotion(
    fast: Duration(milliseconds: 120),
    base: Duration(milliseconds: 180),
    slow: Duration(milliseconds: 240),
    standard: Curves.easeOutCubic,
    emphasized: Curves.easeOutQuart,
  );
}
