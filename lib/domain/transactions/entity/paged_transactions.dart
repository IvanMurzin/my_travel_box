import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';

part 'paged_transactions.freezed.dart';

@freezed
sealed class PagedTransactions with _$PagedTransactions {
  const factory PagedTransactions({
    required List<TransactionEntity> items,
    required String? nextCursor,
  }) = _PagedTransactions;
}
