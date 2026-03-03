import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'analytics_category_item_entity.freezed.dart';

@freezed
sealed class AnalyticsCategoryItemEntity with _$AnalyticsCategoryItemEntity {
  const factory AnalyticsCategoryItemEntity({
    required int categoryId,
    required Decimal amount,
    required Decimal percent,
  }) = _AnalyticsCategoryItemEntity;
}
