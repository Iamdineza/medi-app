import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dose_log.dart';
import '../providers/app_providers.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/glass_card.dart';
import 'add_medication_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appControllerProvider);
    final progress = ref.watch(todayProgressProvider);
    final nextDose = ref.watch(nextDoseProvider);

    return AppGradientScaffold(
      appBar: AppBar(
        title: const Text('EyeDrop AI'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => ref.read(appControllerProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      child: appState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Next Dose', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(
                    nextDose == null
                        ? 'No pending doses'
                        : '${state.medicationById[nextDose.medicationId]?.name ?? 'Medication'} – ${_time(nextDose.scheduledTime)}',
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Today\'s Progress', style: TextStyle(color: Colors.white70)),
                  Text(progress, style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Medications', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  ...state.medications.map(
                    (m) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(m.name, style: const TextStyle(color: Colors.white)),
                      subtitle: Text('${m.eyeLabel} Eye', style: const TextStyle(color: Colors.white70)),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AddMedicationScreen(initial: m),
                              ),
                            ),
                            icon: const Icon(Icons.edit, color: Colors.white70),
                          ),
                          IconButton(
                            onPressed: () async {
                              if (m.id == null) return;
                              await ref.read(appControllerProvider.notifier).deleteMedication(m.id!);
                            },
                            icon: const Icon(Icons.delete_outline, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.medications.isEmpty)
                    const Text('No medication yet.', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pending Actions', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  ...state.todayLogs
                      .where((l) => l.status == DoseStatus.pending)
                      .take(4)
                      .map((log) {
                    final med = state.medicationById[log.medicationId];
                    return Card(
                      color: Colors.white.withOpacity(0.06),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${med?.name ?? 'Medication'} • ${_time(log.scheduledTime)}',
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                OutlinedButton(
                                  onPressed: () => ref
                                      .read(appControllerProvider.notifier)
                                      .markTaken(log.id!),
                                  child: const Text('Taken'),
                                ),
                                OutlinedButton(
                                  onPressed: () => ref
                                      .read(appControllerProvider.notifier)
                                      .skipDose(log.id!),
                                  child: const Text('Skip'),
                                ),
                                PopupMenuButton<int>(
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 5, child: Text('Snooze 5 min')),
                                    PopupMenuItem(value: 10, child: Text('Snooze 10 min')),
                                    PopupMenuItem(value: 30, child: Text('Snooze 30 min')),
                                  ],
                                  onSelected: (minutes) => ref
                                      .read(appControllerProvider.notifier)
                                      .snoozeDose(log.id!, minutes),
                                  child: const Chip(label: Text('Snooze')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
