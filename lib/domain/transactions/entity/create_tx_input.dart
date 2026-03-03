import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/decimal.dart';

part 'create_tx_input.freezed.dart';

@freezed
sealed class CreateTxInput with _$CreateTxInput {
  const factory CreateTxInput({
    required String tripId,
    required String title,
    required Decimal amount,
    required String currencyCode,
    required DateTime occurredAt,
    required int categoryId,
    required String? description,
    required String? authorUserId,
    required bool isShared,
  }) = _CreateTxInput;
}
