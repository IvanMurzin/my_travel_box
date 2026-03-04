import 'package:my_travel_box/core/types/decimal.dart';

abstract final class DSMoneys {
  static String format(Decimal value, {String? currencyCode}) {
    final normalized = value.value;
    final parts = _parse(normalized);
    final isSmall = !parts.isZero && _isAbsLessThan001(parts);
    final precision = isSmall ? 6 : 2;
    var body = _roundToScale(parts, precision);
    if (isSmall) {
      body = _trimTrailingZeros(body);
    }
    if (currencyCode == null || currencyCode.isEmpty) {
      return body;
    }
    return '$body $currencyCode';
  }

  static _DecimalParts _parse(String value) {
    final isNegative = value.startsWith('-');
    final unsigned = isNegative ? value.substring(1) : value;
    final split = unsigned.split('.');
    final integer = split.first;
    final fraction = split.length > 1 ? split.last : '';
    final isZero = integer == '0' && fraction.isEmpty;

    return _DecimalParts(
      isNegative: isNegative,
      integer: integer,
      fraction: fraction,
      isZero: isZero,
    );
  }

  static bool _isAbsLessThan001(_DecimalParts value) {
    if (value.integer != '0') {
      return false;
    }
    final probe = value.fraction.padRight(2, '0').substring(0, 2);
    return probe == '00';
  }

  static String _roundToScale(_DecimalParts value, int scale) {
    final factor = _pow10(scale);
    final fractionLength = value.fraction.length;
    final source = BigInt.parse('${value.integer}${value.fraction}');

    BigInt rounded;
    if (fractionLength > scale) {
      final divider = _pow10(fractionLength - scale);
      rounded = source ~/ divider;
      final remainder = source % divider;
      if (remainder * BigInt.from(2) >= divider) {
        rounded += BigInt.one;
      }
    } else if (fractionLength < scale) {
      final multiplier = _pow10(scale - fractionLength);
      rounded = source * multiplier;
    } else {
      rounded = source;
    }

    final integerPart = rounded ~/ factor;
    var fractionPart = (rounded % factor).toString();
    while (fractionPart.length < scale) {
      fractionPart = '0$fractionPart';
    }

    final sign = value.isNegative && rounded != BigInt.zero ? '-' : '';
    if (scale == 0) {
      return '$sign$integerPart';
    }
    return '$sign$integerPart.$fractionPart';
  }

  static BigInt _pow10(int exponent) {
    var result = BigInt.one;
    for (var index = 0; index < exponent; index++) {
      result *= BigInt.from(10);
    }
    return result;
  }

  static String _trimTrailingZeros(String value) {
    if (!value.contains('.')) {
      return value;
    }

    var normalized = value;
    while (normalized.endsWith('0')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    if (normalized.endsWith('.')) {
      return normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }
}

class _DecimalParts {
  const _DecimalParts({
    required this.isNegative,
    required this.integer,
    required this.fraction,
    required this.isZero,
  });

  final bool isNegative;
  final String integer;
  final String fraction;
  final bool isZero;
}
