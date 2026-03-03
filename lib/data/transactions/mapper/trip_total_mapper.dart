import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/data/transactions/dto/trip_total_dto.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';

abstract final class TripTotalMapper {
  static TripTotal toEntity(TripTotalDto dto) {
    return TripTotal(
      totalSpent: Decimal.parse(dto.totalSpent),
      currencyCode: dto.currencyCode,
    );
  }
}
