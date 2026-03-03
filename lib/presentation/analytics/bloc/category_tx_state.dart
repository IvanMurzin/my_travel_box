import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';

part 'category_tx_state.freezed.dart';

enum CategoryTxStatus { loading, success, empty, error }

@freezed
sealed class CategoryTxState with _$CategoryTxState {
  const factory CategoryTxState({
    @Default(CategoryTxStatus.loading) CategoryTxStatus status,
    @Default(<TransactionEntity>[]) List<TransactionEntity> items,
    String? nextCursor,
    @Default(false) bool isLoadingMore,
    String? loadMoreError,
    String? errorMessage,
  }) = _CategoryTxState;
}
