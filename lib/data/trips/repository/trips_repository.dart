import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/api/supabase_functions.dart';
import 'package:my_travel_box/core/api/supabase_service.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/data/trips/dto/trip_dto.dart';
import 'package:my_travel_box/data/trips/dto/trip_member_dto.dart';
import 'package:my_travel_box/data/trips/mapper/trip_mapper.dart';
import 'package:my_travel_box/data/trips/mapper/trip_member_mapper.dart';
import 'package:my_travel_box/domain/trips/entity/create_trip_input.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';
import 'package:my_travel_box/domain/trips/entity/update_trip_input.dart';
import 'package:my_travel_box/domain/trips/repository/i_trips_repository.dart';

@LazySingleton(as: ITripsRepository)
class TripsRepository implements ITripsRepository {
  TripsRepository(this._supabaseService);

  final SupabaseService _supabaseService;

  @override
  Future<Result<List<TripEntity>>> list({required bool includeArchived}) {
    return _supabaseService.call<List<TripEntity>>(
      functionName: SupabaseFunctions.tripsList,
      body: {'includeArchived': includeArchived},
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid trips list response data');
        final items = map['items'];
        if (items is! List) {
          throw StateError('Missing trips items');
        }

        return items
            .map(
              (item) => TripMapper.toEntity(
                TripDto.fromJson(_requireJsonMap(item, 'Invalid trip item')),
              ),
            )
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Result<TripEntity>> create(CreateTripInput input) {
    return _supabaseService.call<TripEntity>(
      functionName: SupabaseFunctions.tripsCreate,
      body: {
        'name': input.name,
        'baseCurrencyCode': input.baseCurrencyCode,
        'startsAt': input.startsAt?.toIso8601String(),
        'endsAt': input.endsAt?.toIso8601String(),
        'description': input.description,
        'timezone': input.timezone,
      },
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid trips create response data');
        final tripRaw = _requireJsonMap(map['trip'], 'Missing created trip');
        return TripMapper.toEntity(TripDto.fromJson(tripRaw));
      },
    );
  }

  @override
  Future<Result<TripEntity>> update(UpdateTripInput input) {
    return _supabaseService.call<TripEntity>(
      functionName: SupabaseFunctions.tripsUpdate,
      body: {
        'tripId': input.tripId,
        'name': input.name,
        'baseCurrencyCode': input.baseCurrencyCode,
        'startsAt': input.startsAt?.toIso8601String(),
        'endsAt': input.endsAt?.toIso8601String(),
        'description': input.description,
        'timezone': input.timezone,
      },
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid trips update response data');
        final tripRaw = map['trip'] ?? data;
        return TripMapper.toEntity(
          TripDto.fromJson(_requireJsonMap(tripRaw, 'Missing updated trip')),
        );
      },
    );
  }

  @override
  Future<Result<void>> archiveToggle({
    required String tripId,
    required bool isArchived,
  }) async {
    final result = await _supabaseService.call<Map<String, dynamic>>(
      functionName: SupabaseFunctions.tripsArchiveToggle,
      body: {'tripId': tripId, 'isArchived': isArchived},
      dataMapper: (data) {
        final map = _requireJsonMap(
          data,
          'Invalid trips archive toggle response data',
        );
        if (map['ok'] != true) {
          throw StateError('Trips archive toggle failed');
        }
        return map;
      },
    );

    return _toVoidResult(result);
  }

  @override
  Future<Result<void>> delete({required String tripId}) async {
    final result = await _supabaseService.call<Map<String, dynamic>>(
      functionName: SupabaseFunctions.tripsDelete,
      body: {'tripId': tripId},
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid trips delete response data');
        if (map['ok'] != true) {
          throw StateError('Trips delete failed');
        }
        return map;
      },
    );

    return _toVoidResult(result);
  }

  @override
  Future<Result<void>> setActive({required String tripId}) async {
    final result = await _supabaseService.call<Map<String, dynamic>>(
      functionName: SupabaseFunctions.tripsSetActive,
      body: {'tripId': tripId},
      dataMapper: (data) {
        final map = _requireJsonMap(
          data,
          'Invalid trips set active response data',
        );
        if (map['ok'] != true) {
          throw StateError('Trips set active failed');
        }
        return map;
      },
    );

    return _toVoidResult(result);
  }

  @override
  Future<Result<TripEntity>> joinByCode({required String code}) {
    return _supabaseService.call<TripEntity>(
      functionName: SupabaseFunctions.tripsJoinByCode,
      body: {'code': code},
      dataMapper: (data) {
        final map = _requireJsonMap(
          data,
          'Invalid trips join by code response data',
        );
        final tripRaw = _requireJsonMap(map['trip'], 'Missing joined trip');
        return TripMapper.toEntity(TripDto.fromJson(tripRaw));
      },
    );
  }

  @override
  Future<Result<void>> leave({required String tripId}) async {
    final result = await _supabaseService.call<Map<String, dynamic>>(
      functionName: SupabaseFunctions.tripsLeave,
      body: {'tripId': tripId},
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid trips leave response data');
        if (map['ok'] != true) {
          throw StateError('Trips leave failed');
        }
        return map;
      },
    );

    return _toVoidResult(result);
  }

  @override
  Future<Result<List<TripMemberEntity>>> members({required String tripId}) {
    return _supabaseService.call<List<TripMemberEntity>>(
      functionName: SupabaseFunctions.tripMembers,
      body: {'tripId': tripId},
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid trip members response data');
        final items = map['items'];
        if (items is! List) {
          throw StateError('Missing trip members items');
        }

        return items
            .map(
              (item) => TripMemberMapper.toEntity(
                TripMemberDto.fromJson(
                  _requireJsonMap(item, 'Invalid trip member item'),
                ),
              ),
            )
            .toList(growable: false);
      },
    );
  }

  Result<void> _toVoidResult(Result<Map<String, dynamic>> result) {
    return result.when(
      success: (_) => const Success<void>(null),
      failure: (failure) => FailureResult<void>(failure),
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
