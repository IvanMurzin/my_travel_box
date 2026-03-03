import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/data/transactions/dto/transaction_dto.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';

abstract final class TransactionMapper {
  static TransactionEntity toEntity(TransactionDto dto) {
    return TransactionEntity(
      id: dto.id,
      tripId: dto.tripId,
      title: dto.title,
      amount: Decimal.parse(dto.amount),
      currencyCode: dto.currencyCode,
      occurredAt: dto.occurredAt,
      categoryId: dto.categoryId,
      description: dto.description,
      authorUserId: dto.authorUserId,
      isShared: dto.isShared,
      createdBy: dto.createdBy,
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
    );
  }
}
