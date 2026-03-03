import 'package:freezed_annotation/freezed_annotation.dart';

part 'analytics_item_dto.freezed.dart';

@freezed
sealed class AnalyticsItemDto with _$AnalyticsItemDto {
  const AnalyticsItemDto._();

  const factory AnalyticsItemDto({
    required int categoryId,
    required String amount,
    required String percent,
  }) = _AnalyticsItemDto;

  factory AnalyticsItemDto.fromJson(Map<String, dynamic> json) {
    return AnalyticsItemDto(
      categoryId: _parseInt(json['category_id']),
      amount: json['amount']?.toString() ?? '0',
      percent: json['percent']?.toString() ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {'category_id': categoryId, 'amount': amount, 'percent': percent};
  }

  static int _parseInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw const FormatException('Invalid integer value');
  }
}
