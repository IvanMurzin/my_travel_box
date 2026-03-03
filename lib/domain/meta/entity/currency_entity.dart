import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'currency_entity.freezed.dart';

@freezed
sealed class CurrencyEntity with _$CurrencyEntity {
  const factory CurrencyEntity({
    required String code,
    required String name,
    required Decimal usdRate,
    required int rank,
    required DateTime updatedAt,
  }) = _CurrencyEntity;
}
