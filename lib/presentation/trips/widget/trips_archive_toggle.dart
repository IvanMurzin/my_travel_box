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

    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: tokens.spacing.s,
        children: [
          DSChip(
            label: 'Активные',
            selected: !includeArchived,
            onTap: () {
              onChanged(false);
            },
          ),
          DSChip(
            label: 'Архив',
            selected: includeArchived,
            onTap: () {
              onChanged(true);
            },
          ),
        ],
      ),
    );
  }
}
