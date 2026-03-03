import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_dto.freezed.dart';

@freezed
sealed class TransactionDto with _$TransactionDto {
  const TransactionDto._();

  const factory TransactionDto({
    required String id,
    required String tripId,
    required String title,
    required String amount,
    required String currencyCode,
    required DateTime occurredAt,
    required int categoryId,
    required String? description,
    required String? authorUserId,
    required bool isShared,
    required String createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TransactionDto;

  factory TransactionDto.fromJson(Map<String, dynamic> json) {
    return TransactionDto(
      id: json['id']?.toString() ?? '',
      tripId: json['trip_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      amount: json['amount']?.toString() ?? '0',
      currencyCode: json['currency_code']?.toString() ?? '',
      occurredAt: _parseRequiredDateTime(json['occurred_at']),
      categoryId: _parseInt(json['category_id']),
      description: json['description']?.toString(),
      authorUserId: json['author_user_id']?.toString(),
      isShared: _parseBool(json['is_shared']),
      createdBy: json['created_by']?.toString() ?? '',
      createdAt: _parseRequiredDateTime(json['created_at']),
      updatedAt: _parseRequiredDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip_id': tripId,
      'title': title,
      'amount': amount,
      'currency_code': currencyCode,
      'occurred_at': occurredAt.toIso8601String(),
      'category_id': categoryId,
      'description': description,
      'author_user_id': authorUserId,
      'is_shared': isShared,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static DateTime _parseRequiredDateTime(Object? value) {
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
