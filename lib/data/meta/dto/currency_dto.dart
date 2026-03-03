import 'package:freezed_annotation/freezed_annotation.dart';

part 'currency_dto.freezed.dart';

@freezed
sealed class CurrencyDto with _$CurrencyDto {
  const CurrencyDto._();

  const factory CurrencyDto({
    required String code,
    required String name,
    required String usdRate,
    required int rank,
    required String updatedAt,
  }) = _CurrencyDto;

  factory CurrencyDto.fromJson(Map<String, dynamic> json) {
    return CurrencyDto(
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      usdRate: json['usd_rate']?.toString() ?? '',
      rank: _parseInt(json['rank']),
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'usd_rate': usdRate,
      'rank': rank,
      'updated_at': updatedAt,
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
}
