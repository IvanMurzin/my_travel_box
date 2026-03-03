import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'trip_entity.freezed.dart';

@freezed
sealed class TripEntity with _$TripEntity {
  const factory TripEntity({
    required String id,
    required String name,
    required String baseCurrencyCode,
    required DateTime? startsAt,
    required DateTime? endsAt,
    required String? description,
    required String timezone,
    required String inviteCode,
    required String createdBy,
    required bool isArchived,
    required Decimal totalSpent,
    required String totalCurrencyCode,
    required int membersCount,
    required DateTime updatedAt,
  }) = _TripEntity;
}
