import 'package:my_travel_box/data/meta/dto/category_dto.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';

abstract final class CategoryMapper {
  static CategoryEntity toEntity(CategoryDto dto) {
    return CategoryEntity(
      id: dto.id,
      title: dto.title,
      sortOrder: dto.sortOrder,
      isActive: dto.isActive,
    );
  }
}
