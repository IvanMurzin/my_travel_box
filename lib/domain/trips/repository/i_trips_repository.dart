import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/trips/entity/create_trip_input.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';
import 'package:my_travel_box/domain/trips/entity/update_trip_input.dart';

abstract interface class ITripsRepository {
  Future<Result<List<TripEntity>>> list({required bool includeArchived});

  Future<Result<TripEntity>> create(CreateTripInput input);

  Future<Result<TripEntity>> update(UpdateTripInput input);

  Future<Result<void>> archiveToggle({
    required String tripId,
    required bool isArchived,
  });

  Future<Result<void>> delete({required String tripId});

  Future<Result<void>> setActive({required String tripId});

  Future<Result<TripEntity>> joinByCode({required String code});

  Future<Result<void>> leave({required String tripId});

  Future<Result<List<TripMemberEntity>>> members({required String tripId});
}
