import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'update_tx_input.freezed.dart';

@freezed
sealed class UpdateTxInput with _$UpdateTxInput {
  const factory UpdateTxInput({
    required String tripId,
    required String txId,
    required String title,
    required Decimal amount,
    required String currencyCode,
    required DateTime occurredAt,
    required int categoryId,
    required String? description,
    required String? authorUserId,
    required bool isShared,
  }) = _UpdateTxInput;
}
