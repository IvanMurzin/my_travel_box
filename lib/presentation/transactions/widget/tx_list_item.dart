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
    required this.convertedAmountLabel,
    this.onLongPress,
  });

  final TransactionEntity transaction;
  final String categoryTitle;
  final String authorTitle;
  final String? convertedAmountLabel;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final badgeColor = DSCategoryColorResolver.resolve(
      context,
      transaction.categoryId,
    );

    return GestureDetector(
      onLongPress: onLongPress,
      child: DSCard(
        contentPadding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            color: badgeColor.withAlpha(14),
            borderRadius: tokens.radii.m,
          ),
          padding: EdgeInsets.all(tokens.spacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.title,
                          style: tokens.typography.h2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: tokens.spacing.xs),
                        _CategoryBadge(
                          text: categoryTitle,
                          color: badgeColor,
                          icon: DSCategoryIconResolver.resolve(
                            transaction.categoryId,
                          ),
                        ),
                        if (_description != null) ...[
                          SizedBox(height: tokens.spacing.xs),
                          Text(
                            _description!,
                            style: tokens.typography.bodyMuted,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: tokens.spacing.m),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DSMoneys.format(
                          transaction.amount,
                          currencyCode: transaction.currencyCode,
                        ),
                        style: tokens.typography.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (convertedAmountLabel != null) ...[
                        SizedBox(height: tokens.spacing.xs),
                        Text(
                          convertedAmountLabel!,
                          style: tokens.typography.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              SizedBox(height: tokens.spacing.s),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dateLabel(context),
                      style: tokens.typography.caption,
                    ),
                  ),
                  _AuthorBadge(text: authorTitle),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dateLabel(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat('dd.MM.yyyy, HH:mm', locale);
    return formatter.format(transaction.occurredAt.toLocal());
  }

  String? get _description {
    final value = transaction.description?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({
    required this.text,
    required this.color,
    required this.icon,
  });

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.s,
        vertical: tokens.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: tokens.radii.s,
        border: Border.all(color: color.withAlpha(72)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: tokens.spacing.l, color: color),
          SizedBox(width: tokens.spacing.xs),
          Text(
            DSLocalizer.tr(context, text),
            style: tokens.typography.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _AuthorBadge extends StatelessWidget {
  const _AuthorBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.s,
        vertical: tokens.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceAlt,
        borderRadius: tokens.radii.s,
        border: Border.all(color: tokens.colors.borderSubtle),
      ),
      child: Text(
        DSLocalizer.tr(context, text),
        style: tokens.typography.caption,
      ),
    );
  }
}
