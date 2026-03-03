import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/config/app_durations.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/domain/meta/repository/i_meta_repository.dart';

import 'meta_state.dart';

@injectable
class MetaCubit extends Cubit<MetaState> {
  MetaCubit(this._metaRepository, this._logger) : super(const MetaState());

  final IMetaRepository _metaRepository;
  final AppLogger _logger;

  Timer? _currenciesTimer;
  bool _started = false;
  bool _isLoadingCategories = false;
  bool _isRefreshingCurrencies = false;

  Future<void> loadOnAppStart() async {
    if (_started) {
      return;
    }

    _started = true;

    await Future.wait([_loadCategories(), refreshCurrencies()]);
    _startCurrenciesTimer();
  }

  Future<void> refreshCurrencies() async {
    if (_isRefreshingCurrencies) {
      return;
    }

    _isRefreshingCurrencies = true;
    final shouldShowLoading = state.currencies.isEmpty;
    emit(
      state.copyWith(
        currenciesStatus: shouldShowLoading
            ? MetaStatus.loading
            : state.currenciesStatus,
        currenciesErrorMessage: null,
      ),
    );

    final result = await _metaRepository.getCurrencies();
    result.when(
      success: (currencies) {
        final sorted = _sortCurrencies(currencies);
        emit(
          state.copyWith(
            currenciesStatus: MetaStatus.success,
            currencies: sorted,
            currenciesErrorMessage: null,
            lastCurrenciesUpdatedAt: _extractLastUpdatedAt(sorted),
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            currenciesStatus: MetaStatus.error,
            currenciesErrorMessage: failure.message,
          ),
        );
      },
    );

    _isRefreshingCurrencies = false;
  }

  Future<void> reloadCategories() => _loadCategories(force: true);

  void clearCategoriesError() {
    emit(state.copyWith(categoriesErrorMessage: null));
  }

  void clearCurrenciesError() {
    emit(state.copyWith(currenciesErrorMessage: null));
  }

  Future<void> _loadCategories({bool force = false}) async {
    if (_isLoadingCategories) {
      return;
    }
    if (!force && state.categoriesStatus == MetaStatus.success) {
      return;
    }

    _isLoadingCategories = true;
    emit(
      state.copyWith(
        categoriesStatus: MetaStatus.loading,
        categoriesErrorMessage: null,
      ),
    );

    final result = await _metaRepository.getCategories();
    result.when(
      success: (categories) {
        emit(
          state.copyWith(
            categoriesStatus: MetaStatus.success,
            categories: _sortCategories(categories),
            categoriesErrorMessage: null,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            categoriesStatus: MetaStatus.error,
            categoriesErrorMessage: failure.message,
          ),
        );
      },
    );

    _isLoadingCategories = false;
  }

  void _startCurrenciesTimer() {
    _currenciesTimer?.cancel();
    _currenciesTimer = Timer.periodic(AppDurations.metaRefreshInterval, (
      _,
    ) async {
      try {
        await refreshCurrencies();
      } catch (error, stackTrace) {
        _logger.error(
          'meta_refresh_currencies_failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    });
  }

  List<CurrencyEntity> _sortCurrencies(List<CurrencyEntity> currencies) {
    final sorted = [...currencies];
    sorted.sort((left, right) {
      final byRank = left.rank.compareTo(right.rank);
      if (byRank != 0) {
        return byRank;
      }
      return left.code.compareTo(right.code);
    });
    return sorted;
  }

  List<CategoryEntity> _sortCategories(List<CategoryEntity> categories) {
    final sorted = [...categories];
    sorted.sort((left, right) {
      final bySortOrder = left.sortOrder.compareTo(right.sortOrder);
      if (bySortOrder != 0) {
        return bySortOrder;
      }
      return left.id.compareTo(right.id);
    });
    return sorted;
  }

  DateTime? _extractLastUpdatedAt(List<CurrencyEntity> currencies) {
    if (currencies.isEmpty) {
      return null;
    }

    var latest = currencies.first.updatedAt;
    for (final currency in currencies.skip(1)) {
      if (currency.updatedAt.isAfter(latest)) {
        latest = currency.updatedAt;
      }
    }

    return latest;
  }

  @override
  Future<void> close() {
    _currenciesTimer?.cancel();
    return super.close();
  }
}
