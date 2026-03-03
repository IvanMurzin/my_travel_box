import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';

import 'profile_update_state.dart';

@injectable
class ProfileUpdateCubit extends Cubit<ProfileUpdateState> {
  ProfileUpdateCubit(this._profileRepository, this._authCubit)
    : super(const ProfileUpdateState.idle());

  final IProfileRepository _profileRepository;
  final AuthCubit _authCubit;

  Future<void> updateName(String name) async {
    if (state is ProfileUpdateLoading) {
      return;
    }

    emit(const ProfileUpdateState.loading());

    final result = await _profileRepository.update(name: name);

    switch (result) {
      case Success<ProfileEntity>(value: final profile):
        _authCubit.setProfile(profile);
        emit(ProfileUpdateState.success(profile));
      case FailureResult<ProfileEntity>(failure: final failure):
        emit(ProfileUpdateState.error(failure.message));
    }
  }
}
