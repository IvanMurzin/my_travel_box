import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class ProfileOptionItem {
  const ProfileOptionItem({
    required this.label,
    required this.value,
    this.subtitle,
    this.leadingIcon,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData? leadingIcon;
}

class ProfileOptionSheet extends StatelessWidget {
  const ProfileOptionSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selectedValue,
  });

  final String title;
  final List<ProfileOptionItem> options;
  final String selectedValue;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required List<ProfileOptionItem> options,
    required String selectedValue,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return ProfileOptionSheet(
          title: title,
          options: options,
          selectedValue: selectedValue,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < options.length; index++) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: tokens.radii.m,
                onTap: () {
                  Navigator.of(context).pop(options[index].value);
                },
                child: AnimatedContainer(
                  duration: tokens.motion.fast,
                  curve: tokens.motion.standard,
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.l,
                    vertical: tokens.spacing.l,
                  ),
                  decoration: BoxDecoration(
                    color: options[index].value == selectedValue
                        ? tokens.colors.accentMuted
                        : tokens.colors.surface,
                    borderRadius: tokens.radii.m,
                    border: Border.all(
                      color: options[index].value == selectedValue
                          ? tokens.colors.accentA.withAlpha(120)
                          : tokens.colors.borderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (options[index].leadingIcon != null) ...[
                        Container(
                          width: tokens.spacing.x3l,
                          height: tokens.spacing.x3l,
                          decoration: BoxDecoration(
                            color: tokens.colors.surfaceAlt,
                            borderRadius: tokens.radii.s,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            options[index].leadingIcon,
                            size: tokens.spacing.l + tokens.spacing.s,
                            color: tokens.colors.textSecondary,
                          ),
                        ),
                        SizedBox(width: tokens.spacing.m),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DSLocalizer.tr(context, options[index].label),
                              style: tokens.typography.h2,
                            ),
                            if (options[index].subtitle != null) ...[
                              SizedBox(height: tokens.spacing.xs),
                              Text(
                                DSLocalizer.tr(
                                  context,
                                  options[index].subtitle!,
                                ),
                                style: tokens.typography.caption,
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: tokens.spacing.s),
                      if (options[index].value == selectedValue)
                        Icon(
                          Icons.check_circle_rounded,
                          size: tokens.spacing.l,
                          color: tokens.colors.accentA,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (index < options.length - 1) SizedBox(height: tokens.spacing.m),
          ],
        ],
      ),
    );
  }
}
