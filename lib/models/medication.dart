enum EyeSide { left, right, both }

enum ScheduleMode { fixedTimes, interval }

class Medication {
  Medication({
    required this.id,
    required this.name,
    required this.type,
    required this.eye,
    required this.frequencyPerDay,
    required this.scheduleMode,
    required this.startDate,
    this.endDate,
    this.notes,
    this.intervalHours,
  });

  final int? id;
  final String name;
  final String type;
  final EyeSide eye;
  final int frequencyPerDay;
  final ScheduleMode scheduleMode;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final int? intervalHours;

  String get eyeLabel => switch (eye) {
        EyeSide.left => 'Left',
        EyeSide.right => 'Right',
        EyeSide.both => 'Both',
      };

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'eye': eye.name,
      'frequency_per_day': frequencyPerDay,
      'schedule_mode': scheduleMode.name,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'notes': notes,
      'interval_hours': intervalHours,
    };
  }

  factory Medication.fromMap(Map<String, Object?> map) {
    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      eye: EyeSide.values.firstWhere((e) => e.name == map['eye']),
      frequencyPerDay: map['frequency_per_day'] as int,
      scheduleMode: ScheduleMode.values
          .firstWhere((e) => e.name == map['schedule_mode']),
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: map['end_date'] == null
          ? null
          : DateTime.parse(map['end_date'] as String),
      notes: map['notes'] as String?,
      intervalHours: map['interval_hours'] as int?,
    );
  }
}
