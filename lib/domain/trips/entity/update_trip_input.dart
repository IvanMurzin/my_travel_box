import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_trip_input.freezed.dart';

@freezed
sealed class UpdateTripInput with _$UpdateTripInput {
  const factory UpdateTripInput({
    required String tripId,
    String? name,
    String? baseCurrencyCode,
    DateTime? startsAt,
    DateTime? endsAt,
    String? description,
    String? timezone,
  }) = _UpdateTripInput;
}
