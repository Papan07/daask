import 'package:daask/data/weekly_timetable.dart';
import 'package:daask/main.dart';
import 'package:daask/models/study_task.dart';
import 'package:daask/state/study_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Weekly timetable math', () {
    test('default weekly target matches 40h GATE + 7h DSA = 47h', () {
      final summary = weeklyTargetSummary(weekendTenHourCap: false);
      expect(summary.gateHours, 40);
      expect(summary.dsaHours, 7);
      expect(summary.totalHours, 47);

      final expectedHours = [5, 5, 5, 5, 5, 11, 11];
      for (int i = 0; i < 7; i++) {
        final tasks = scheduledTasksForTemplate(
          weeklyTimetableTemplates[i],
          weekendTenHourCap: false,
        );
        final minutes = tasks.fold<int>(0, (sum, t) => sum + t.durationMinutes);
        expect(
          minutes / 60.0,
          expectedHours[i],
          reason: '${weeklyTimetableTemplates[i].dayName} hours mismatch',
        );
      }
    });

    test('weekend 10-hour cap reduces Sat & Sun to 10h (45h/week)', () {
      final summary = weeklyTargetSummary(weekendTenHourCap: true);
      expect(summary.gateHours, 38);
      expect(summary.dsaHours, 7);
      expect(summary.totalHours, 45);
    });
  });

  group('StudyStore date-range tasks & persistence', () {
    test('toggling a task is scoped to its date and survives reload', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = StudyStore(prefs);
      final monday1 = DateTime(2027, 1, 4);
      final monday2 = DateTime(2027, 1, 11);

      await store.toggleTask(monday1, 'mon_os_1');
      expect(
        store
            .tasksForDate(monday1)
            .firstWhere((t) => t.id == 'mon_os_1')
            .isCompleted,
        isTrue,
      );
      expect(
        store
            .tasksForDate(monday2)
            .firstWhere((t) => t.id == 'mon_os_1')
            .isCompleted,
        isFalse,
      );

      final reloaded = StudyStore(prefs);
      expect(
        reloaded
            .tasksForDate(monday1)
            .firstWhere((t) => t.id == 'mon_os_1')
            .isCompleted,
        isTrue,
      );
    });

    test('date-range custom task repeats, excludes one day, and deletes series',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final store = StudyStore(prefs);
      final jan1 = DateTime(2027, 1, 1);
      final jan2 = DateTime(2027, 1, 2);
      final jan3 = DateTime(2027, 1, 3);
      final jan4 = DateTime(2027, 1, 4);

      await store.addCustomTask(
        jan1,
        endDate: jan3,
        title: 'Revise DBMS notes',
        subject: 'DBMS',
        durationMinutes: 60,
        category: TaskCategory.gate,
      );

      expect(store.customTaskCountForDate(jan1), 1);
      expect(store.customTaskCountForDate(jan2), 1);
      expect(store.customTaskCountForDate(jan3), 1);
      expect(store.customTaskCountForDate(jan4), 0);

      final task =
          store.tasksForDate(jan1).firstWhere((t) => !t.isFromTimetable);
      expect(task.isMultiDay, isTrue);

      // Tick only on Jan 1
      await store.toggleTask(jan1, task.id);
      expect(store.dayProgress(jan1).completedTasks, 1);
      expect(store.dayProgress(jan2).completedTasks, 0);

      // Remove only from Jan 2
      await store.excludeCustomTaskForDate(task.id, jan2);
      expect(store.customTaskCountForDate(jan1), 1);
      expect(store.customTaskCountForDate(jan2), 0);
      expect(store.customTaskCountForDate(jan3), 1);

      // Persistence check
      final reloaded = StudyStore(prefs);
      expect(reloaded.customTaskCountForDate(jan1), 1);
      expect(reloaded.customTaskCountForDate(jan2), 0);
      expect(reloaded.customTaskCountForDate(jan3), 1);

      // Delete entire series
      await reloaded.deleteCustomTask(task.id);
      expect(reloaded.customTaskCountForDate(jan1), 0);
      expect(reloaded.customTaskCountForDate(jan3), 0);
      expect(reloaded.dayProgress(jan1).completedTasks, 0);
    });

    test('monthly and weekly period progress aggregate active days', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = StudyStore(prefs);
      final monday = DateTime(2027, 1, 4);

      await store.toggleTask(monday, 'mon_os_1'); // 2h

      final week = store.weekPeriodProgress(monday);
      expect(week.totalDays, 7);
      expect(week.activeDays, 1);
      expect(week.totals.completedMinutes, 120);

      final month = store.monthPeriodProgress(monday);
      expect(month.totalDays, 31);
      expect(month.activeDays, 1);
      expect(month.totals.completedMinutes, 120);
    });

    test('no scheduled tasks appear before 31 Dec 2026 course start date',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final store = StudyStore(prefs);
      final beforeStart = DateTime(2026, 12, 30);
      final onStart = DateTime(2026, 12, 31); // Thursday

      expect(store.tasksForDate(beforeStart), isEmpty);
      expect(store.dayProgress(beforeStart).plannedMinutes, 0);

      expect(store.tasksForDate(onStart), isNotEmpty);
      expect(store.dayProgress(onStart).plannedMinutes, 5 * 60);

      // Dec 2026 only plans tasks for Dec 31 (1 day): Thu(31) = 5h
      final decProgress = store.monthPeriodProgress(DateTime(2026, 12, 15));
      expect(decProgress.totals.plannedMinutes, 5 * 60);
    });
  });

  testWidgets('previous date before course start shows start notice, not Today label',
      (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final store = StudyStore(prefs);

    await tester.pumpWidget(DaaskStudyTrackerApp(store: store));
    await tester.pumpAndSettle();

    // Check Today first, then tap Previous day to confirm "Today's DSA Focus:" disappears.
    expect(find.textContaining("Today's DSA Focus:"), findsOneWidget);
    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Today's DSA Focus:"), findsNothing);
    expect(find.textContaining('DSA Focus ('), findsOneWidget);
  });

  testWidgets('app hides GATE+DSA badge and shows Day/Week/Month Progress tab',
      (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final store = StudyStore(prefs);

    await tester.pumpWidget(DaaskStudyTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Daily Plan'), findsOneWidget);
    expect(find.text('GATE + DSA'), findsNothing);

    // Tick the first task checkbox
    final checkboxes = find.byType(Checkbox);
    expect(checkboxes, findsWidgets);
    await tester.tap(checkboxes.first);
    await tester.pumpAndSettle();
    expect(store.dayProgress(DateTime.now()).completedTasks, 1);

    // Navigate to Progress tab (last destination)
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Total Progress'), findsOneWidget);
    expect(find.text('Day Progress'), findsOneWidget);
    expect(find.text('Week Progress'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Monthly Progress'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Monthly Progress'), findsOneWidget);

    // Navigate to Timetable tab
    await tester.tap(find.text('Timetable'));
    await tester.pumpAndSettle();
    expect(find.text('47h/wk'), findsOneWidget);
    expect(find.text('40h/wk'), findsOneWidget);
    expect(find.text('7h/wk'), findsOneWidget);

    // Toggle dark mode from AppBar and confirm persistence
    expect(store.isDarkMode, isFalse);
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(store.isDarkMode, isTrue);
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);

    final reloaded = StudyStore(prefs);
    expect(reloaded.isDarkMode, isTrue);
  });
}
