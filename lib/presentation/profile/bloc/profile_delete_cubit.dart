import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';

import 'profile_delete_state.dart';

@injectable
class ProfileDeleteCubit extends Cubit<ProfileDeleteState> {
  ProfileDeleteCubit(this._profileRepository, this._authCubit)
    : super(const ProfileDeleteState.idle());

  final IProfileRepository _profileRepository;
  final AuthCubit _authCubit;

  Future<void> deleteAccount() async {
    if (state is ProfileDeleteLoading) {
      return;
    }

    emit(const ProfileDeleteState.loading());

    final result = await _profileRepository.deleteAccount();

    switch (result) {
      case Success<void>():
        await _authCubit.signOut();
        emit(const ProfileDeleteState.success());
      case FailureResult<void>(failure: final failure):
        emit(ProfileDeleteState.error(failure.message));
    }
  }
}
