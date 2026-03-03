import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.isActive,
    required this.onTap,
    this.onLongPress,
  });

  final TripEntity trip;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return GestureDetector(
      onLongPress: onLongPress,
      child: DSCard(
        variant: isActive ? DSCardVariant.highlight : DSCardVariant.standard,
        child: DSListItem(
          title: trip.name,
          subtitle: _subtitle,
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${trip.totalSpent.value} ${trip.totalCurrencyCode}',
                style: tokens.typography.button,
              ),
              if (isActive)
                Text(
                  'Активное',
                  style: tokens.typography.caption.copyWith(
                    color: tokens.colors.accentA,
                  ),
                ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  String get _subtitle {
    if (trip.startsAt == null && trip.endsAt == null) {
      return 'Без дат';
    }

    final formatter = DateFormat('dd MMM yyyy');
    final start = trip.startsAt == null
        ? '...'
        : formatter.format(trip.startsAt!);
    final end = trip.endsAt == null ? '...' : formatter.format(trip.endsAt!);
    return '$start - $end';
  }
}
