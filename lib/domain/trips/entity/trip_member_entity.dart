import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_member_entity.freezed.dart';

@freezed
sealed class TripMemberEntity with _$TripMemberEntity {
  const factory TripMemberEntity({
    required String userId,
    required String name,
    required bool isCreator,
  }) = _TripMemberEntity;
}
