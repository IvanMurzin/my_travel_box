import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

enum TripContextAction { open, makeActive, archiveToggle, delete }

class TripContextSheet extends StatelessWidget {
  const TripContextSheet({
    super.key,
    required this.isArchived,
    required this.isActive,
  });

  final bool isArchived;
  final bool isActive;

  static Future<TripContextAction?> show(
    BuildContext context, {
    required bool isArchived,
    required bool isActive,
  }) {
    return showModalBottomSheet<TripContextAction>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return TripContextSheet(isArchived: isArchived, isActive: isActive);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: 'Действия',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DSButton(
            label: 'Открыть',
            onPressed: () {
              Navigator.of(context).pop(TripContextAction.open);
            },
          ),
          SizedBox(height: tokens.spacing.s),
          DSButton(
            label: 'Сделать активным',
            variant: DSButtonVariant.secondary,
            onPressed: isActive
                ? null
                : () {
                    Navigator.of(context).pop(TripContextAction.makeActive);
                  },
          ),
          SizedBox(height: tokens.spacing.s),
          DSButton(
            label: isArchived ? 'Разархивировать' : 'Архивировать',
            variant: DSButtonVariant.secondary,
            onPressed: () {
              Navigator.of(context).pop(TripContextAction.archiveToggle);
            },
          ),
          SizedBox(height: tokens.spacing.s),
          DSButton(
            label: 'Удалить',
            variant: DSButtonVariant.destructive,
            onPressed: () {
              Navigator.of(context).pop(TripContextAction.delete);
            },
          ),
        ],
      ),
    );
  }
}
