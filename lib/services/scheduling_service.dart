import '../models/medication.dart';

class SchedulingService {
  List<DateTime> generateForDay({
    required Medication medication,
    required DateTime day,
    List<DateTime> fixedTimes = const [],
  }) {
    final base = DateTime(day.year, day.month, day.day);
    if (medication.scheduleMode == ScheduleMode.fixedTimes) {
      return fixedTimes
          .map((t) => DateTime(base.year, base.month, base.day, t.hour, t.minute))
          .toList()
        ..sort();
    }

    final interval = medication.intervalHours ?? 4;
    final List<DateTime> times = [];
    var current = DateTime(base.year, base.month, base.day, 8);
    while (current.day == base.day) {
      times.add(current);
      current = current.add(Duration(hours: interval));
    }
    return times;
  }
}
