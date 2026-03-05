import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dose_log.dart';
import '../providers/app_providers.dart';
import '../widgets/app_scaffold.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppGradientScaffold(
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Colors.transparent,
      ),
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Today', style: TextStyle(color: Colors.white, fontSize: 20)),
            const SizedBox(height: 12),
            ...data.todayLogs.map(
              (log) {
                final med = data.medicationById[log.medicationId];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${_icon(log.status)} ${_time(log.scheduledTime)} • ${med?.name ?? 'Medication'}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    log.status.name,
                    style: const TextStyle(color: Colors.white70),
                  ),
                );
              },
            ),
            if (data.todayLogs.isEmpty)
              const Text('No doses logged yet.', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  String _icon(DoseStatus status) => switch (status) {
        DoseStatus.taken => '✓',
        DoseStatus.missed => '✗',
        DoseStatus.skipped => '⏭',
        DoseStatus.pending => '⏳',
      };
}
