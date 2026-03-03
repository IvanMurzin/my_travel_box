import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/transactions/entity/paged_transactions.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/domain/transactions/repository/i_transactions_repository.dart';

import 'category_tx_state.dart';

@injectable
class CategoryTxCubit extends Cubit<CategoryTxState> {
  CategoryTxCubit(this._transactionsRepository)
    : super(const CategoryTxState());

  final ITransactionsRepository _transactionsRepository;

  static const int _pageSize = 30;

  String? _tripId;
  int? _categoryId;
  DateTime? _from;
  DateTime? _to;
  bool _isLoadingInitial = false;

  Future<void> load({
    required String tripId,
    required int categoryId,
    DateTime? from,
    DateTime? to,
  }) async {
    if (_isLoadingInitial) {
      return;
    }

    _isLoadingInitial = true;
    _tripId = tripId;
    _categoryId = categoryId;
    _from = from;
    _to = to;

    emit(
      state.copyWith(
        status: CategoryTxStatus.loading,
        errorMessage: null,
        loadMoreError: null,
        isLoadingMore: false,
      ),
    );

    final result = await _transactionsRepository.list(
      tripId: tripId,
      limit: _pageSize,
      categoryId: categoryId,
      from: from,
      to: to,
    );

    switch (result) {
      case Success<PagedTransactions>(value: final page):
        final items = _deduplicateById(page.items);
        emit(
          state.copyWith(
            status: items.isEmpty
                ? CategoryTxStatus.empty
                : CategoryTxStatus.success,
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
            status: CategoryTxStatus.error,
            errorMessage: failure.message,
            items: const [],
            nextCursor: null,
            isLoadingMore: false,
          ),
        );
    }

    _isLoadingInitial = false;
  }

  Future<void> reload() {
    final tripId = _tripId;
    final categoryId = _categoryId;
    if (tripId == null || categoryId == null) {
      return Future.value();
    }

    return load(tripId: tripId, categoryId: categoryId, from: _from, to: _to);
  }

  Future<void> loadMore() async {
    final tripId = _tripId;
    final categoryId = _categoryId;
    final cursor = state.nextCursor;

    if (tripId == null ||
        categoryId == null ||
        cursor == null ||
        state.isLoadingMore ||
        state.status == CategoryTxStatus.loading) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, loadMoreError: null));

    final result = await _transactionsRepository.list(
      tripId: tripId,
      limit: _pageSize,
      cursor: cursor,
      categoryId: categoryId,
      from: _from,
      to: _to,
    );

    switch (result) {
      case Success<PagedTransactions>(value: final page):
        final merged = _deduplicateById([...state.items, ...page.items]);
        emit(
          state.copyWith(
            status: merged.isEmpty
                ? CategoryTxStatus.empty
                : CategoryTxStatus.success,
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
