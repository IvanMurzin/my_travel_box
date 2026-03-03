import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';

part 'analytics_state.freezed.dart';

enum AnalyticsStatus { loading, success, empty, error }

enum AnalyticsPreset { last7, last30, all, custom }

@freezed
sealed class AnalyticsState with _$AnalyticsState {
  const factory AnalyticsState({
    @Default(AnalyticsStatus.loading) AnalyticsStatus status,
    @Default('') String tripId,
    @Default(AnalyticsPreset.all) AnalyticsPreset preset,
    DateTime? from,
    DateTime? to,
    AnalyticsSummaryEntity? summary,
    String? errorMessage,
  }) = _AnalyticsState;
}
