import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weekly_timetable.dart';
import '../state/study_store.dart';
import '../theme/bandra_theme.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({
    super.key,
    required this.store,
    required this.selectedDate,
    required this.onJumpToDate,
  });

  final StudyStore store;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onJumpToDate;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final weekStart = startOfWeek(selectedDate);
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekProgress = store.weekProgress(selectedDate);
    final target = weeklyTargetSummary(
      weekendTenHourCap: store.weekendTenHourCap,
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            // Weekly progress summary card (signature marigold card)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: bandraBox(
                color: BandraColors.marigold,
                radius: 22,
                borderWidth: 2.2,
                shadowOffset: 5,
                borderColor: p.border,
                shadowColor: p.shadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Weekly Study Hours',
                              style: frauncesStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: BandraColors.ink,
                              ),
                            ),
                            Text(
                              '${DateFormat('d MMM').format(weekStart)} – ${DateFormat('d MMM yyyy').format(weekEnd)}',
                              style: jakartaStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: BandraColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: bandraBox(
                          color: BandraColors.paper,
                          radius: 999,
                          borderWidth: 1.6,
                          shadowOffset: 2,
                        ),
                        child: Text(
                          '${formatMinutesAsHours(weekProgress.completedMinutes)} / ${formatMinutesAsHours(weekProgress.plannedMinutes)}',
                          style: bricolageStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: BandraColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: BandraColors.paper,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: BandraColors.ink, width: 1.8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: weekProgress.timeRatio,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          BandraColors.coral,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HoursMetricTile(
                          label: 'GATE lectures',
                          completed: formatMinutesAsHours(
                            weekProgress.gateCompletedMinutes,
                          ),
                          planned: '${formatHours(target.gateHours)}/wk',
                          bg: BandraColors.cobaltBg,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HoursMetricTile(
                          label: 'Placement DSA',
                          completed: formatMinutesAsHours(
                            weekProgress.dsaCompletedMinutes,
                          ),
                          planned: '${formatHours(target.dsaHours)}/wk',
                          bg: BandraColors.peachBg,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HoursMetricTile(
                          label: 'Total target',
                          completed: formatMinutesAsHours(
                            weekProgress.completedMinutes,
                          ),
                          planned: '${formatHours(target.totalHours)}/wk',
                          bg: BandraColors.paper,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Weekend 10-hour cap toggle
            Container(
              decoration: bandraBox(
                color: p.surfaceWarm,
                radius: 18,
                borderWidth: 2,
                shadowOffset: 3,
                borderColor: p.border,
                shadowColor: p.shadow,
              ),
              child: Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  title: Text(
                    'Keep 10-hour weekend limit',
                    style: bricolageStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.text,
                    ),
                  ),
                  subtitle: Text(
                    store.weekendTenHourCap
                        ? 'Weekend DBMS trimmed by 1 hr (Sat/Sun = 10h, Total = 45h/wk).'
                        : 'Default timetable active (Sat/Sun = 11h including 1 hr DSA, Total = 47h/wk).',
                    style: jakartaStyle(
                      fontSize: 12.5,
                      color: p.muted,
                    ),
                  ),
                  value: store.weekendTenHourCap,
                  onChanged: store.setWeekendTenHourCap,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Section 1: Weekly study routine
            Text(
              '1. Weekly Study Routine',
              style: bricolageStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < weeklyTimetableTemplates.length; i++) ...[
              Builder(
                builder: (context) {
                  final template = weeklyTimetableTemplates[i];
                  final dayDate = weekStart.add(Duration(days: i));
                  final courseActive = isCourseActiveOn(dayDate);
                  final dayProg = store.dayProgress(dayDate);
                  final isSelected = dayDate.year == selectedDate.year &&
                      dayDate.month == selectedDate.month &&
                      dayDate.day == selectedDate.day;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: bandraBox(
                      color: isSelected ? p.selectedCardBg : p.surface,
                      radius: 18,
                      borderWidth: 2,
                      shadowOffset: isSelected ? 5 : 3,
                      borderColor: p.border,
                      shadowColor: p.shadow,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => onJumpToDate(dayDate),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    template.dayName,
                                    style: bricolageStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: p.text,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat('d MMM').format(dayDate),
                                    style: jakartaStyle(
                                      fontSize: 12.5,
                                      color: p.muted,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: dayProg.isFullyDone
                                          ? BandraColors.emeraldBg
                                          : BandraColors.peachBg,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: BandraColors.ink,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      '${formatMinutesAsHours(dayProg.completedMinutes)} / ${formatMinutesAsHours(dayProg.plannedMinutes)}',
                                      style: jakartaStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: BandraColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              if (!courseActive)
                                Text(
                                  'No course tasks (courses start 31 Dec 2026)',
                                  style: jakartaStyle(
                                    fontSize: 12.5,
                                    color: p.muted,
                                    fontStyle: FontStyle.italic,
                                  ),
                                )
                              else ...[
                                Text(
                                  template.subject2Summary == '—'
                                      ? template.subject1Summary
                                      : '${template.subject1Summary}  •  ${template.subject2Summary}',
                                  style: jakartaStyle(
                                    fontSize: 12.5,
                                    color: p.muted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'DSA (1h): ${template.dsaTopic}',
                                  style: jakartaStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: BandraColors.coral,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: p.surfaceAlt,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: p.border,
                                    width: 1.2,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: dayProg.timeRatio,
                                    backgroundColor: Colors.transparent,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      dayProg.isFullyDone
                                          ? BandraColors.emerald
                                          : BandraColors.coral,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 16),

            // Section 2: Daily Placement DSA summary
            Text(
              '2. Daily Placement DSA Topics',
              style: bricolageStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: bandraBox(
                color: p.surface,
                radius: 20,
                borderWidth: 2,
                shadowOffset: 4,
                borderColor: p.border,
                shadowColor: p.shadow,
              ),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    for (int i = 0; i < weeklyTimetableTemplates.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        dense: true,
                        leading: SizedBox(
                          width: 84,
                          child: Text(
                            weeklyTimetableTemplates[i].dayName,
                            style: bricolageStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                        ),
                        title: Text(
                          weeklyTimetableTemplates[i].dsaTopic,
                          style: jakartaStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: p.text,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: BandraColors.peachBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: BandraColors.ink,
                              width: 1.3,
                            ),
                          ),
                          child: Text(
                            '1 hr',
                            style: jakartaStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: BandraColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoursMetricTile extends StatelessWidget {
  const _HoursMetricTile({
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BandraColors.ink, width: 1.6),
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
          const SizedBox(height: 4),
          Text(
            completed,
            style: frauncesStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: BandraColors.ink,
            ),
          ),
          Text(
            planned,
            style: jakartaStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: BandraColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
