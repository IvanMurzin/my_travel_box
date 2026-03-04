import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

class DSBottomNavItem {
  const DSBottomNavItem({
    required this.icon,
    required this.label,
    this.isEnabled = true,
  });

  final IconData icon;
  final String label;
  final bool isEnabled;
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
                final foregroundColor = selected && item.isEnabled
                    ? tokens.colors.navActive
                    : item.isEnabled
                    ? tokens.colors.navInactive
                    : tokens.colors.navInactive.withAlpha(130);
                final tileOpacity = item.isEnabled ? 1.0 : 0.52;

                return Expanded(
                  child: AnimatedOpacity(
                    duration: tokens.motion.fast,
                    curve: tokens.motion.standard,
                    opacity: tileOpacity,
                    child: Padding(
                      padding: EdgeInsets.all(tokens.spacing.xs),
                      child: ClipRRect(
                        borderRadius: tokens.radii.m,
                        child: Material(
                          color: selected && item.isEnabled
                              ? tokens.colors.accentMuted
                              : Colors.transparent,
                          child: InkWell(
                            onTap: item.isEnabled ? () => onTap(index) : null,
                            borderRadius: tokens.radii.m,
                            splashFactory: InkRipple.splashFactory,
                            splashColor: tokens.colors.accentA.withAlpha(48),
                            highlightColor: tokens.colors.accentA.withAlpha(24),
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
                                    scale: selected && item.isEnabled
                                        ? 1.04
                                        : 1,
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
                                      fontWeight: selected && item.isEnabled
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                    child: Text(
                                      DSLocalizer.tr(context, item.label),
                                    ),
                                  ),
                                ],
                              ),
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
