import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/api/supabase_functions.dart';
import 'package:my_travel_box/core/api/supabase_service.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/data/meta/dto/category_dto.dart';
import 'package:my_travel_box/data/meta/dto/currency_dto.dart';
import 'package:my_travel_box/data/meta/mapper/category_mapper.dart';
import 'package:my_travel_box/data/meta/mapper/currency_mapper.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/domain/meta/repository/i_meta_repository.dart';

@LazySingleton(as: IMetaRepository)
class MetaRepository implements IMetaRepository {
  MetaRepository(this._supabaseService);

  final SupabaseService _supabaseService;

  @override
  Future<Result<List<CategoryEntity>>> getCategories() {
    return _supabaseService.call<List<CategoryEntity>>(
      functionName: SupabaseFunctions.getCategories,
      body: const {},
      dataMapper: _mapCategories,
    );
  }

  @override
  Future<Result<List<CurrencyEntity>>> getCurrencies() {
    return _supabaseService.call<List<CurrencyEntity>>(
      functionName: SupabaseFunctions.getCurrencies,
      body: const {},
      dataMapper: _mapCurrencies,
    );
  }

  List<CategoryEntity> _mapCategories(Object? data) {
    final map = _requireJsonMap(data, 'Invalid categories response data');
    final items = map['items'];
    if (items is! List) {
      throw StateError('Missing categories items');
    }

    return items
        .map(
          (item) => CategoryMapper.toEntity(
            CategoryDto.fromJson(
              _requireJsonMap(item, 'Invalid category item'),
            ),
          ),
        )
        .toList(growable: false);
  }

  List<CurrencyEntity> _mapCurrencies(Object? data) {
    final map = _requireJsonMap(data, 'Invalid currencies response data');
    final items = map['items'];
    if (items is! List) {
      throw StateError('Missing currencies items');
    }

    return items
        .map(
          (item) => CurrencyMapper.toEntity(
            CurrencyDto.fromJson(
              _requireJsonMap(item, 'Invalid currency item'),
            ),
          ),
        )
        .toList(growable: false);
  }

  Map<String, dynamic> _requireJsonMap(Object? value, String message) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }

    throw StateError(message);
  }
}
