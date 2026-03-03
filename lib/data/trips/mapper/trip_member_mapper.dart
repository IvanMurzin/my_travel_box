import 'package:my_travel_box/data/trips/dto/trip_member_dto.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';

abstract final class TripMemberMapper {
  static TripMemberEntity toEntity(TripMemberDto dto) {
    return TripMemberEntity(
      userId: dto.userId,
      name: dto.name,
      isCreator: dto.isCreator,
    );
  }
}
