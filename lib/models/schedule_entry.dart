class ScheduleEntry {
  ScheduleEntry({
    required this.id,
    required this.medicationId,
    required this.time,
  });

  final int? id;
  final int medicationId;
  final DateTime time;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'time': time.toIso8601String(),
    };
  }

  factory ScheduleEntry.fromMap(Map<String, Object?> map) {
    return ScheduleEntry(
      id: map['id'] as int?,
      medicationId: map['medication_id'] as int,
      time: DateTime.parse(map['time'] as String),
    );
  }
}
