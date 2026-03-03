import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';

abstract interface class IProfileRepository {
  Future<Result<ProfileEntity>> me();

  Future<Result<ProfileEntity>> update({String? name});

  Future<Result<void>> deleteAccount();
}
