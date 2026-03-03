import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_dto.freezed.dart';

@freezed
sealed class CategoryDto with _$CategoryDto {
  const CategoryDto._();

  const factory CategoryDto({
    required int id,
    required String title,
    required int sortOrder,
    required bool isActive,
  }) = _CategoryDto;

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: _parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      sortOrder: _parseInt(json['sort_order']),
      isActive: _parseBool(json['is_active']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }

  static int _parseInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw const FormatException('Invalid integer value');
  }

  static bool _parseBool(Object? value) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      if (value == 'true') {
        return true;
      }
      if (value == 'false') {
        return false;
      }
    }
    throw const FormatException('Invalid boolean value');
  }
}
