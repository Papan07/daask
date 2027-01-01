import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weekly_timetable.dart';
import '../models/study_task.dart';
import '../state/study_store.dart';
import '../theme/bandra_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.selectedDate,
    required this.onDateChanged,
  });

  final StudyStore store;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final dayProg = store.dayProgress(selectedDate);
    final weekStart = startOfWeek(selectedDate);
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekPeriod = store.weekPeriodProgress(selectedDate);
    final monthPeriod = store.monthPeriodProgress(selectedDate);
    final streak = store.activeStreak();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Progress',
                        style: frauncesStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                        ),
                      ),
                      Text(
                        'Reference date: ${DateFormat('EEE, d MMM yyyy').format(selectedDate)}',
                        style: jakartaStyle(
                          fontSize: 12.5,
                          color: p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: bandraBox(
                    color: BandraColors.peachBg,
                    radius: 999,
                    borderWidth: 1.8,
                    shadowOffset: 2,
                    borderColor: p.border,
                    shadowColor: p.shadow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: BandraColors.coral,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak day${streak == 1 ? '' : 's'}',
                        style: jakartaStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: BandraColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 1. Day Progress
            _ProgressSummaryCard(
              title: 'Day Progress',
              subtitle: DateFormat('EEEE, d MMM yyyy').format(selectedDate),
              icon: Icons.today_rounded,
              cardBg: p.dayCardBg,
              accent: BandraColors.coral,
              progress: dayProg,
              trailingNav: _MiniDateNav(
                onPrev: () => onDateChanged(
                  selectedDate.subtract(const Duration(days: 1)),
                ),
                onNext: () => onDateChanged(
                  selectedDate.add(const Duration(days: 1)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Week Progress + Mon-Sun chart
            _ProgressSummaryCard(
              title: 'Week Progress',
              subtitle:
                  '${DateFormat('d MMM').format(weekStart)} – ${DateFormat('d MMM yyyy').format(weekEnd)} • ${weekPeriod.activeDays}/7 active days • ${weekPeriod.completedDays} full days',
              icon: Icons.view_week_rounded,
              cardBg: p.surface,
              accent: BandraColors.cyan,
              progress: weekPeriod.totals,
              trailingNav: _MiniDateNav(
                onPrev: () => onDateChanged(
                  selectedDate.subtract(const Duration(days: 7)),
                ),
                onNext: () => onDateChanged(
                  selectedDate.add(const Duration(days: 7)),
                ),
              ),
              footer: _WeeklyBars(
                store: store,
                weekStart: weekStart,
                selectedDate: selectedDate,
                onSelectDay: onDateChanged,
              ),
            ),
            const SizedBox(height: 16),

            // 3. Monthly Progress
            _ProgressSummaryCard(
              title: 'Monthly Progress',
              subtitle:
                  '${DateFormat('MMMM yyyy').format(selectedDate)} • ${monthPeriod.activeDays}/${monthPeriod.totalDays} active days • ${monthPeriod.completedDays} full days',
              icon: Icons.calendar_month_rounded,
              cardBg: p.monthCardBg,
              accent: BandraColors.violet,
              progress: monthPeriod.totals,
              trailingNav: _MiniDateNav(
                onPrev: () => onDateChanged(
                  DateTime(selectedDate.year, selectedDate.month - 1, 1),
                ),
                onNext: () => onDateChanged(
                  DateTime(selectedDate.year, selectedDate.month + 1, 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniDateNav extends StatelessWidget {
  const _MiniDateNav({
    required this.onPrev,
    required this.onNext,
  });

  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TinyBtn(icon: Icons.chevron_left_rounded, onTap: onPrev),
        const SizedBox(width: 6),
        _TinyBtn(icon: Icons.chevron_right_rounded, onTap: onNext),
      ],
    );
  }
}

class _TinyBtn extends StatelessWidget {
  const _TinyBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border, width: 1.6),
        ),
        child: Icon(icon, size: 18, color: p.text),
      ),
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  const _ProgressSummaryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.cardBg,
    required this.accent,
    required this.progress,
    this.trailingNav,
    this.footer,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color cardBg;
  final Color accent;
  final DayProgress progress;
  final Widget? trailingNav;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final pct = (progress.timeRatio * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: bandraBox(
        color: cardBg,
        radius: 22,
        borderWidth: 2,
        shadowOffset: 5,
        borderColor: p.border,
        shadowColor: p.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border, width: 1.6),
                ),
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: bricolageStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: jakartaStyle(
                        fontSize: 12,
                        color: p.muted,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailingNav,
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct%',
                style: frauncesStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: p.text,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${formatMinutesAsHours(progress.completedMinutes)} / ${formatMinutesAsHours(progress.plannedMinutes)}',
                  style: bricolageStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: p.text,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${progress.completedTasks}/${progress.totalTasks} tasks',
                  style: jakartaStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.textSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.border, width: 1.6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress.timeRatio,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniBreakdown(
                  label: 'GATE',
                  completed:
                      formatMinutesAsHours(progress.gateCompletedMinutes),
                  planned: formatMinutesAsHours(progress.gateMinutes),
                  bg: BandraColors.cobaltBg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniBreakdown(
                  label: 'DSA',
                  completed: formatMinutesAsHours(progress.dsaCompletedMinutes),
                  planned: formatMinutesAsHours(progress.dsaMinutes),
                  bg: BandraColors.peachBg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniBreakdown(
                  label: 'Extra',
                  completed:
                      formatMinutesAsHours(progress.customCompletedMinutes),
                  planned: formatMinutesAsHours(progress.customMinutes),
                  bg: BandraColors.emeraldBg,
                ),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: 16),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _MiniBreakdown extends StatelessWidget {
  const _MiniBreakdown({
    required this.label,
    required this.completed,
    required this.planned,
    required this.bg,
  });

  final String label;
  final String completed;
  final String planned;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BandraColors.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: jakartaStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: BandraColors.inkSoft,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$completed / $planned',
            style: bricolageStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: BandraColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars({
    required this.store,
    required this.weekStart,
    required this.selectedDate,
    required this.onSelectDay,
  });

  final StudyStore store;
  final DateTime weekStart;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (int i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = weekStart.add(Duration(days: i));
                final prog = store.dayProgress(day);
                final isSelected = day.year == selectedDate.year &&
                    day.month == selectedDate.month &&
                    day.day == selectedDate.day;
                const barHeight = 56.0;
                final fillHeight = (barHeight * prog.timeRatio).clamp(
                  prog.timeRatio > 0 ? 5.0 : 0.0,
                  barHeight,
                );

                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelectDay(day),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(prog.timeRatio * 100).round()}%',
                          style: jakartaStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? BandraColors.coral : p.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 24,
                          height: barHeight,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: isSelected ? p.surfaceWarm : p.surfaceAlt,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: p.border,
                              width: isSelected ? 2.2 : 1.5,
                            ),
                          ),
                          child: Container(
                            width: 24,
                            height: fillHeight,
                            decoration: BoxDecoration(
                              color: prog.isFullyDone
                                  ? BandraColors.emerald
                                  : BandraColors.marigold,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          labels[i],
                          style: bricolageStyle(
                            fontSize: 11.5,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? BandraColors.coral : p.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
