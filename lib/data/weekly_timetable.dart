import 'package:flutter/material.dart';

import '../models/study_task.dart';

class DayTimetableTemplate {
  const DayTimetableTemplate({
    required this.weekday,
    required this.dayName,
    required this.shortName,
    required this.dsaTopic,
    required this.subject1Summary,
    required this.subject2Summary,
    required this.tasks,
  });

  final int weekday;
  final String dayName;
  final String shortName;
  final String dsaTopic;
  final String subject1Summary;
  final String subject2Summary;
  final List<StudyTask> tasks;

  bool get isWeekend =>
      weekday == DateTime.saturday || weekday == DateTime.sunday;
}

class WeeklyHoursSummary {
  const WeeklyHoursSummary({
    required this.gateHours,
    required this.dsaHours,
  });

  final double gateHours;
  final double dsaHours;
  double get totalHours => gateHours + dsaHours;
}

/// First day the GATE + Placement DSA courses begin.
/// Dates before this day have no scheduled timetable tasks.
final DateTime courseStartDate = DateTime(2026, 12, 31);

bool isCourseActiveOn(DateTime date) {
  final normalized = normalizeDate(date);
  return !normalized.isBefore(courseStartDate);
}

DateTime normalizeDate(DateTime date) =>
    DateTime(date.year, date.month, date.day);

String formatDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatHours(double hours) {
  if (hours == hours.roundToDouble()) {
    return '${hours.toInt()}h';
  }
  return '${hours.toStringAsFixed(1)}h';
}

String formatMinutesAsHours(int minutes) => formatHours(minutes / 60.0);

DateTime startOfWeek(DateTime date) {
  final normalized = normalizeDate(date);
  return normalized.subtract(Duration(days: normalized.weekday - 1));
}

Color subjectColor(String subject) {
  switch (subject.toUpperCase()) {
    case 'OS':
      return const Color(0xFF2563EB); // Cobalt
    case 'DBMS':
      return const Color(0xFF7C3AED); // Violet
    case 'CN':
      return const Color(0xFF0891B2); // Cyan
    case 'DS':
      return const Color(0xFF16A34A); // Emerald
    case 'ALGORITHM':
    case 'ALGO':
      return const Color(0xFFE11D48); // Rose
    case 'DSA':
      return const Color(0xFFFF5A36); // Coral tangerine
    case 'REVISION':
      return const Color(0xFFD97706); // Warm amber
    default:
      return const Color(0xFF18181B); // Ink
  }
}

Color subjectPastelColor(String subject) {
  switch (subject.toUpperCase()) {
    case 'OS':
      return const Color(0xFFDBEAFE);
    case 'DBMS':
      return const Color(0xFFF3E8FF);
    case 'CN':
      return const Color(0xFFCFFAFE);
    case 'DS':
      return const Color(0xFFDCFCE7);
    case 'ALGORITHM':
    case 'ALGO':
      return const Color(0xFFFFE4E6);
    case 'DSA':
      return const Color(0xFFFFEDD5);
    case 'REVISION':
      return const Color(0xFFFEF08A);
    default:
      return const Color(0xFFFAF5EE);
  }
}

const List<String> availableSubjects = [
  'OS',
  'DBMS',
  'CN',
  'DS',
  'Algorithm',
  'DSA',
  'Revision',
  'Other',
];

const List<DayTimetableTemplate> weeklyTimetableTemplates = [
  DayTimetableTemplate(
    weekday: DateTime.monday,
    dayName: 'Monday',
    shortName: 'Mon',
    dsaTopic: 'Arrays',
    subject1Summary: 'OS – 1 lecture',
    subject2Summary: 'DBMS – 2 lectures',
    tasks: [
      StudyTask(
        id: 'mon_os_1',
        title: 'OS – Lecture 1',
        subject: 'OS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'mon_dbms_1',
        title: 'DBMS – Lecture 1',
        subject: 'DBMS',
        subtitle: 'GATE lecture (1 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'mon_dbms_2',
        title: 'DBMS – Lecture 2',
        subject: 'DBMS',
        subtitle: 'GATE lecture (2 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'mon_dsa',
        title: 'DSA Practice – Arrays',
        subject: 'DSA',
        subtitle: 'Placement coding & problem solving',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
  DayTimetableTemplate(
    weekday: DateTime.tuesday,
    dayName: 'Tuesday',
    shortName: 'Tue',
    dsaTopic: 'Strings',
    subject1Summary: 'CN – 1 lecture',
    subject2Summary: 'DS – 1 lecture',
    tasks: [
      StudyTask(
        id: 'tue_cn_1',
        title: 'CN – Lecture 1',
        subject: 'CN',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'tue_ds_1',
        title: 'DS – Lecture 1',
        subject: 'DS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'tue_dsa',
        title: 'DSA Practice – Strings',
        subject: 'DSA',
        subtitle: 'Placement coding & problem solving',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
  DayTimetableTemplate(
    weekday: DateTime.wednesday,
    dayName: 'Wednesday',
    shortName: 'Wed',
    dsaTopic: 'Searching & Sorting',
    subject1Summary: 'Algorithm – 1 lecture',
    subject2Summary: 'DBMS – 2 lectures',
    tasks: [
      StudyTask(
        id: 'wed_algo_1',
        title: 'Algorithm – Lecture 1',
        subject: 'Algorithm',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'wed_dbms_1',
        title: 'DBMS – Lecture 1',
        subject: 'DBMS',
        subtitle: 'GATE lecture (1 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'wed_dbms_2',
        title: 'DBMS – Lecture 2',
        subject: 'DBMS',
        subtitle: 'GATE lecture (2 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'wed_dsa',
        title: 'DSA Practice – Searching & Sorting',
        subject: 'DSA',
        subtitle: 'Placement coding & problem solving',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
  DayTimetableTemplate(
    weekday: DateTime.thursday,
    dayName: 'Thursday',
    shortName: 'Thu',
    dsaTopic: 'Linked List',
    subject1Summary: 'OS – 1 lecture',
    subject2Summary: 'CN – 1 lecture',
    tasks: [
      StudyTask(
        id: 'thu_os_1',
        title: 'OS – Lecture 1',
        subject: 'OS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'thu_cn_1',
        title: 'CN – Lecture 1',
        subject: 'CN',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'thu_dsa',
        title: 'DSA Practice – Linked List',
        subject: 'DSA',
        subtitle: 'Placement coding & problem solving',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
  DayTimetableTemplate(
    weekday: DateTime.friday,
    dayName: 'Friday',
    shortName: 'Fri',
    dsaTopic: 'Stack & Queue',
    subject1Summary: 'DS – 1 lecture',
    subject2Summary: 'Algorithm – 1 lecture',
    tasks: [
      StudyTask(
        id: 'fri_ds_1',
        title: 'DS – Lecture 1',
        subject: 'DS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'fri_algo_1',
        title: 'Algorithm – Lecture 1',
        subject: 'Algorithm',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'fri_dsa',
        title: 'DSA Practice – Stack & Queue',
        subject: 'DSA',
        subtitle: 'Placement coding & problem solving',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
  DayTimetableTemplate(
    weekday: DateTime.saturday,
    dayName: 'Saturday',
    shortName: 'Sat',
    dsaTopic: 'Recursion & Backtracking',
    subject1Summary: 'CN, OS, DS, Algorithm – 1 each + DBMS – 2',
    subject2Summary: '—',
    tasks: [
      StudyTask(
        id: 'sat_cn_1',
        title: 'CN – Lecture 1',
        subject: 'CN',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sat_os_1',
        title: 'OS – Lecture 1',
        subject: 'OS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sat_ds_1',
        title: 'DS – Lecture 1',
        subject: 'DS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sat_algo_1',
        title: 'Algorithm – Lecture 1',
        subject: 'Algorithm',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sat_dbms_1',
        title: 'DBMS – Lecture 1',
        subject: 'DBMS',
        subtitle: 'GATE lecture (1 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sat_dbms_2',
        title: 'DBMS – Lecture 2',
        subject: 'DBMS',
        subtitle: 'GATE lecture (2 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
        isOptionalForWeekendCap: true,
      ),
      StudyTask(
        id: 'sat_dsa',
        title: 'DSA Practice – Recursion & Backtracking',
        subject: 'DSA',
        subtitle: 'Placement coding & problem solving',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
  DayTimetableTemplate(
    weekday: DateTime.sunday,
    dayName: 'Sunday',
    shortName: 'Sun',
    dsaTopic: 'Trees + Weekly revision',
    subject1Summary: 'CN, OS, DS, Algorithm – 1 each + DBMS – 2',
    subject2Summary: '—',
    tasks: [
      StudyTask(
        id: 'sun_cn_1',
        title: 'CN – Lecture 1',
        subject: 'CN',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sun_os_1',
        title: 'OS – Lecture 1',
        subject: 'OS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sun_ds_1',
        title: 'DS – Lecture 1',
        subject: 'DS',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sun_algo_1',
        title: 'Algorithm – Lecture 1',
        subject: 'Algorithm',
        subtitle: 'GATE lecture',
        durationMinutes: 120,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sun_dbms_1',
        title: 'DBMS – Lecture 1',
        subject: 'DBMS',
        subtitle: 'GATE lecture (1 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
      ),
      StudyTask(
        id: 'sun_dbms_2',
        title: 'DBMS – Lecture 2',
        subject: 'DBMS',
        subtitle: 'GATE lecture (2 of 2)',
        durationMinutes: 60,
        category: TaskCategory.gate,
        isFromTimetable: true,
        isOptionalForWeekendCap: true,
      ),
      StudyTask(
        id: 'sun_dsa',
        title: 'DSA Practice – Trees + Weekly revision',
        subject: 'DSA',
        subtitle: 'Solve problems & revise solved questions',
        durationMinutes: 60,
        category: TaskCategory.dsa,
        isFromTimetable: true,
      ),
    ],
  ),
];

DayTimetableTemplate templateForDate(DateTime date) {
  return weeklyTimetableTemplates[date.weekday - 1];
}

List<StudyTask> scheduledTasksForTemplate(
  DayTimetableTemplate template, {
  required bool weekendTenHourCap,
}) {
  if (!weekendTenHourCap || !template.isWeekend) {
    return template.tasks;
  }
  return template.tasks
      .where((task) => !task.isOptionalForWeekendCap)
      .toList(growable: false);
}

WeeklyHoursSummary weeklyTargetSummary({required bool weekendTenHourCap}) {
  int gateMinutes = 0;
  int dsaMinutes = 0;
  for (final template in weeklyTimetableTemplates) {
    final tasks = scheduledTasksForTemplate(
      template,
      weekendTenHourCap: weekendTenHourCap,
    );
    for (final task in tasks) {
      if (task.category == TaskCategory.gate) {
        gateMinutes += task.durationMinutes;
      } else if (task.category == TaskCategory.dsa) {
        dsaMinutes += task.durationMinutes;
      }
    }
  }
  return WeeklyHoursSummary(
    gateHours: gateMinutes / 60.0,
    dsaHours: dsaMinutes / 60.0,
  );
}
