import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';

part 'tx_mutation_result.freezed.dart';

@freezed
sealed class TxMutationResult with _$TxMutationResult {
  const factory TxMutationResult({
    required TransactionEntity transaction,
    required TripTotal tripTotal,
  }) = _TxMutationResult;
}
