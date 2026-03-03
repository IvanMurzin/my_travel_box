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

    return Row(
      children: [
        Text('Показать архивные', style: tokens.typography.caption),
        SizedBox(width: tokens.spacing.s),
        DSChip(
          label: includeArchived ? 'Включено' : 'Выключено',
          selected: includeArchived,
          onTap: () {
            onChanged(!includeArchived);
          },
        ),
      ],
    );
  }
}
