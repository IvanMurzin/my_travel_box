import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'transaction_entity.freezed.dart';

@freezed
sealed class TransactionEntity with _$TransactionEntity {
  const factory TransactionEntity({
    required String id,
    required String tripId,
    required String title,
    required Decimal amount,
    required String currencyCode,
    required DateTime occurredAt,
    required int categoryId,
    required String? description,
    required String? authorUserId,
    required bool isShared,
    required String createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TransactionEntity;
}
