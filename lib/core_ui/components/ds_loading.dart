import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

enum DSLoadingType { spinner, skeleton }

class DSLoading extends StatelessWidget {
  const DSLoading({
    super.key,
    this.type = DSLoadingType.spinner,
    this.size = 20,
    this.width,
    this.height,
    this.color,
  });

  final DSLoadingType type;
  final double size;
  final double? width;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    if (type == DSLoadingType.skeleton) {
      return Container(
        width: width ?? size * 3,
        height: height ?? size,
        decoration: BoxDecoration(
          color: tokens.colors.surfaceAlt,
          borderRadius: tokens.radii.s,
          border: Border.all(color: tokens.colors.borderSubtle),
        ),
      );
    }

    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? tokens.colors.textPrimary,
        ),
      ),
    );
  }
}
