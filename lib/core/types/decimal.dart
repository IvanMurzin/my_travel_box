final RegExp _decimalPattern = RegExp(r'^([+-]?)(\d+)(?:\.(\d+))?$');

class Decimal {
  const Decimal._(this.value);

  final String value;

  factory Decimal.parse(String source) {
    final trimmed = source.trim();
    final match = _decimalPattern.firstMatch(trimmed);
    if (match == null) {
      throw FormatException('Invalid decimal value', source);
    }

    final sign = match.group(1) ?? '';
    final integerPart = _normalizeIntegerPart(match.group(2) ?? '0');
    final fractionalPart = _normalizeFractionalPart(match.group(3) ?? '');

    final isZero = integerPart == '0' && fractionalPart.isEmpty;
    final prefix = sign == '-' && !isZero ? '-' : '';
    final normalized = fractionalPart.isEmpty
        ? '$prefix$integerPart'
        : '$prefix$integerPart.$fractionalPart';

    return Decimal._(normalized);
  }

  static String _normalizeIntegerPart(String value) {
    final normalized = value.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (normalized.isEmpty) {
      return '0';
    }
    return normalized;
  }

  static String _normalizeFractionalPart(String value) {
    return value.replaceFirst(RegExp(r'0+$'), '');
  }

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Decimal && other.value == value;
  }

  @override
  int get hashCode => value.hashCode;
}
