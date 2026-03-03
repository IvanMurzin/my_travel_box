import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';

part 'meta_state.freezed.dart';

enum MetaStatus { loading, success, error }

@freezed
sealed class MetaState with _$MetaState {
  const factory MetaState({
    @Default(MetaStatus.loading) MetaStatus categoriesStatus,
    @Default(MetaStatus.loading) MetaStatus currenciesStatus,
    @Default(<CategoryEntity>[]) List<CategoryEntity> categories,
    @Default(<CurrencyEntity>[]) List<CurrencyEntity> currencies,
    DateTime? lastCurrenciesUpdatedAt,
    String? categoriesErrorMessage,
    String? currenciesErrorMessage,
  }) = _MetaState;
}
