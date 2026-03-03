import 'package:flutter/material.dart';

import 'ds_colors.dart';
import 'ds_effects.dart';
import 'ds_gradients.dart';
import 'ds_motion.dart';
import 'ds_radii.dart';
import 'ds_spacing.dart';
import 'ds_typography.dart';

class DSTokens extends ThemeExtension<DSTokens> {
  const DSTokens({
    required this.colors,
    required this.gradients,
    required this.typography,
    required this.spacing,
    required this.radii,
    required this.effects,
    required this.motion,
  });

  final DSColors colors;
  final DSGradients gradients;
  final DSTypography typography;
  final DSSpacing spacing;
  final DSRadii radii;
  final DSEffects effects;
  final DSMotion motion;

  static final DSTokens dark = DSTokens(
    colors: DSColors.dark,
    gradients: DSGradients.dark,
    typography: DSTypography.fromColors(DSColors.dark),
    spacing: DSSpacing.base,
    radii: DSRadii.base,
    effects: DSEffects.dark,
    motion: DSMotion.baseTokens,
  );

  static final DSTokens light = DSTokens(
    colors: DSColors.light,
    gradients: DSGradients.light,
    typography: DSTypography.fromColors(DSColors.light),
    spacing: DSSpacing.base,
    radii: DSRadii.base,
    effects: DSEffects.light,
    motion: DSMotion.baseTokens,
  );

  static DSTokens of(BuildContext context) {
    return Theme.of(context).extension<DSTokens>() ?? DSTokens.dark;
  }

  @override
  DSTokens copyWith({
    DSColors? colors,
    DSGradients? gradients,
    DSTypography? typography,
    DSSpacing? spacing,
    DSRadii? radii,
    DSEffects? effects,
    DSMotion? motion,
  }) {
    return DSTokens(
      colors: colors ?? this.colors,
      gradients: gradients ?? this.gradients,
      typography: typography ?? this.typography,
      spacing: spacing ?? this.spacing,
      radii: radii ?? this.radii,
      effects: effects ?? this.effects,
      motion: motion ?? this.motion,
    );
  }

  @override
  DSTokens lerp(ThemeExtension<DSTokens>? other, double t) {
    if (other is! DSTokens) {
      return this;
    }
    if (t < 0.5) {
      return this;
    }
    return other;
  }
}
