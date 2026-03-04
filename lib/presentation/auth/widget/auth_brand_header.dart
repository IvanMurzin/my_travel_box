import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Column(
      children: [
        Container(
          width: tokens.spacing.x3l * 2,
          height: tokens.spacing.x3l * 2,
          decoration: BoxDecoration(
            color: tokens.colors.accentMuted,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.wallet_travel_outlined,
            size: tokens.spacing.x2l,
            color: tokens.colors.accentA,
          ),
        ),
        SizedBox(height: tokens.spacing.m),
        Text(
          DSLocalizer.tr(context, 'Travel Spend'),
          style: tokens.typography.h1,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.spacing.xs),
        Text(
          DSLocalizer.tr(context, 'Учет расходов в путешествиях'),
          style: tokens.typography.bodyMuted,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
