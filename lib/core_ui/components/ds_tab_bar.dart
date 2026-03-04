import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

class DSTabBar extends StatelessWidget {
  const DSTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  }) : assert(tabs.length == 2);

  final List<String> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        borderRadius: tokens.radii.m,
        border: Border.all(color: tokens.colors.borderSubtle),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: tokens.motion.base,
            curve: tokens.motion.emphasized,
            alignment: currentIndex == 0
                ? Alignment.bottomLeft
                : Alignment.bottomRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.l),
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: tokens.gradients.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: List<Widget>.generate(tabs.length, (index) {
              final selected = currentIndex == index;

              return Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: tokens.radii.m,
                    onTap: () => onTap(index),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: tokens.motion.base,
                        curve: tokens.motion.standard,
                        style: tokens.typography.button.copyWith(
                          color: selected
                              ? tokens.colors.textPrimary
                              : tokens.colors.textTertiary,
                        ),
                        child: Text(DSLocalizer.tr(context, tabs[index])),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
