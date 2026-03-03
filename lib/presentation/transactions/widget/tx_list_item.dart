import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';

class TxListItem extends StatelessWidget {
  const TxListItem({
    super.key,
    required this.transaction,
    required this.categoryTitle,
    required this.authorTitle,
    this.onLongPress,
  });

  final TransactionEntity transaction;
  final String categoryTitle;
  final String authorTitle;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return GestureDetector(
      onLongPress: onLongPress,
      child: DSCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(transaction.title, style: tokens.typography.h2),
                ),
                SizedBox(width: tokens.spacing.m),
                Text(
                  '${transaction.amount.value} ${transaction.currencyCode}',
                  style: tokens.typography.button,
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.xs),
            Text(_subtitle(context), style: tokens.typography.caption),
            if (_description != null) ...[
              SizedBox(height: tokens.spacing.s),
              Text(_description!, style: tokens.typography.bodyMuted),
            ],
          ],
        ),
      ),
    );
  }

  String _subtitle(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat('dd MMM yyyy', locale);
    final date = formatter.format(transaction.occurredAt.toLocal());
    return '$date · $categoryTitle · $authorTitle';
  }

  String? get _description {
    final value = transaction.description?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}
