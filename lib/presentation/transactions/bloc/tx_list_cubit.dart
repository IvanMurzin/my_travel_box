import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/transactions/entity/create_tx_input.dart';
import 'package:my_travel_box/domain/transactions/entity/paged_transactions.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';
import 'package:my_travel_box/domain/transactions/entity/tx_mutation_result.dart';
import 'package:my_travel_box/domain/transactions/entity/update_tx_input.dart';
import 'package:my_travel_box/domain/transactions/repository/i_transactions_repository.dart';

import 'tx_list_state.dart';

@injectable
class TxListCubit extends Cubit<TxListState> {
  TxListCubit(this._transactionsRepository) : super(const TxListState());

  final ITransactionsRepository _transactionsRepository;

  static const int _pageSize = 30;

  String? _tripId;
  bool _isLoadingInitial = false;
  bool _isMutating = false;

  Future<void> load(String tripId) async {
    if (_isLoadingInitial) {
      return;
    }

    _isLoadingInitial = true;
    _tripId = tripId;

    emit(
      state.copyWith(
        status: TxListStatus.loading,
        errorMessage: null,
        loadMoreError: null,
        isLoadingMore: false,
      ),
    );

    final result = await _transactionsRepository.list(
      tripId: tripId,
      limit: _pageSize,
    );

    switch (result) {
      case Success<PagedTransactions>(value: final page):
        final items = _deduplicateById(page.items);
        emit(
          state.copyWith(
            status: _resolveStatus(items),
            items: items,
            nextCursor: page.nextCursor,
            errorMessage: null,
            loadMoreError: null,
            isLoadingMore: false,
          ),
        );
      case FailureResult<PagedTransactions>(failure: final failure):
        emit(
          state.copyWith(
            status: TxListStatus.error,
            errorMessage: failure.message,
            items: const [],
            nextCursor: null,
            isLoadingMore: false,
          ),
        );
    }

    _isLoadingInitial = false;
  }

  Future<void> reload() async {
    final tripId = _tripId;
    if (tripId == null) {
      return;
    }

    await load(tripId);
  }

  Future<void> loadMore() async {
    final tripId = _tripId;
    final cursor = state.nextCursor;

    if (tripId == null ||
        cursor == null ||
        state.isLoadingMore ||
        state.status == TxListStatus.loading) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, loadMoreError: null));

    final result = await _transactionsRepository.list(
      tripId: tripId,
      limit: _pageSize,
      cursor: cursor,
    );

    switch (result) {
      case Success<PagedTransactions>(value: final page):
        final merged = _deduplicateById([...state.items, ...page.items]);
        emit(
          state.copyWith(
            status: _resolveStatus(merged),
            items: merged,
            nextCursor: page.nextCursor,
            isLoadingMore: false,
            loadMoreError: null,
          ),
        );
      case FailureResult<PagedTransactions>(failure: final failure):
        emit(
          state.copyWith(isLoadingMore: false, loadMoreError: failure.message),
        );
    }
  }

  Future<String?> createTx(CreateTxInput input) async {
    if (_isMutating) {
      return 'Операция уже выполняется';
    }

    _isMutating = true;

    final result = await _transactionsRepository.create(input);
    _isMutating = false;

    return switch (result) {
      Success<TxMutationResult>(value: final mutation) => _applyCreatedMutation(
        mutation,
      ),
      FailureResult<TxMutationResult>(failure: final failure) =>
        failure.message,
    };
  }

  Future<String?> updateTx(UpdateTxInput input) async {
    if (_isMutating) {
      return 'Операция уже выполняется';
    }

    _isMutating = true;

    final result = await _transactionsRepository.update(input);
    _isMutating = false;

    return switch (result) {
      Success<TxMutationResult>(value: final mutation) => _applyUpdatedMutation(
        mutation,
      ),
      FailureResult<TxMutationResult>(failure: final failure) =>
        failure.message,
    };
  }

  Future<String?> deleteTx({
    required String tripId,
    required String txId,
  }) async {
    if (_isMutating) {
      return 'Операция уже выполняется';
    }

    _isMutating = true;

    final result = await _transactionsRepository.delete(
      tripId: tripId,
      txId: txId,
    );
    _isMutating = false;

    return switch (result) {
      Success<TripTotal>(value: final tripTotal) => _applyDeletedMutation(
        txId: txId,
        tripTotal: tripTotal,
      ),
      FailureResult<TripTotal>(failure: final failure) => failure.message,
    };
  }

  String? _applyCreatedMutation(TxMutationResult mutation) {
    final merged = _deduplicateById([mutation.transaction, ...state.items]);

    emit(
      state.copyWith(
        status: _resolveStatus(merged),
        items: merged,
        tripTotal: mutation.tripTotal,
        loadMoreError: null,
      ),
    );

    return null;
  }

  String? _applyUpdatedMutation(TxMutationResult mutation) {
    final updated = state.items
        .map((item) {
          if (item.id == mutation.transaction.id) {
            return mutation.transaction;
          }
          return item;
        })
        .toList(growable: false);

    final sorted = _sortByOccurredAt(updated);

    emit(
      state.copyWith(
        status: _resolveStatus(sorted),
        items: sorted,
        tripTotal: mutation.tripTotal,
      ),
    );

    return null;
  }

  String? _applyDeletedMutation({
    required String txId,
    required TripTotal tripTotal,
  }) {
    final updated = state.items
        .where((item) => item.id != txId)
        .toList(growable: false);

    emit(
      state.copyWith(
        status: _resolveStatus(updated),
        items: updated,
        tripTotal: tripTotal,
      ),
    );

    return null;
  }

  TxListStatus _resolveStatus(List<TransactionEntity> items) {
    if (items.isEmpty) {
      return TxListStatus.empty;
    }
    return TxListStatus.success;
  }

  List<TransactionEntity> _deduplicateById(List<TransactionEntity> items) {
    final byId = <String, TransactionEntity>{};
    for (final item in items) {
      byId[item.id] = item;
    }

    return _sortByOccurredAt(byId.values.toList(growable: false));
  }

  List<TransactionEntity> _sortByOccurredAt(List<TransactionEntity> items) {
    final sorted = [...items];
    sorted.sort((left, right) {
      final byDate = right.occurredAt.compareTo(left.occurredAt);
      if (byDate != 0) {
        return byDate;
      }
      return right.id.compareTo(left.id);
    });
    return sorted;
  }
}
