enum DoseStatus { pending, taken, skipped, missed }

class DoseLog {
  DoseLog({
    required this.id,
    required this.medicationId,
    required this.scheduledTime,
    this.actualTime,
    this.status = DoseStatus.pending,
  });

  final int? id;
  final int medicationId;
  final DateTime scheduledTime;
  final DateTime? actualTime;
  final DoseStatus status;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'scheduled_time': scheduledTime.toIso8601String(),
      'actual_time': actualTime?.toIso8601String(),
      'status': status.name,
    };
  }

  factory DoseLog.fromMap(Map<String, Object?> map) {
    return DoseLog(
      id: map['id'] as int?,
      medicationId: map['medication_id'] as int,
      scheduledTime: DateTime.parse(map['scheduled_time'] as String),
      actualTime: map['actual_time'] == null
          ? null
          : DateTime.parse(map['actual_time'] as String),
      status: DoseStatus.values.firstWhere((s) => s.name == map['status']),
    );
  }

  DoseLog copyWith({
    DateTime? scheduledTime,
    DateTime? actualTime,
    DoseStatus? status,
  }) {
    return DoseLog(
      id: id,
      medicationId: medicationId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      actualTime: actualTime ?? this.actualTime,
      status: status ?? this.status,
    );
  }
}
