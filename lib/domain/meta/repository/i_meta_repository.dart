import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';

abstract interface class IMetaRepository {
  Future<Result<List<CurrencyEntity>>> getCurrencies();

  Future<Result<List<CategoryEntity>>> getCategories();
}
