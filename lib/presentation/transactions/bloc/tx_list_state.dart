import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';

part 'tx_list_state.freezed.dart';

enum TxListStatus { loading, success, empty, error }

@freezed
sealed class TxListState with _$TxListState {
  const factory TxListState({
    @Default(TxListStatus.loading) TxListStatus status,
    @Default(<TransactionEntity>[]) List<TransactionEntity> items,
    String? nextCursor,
    @Default(false) bool isLoadingMore,
    String? loadMoreError,
    TripTotal? tripTotal,
    String? errorMessage,
  }) = _TxListState;
}
