import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/utils/app_dates.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';
import 'package:my_travel_box/domain/analytics/repository/i_analytics_repository.dart';

import 'analytics_state.dart';

@injectable
class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit(this._analyticsRepository) : super(const AnalyticsState());

  final IAnalyticsRepository _analyticsRepository;

  bool _isLoading = false;

  Future<void> loadInitial(String tripId) {
    return _load(
      tripId: tripId,
      preset: AnalyticsPreset.all,
      from: null,
      to: null,
    );
  }

  Future<void> setPreset(AnalyticsPreset preset) async {
    final tripId = state.tripId;
    if (tripId.isEmpty) {
      return;
    }

    if (preset == AnalyticsPreset.custom) {
      emit(state.copyWith(preset: AnalyticsPreset.custom, errorMessage: null));
      return;
    }

    final now = DateTime.now();
    final values = _resolveRangeByPreset(preset, now);

    await _load(tripId: tripId, preset: preset, from: values.$1, to: values.$2);
  }

  Future<void> setCustomRange(DateTimeRange range) {
    final tripId = state.tripId;
    if (tripId.isEmpty) {
      return Future.value();
    }

    final from = DateTime(range.start.year, range.start.month, range.start.day);
    final to = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
      999,
    );

    return _load(
      tripId: tripId,
      preset: AnalyticsPreset.custom,
      from: from,
      to: to,
    );
  }

  Future<void> reload() {
    final tripId = state.tripId;
    if (tripId.isEmpty) {
      return Future.value();
    }

    final preset = state.preset;
    if (preset == AnalyticsPreset.custom &&
        (state.from == null || state.to == null)) {
      return Future.value();
    }

    final from = preset == AnalyticsPreset.all ? null : state.from;
    final to = preset == AnalyticsPreset.all ? null : state.to;

    return _load(tripId: tripId, preset: preset, from: from, to: to);
  }

  Future<void> _load({
    required String tripId,
    required AnalyticsPreset preset,
    required DateTime? from,
    required DateTime? to,
  }) async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;

    emit(
      state.copyWith(
        status: AnalyticsStatus.loading,
        tripId: tripId,
        preset: preset,
        from: from,
        to: to,
        errorMessage: null,
      ),
    );

    final result = await _analyticsRepository.get(
      tripId: tripId,
      from: from,
      to: to,
    );

    switch (result) {
      case Success<AnalyticsSummaryEntity>(value: final summary):
        final hasItems = summary.items.isNotEmpty;
        emit(
          state.copyWith(
            status: hasItems ? AnalyticsStatus.success : AnalyticsStatus.empty,
            tripId: tripId,
            preset: preset,
            from: summary.from,
            to: summary.to,
            summary: summary,
            errorMessage: null,
          ),
        );
      case FailureResult<AnalyticsSummaryEntity>(failure: final failure):
        emit(
          state.copyWith(
            status: AnalyticsStatus.error,
            tripId: tripId,
            preset: preset,
            from: from,
            to: to,
            errorMessage: failure.message,
          ),
        );
    }

    _isLoading = false;
  }

  (DateTime?, DateTime?) _resolveRangeByPreset(
    AnalyticsPreset preset,
    DateTime now,
  ) {
    switch (preset) {
      case AnalyticsPreset.last7:
        return (AppDates.subtractDays(now, 7), now);
      case AnalyticsPreset.last30:
        return (AppDates.subtractDays(now, 30), now);
      case AnalyticsPreset.all:
      case AnalyticsPreset.custom:
        return (null, null);
    }
  }
}
