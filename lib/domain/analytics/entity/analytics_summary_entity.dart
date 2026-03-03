import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_category_item_entity.dart';

part 'analytics_summary_entity.freezed.dart';

@freezed
sealed class AnalyticsSummaryEntity with _$AnalyticsSummaryEntity {
  const factory AnalyticsSummaryEntity({
    required String tripId,
    required String currencyCode,
    required DateTime? from,
    required DateTime? to,
    required Decimal totalSpent,
    required List<AnalyticsCategoryItemEntity> items,
  }) = _AnalyticsSummaryEntity;
}
