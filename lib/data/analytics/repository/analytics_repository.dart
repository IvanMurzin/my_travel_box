import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/api/supabase_functions.dart';
import 'package:my_travel_box/core/api/supabase_service.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/data/analytics/dto/analytics_summary_dto.dart';
import 'package:my_travel_box/data/analytics/mapper/analytics_summary_mapper.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';
import 'package:my_travel_box/domain/analytics/repository/i_analytics_repository.dart';

@LazySingleton(as: IAnalyticsRepository)
class AnalyticsRepository implements IAnalyticsRepository {
  AnalyticsRepository(this._supabaseService);

  final SupabaseService _supabaseService;

  @override
  Future<Result<AnalyticsSummaryEntity>> get({
    required String tripId,
    DateTime? from,
    DateTime? to,
  }) {
    return _supabaseService.call<AnalyticsSummaryEntity>(
      functionName: SupabaseFunctions.txAnalytics,
      body: {
        'tripId': tripId,
        'from': from?.toUtc().toIso8601String(),
        'to': to?.toUtc().toIso8601String(),
      },
      dataMapper: (data) {
        final map = _requireJsonMap(data, 'Invalid analytics response data');
        final dto = AnalyticsSummaryDto.fromJson(map);
        return AnalyticsSummaryMapper.toEntity(dto);
      },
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
