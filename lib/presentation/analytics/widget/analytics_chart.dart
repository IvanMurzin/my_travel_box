import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AnalyticsChartSegment {
  const AnalyticsChartSegment({
    required this.value,
    required this.color,
    required this.label,
    required this.icon,
  });

  final double value;
  final Color color;
  final String label;
  final IconData icon;
}

class AnalyticsChart extends StatelessWidget {
  const AnalyticsChart({
    super.key,
    required this.segments,
    required this.centerLabel,
  });

  final List<AnalyticsChartSegment> segments;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSCard(
      contentPadding: EdgeInsets.fromLTRB(
        tokens.spacing.m,
        tokens.spacing.s,
        tokens.spacing.m,
        tokens.spacing.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            DSLocalizer.tr(context, 'Итого'),
            style: tokens.typography.caption,
          ),
          SizedBox(height: tokens.spacing.xs),
          Text(centerLabel, style: tokens.typography.h2),
          SizedBox(height: tokens.spacing.s),
          SizedBox(
            height: tokens.spacing.x3l * 5,
            child: CustomPaint(painter: _PieChartPainter(segments: segments)),
          ),
          SizedBox(height: tokens.spacing.s),
          Wrap(
            spacing: tokens.spacing.s,
            runSpacing: tokens.spacing.xs,
            children: segments
                .map(
                  (segment) => _ChartLegendItem(
                    color: segment.color,
                    label: segment.label,
                    icon: segment.icon,
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  const _ChartLegendItem({
    required this.color,
    required this.label,
    required this.icon,
  });

  final Color color;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.s,
        vertical: tokens.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: tokens.radii.s,
        border: Border.all(color: color.withAlpha(72)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: tokens.spacing.l, color: color),
          SizedBox(width: tokens.spacing.xs),
          Text(
            DSLocalizer.tr(context, label),
            style: tokens.typography.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  _PieChartPainter({required this.segments});

  final List<AnalyticsChartSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = segments.fold<double>(0, (sum, item) => sum + item.value);

    if (total <= 0) {
      return;
    }

    var startAngle = -math.pi / 2;
    for (final segment in segments) {
      if (segment.value <= 0) {
        continue;
      }

      final sweep = (segment.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweep, true, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    if (oldDelegate.segments.length != segments.length) {
      return true;
    }
    for (var index = 0; index < segments.length; index++) {
      final left = segments[index];
      final right = oldDelegate.segments[index];
      if (left.value != right.value || left.color != right.color) {
        return true;
      }
    }
    return false;
  }
}
