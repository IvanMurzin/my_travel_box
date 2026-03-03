import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/data/transactions/dto/transaction_dto.dart';

part 'tx_list_response_dto.freezed.dart';

@freezed
sealed class TxListResponseDto with _$TxListResponseDto {
  const TxListResponseDto._();

  const factory TxListResponseDto({
    required List<TransactionDto> items,
    required String? nextCursor,
  }) = _TxListResponseDto;

  factory TxListResponseDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('Invalid items payload');
    }

    return TxListResponseDto(
      items: rawItems
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid transaction item');
            }
            return TransactionDto.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            );
          })
          .toList(growable: false),
      nextCursor:
          json['nextCursor']?.toString() ?? json['next_cursor']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(growable: false),
      'nextCursor': nextCursor,
    };
  }
}
