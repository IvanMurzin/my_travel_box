import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_trip_input.freezed.dart';

@freezed
sealed class CreateTripInput with _$CreateTripInput {
  const factory CreateTripInput({
    required String name,
    required String baseCurrencyCode,
    required DateTime? startsAt,
    required DateTime? endsAt,
    required String? description,
    required String timezone,
  }) = _CreateTripInput;
}
