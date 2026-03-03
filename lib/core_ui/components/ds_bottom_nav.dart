import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

class DSBottomNavItem {
  const DSBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class DSBottomNav extends StatelessWidget {
  const DSBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<DSBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spacing.l,
          0,
          tokens.spacing.l,
          tokens.spacing.m,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.bgElevated,
            borderRadius: tokens.radii.l,
            border: Border.all(color: tokens.colors.borderSubtle),
          ),
          child: SizedBox(
            height: 68,
            child: Row(
              children: List<Widget>.generate(items.length, (index) {
                final item = items[index];
                final selected = index == currentIndex;
                final foregroundColor = selected
                    ? tokens.colors.navActive
                    : tokens.colors.navInactive;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(tokens.spacing.xs),
                    child: ClipRRect(
                      borderRadius: tokens.radii.m,
                      child: Material(
                        color: selected
                            ? tokens.colors.accentMuted
                            : Colors.transparent,
                        child: InkWell(
                          onTap: () => onTap(index),
                          borderRadius: tokens.radii.m,
                          splashFactory: InkRipple.splashFactory,
                          splashColor: const Color(0x304DA3FF),
                          highlightColor: const Color(0x144DA3FF),
                          child: AnimatedContainer(
                            duration: tokens.motion.fast,
                            curve: tokens.motion.standard,
                            padding: EdgeInsets.symmetric(
                              horizontal: tokens.spacing.s,
                              vertical: tokens.spacing.s,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedScale(
                                  duration: tokens.motion.fast,
                                  curve: tokens.motion.emphasized,
                                  scale: selected ? 1.04 : 1,
                                  child: Icon(
                                    item.icon,
                                    size: 22,
                                    color: foregroundColor,
                                  ),
                                ),
                                SizedBox(height: tokens.spacing.xs),
                                AnimatedDefaultTextStyle(
                                  duration: tokens.motion.fast,
                                  curve: tokens.motion.standard,
                                  style: tokens.typography.caption.copyWith(
                                    color: foregroundColor,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                  child: Text(item.label),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
