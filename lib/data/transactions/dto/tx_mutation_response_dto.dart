import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/data/transactions/dto/transaction_dto.dart';
import 'package:my_travel_box/data/transactions/dto/trip_total_dto.dart';

part 'tx_mutation_response_dto.freezed.dart';

@freezed
sealed class TxMutationResponseDto with _$TxMutationResponseDto {
  const TxMutationResponseDto._();

  const factory TxMutationResponseDto({
    required TransactionDto transaction,
    required TripTotalDto tripTotal,
  }) = _TxMutationResponseDto;

  factory TxMutationResponseDto.fromJson(Map<String, dynamic> json) {
    final transactionRaw = json['transaction'];
    if (transactionRaw is! Map) {
      throw const FormatException('Invalid transaction payload');
    }

    final tripTotalRaw = json['tripTotal'] ?? json['trip_total'];
    if (tripTotalRaw is! Map) {
      throw const FormatException('Invalid trip total payload');
    }

    return TxMutationResponseDto(
      transaction: TransactionDto.fromJson(
        transactionRaw.map((key, value) => MapEntry(key.toString(), value)),
      ),
      tripTotal: TripTotalDto.fromJson(
        tripTotalRaw.map((key, value) => MapEntry(key.toString(), value)),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaction': transaction.toJson(),
      'tripTotal': tripTotal.toJson(),
    };
  }
}
