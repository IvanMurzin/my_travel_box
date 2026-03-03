import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

enum TxContextAction { edit, delete }

class TxContextSheet extends StatelessWidget {
  const TxContextSheet({super.key});

  static Future<TxContextAction?> show(BuildContext context) {
    return showModalBottomSheet<TxContextAction>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return const TxContextSheet();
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
            label: 'Редактировать',
            onPressed: () {
              Navigator.of(context).pop(TxContextAction.edit);
            },
          ),
          SizedBox(height: tokens.spacing.s),
          DSButton(
            label: 'Удалить',
            variant: DSButtonVariant.destructive,
            onPressed: () {
              Navigator.of(context).pop(TxContextAction.delete);
            },
          ),
        ],
      ),
    );
  }
}
