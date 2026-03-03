import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/transactions/entity/create_tx_input.dart';
import 'package:my_travel_box/domain/transactions/entity/paged_transactions.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';
import 'package:my_travel_box/domain/transactions/entity/tx_mutation_result.dart';
import 'package:my_travel_box/domain/transactions/entity/update_tx_input.dart';

abstract interface class ITransactionsRepository {
  Future<Result<PagedTransactions>> list({
    required String tripId,
    required int limit,
    String? cursor,
    int? categoryId,
    DateTime? from,
    DateTime? to,
  });

  Future<Result<TxMutationResult>> create(CreateTxInput input);

  Future<Result<TxMutationResult>> update(UpdateTxInput input);

  Future<Result<TripTotal>> delete({
    required String tripId,
    required String txId,
  });
}
