import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';

abstract interface class IAnalyticsRepository {
  Future<Result<AnalyticsSummaryEntity>> get({
    required String tripId,
    DateTime? from,
    DateTime? to,
  });
}
