import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/weekly_timetable.dart';
import '../models/study_task.dart';

class StudyStore extends ChangeNotifier {
  StudyStore(this._prefs) {
    _load();
  }

  static const _completedKey = 'study_completed_task_ids_v1';
  static const _customTasksV1Key = 'study_custom_tasks_v1';
  static const _customTasksV2Key = 'study_custom_tasks_v2';
  static const _weekendCapKey = 'study_weekend_ten_hour_cap_v1';
  static const _darkModeKey = 'study_dark_mode_v1';

  final SharedPreferences _prefs;

  final Set<String> _completedIds = {};
  final List<StudyTask> _customTasks = [];
  bool _weekendTenHourCap = false;
  bool _isDarkMode = false;

  bool get weekendTenHourCap => _weekendTenHourCap;
  bool get isDarkMode => _isDarkMode;

  String _completionKey(String dateKey, String taskId) => '$dateKey::$taskId';

  DateTime? _parseDateKey(String raw) {
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  void _load() {
    final completedList = _prefs.getStringList(_completedKey) ?? const [];
    _completedIds
      ..clear()
      ..addAll(completedList);

    _weekendTenHourCap = _prefs.getBool(_weekendCapKey) ?? false;
    _isDarkMode = _prefs.getBool(_darkModeKey) ?? false;

    _customTasks.clear();
    final rawV2 = _prefs.getString(_customTasksV2Key);
    if (rawV2 != null && rawV2.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawV2) as List<dynamic>;
        for (final entry in decoded) {
          _customTasks.add(
            StudyTask.fromJson(entry as Map<String, dynamic>),
          );
        }
        return;
      } catch (_) {
        // Fall through to v1 migration attempt if v2 is corrupted.
      }
    }

    // Backward-compatible migration from v1 date-map format.
    final rawV1 = _prefs.getString(_customTasksV1Key);
    if (rawV1 != null && rawV1.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawV1) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          final fallbackDate = _parseDateKey(entry.key);
          final items = (entry.value as List<dynamic>).map(
            (e) => StudyTask.fromJson(
              e as Map<String, dynamic>,
              fallbackDate: fallbackDate,
            ),
          );
          _customTasks.addAll(items);
        }
      } catch (_) {
        // Ignore malformed local state and start fresh.
      }
    }
  }

  Future<void> _saveCompleted() async {
    await _prefs.setStringList(_completedKey, _completedIds.toList());
  }

  Future<void> _saveCustomTasks() async {
    final payload = _customTasks.map((t) => t.toJson()).toList();
    await _prefs.setString(_customTasksV2Key, jsonEncode(payload));
  }

  List<StudyTask> tasksForDate(DateTime date) {
    final normalized = normalizeDate(date);
    final key = formatDateKey(normalized);
    final scheduled = isCourseActiveOn(normalized)
        ? scheduledTasksForTemplate(
            templateForDate(normalized),
            weekendTenHourCap: _weekendTenHourCap,
          )
        : const <StudyTask>[];
    final custom = _customTasks.where((t) => t.appliesToDate(normalized));

    return [
      for (final task in scheduled)
        task.copyWith(
          isCompleted: _completedIds.contains(_completionKey(key, task.id)),
        ),
      for (final task in custom)
        task.copyWith(
          isCompleted: _completedIds.contains(_completionKey(key, task.id)),
        ),
    ];
  }

  int customTaskCountForDate(DateTime date) {
    final normalized = normalizeDate(date);
    return _customTasks.where((t) => t.appliesToDate(normalized)).length;
  }

  Future<void> toggleTask(DateTime date, String taskId) async {
    final key = _completionKey(formatDateKey(normalizeDate(date)), taskId);
    if (_completedIds.contains(key)) {
      _completedIds.remove(key);
    } else {
      _completedIds.add(key);
    }
    notifyListeners();
    await _saveCompleted();
  }

  Future<void> addCustomTask(
    DateTime startDate, {
    DateTime? endDate,
    required String title,
    required String subject,
    required int durationMinutes,
    required TaskCategory category,
    String subtitle = '',
  }) async {
    final s = normalizeDate(startDate);
    final rawEnd = endDate != null ? normalizeDate(endDate) : s;
    final e = rawEnd.isBefore(s) ? s : rawEnd;

    final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';
    final task = StudyTask(
      id: id,
      title: title.trim(),
      subject: subject.trim().isEmpty ? 'Other' : subject.trim(),
      subtitle: subtitle.trim(),
      durationMinutes: durationMinutes,
      category: category,
      isFromTimetable: false,
      startDate: s,
      endDate: e,
    );
    _customTasks.add(task);
    notifyListeners();
    await _saveCustomTasks();
  }

  Future<void> updateCustomTask(StudyTask updated) async {
    final idx = _customTasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    final s = updated.startDate != null
        ? normalizeDate(updated.startDate!)
        : null;
    var e = updated.endDate != null ? normalizeDate(updated.endDate!) : s;
    if (s != null && e != null && e.isBefore(s)) {
      e = s;
    }
    _customTasks[idx] = updated.copyWith(
      isFromTimetable: false,
      startDate: s,
      endDate: e,
    );
    notifyListeners();
    await _saveCustomTasks();
  }

  /// Removes a custom task completely across all dates in its range.
  Future<void> deleteCustomTask(String taskId) async {
    _customTasks.removeWhere((t) => t.id == taskId);
    _completedIds.removeWhere((id) => id.endsWith('::$taskId'));
    notifyListeners();
    await Future.wait([_saveCustomTasks(), _saveCompleted()]);
  }

  /// Excludes a repeating (multi-day) custom task from a single date only.
  Future<void> excludeCustomTaskForDate(String taskId, DateTime date) async {
    final idx = _customTasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _customTasks[idx];
    final key = formatDateKey(normalizeDate(date));
    final updatedExcluded = {...task.excludedDateKeys, key};

    // Check if any date remains active in the task's range.
    bool hasRemaining = false;
    if (task.startDate != null && task.endDate != null) {
      var cursor = normalizeDate(task.startDate!);
      final end = normalizeDate(task.endDate!);
      while (!cursor.isAfter(end)) {
        if (!updatedExcluded.contains(formatDateKey(cursor))) {
          hasRemaining = true;
          break;
        }
        cursor = cursor.add(const Duration(days: 1));
      }
    }

    if (!hasRemaining) {
      await deleteCustomTask(taskId);
      return;
    }

    _customTasks[idx] = task.copyWith(excludedDateKeys: updatedExcluded);
    _completedIds.remove(_completionKey(key, taskId));
    notifyListeners();
    await Future.wait([_saveCustomTasks(), _saveCompleted()]);
  }

  Future<void> resetDayProgress(DateTime date) async {
    final keyPrefix = '${formatDateKey(normalizeDate(date))}::';
    _completedIds.removeWhere((id) => id.startsWith(keyPrefix));
    notifyListeners();
    await _saveCompleted();
  }

  Future<void> setWeekendTenHourCap(bool enabled) async {
    if (_weekendTenHourCap == enabled) return;
    _weekendTenHourCap = enabled;
    notifyListeners();
    await _prefs.setBool(_weekendCapKey, enabled);
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _prefs.setBool(_darkModeKey, _isDarkMode);
  }

  DayProgress dayProgress(DateTime date) {
    final tasks = tasksForDate(date);
    int completedTasks = 0;
    int plannedMinutes = 0;
    int completedMinutes = 0;
    int gateMinutes = 0;
    int gateCompletedMinutes = 0;
    int dsaMinutes = 0;
    int dsaCompletedMinutes = 0;
    int customMinutes = 0;
    int customCompletedMinutes = 0;
    int customCount = 0;

    for (final task in tasks) {
      plannedMinutes += task.durationMinutes;
      if (task.isCompleted) {
        completedTasks++;
        completedMinutes += task.durationMinutes;
      }
      if (!task.isFromTimetable) {
        customCount++;
        customMinutes += task.durationMinutes;
        if (task.isCompleted) {
          customCompletedMinutes += task.durationMinutes;
        }
      } else if (task.category == TaskCategory.gate) {
        gateMinutes += task.durationMinutes;
        if (task.isCompleted) {
          gateCompletedMinutes += task.durationMinutes;
        }
      } else if (task.category == TaskCategory.dsa) {
        dsaMinutes += task.durationMinutes;
        if (task.isCompleted) {
          dsaCompletedMinutes += task.durationMinutes;
        }
      }
    }

    return DayProgress(
      totalTasks: tasks.length,
      completedTasks: completedTasks,
      plannedMinutes: plannedMinutes,
      completedMinutes: completedMinutes,
      gateMinutes: gateMinutes,
      gateCompletedMinutes: gateCompletedMinutes,
      dsaMinutes: dsaMinutes,
      dsaCompletedMinutes: dsaCompletedMinutes,
      customMinutes: customMinutes,
      customCompletedMinutes: customCompletedMinutes,
      customTaskCount: customCount,
    );
  }

  PeriodProgress _aggregateRange(DateTime start, int dayCount) {
    int totalTasks = 0;
    int completedTasks = 0;
    int plannedMinutes = 0;
    int completedMinutes = 0;
    int gateMinutes = 0;
    int gateCompletedMinutes = 0;
    int dsaMinutes = 0;
    int dsaCompletedMinutes = 0;
    int customMinutes = 0;
    int customCompletedMinutes = 0;
    int customTaskCount = 0;
    int activeDays = 0;
    int completedDays = 0;

    for (int i = 0; i < dayCount; i++) {
      final p = dayProgress(start.add(Duration(days: i)));
      totalTasks += p.totalTasks;
      completedTasks += p.completedTasks;
      plannedMinutes += p.plannedMinutes;
      completedMinutes += p.completedMinutes;
      gateMinutes += p.gateMinutes;
      gateCompletedMinutes += p.gateCompletedMinutes;
      dsaMinutes += p.dsaMinutes;
      dsaCompletedMinutes += p.dsaCompletedMinutes;
      customMinutes += p.customMinutes;
      customCompletedMinutes += p.customCompletedMinutes;
      customTaskCount += p.customTaskCount;
      if (p.completedTasks > 0) activeDays++;
      if (p.isFullyDone) completedDays++;
    }

    return PeriodProgress(
      totals: DayProgress(
        totalTasks: totalTasks,
        completedTasks: completedTasks,
        plannedMinutes: plannedMinutes,
        completedMinutes: completedMinutes,
        gateMinutes: gateMinutes,
        gateCompletedMinutes: gateCompletedMinutes,
        dsaMinutes: dsaMinutes,
        dsaCompletedMinutes: dsaCompletedMinutes,
        customMinutes: customMinutes,
        customCompletedMinutes: customCompletedMinutes,
        customTaskCount: customTaskCount,
      ),
      totalDays: dayCount,
      activeDays: activeDays,
      completedDays: completedDays,
    );
  }

  DayProgress weekProgress(DateTime anchorDate) {
    return weekPeriodProgress(anchorDate).totals;
  }

  PeriodProgress weekPeriodProgress(DateTime anchorDate) {
    final monday = startOfWeek(anchorDate);
    return _aggregateRange(monday, 7);
  }

  PeriodProgress monthPeriodProgress(DateTime anchorDate) {
    final firstDay = DateTime(anchorDate.year, anchorDate.month, 1);
    final daysInMonth = DateTime(anchorDate.year, anchorDate.month + 1, 0).day;
    return _aggregateRange(firstDay, daysInMonth);
  }

  /// Consecutive days with at least one completed task ending today
  /// (or yesterday if today hasn't started yet).
  int activeStreak([DateTime? referenceDate]) {
    var cursor = normalizeDate(referenceDate ?? DateTime.now());
    if (dayProgress(cursor).completedTasks == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (dayProgress(cursor).completedTasks > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
