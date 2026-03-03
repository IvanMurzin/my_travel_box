import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/data/trips/dto/trip_dto.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';

abstract final class TripMapper {
  static TripEntity toEntity(TripDto dto) {
    return TripEntity(
      id: dto.id,
      name: dto.name,
      baseCurrencyCode: dto.baseCurrencyCode,
      startsAt: dto.startsAt,
      endsAt: dto.endsAt,
      description: dto.description,
      timezone: dto.timezone,
      inviteCode: dto.inviteCode,
      createdBy: dto.createdBy,
      isArchived: dto.isArchived,
      totalSpent: Decimal.parse(dto.totalSpent),
      totalCurrencyCode: dto.totalCurrencyCode,
      membersCount: dto.membersCount,
      updatedAt: dto.updatedAt,
    );
  }
}
