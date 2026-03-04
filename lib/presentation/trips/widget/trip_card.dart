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

    return DSCard(
      variant: isActive ? DSCardVariant.highlight : DSCardVariant.standard,
      contentPadding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: tokens.radii.m,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.l,
              tokens.spacing.m,
              tokens.spacing.l,
              tokens.spacing.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(trip.name, style: tokens.typography.h2),
                    ),
                    if (isActive)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.spacing.s,
                          vertical: tokens.spacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.colors.accentMuted,
                          borderRadius: tokens.radii.s,
                          border: Border.all(color: tokens.colors.borderSubtle),
                        ),
                        child: Text(
                          'Активное',
                          style: tokens.typography.caption.copyWith(
                            color: tokens.colors.accentA,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: tokens.spacing.s),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: tokens.spacing.m,
                      color: tokens.colors.textSecondary,
                    ),
                    SizedBox(width: tokens.spacing.xs),
                    Expanded(
                      child: Text(
                        _subtitle,
                        style: tokens.typography.bodyMuted,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.s),
                Row(
                  children: [
                    Icon(
                      Icons.group_outlined,
                      size: tokens.spacing.m,
                      color: tokens.colors.textSecondary,
                    ),
                    SizedBox(width: tokens.spacing.xs),
                    Text(_membersLabel, style: tokens.typography.caption),
                    const Spacer(),
                    Text(
                      '${trip.totalSpent.value} ${trip.totalCurrencyCode}',
                      style: tokens.typography.button,
                    ),
                  ],
                ),
              ],
            ),
          ),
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

  String get _membersLabel {
    final count = trip.membersCount;
    if (count == 1) {
      return '1 участник';
    }

    return '$count участников';
  }
}
