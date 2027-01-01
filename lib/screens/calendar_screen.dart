import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart' hide normalizeDate;

import '../data/weekly_timetable.dart';
import '../state/study_store.dart';
import '../theme/bandra_theme.dart';
import '../widgets/day_task_list.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.store,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onAddTaskPressed,
  });

  final StudyStore store;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback onAddTaskPressed;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  late DateTime _focusedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDate;
  }

  @override
  void didUpdateWidget(covariant CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      _focusedDay = widget.selectedDate;
    }
  }

  Widget _buildCalendarCard(BuildContext context) {
    final p = BandraPalette.of(context);
    return Container(
      decoration: bandraBox(
        color: p.surface,
        radius: 22,
        borderWidth: 2,
        shadowOffset: 5,
        borderColor: p.border,
        shadowColor: p.shadow,
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TableCalendar(
            firstDay: DateTime(2024, 1, 1),
            lastDay: DateTime(2032, 12, 31),
            focusedDay: _focusedDay,
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarFormat: _calendarFormat,
            availableCalendarFormats: const {
              CalendarFormat.month: 'Month',
              CalendarFormat.twoWeeks: '2 weeks',
              CalendarFormat.week: 'Week',
            },
            selectedDayPredicate: (day) => isSameDay(widget.selectedDate, day),
            onDaySelected: (selectedDay, focusedDay) {
              final normalized = normalizeDate(selectedDay);
              setState(() {
                _focusedDay = normalized;
              });
              widget.onDateChanged(normalized);
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              leftChevronIcon: Icon(Icons.chevron_left_rounded, color: p.text),
              rightChevronIcon:
                  Icon(Icons.chevron_right_rounded, color: p.text),
              formatButtonDecoration: BoxDecoration(
                color: BandraColors.marigold,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: p.border, width: 1.5),
              ),
              formatButtonTextStyle: jakartaStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: BandraColors.ink,
              ),
              titleTextStyle: frauncesStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: bricolageStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
              weekendStyle: bricolageStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: BandraColors.coral,
              ),
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: BandraColors.marigold,
                shape: BoxShape.circle,
                border: Border.all(color: BandraColors.ink, width: 1.8),
              ),
              todayTextStyle: jakartaStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: BandraColors.ink,
              ),
              selectedDecoration: const BoxDecoration(
                color: BandraColors.coral,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: jakartaStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
              defaultTextStyle: jakartaStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.text,
              ),
              weekendTextStyle: jakartaStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.textSoft,
              ),
              outsideTextStyle: jakartaStyle(
                fontSize: 13,
                color: p.muted.withValues(alpha: 0.55),
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                final progress = widget.store.dayProgress(day);
                if (!progress.isFullyDone &&
                    !progress.hasProgress &&
                    progress.customTaskCount == 0) {
                  return null;
                }
                return Positioned(
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (progress.isFullyDone)
                        const _Dot(color: BandraColors.emerald)
                      else if (progress.hasProgress)
                        const _Dot(color: BandraColors.marigold),
                      if (progress.customTaskCount > 0) ...[
                        if (progress.isFullyDone || progress.hasProgress)
                          const SizedBox(width: 3),
                        const _Dot(color: BandraColors.violet),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 14,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _LegendItem(color: BandraColors.emerald, label: 'All done'),
              _LegendItem(color: BandraColors.marigold, label: 'In progress'),
              _LegendItem(color: BandraColors.violet, label: 'Extra task'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDayPanel(BuildContext context) {
    final p = BandraPalette.of(context);
    final progress = widget.store.dayProgress(widget.selectedDate);
    final template = templateForDate(widget.selectedDate);
    final courseActive = isCourseActiveOn(widget.selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, d MMM yyyy').format(widget.selectedDate),
                    style: frauncesStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    courseActive
                        ? 'DSA: ${template.dsaTopic} • ${formatMinutesAsHours(progress.completedMinutes)} / ${formatMinutesAsHours(progress.plannedMinutes)}'
                        : 'Before course start (starts 31 Dec 2026)',
                    style: jakartaStyle(
                      fontSize: 12.5,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: bandraBox(
                color: progress.isFullyDone
                    ? BandraColors.emeraldBg
                    : BandraColors.marigold,
                radius: 999,
                borderWidth: 1.6,
                shadowOffset: 2,
                borderColor: p.border,
                shadowColor: p.shadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    progress.isFullyDone
                        ? Icons.check_circle_rounded
                        : Icons.timelapse_rounded,
                    size: 16,
                    color: BandraColors.ink,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${progress.completedTasks}/${progress.totalTasks}',
                    style: jakartaStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: BandraColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DayTaskList(
          store: widget.store,
          date: widget.selectedDate,
          onAddTaskPressed: widget.onAddTaskPressed,
          onJumpToCourseStart: () {
            setState(() => _focusedDay = courseStartDate);
            widget.onDateChanged(courseStartDate);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 430,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 10, 96),
                  child: _buildCalendarCard(context),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(10, 18, 16, 96),
                  child: _buildSelectedDayPanel(context),
                ),
              ),
            ],
          );
        }

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _buildCalendarCard(context),
                const SizedBox(height: 22),
                _buildSelectedDayPanel(context),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: BandraColors.ink, width: 1),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: jakartaStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.textSoft,
          ),
        ),
      ],
    );
  }
}
