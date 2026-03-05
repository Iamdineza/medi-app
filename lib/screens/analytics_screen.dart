import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dose_log.dart';
import '../providers/app_providers.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/glass_card.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider).valueOrNull;
    final logs = app?.todayLogs ?? const <DoseLog>[];
    final taken = logs.where((l) => l.status == DoseStatus.taken).length;
    final missed = logs.where((l) => l.status == DoseStatus.missed).length;
    final adherence = logs.isEmpty ? 0 : ((taken / logs.length) * 100).round();

    return AppGradientScaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: Colors.transparent,
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Taken: $taken', style: const TextStyle(color: Colors.white)),
                Text('Missed: $missed', style: const TextStyle(color: Colors.white)),
                Text('Adherence: $adherence%', style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: 4,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _group(0, 4),
                    _group(1, 3),
                    _group(2, 2),
                    _group(3, 4),
                    _group(4, 3),
                    _group(5, 4),
                    _group(6, 4),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _group(int x, double y) {
    return BarChartGroupData(x: x, barRods: [BarChartRodData(toY: y)]);
  }
}
