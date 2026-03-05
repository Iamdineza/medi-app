import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dose_log.dart';
import '../models/medication.dart';
import '../models/schedule_entry.dart';
import '../services/database_service.dart';
import '../services/medication_repository.dart';
import '../services/scheduling_service.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

final schedulingServiceProvider = Provider<SchedulingService>((ref) {
  return SchedulingService();
});

final medicationRepositoryProvider = Provider<MedicationRepository>((ref) {
  return MedicationRepository(
    ref.watch(databaseServiceProvider),
    ref.watch(schedulingServiceProvider),
  );
});

class AppState {
  const AppState({
    this.medications = const [],
    this.todayLogs = const [],
    this.medicationById = const {},
    this.schedules = const {},
  });

  final List<Medication> medications;
  final List<DoseLog> todayLogs;
  final Map<int, Medication> medicationById;
  final Map<int, List<ScheduleEntry>> schedules;

  AppState copyWith({
    List<Medication>? medications,
    List<DoseLog>? todayLogs,
    Map<int, Medication>? medicationById,
    Map<int, List<ScheduleEntry>>? schedules,
  }) {
    return AppState(
      medications: medications ?? this.medications,
      todayLogs: todayLogs ?? this.todayLogs,
      medicationById: medicationById ?? this.medicationById,
      schedules: schedules ?? this.schedules,
    );
  }
}

class AppController extends StateNotifier<AsyncValue<AppState>> {
  AppController(this._repo) : super(const AsyncValue.loading()) {
    refresh();
  }

  final MedicationRepository _repo;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    await _repo.markMissedOlderThan60Minutes();

    final meds = await _repo.getMedications();
    final logs = await _repo.getDoseLogsForDay(DateTime.now());
    final map = await _repo.medicationLookup();
    final schedules = <int, List<ScheduleEntry>>{};
    for (final med in meds) {
      if (med.id == null) continue;
      schedules[med.id!] = await _repo.getSchedulesForMedication(med.id!);
    }

    state = AsyncValue.data(AppState(
      medications: meds,
      todayLogs: logs,
      medicationById: map,
      schedules: schedules,
    ));
  }

  Future<void> createMedication(
    Medication medication,
    List<DateTime> fixedTimes,
  ) async {
    await _repo.createMedication(medication: medication, fixedTimes: fixedTimes);
    await refresh();
  }

  Future<void> updateMedication(
    Medication medication,
    List<DateTime> fixedTimes,
  ) async {
    await _repo.updateMedication(medication: medication, fixedTimes: fixedTimes);
    await refresh();
  }

  Future<void> deleteMedication(int medicationId) async {
    await _repo.deleteMedication(medicationId);
    await refresh();
  }

  Future<void> markTaken(int doseLogId) async {
    await _repo.setDoseStatus(doseLogId, DoseStatus.taken);
    await refresh();
  }

  Future<void> skipDose(int doseLogId) async {
    await _repo.setDoseStatus(doseLogId, DoseStatus.skipped);
    await refresh();
  }

  Future<void> snoozeDose(int doseLogId, int minutes) async {
    await _repo.snoozeDose(doseLogId, minutes);
    await refresh();
  }
}

final appControllerProvider =
    StateNotifierProvider<AppController, AsyncValue<AppState>>((ref) {
  return AppController(ref.watch(medicationRepositoryProvider));
});

final nextDoseProvider = Provider<DoseLog?>((ref) {
  final state = ref.watch(appControllerProvider).valueOrNull;
  if (state == null) return null;
  final now = DateTime.now();
  final pending = state.todayLogs.where(
    (l) => l.status == DoseStatus.pending && l.scheduledTime.isAfter(now),
  );
  if (pending.isEmpty) return null;
  return pending.reduce((a, b) => a.scheduledTime.isBefore(b.scheduledTime) ? a : b);
});

final todayProgressProvider = Provider<String>((ref) {
  final state = ref.watch(appControllerProvider).valueOrNull;
  if (state == null || state.todayLogs.isEmpty) return '0 / 0 doses';
  final taken = state.todayLogs.where((l) => l.status == DoseStatus.taken).length;
  return '$taken / ${state.todayLogs.length} doses';
});

final dailyAdherenceProvider = Provider<double>((ref) {
  final state = ref.watch(appControllerProvider).valueOrNull;
  if (state == null || state.todayLogs.isEmpty) return 0;
  final taken = state.todayLogs.where((l) => l.status == DoseStatus.taken).length;
  return taken / state.todayLogs.length;
});
