import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_member_dto.freezed.dart';

@freezed
sealed class TripMemberDto with _$TripMemberDto {
  const TripMemberDto._();

  const factory TripMemberDto({
    required String userId,
    required String name,
    required bool isCreator,
  }) = _TripMemberDto;

  factory TripMemberDto.fromJson(Map<String, dynamic> json) {
    return TripMemberDto(
      userId: json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isCreator: _parseBool(json['is_creator']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'user_id': userId, 'name': name, 'is_creator': isCreator};
  }

  static bool _parseBool(Object? value) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true') {
        return true;
      }
      if (normalized == 'false') {
        return false;
      }
    }
    throw const FormatException('Invalid boolean value');
  }
}
