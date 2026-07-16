import 'package:flutter/material.dart';
import '../../models/dashboard_stats_model.dart';

/// Chhoto badge - % change up/down dekhanor jonno, stat card-er niche boshe
class TrendBadge extends StatelessWidget {
  final TrendData trend;

  const TrendBadge({super.key, required this.trend});

  @override
  Widget build(BuildContext context) {
    final color = trend.isUp ? Colors.green : Colors.red;
    final icon = trend.isUp ? Icons.arrow_upward : Icons.arrow_downward;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 2),
        Text(
          '${trend.percent}%',
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}