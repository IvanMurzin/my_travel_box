import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/data/analytics/dto/analytics_item_dto.dart';

part 'analytics_summary_dto.freezed.dart';

@freezed
sealed class AnalyticsSummaryDto with _$AnalyticsSummaryDto {
  const AnalyticsSummaryDto._();

  const factory AnalyticsSummaryDto({
    required String tripId,
    required String currencyCode,
    required DateTime? from,
    required DateTime? to,
    required String totalSpent,
    required List<AnalyticsItemDto> items,
  }) = _AnalyticsSummaryDto;

  factory AnalyticsSummaryDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('Invalid items payload');
    }

    return AnalyticsSummaryDto(
      tripId: json['trip_id']?.toString() ?? '',
      currencyCode: json['currency_code']?.toString() ?? '',
      from: _parseDateTime(json['from']),
      to: _parseDateTime(json['to']),
      totalSpent: json['total_spent']?.toString() ?? '0',
      items: rawItems
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid analytics item');
            }
            return AnalyticsItemDto.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            );
          })
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trip_id': tripId,
      'currency_code': currencyCode,
      'from': from?.toIso8601String(),
      'to': to?.toIso8601String(),
      'total_spent': totalSpent,
      'items': items.map((item) => item.toJson()).toList(growable: false),
    };
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value);
    }
    throw const FormatException('Invalid datetime value');
  }
}
