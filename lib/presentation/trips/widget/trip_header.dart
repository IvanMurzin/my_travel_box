import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';

class TripHeader extends StatelessWidget {
  const TripHeader({super.key, required this.trip});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSCard(
      variant: DSCardVariant.highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DSLocalizer.tr(context, 'Потрачено'),
            style: tokens.typography.caption,
          ),
          SizedBox(height: tokens.spacing.xs),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: DSMoneys.format(trip.totalSpent)),
                TextSpan(
                  text: ' ${trip.totalCurrencyCode}',
                  style: tokens.typography.display.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ],
            ),
            style: tokens.typography.display,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: tokens.spacing.s),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: tokens.spacing.l,
                color: tokens.colors.textSecondary,
              ),
              SizedBox(width: tokens.spacing.xs),
              Expanded(
                child: Text(
                  DSLocalizer.tr(context, _datesLabel()),
                  style: tokens.typography.bodyMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _datesLabel() {
    if (trip.startsAt == null && trip.endsAt == null) {
      return 'Даты не заданы';
    }

    final formatter = DateFormat('dd.MM.yyyy');
    final start = trip.startsAt == null
        ? '...'
        : formatter.format(trip.startsAt!);
    final end = trip.endsAt == null ? '...' : formatter.format(trip.endsAt!);
    return '$start - $end';
  }
}
