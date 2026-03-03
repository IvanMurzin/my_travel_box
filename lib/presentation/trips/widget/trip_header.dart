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
          Text('Всего потрачено', style: tokens.typography.caption),
          SizedBox(height: tokens.spacing.xs),
          Text(
            '${trip.totalSpent.value} ${trip.totalCurrencyCode}',
            style: tokens.typography.h1,
          ),
          SizedBox(height: tokens.spacing.s),
          Text(_datesLabel, style: tokens.typography.bodyMuted),
        ],
      ),
    );
  }

  String get _datesLabel {
    if (trip.startsAt == null && trip.endsAt == null) {
      return 'Даты не заданы';
    }

    final formatter = DateFormat('dd MMM yyyy');
    final start = trip.startsAt == null
        ? '...'
        : formatter.format(trip.startsAt!);
    final end = trip.endsAt == null ? '...' : formatter.format(trip.endsAt!);
    return '$start - $end';
  }
}
