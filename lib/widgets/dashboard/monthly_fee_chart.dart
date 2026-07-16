import 'package:flutter/material.dart';
import '../../models/dashboard_stats_model.dart';
import '../../utils/formatters.dart';

/// Last 6 mash-er fee collection dekhanor jonno simple horizontal bar chart
class MonthlyFeeChart extends StatelessWidget {
  final List<MonthlyFeePoint> data;

  const MonthlyFeeChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (data.isEmpty) {
      return Center(
        child: Text(
          'Kono fee collection data nei',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final maxTotal = data
        .map((e) => e.total)
        .fold<double>(0, (prev, curr) => curr > prev ? curr : prev);
    final safeMax = maxTotal == 0 ? 1.0 : maxTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data.map((item) {
        final fraction = item.total / safeMax;

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.month, style: theme.textTheme.bodyMedium),
                  Text(
                    Formatters.currency(item.total),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: fraction.clamp(0.02, 1.0),
                  minHeight: 10,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}