import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_dto.freezed.dart';

@freezed
sealed class TripDto with _$TripDto {
  const TripDto._();

  const factory TripDto({
    required String id,
    required String name,
    required String baseCurrencyCode,
    required DateTime? startsAt,
    required DateTime? endsAt,
    required String? description,
    required String timezone,
    required String inviteCode,
    required String createdBy,
    required bool isArchived,
    required String totalSpent,
    required String totalCurrencyCode,
    required int membersCount,
    required DateTime updatedAt,
  }) = _TripDto;

  factory TripDto.fromJson(Map<String, dynamic> json) {
    return TripDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      baseCurrencyCode: json['base_currency_code']?.toString() ?? '',
      startsAt: _parseDateTime(json['starts_at']),
      endsAt: _parseDateTime(json['ends_at']),
      description: json['description']?.toString(),
      timezone: json['timezone']?.toString() ?? '',
      inviteCode: json['invite_code']?.toString() ?? '',
      createdBy: json['created_by']?.toString() ?? '',
      isArchived: _parseBool(json['is_archived']),
      totalSpent: json['total_spent']?.toString() ?? '0',
      totalCurrencyCode: json['total_currency_code']?.toString() ?? '',
      membersCount: _parseInt(json['members_count']),
      updatedAt:
          _parseDateTime(json['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'base_currency_code': baseCurrencyCode,
      'starts_at': startsAt?.toIso8601String(),
      'ends_at': endsAt?.toIso8601String(),
      'description': description,
      'timezone': timezone,
      'invite_code': inviteCode,
      'created_by': createdBy,
      'is_archived': isArchived,
      'total_spent': totalSpent,
      'total_currency_code': totalCurrencyCode,
      'members_count': membersCount,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value);
    }
    throw const FormatException('Invalid datetime value');
  }

  static int _parseInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw const FormatException('Invalid integer value');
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
