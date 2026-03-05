import 'package:sqflite/sqflite.dart';

import '../models/dose_log.dart';
import '../models/medication.dart';
import '../models/schedule_entry.dart';
import 'database_service.dart';
import 'scheduling_service.dart';

class MedicationRepository {
  MedicationRepository(this._databaseService, this._schedulingService);

  final DatabaseService _databaseService;
  final SchedulingService _schedulingService;

  Future<List<Medication>> getMedications() async {
    final db = await _databaseService.db;
    final rows = await db.query('medication', orderBy: 'id DESC');
    return rows.map(Medication.fromMap).toList();
  }

  Future<List<ScheduleEntry>> getSchedulesForMedication(int medicationId) async {
    final db = await _databaseService.db;
    final rows = await db.query(
      'schedule',
      where: 'medication_id = ?',
      whereArgs: [medicationId],
      orderBy: 'time ASC',
    );
    return rows.map(ScheduleEntry.fromMap).toList();
  }

  Future<int> createMedication({
    required Medication medication,
    required List<DateTime> fixedTimes,
  }) async {
    final db = await _databaseService.db;
    return db.transaction((txn) async {
      final medId = await txn.insert('medication', medication.toMap());
      await _refreshSchedulesAndLogs(
        txn,
        medication.copyWithId(medId),
        fixedTimes,
      );
      return medId;
    });
  }

  Future<void> updateMedication({
    required Medication medication,
    required List<DateTime> fixedTimes,
  }) async {
    final db = await _databaseService.db;
    if (medication.id == null) return;
    await db.transaction((txn) async {
      await txn.update(
        'medication',
        medication.toMap(),
        where: 'id = ?',
        whereArgs: [medication.id],
      );
      await txn.delete('schedule',
          where: 'medication_id = ?', whereArgs: [medication.id]);
      await txn.delete('dose_log',
          where: 'medication_id = ? AND status = ?',
          whereArgs: [medication.id, DoseStatus.pending.name]);
      await _refreshSchedulesAndLogs(txn, medication, fixedTimes);
    });
  }

  Future<void> deleteMedication(int medicationId) async {
    final db = await _databaseService.db;
    await db.delete('medication', where: 'id = ?', whereArgs: [medicationId]);
    await db.delete('schedule', where: 'medication_id = ?', whereArgs: [medicationId]);
    await db.delete('dose_log', where: 'medication_id = ?', whereArgs: [medicationId]);
  }

  Future<List<DoseLog>> getDoseLogsForDay(DateTime day) async {
    final db = await _databaseService.db;
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));

    final rows = await db.query(
      'dose_log',
      where: 'scheduled_time >= ? AND scheduled_time < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'scheduled_time ASC',
    );

    return rows.map(DoseLog.fromMap).toList();
  }

  Future<void> setDoseStatus(int doseLogId, DoseStatus status) async {
    final db = await _databaseService.db;
    await db.update(
      'dose_log',
      {
        'status': status.name,
        'actual_time': status == DoseStatus.taken
            ? DateTime.now().toIso8601String()
            : null,
      },
      where: 'id = ?',
      whereArgs: [doseLogId],
    );
  }

  Future<void> snoozeDose(int doseLogId, int minutes) async {
    final db = await _databaseService.db;
    final rows = await db.query('dose_log', where: 'id = ?', whereArgs: [doseLogId]);
    if (rows.isEmpty) return;
    final log = DoseLog.fromMap(rows.first);
    final next = log.scheduledTime.add(Duration(minutes: minutes));
    await db.update(
      'dose_log',
      {'scheduled_time': next.toIso8601String(), 'status': DoseStatus.pending.name},
      where: 'id = ?',
      whereArgs: [doseLogId],
    );
  }

  Future<void> markMissedOlderThan60Minutes() async {
    final db = await _databaseService.db;
    final threshold = DateTime.now().subtract(const Duration(minutes: 60));
    await db.update(
      'dose_log',
      {'status': DoseStatus.missed.name},
      where: 'status = ? AND scheduled_time <= ?',
      whereArgs: [DoseStatus.pending.name, threshold.toIso8601String()],
    );
  }

  Future<Map<int, Medication>> medicationLookup() async {
    final meds = await getMedications();
    return {for (final m in meds) if (m.id != null) m.id!: m};
  }

  Future<void> _refreshSchedulesAndLogs(
    Transaction txn,
    Medication medication,
    List<DateTime> fixedTimes,
  ) async {
    final start = DateTime(
      medication.startDate.year,
      medication.startDate.month,
      medication.startDate.day,
    );
    final endDate = medication.endDate ?? start.add(const Duration(days: 6));
    final end = DateTime(endDate.year, endDate.month, endDate.day);

    for (var day = start;
        !day.isAfter(end);
        day = day.add(const Duration(days: 1))) {
      final slots = _schedulingService.generateForDay(
        medication: medication,
        day: day,
        fixedTimes: fixedTimes,
      );

      for (final slot in slots) {
        await txn.insert('schedule', {
          'medication_id': medication.id,
          'time': slot.toIso8601String(),
        });
        await txn.insert('dose_log', {
          'medication_id': medication.id,
          'scheduled_time': slot.toIso8601String(),
          'status': DoseStatus.pending.name,
          'actual_time': null,
        });
      }
    }
  }
}

extension on Medication {
  Medication copyWithId(int id) {
    return Medication(
      id: id,
      name: name,
      type: type,
      eye: eye,
      frequencyPerDay: frequencyPerDay,
      scheduleMode: scheduleMode,
      startDate: startDate,
      endDate: endDate,
      notes: notes,
      intervalHours: intervalHours,
    );
  }
}
