import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/data/meta/dto/currency_dto.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';

abstract final class CurrencyMapper {
  static CurrencyEntity toEntity(CurrencyDto dto) {
    return CurrencyEntity(
      code: dto.code,
      name: dto.name,
      usdRate: Decimal.parse(dto.usdRate),
      rank: dto.rank,
      updatedAt: DateTime.parse(dto.updatedAt),
    );
  }
}
