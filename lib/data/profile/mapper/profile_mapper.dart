import 'package:my_travel_box/data/profile/dto/profile_dto.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';

abstract final class ProfileMapper {
  static ProfileEntity toEntity(ProfileDto dto) {
    return ProfileEntity(
      id: dto.id,
      name: dto.name,
      email: dto.email,
      activeTripId: dto.activeTripId,
      isDeleted: dto.isDeleted,
    );
  }
}
