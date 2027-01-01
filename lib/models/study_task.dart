enum TaskCategory {
  gate,
  dsa,
  custom;

  String get label {
    switch (this) {
      case TaskCategory.gate:
        return 'GATE';
      case TaskCategory.dsa:
        return 'DSA';
      case TaskCategory.custom:
        return 'Custom';
    }
  }

  static TaskCategory fromName(String? value) {
    return TaskCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => TaskCategory.custom,
    );
  }
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String _dateKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime? _parseDateKey(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

class StudyTask {
  const StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.durationMinutes,
    required this.category,
    this.subtitle = '',
    this.isFromTimetable = false,
    this.isOptionalForWeekendCap = false,
    this.isCompleted = false,
    this.startDate,
    this.endDate,
    this.excludedDateKeys = const {},
  });

  final String id;
  final String title;
  final String subject;
  final String subtitle;
  final int durationMinutes;
  final TaskCategory category;
  final bool isFromTimetable;
  final bool isOptionalForWeekendCap;
  final bool isCompleted;
  final DateTime? startDate;
  final DateTime? endDate;
  final Set<String> excludedDateKeys;

  double get durationHours => durationMinutes / 60.0;

  bool get isMultiDay {
    if (startDate == null || endDate == null) return false;
    final s = _dateOnly(startDate!);
    final e = _dateOnly(endDate!);
    return s.isBefore(e);
  }

  int get totalRangeDays {
    if (startDate == null || endDate == null) return 1;
    final s = _dateOnly(startDate!);
    final e = _dateOnly(endDate!);
    return e.difference(s).inDays + 1;
  }

  bool appliesToDate(DateTime date) {
    final target = _dateOnly(date);
    if (excludedDateKeys.contains(_dateKey(target))) {
      return false;
    }
    if (startDate == null || endDate == null) {
      return true;
    }
    final s = _dateOnly(startDate!);
    final e = _dateOnly(endDate!);
    return !target.isBefore(s) && !target.isAfter(e);
  }

  String get formattedDuration {
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    if (hours > 0 && mins > 0) {
      return '${hours}h ${mins}m';
    }
    if (hours > 0) {
      return '${hours}h';
    }
    return '${mins}m';
  }

  StudyTask copyWith({
    String? id,
    String? title,
    String? subject,
    String? subtitle,
    int? durationMinutes,
    TaskCategory? category,
    bool? isFromTimetable,
    bool? isOptionalForWeekendCap,
    bool? isCompleted,
    DateTime? startDate,
    DateTime? endDate,
    Set<String>? excludedDateKeys,
  }) {
    return StudyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      subtitle: subtitle ?? this.subtitle,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      category: category ?? this.category,
      isFromTimetable: isFromTimetable ?? this.isFromTimetable,
      isOptionalForWeekendCap:
          isOptionalForWeekendCap ?? this.isOptionalForWeekendCap,
      isCompleted: isCompleted ?? this.isCompleted,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      excludedDateKeys: excludedDateKeys ?? this.excludedDateKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'subtitle': subtitle,
      'durationMinutes': durationMinutes,
      'category': category.name,
      'isFromTimetable': isFromTimetable,
      'isOptionalForWeekendCap': isOptionalForWeekendCap,
      if (startDate != null) 'startDate': _dateKey(_dateOnly(startDate!)),
      if (endDate != null) 'endDate': _dateKey(_dateOnly(endDate!)),
      if (excludedDateKeys.isNotEmpty)
        'excludedDateKeys': excludedDateKeys.toList(),
    };
  }

  factory StudyTask.fromJson(
    Map<String, dynamic> json, {
    DateTime? fallbackDate,
  }) {
    final start = _parseDateKey(json['startDate'] as String?) ??
        (fallbackDate != null ? _dateOnly(fallbackDate) : null);
    final end = _parseDateKey(json['endDate'] as String?) ?? start;
    final excludedRaw = json['excludedDateKeys'] as List<dynamic>?;
    return StudyTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled task',
      subject: json['subject'] as String? ?? 'Other',
      subtitle: json['subtitle'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 60,
      category: TaskCategory.fromName(json['category'] as String?),
      isFromTimetable: json['isFromTimetable'] as bool? ?? false,
      isOptionalForWeekendCap:
          json['isOptionalForWeekendCap'] as bool? ?? false,
      startDate: start,
      endDate: end,
      excludedDateKeys: excludedRaw != null
          ? excludedRaw.map((e) => e.toString()).toSet()
          : const {},
    );
  }
}

class DayProgress {
  const DayProgress({
    required this.totalTasks,
    required this.completedTasks,
    required this.plannedMinutes,
    required this.completedMinutes,
    required this.gateMinutes,
    required this.gateCompletedMinutes,
    required this.dsaMinutes,
    required this.dsaCompletedMinutes,
    required this.customMinutes,
    required this.customCompletedMinutes,
    required this.customTaskCount,
  });

  final int totalTasks;
  final int completedTasks;
  final int plannedMinutes;
  final int completedMinutes;
  final int gateMinutes;
  final int gateCompletedMinutes;
  final int dsaMinutes;
  final int dsaCompletedMinutes;
  final int customMinutes;
  final int customCompletedMinutes;
  final int customTaskCount;

  double get taskRatio => totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
  double get timeRatio =>
      plannedMinutes == 0 ? 0.0 : completedMinutes / plannedMinutes;
  bool get isFullyDone => totalTasks > 0 && completedTasks == totalTasks;
  bool get hasProgress => completedTasks > 0 && completedTasks < totalTasks;
}

class PeriodProgress {
  const PeriodProgress({
    required this.totals,
    required this.totalDays,
    required this.activeDays,
    required this.completedDays,
  });

  final DayProgress totals;
  final int totalDays;
  final int activeDays;
  final int completedDays;
}
