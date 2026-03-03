import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/analytics/bloc/analytics_state.dart';

class AnalyticsPeriodChips extends StatelessWidget {
  const AnalyticsPeriodChips({
    super.key,
    required this.selectedPreset,
    required this.onSelected,
  });

  final AnalyticsPreset selectedPreset;
  final ValueChanged<AnalyticsPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Wrap(
      spacing: tokens.spacing.s,
      runSpacing: tokens.spacing.s,
      children: [
        DSChip(
          label: '7д',
          selected: selectedPreset == AnalyticsPreset.last7,
          onTap: () {
            onSelected(AnalyticsPreset.last7);
          },
        ),
        DSChip(
          label: '30д',
          selected: selectedPreset == AnalyticsPreset.last30,
          onTap: () {
            onSelected(AnalyticsPreset.last30);
          },
        ),
        DSChip(
          label: 'Всё',
          selected: selectedPreset == AnalyticsPreset.all,
          onTap: () {
            onSelected(AnalyticsPreset.all);
          },
        ),
        DSChip(
          label: 'Кастом',
          selected: selectedPreset == AnalyticsPreset.custom,
          onTap: () {
            onSelected(AnalyticsPreset.custom);
          },
        ),
      ],
    );
  }
}
