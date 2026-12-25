import 'package:flutter/material.dart';

import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

/// Stacked 7-day bar chart showing Grammar vs. Communication learning activities.
class ActivityBarChart extends StatelessWidget {
  const ActivityBarChart({
    super.key,
    required this.buckets,
    required this.dailyGoal,
  });

  final List<DailyActivityBucket> buckets;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final peakCount = buckets.fold<int>(
      dailyGoal,
      (maxVal, bucket) => bucket.totalCount > maxVal ? bucket.totalCount : maxVal,
    );
    final safeMax = peakCount <= 0 ? 1 : peakCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '7-Day Learning Activity',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Daily target: $dailyGoal completed selections',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _LegendDot(color: scheme.primary, label: 'Grammar'),
                const SizedBox(width: 10),
                _LegendDot(color: semantic.success, label: 'Speak'),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 148,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: buckets.map((bucket) {
                  const maxBarHeight = 96.0;
                  final totalHeight = bucket.totalCount == 0
                      ? 8.0
                      : (bucket.totalCount / safeMax) * maxBarHeight;
                  final grammarFraction = bucket.totalCount == 0
                      ? 0.0
                      : bucket.grammarCount / bucket.totalCount;
                  final grammarHeight = totalHeight * grammarFraction;
                  final commHeight = totalHeight - grammarHeight;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${bucket.totalCount}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: bucket.isToday
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: bucket.isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (bucket.totalCount == 0)
                          Container(
                            width: 22,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 22,
                              height: totalHeight.clamp(12.0, maxBarHeight),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (commHeight > 0)
                                    Container(
                                      height: commHeight,
                                      color: semantic.success,
                                    ),
                                  if (grammarHeight > 0)
                                    Container(
                                      height: grammarHeight,
                                      color: scheme.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: bucket.isToday
                              ? BoxDecoration(
                                  color: scheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                )
                              : null,
                          child: Text(
                            bucket.isToday ? 'Today' : bucket.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: bucket.isToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: bucket.isToday
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
