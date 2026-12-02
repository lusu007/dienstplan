import 'package:dienstplan/core/utils/calendar_date_math.dart';
import 'package:dienstplan/domain/entities/schedule.dart';
import 'package:dienstplan/domain/value_objects/date_range.dart';

class ScheduleMergeService {
  // Upsert by unique schedule key (date + dutyGroup + config):
  // - Keeps all existing items not present in incoming
  // - Replaces existing matches with incoming
  List<Schedule> upsertByKey({
    required List<Schedule> existing,
    required List<Schedule> incoming,
  }) {
    if (existing.isEmpty) return List<Schedule>.from(incoming);
    if (incoming.isEmpty) return List<Schedule>.from(existing);

    // O(n + m) using map keyed by composite schedule identity
    final Map<String, Schedule> byKey = <String, Schedule>{};
    for (final Schedule s in existing) {
      byKey[_keyOf(s)] = s;
    }
    for (final Schedule s in incoming) {
      byKey[_keyOf(s)] = s; // replace or insert
    }
    return byKey.values.toList(growable: false);
  }

  List<Schedule> mergeOutsideRange({
    required List<Schedule> existing,
    required List<Schedule> incoming,
    required DateRange range,
  }) {
    final List<Schedule> merged = <Schedule>[];
    final Set<String> mergedKeys = <String>{};

    for (final Schedule oldItem in existing) {
      if (!range.containsDate(oldItem.date)) {
        merged.add(oldItem);
        mergedKeys.add(_keyOf(oldItem));
      }
    }

    for (final Schedule newItem in incoming) {
      final String key = _keyOf(newItem);
      if (mergedKeys.add(key)) {
        merged.add(newItem);
      }
    }

    return merged;
  }

  // Merge that preserves existing items inside range for other configs,
  // and replaces only items belonging to the given replaceConfigName.
  List<Schedule> mergeReplacingConfigInRange({
    required List<Schedule> existing,
    required List<Schedule> incoming,
    required DateRange range,
    required String replaceConfigName,
  }) {
    // Match SQLite's date_ymd bounds, independent of time and UTC/local storage.
    final DateTime start = utcCalendarDateOnly(range.start);
    final DateTime end = utcCalendarDateOnly(range.end);
    final Map<String, Schedule> result = <String, Schedule>{};
    for (final Schedule s in existing) {
      final DateTime day = utcCalendarDateOnly(s.date);
      final bool inRange = !day.isBefore(start) && !day.isAfter(end);
      if (!(inRange && s.configName == replaceConfigName)) {
        // keep all outside the replace window or different config
        result[_keyOf(s)] = s;
      }
    }
    for (final Schedule s in incoming) {
      result[_keyOf(s)] = s;
    }
    return result.values.toList(growable: false);
  }

  List<Schedule> deduplicate(List<Schedule> schedules) {
    if (schedules.isEmpty) return const <Schedule>[];
    final Map<String, Schedule> byKey = <String, Schedule>{};
    for (final Schedule s in schedules) {
      byKey[_keyOf(s)] = s;
    }
    return byKey.values.toList(growable: false);
  }

  /// Removes schedules outside the specified date range to prevent memory accumulation
  /// Always preserves the month containing the selected day ±1 month for off days
  List<Schedule> cleanupOldSchedules({
    required List<Schedule> schedules,
    required DateTime currentDate,
    required int monthsToKeep,
    DateTime? selectedDay,
  }) {
    if (schedules.isEmpty) return [];

    final List<Schedule> userDefined = schedules
        .where((Schedule s) => s.isUserDefined)
        .toList(growable: false);
    final List<Schedule> officialOnly = schedules
        .where((Schedule s) => !s.isUserDefined)
        .toList(growable: false);

    // Sort schedules by date ascending (only if not already sorted)
    List<Schedule> sortedSchedules;
    if (_isAlreadySorted(officialOnly)) {
      sortedSchedules = officialOnly;
    } else {
      sortedSchedules = List<Schedule>.from(officialOnly)
        ..sort((Schedule a, Schedule b) => a.date.compareTo(b.date));
    }

    final DateTime cutoffDate = DateTime(
      currentDate.year,
      currentDate.month - monthsToKeep,
      1,
    );

    // Binary search for cutoffDate
    final int cutoffIdx = _lowerBound(sortedSchedules, cutoffDate);

    // Collect indices to keep
    final Set<int> keepIndices = <int>{};

    // Keep all schedules after or at cutoffDate
    for (int i = cutoffIdx; i < sortedSchedules.length; i++) {
      keepIndices.add(i);
    }

    // If there's a selected day, ensure its month ±1 is always preserved
    if (selectedDay != null) {
      final selectedMonth = DateTime(selectedDay.year, selectedDay.month, 1);
      final selectedMonthStart = DateTime(
        selectedMonth.year,
        selectedMonth.month - 1,
        1,
      );
      // selectedMonthEnd is the last day of the month after selectedMonth
      final selectedMonthEnd = DateTime(
        selectedMonth.year,
        selectedMonth.month + 2,
        0,
      );

      // Find lower and upper bounds for the selected month window
      final int startIdx = _lowerBound(sortedSchedules, selectedMonthStart);
      final int endIdx = _upperBound(sortedSchedules, selectedMonthEnd);

      for (int i = startIdx; i < endIdx; i++) {
        keepIndices.add(i);
      }
    }

    // Return only the kept schedules, preserving original order as much as possible
    final sortedIndices = keepIndices.toList()..sort();
    final List<Schedule> cleanedOfficial = sortedIndices
        .map((int i) => sortedSchedules[i])
        .toList();
    return <Schedule>[...userDefined, ...cleanedOfficial];
  }

  /// Returns the first index where schedule.date >= target
  int _lowerBound(List<Schedule> schedules, DateTime target) {
    int low = 0;
    int high = schedules.length;
    while (low < high) {
      final int mid = low + ((high - low) >> 1);
      if (schedules[mid].date.isBefore(target)) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  /// Returns the first index where schedule.date > target
  int _upperBound(List<Schedule> schedules, DateTime target) {
    int low = 0;
    int high = schedules.length;
    while (low < high) {
      final int mid = low + ((high - low) >> 1);
      if (!schedules[mid].date.isAfter(target)) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  String _keyOf(Schedule s) {
    final DateTime d = s.date;
    return '${d.year}-${d.month}-${d.day}|${s.configName}|${s.dutyGroupName}|${s.dutyTypeId}|${s.service}';
  }

  /// Checks if the schedules list is already sorted by date in ascending order
  bool _isAlreadySorted(List<Schedule> schedules) {
    if (schedules.length <= 1) return true;

    for (int i = 1; i < schedules.length; i++) {
      if (schedules[i - 1].date.isAfter(schedules[i].date)) {
        return false;
      }
    }
    return true;
  }
}
