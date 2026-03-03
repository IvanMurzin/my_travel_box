import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_total_dto.freezed.dart';

@freezed
sealed class TripTotalDto with _$TripTotalDto {
  const TripTotalDto._();

  const factory TripTotalDto({
    required String totalSpent,
    required String currencyCode,
  }) = _TripTotalDto;

  factory TripTotalDto.fromJson(Map<String, dynamic> json) {
    return TripTotalDto(
      totalSpent: json['total_spent']?.toString() ?? '0',
      currencyCode:
          json['currency_code']?.toString() ??
          json['currencyCode']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'total_spent': totalSpent, 'currency_code': currencyCode};
  }
}
