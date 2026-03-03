import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/api/supabase_functions.dart';
import 'package:my_travel_box/core/api/supabase_service.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/data/transactions/dto/trip_total_dto.dart';
import 'package:my_travel_box/data/transactions/dto/tx_list_response_dto.dart';
import 'package:my_travel_box/data/transactions/dto/tx_mutation_response_dto.dart';
import 'package:my_travel_box/data/transactions/mapper/transaction_mapper.dart';
import 'package:my_travel_box/data/transactions/mapper/trip_total_mapper.dart';
import 'package:my_travel_box/domain/transactions/entity/create_tx_input.dart';
import 'package:my_travel_box/domain/transactions/entity/paged_transactions.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';
import 'package:my_travel_box/domain/transactions/entity/tx_mutation_result.dart';
import 'package:my_travel_box/domain/transactions/entity/update_tx_input.dart';
import 'package:my_travel_box/domain/transactions/repository/i_transactions_repository.dart';

@LazySingleton(as: ITransactionsRepository)
class TransactionsRepository implements ITransactionsRepository {
  TransactionsRepository(this._supabaseService);

  final SupabaseService _supabaseService;

  @override
  Future<Result<PagedTransactions>> list({
    required String tripId,
    required int limit,
    String? cursor,
    int? categoryId,
    DateTime? from,
    DateTime? to,
  }) {
    return _supabaseService.call<PagedTransactions>(
      functionName: SupabaseFunctions.txList,
      body: {
        'tripId': tripId,
        'limit': limit,
        if (cursor != null) 'cursor': cursor,
        if (categoryId != null) 'categoryId': categoryId,
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
      },
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid tx list response data');
        final dto = TxListResponseDto.fromJson(map);

        return PagedTransactions(
          items: dto.items
              .map(TransactionMapper.toEntity)
              .toList(growable: false),
          nextCursor: dto.nextCursor,
        );
      },
    );
  }

  @override
  Future<Result<TxMutationResult>> create(CreateTxInput input) {
    return _supabaseService.call<TxMutationResult>(
      functionName: SupabaseFunctions.txCreate,
      body: {
        'tripId': input.tripId,
        'title': input.title,
        'amount': input.amount.value,
        'currencyCode': input.currencyCode,
        'occurredAt': input.occurredAt.toIso8601String(),
        'categoryId': input.categoryId,
        'description': input.description,
        'authorUserId': input.authorUserId,
        'isShared': input.isShared,
      },
      dataMapper: (data) => _mapMutation(data, 'Invalid tx create response'),
    );
  }

  @override
  Future<Result<TxMutationResult>> update(UpdateTxInput input) {
    return _supabaseService.call<TxMutationResult>(
      functionName: SupabaseFunctions.txUpdate,
      body: {
        'tripId': input.tripId,
        'txId': input.txId,
        'title': input.title,
        'amount': input.amount.value,
        'currencyCode': input.currencyCode,
        'occurredAt': input.occurredAt.toIso8601String(),
        'categoryId': input.categoryId,
        'description': input.description,
        'authorUserId': input.authorUserId,
        'isShared': input.isShared,
      },
      dataMapper: (data) => _mapMutation(data, 'Invalid tx update response'),
    );
  }

  @override
  Future<Result<TripTotal>> delete({
    required String tripId,
    required String txId,
  }) {
    return _supabaseService.call<TripTotal>(
      functionName: SupabaseFunctions.txDelete,
      body: {'tripId': tripId, 'txId': txId},
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid tx delete response data');
        if (map['ok'] != true) {
          throw StateError('Tx delete failed');
        }

        final tripTotalRaw = map['tripTotal'] ?? map['trip_total'];
        final tripTotalMap = _requireJsonMap(
          tripTotalRaw,
          'Invalid tx delete trip total',
        );

        return TripTotalMapper.toEntity(TripTotalDto.fromJson(tripTotalMap));
      },
    );
  }

  TxMutationResult _mapMutation(Object? data, String message) {
    final map = _requireJsonMap(data, message);
    final dto = TxMutationResponseDto.fromJson(map);

    return TxMutationResult(
      transaction: TransactionMapper.toEntity(dto.transaction),
      tripTotal: TripTotalMapper.toEntity(dto.tripTotal),
    );
  }

  Map<String, dynamic> _requireJsonMap(Object? value, String message) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }

    throw StateError(message);
  }
}
