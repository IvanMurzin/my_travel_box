import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class ProfileOptionItem {
  const ProfileOptionItem({
    required this.label,
    required this.value,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;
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

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            DSCard(
              child: DSListItem(
                title: option.label,
                subtitle: option.subtitle,
                trailing: option.value == selectedValue
                    ? Icon(Icons.check, color: tokens.colors.accentA)
                    : null,
                onTap: () {
                  Navigator.of(context).pop(option.value);
                },
              ),
            ),
        ],
      ),
    );
  }
}
