import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class TripsArchiveToggle extends StatelessWidget {
  const TripsArchiveToggle({
    super.key,
    required this.includeArchived,
    required this.onChanged,
  });

  final bool includeArchived;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSListItem(
      compact: true,
      leading: Icon(
        Icons.archive_outlined,
        size: tokens.spacing.l,
        color: tokens.colors.textSecondary,
      ),
      title: 'Показать архивные',
      trailing: Switch.adaptive(
        value: includeArchived,
        onChanged: onChanged,
        activeThumbColor: tokens.colors.accentA,
      ),
      onTap: () {
        onChanged(!includeArchived);
      },
    );
  }
}
