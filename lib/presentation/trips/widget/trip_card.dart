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
    final accentColor = tokens.colors.accentA;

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
            padding: EdgeInsets.all(tokens.spacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: tokens.spacing.x2l + tokens.spacing.m,
                      height: tokens.spacing.x2l + tokens.spacing.m,
                      decoration: BoxDecoration(
                        color: accentColor.withAlpha(32),
                        borderRadius: tokens.radii.m,
                        border: Border.all(color: accentColor.withAlpha(90)),
                      ),
                      child: Icon(
                        Icons.luggage_outlined,
                        size: tokens.spacing.xl,
                        color: accentColor,
                      ),
                    ),
                    SizedBox(width: tokens.spacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.name,
                            style: tokens.typography.h2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: tokens.spacing.xs),
                          Text(
                            DSLocalizer.tr(context, _subtitle(context)),
                            style: tokens.typography.caption,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: tokens.spacing.s),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        DSAmountText(
                          amount: trip.totalSpent,
                          currencyCode: trip.totalCurrencyCode,
                          style: tokens.typography.h2,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.s),
                Row(
                  children: [
                    _TripInfoBadge(
                      icon: Icons.group_outlined,
                      label: _membersLabel,
                      color: tokens.colors.info,
                    ),
                    SizedBox(width: tokens.spacing.s),
                    _TripInfoBadge(
                      icon: Icons.schedule_outlined,
                      label: trip.isArchived ? 'Архив' : 'Активно',
                      color: trip.isArchived
                          ? tokens.colors.navInactive
                          : tokens.colors.success,
                    ),
                    const Spacer(),
                    if (isActive)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.spacing.s,
                          vertical: tokens.spacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withAlpha(36),
                          borderRadius: tokens.radii.s,
                          border: Border.all(color: accentColor.withAlpha(100)),
                        ),
                        child: Text(
                          DSLocalizer.tr(context, 'Текущее'),
                          style: tokens.typography.caption.copyWith(
                            color: accentColor,
                          ),
                        ),
                      ),
                  ],
                ),
                if ((trip.description?.trim().isNotEmpty ?? false)) ...[
                  SizedBox(height: tokens.spacing.s),
                  Text(
                    trip.description!.trim(),
                    style: tokens.typography.bodyMuted,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _subtitle(BuildContext context) {
    if (trip.startsAt == null && trip.endsAt == null) {
      return 'Без дат';
    }

    final formatter = DateFormat('dd.MM.yyyy');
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

class _TripInfoBadge extends StatelessWidget {
  const _TripInfoBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.s,
        vertical: tokens.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: tokens.radii.s,
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: tokens.spacing.l, color: color),
          SizedBox(width: tokens.spacing.xs),
          Text(
            DSLocalizer.tr(context, label),
            style: tokens.typography.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
