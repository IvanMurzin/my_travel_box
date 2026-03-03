import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'trip_total.freezed.dart';

@freezed
sealed class TripTotal with _$TripTotal {
  const factory TripTotal({
    required Decimal totalSpent,
    required String currencyCode,
  }) = _TripTotal;
}
