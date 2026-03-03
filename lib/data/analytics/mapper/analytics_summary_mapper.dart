import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/data/analytics/dto/analytics_item_dto.dart';
import 'package:my_travel_box/data/analytics/dto/analytics_summary_dto.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_category_item_entity.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';

abstract final class AnalyticsSummaryMapper {
  static AnalyticsSummaryEntity toEntity(AnalyticsSummaryDto dto) {
    return AnalyticsSummaryEntity(
      tripId: dto.tripId,
      currencyCode: dto.currencyCode,
      from: dto.from,
      to: dto.to,
      totalSpent: Decimal.parse(dto.totalSpent),
      items: dto.items.map(toItemEntity).toList(growable: false),
    );
  }

  static AnalyticsCategoryItemEntity toItemEntity(AnalyticsItemDto dto) {
    return AnalyticsCategoryItemEntity(
      categoryId: dto.categoryId,
      amount: Decimal.parse(dto.amount),
      percent: Decimal.parse(dto.percent),
    );
  }
}
