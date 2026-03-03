import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/api/supabase_functions.dart';
import 'package:my_travel_box/core/api/supabase_service.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/data/profile/dto/profile_dto.dart';
import 'package:my_travel_box/data/profile/mapper/profile_mapper.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';

@LazySingleton(as: IProfileRepository)
class ProfileRepository implements IProfileRepository {
  ProfileRepository(this._supabaseService);

  final SupabaseService _supabaseService;

  @override
  Future<Result<ProfileEntity>> me() {
    return _supabaseService.call<ProfileEntity>(
      functionName: SupabaseFunctions.me,
      body: const {},
      dataMapper: _mapProfile,
    );
  }

  @override
  Future<Result<ProfileEntity>> update({String? name}) {
    return _supabaseService.call<ProfileEntity>(
      functionName: SupabaseFunctions.profileUpdate,
      body: {if (name != null) 'name': name},
      dataMapper: _mapProfile,
    );
  }

  @override
  Future<Result<void>> deleteAccount() async {
    final result = await _supabaseService.call<Map<String, dynamic>>(
      functionName: SupabaseFunctions.accountDelete,
      body: const {},
      dataMapper: (data) {
        if (data is! Map<String, dynamic>) {
          throw StateError('Invalid account_delete response data');
        }

        final ok = data['ok'];
        if (ok != true) {
          throw StateError('Invalid account_delete response payload');
        }

        return data;
      },
    );

    return result.when(
      success: (_) => const Success<void>(null),
      failure: (failure) => FailureResult<void>(failure),
    );
  }

  ProfileEntity _mapProfile(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw StateError('Invalid profile response data');
    }

    final profileRaw = data['profile'];
    if (profileRaw is! Map<String, dynamic>) {
      throw StateError('Missing profile in response data');
    }

    final dto = ProfileDto.fromJson(profileRaw);
    return ProfileMapper.toEntity(dto);
  }
}
