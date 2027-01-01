import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weekly_timetable.dart';
import '../state/study_store.dart';
import '../theme/bandra_theme.dart';
import '../widgets/day_task_list.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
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

  bool get _isToday {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final template = templateForDate(selectedDate);
    final courseActive = isCourseActiveOn(selectedDate);
    final progress = store.dayProgress(selectedDate);
    final streak = store.activeStreak();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            // Date navigator
            Row(
              children: [
                _InkIconButton(
                  tooltip: 'Previous day',
                  icon: Icons.chevron_left_rounded,
                  onTap: () => onDateChanged(
                    selectedDate.subtract(const Duration(days: 1)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('EEEE').format(selectedDate),
                            style: frauncesStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                          if (_isToday) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 2,
                              ),
                              decoration: bandraBox(
                                color: BandraColors.marigold,
                                radius: 999,
                                borderWidth: 1.5,
                                shadowOffset: 2,
                                borderColor: p.border,
                                shadowColor: p.shadow,
                              ),
                              child: Text(
                                'Today',
                                style: jakartaStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: BandraColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('d MMMM yyyy').format(selectedDate),
                        style: jakartaStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (!_isToday) ...[
                  OutlinedButton.icon(
                    onPressed: () =>
                        onDateChanged(normalizeDate(DateTime.now())),
                    icon: const Icon(Icons.my_location_rounded, size: 15),
                    label: const Text('Today'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: p.surfaceWarm,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                _InkIconButton(
                  tooltip: 'Next day',
                  icon: Icons.chevron_right_rounded,
                  onTap: () => onDateChanged(
                    selectedDate.add(const Duration(days: 1)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Hero progress card (signature marigold pop with crisp ink text)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: bandraBox(
                color: progress.isFullyDone
                    ? BandraColors.emeraldBg
                    : BandraColors.marigold,
                radius: 24,
                borderWidth: 2.2,
                shadowOffset: 6,
                borderColor: p.border,
                shadowColor: p.shadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          progress.isFullyDone
                              ? 'All tasks completed!'
                              : 'Daily Study Progress',
                          style: bricolageStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: BandraColors.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: bandraBox(
                          color: BandraColors.paper,
                          radius: 999,
                          borderWidth: 1.6,
                          shadowOffset: 2,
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
                              '$streak day${streak == 1 ? '' : 's'} streak',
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
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatMinutesAsHours(progress.completedMinutes),
                        style: frauncesStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          fontStyle: FontStyle.italic,
                          color: BandraColors.ink,
                          height: 1.0,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, left: 8),
                        child: Text(
                          '/ ${formatMinutesAsHours(progress.plannedMinutes)} planned',
                          style: bricolageStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: BandraColors.inkSoft,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          '${progress.completedTasks}/${progress.totalTasks} tasks',
                          style: bricolageStyle(
                            fontSize: 16,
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
                        value: progress.timeRatio,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress.isFullyDone
                              ? BandraColors.emerald
                              : BandraColors.coral,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroStatChip(
                        label:
                            'GATE ${formatMinutesAsHours(progress.gateCompletedMinutes)}/${formatMinutesAsHours(progress.gateMinutes)}',
                        bg: BandraColors.cobaltBg,
                      ),
                      _HeroStatChip(
                        label:
                            'DSA ${formatMinutesAsHours(progress.dsaCompletedMinutes)}/${formatMinutesAsHours(progress.dsaMinutes)}',
                        bg: BandraColors.peachBg,
                      ),
                      if (progress.customTaskCount > 0)
                        _HeroStatChip(
                          label:
                              'Extra ${formatMinutesAsHours(progress.customCompletedMinutes)}/${formatMinutesAsHours(progress.customMinutes)}',
                          bg: BandraColors.violetBg,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // DSA Focus Banner (only when courses are active on this date)
            if (courseActive) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: bandraBox(
                  color: p.bannerBg,
                  radius: 18,
                  borderWidth: 2,
                  shadowOffset: 3,
                  borderColor: p.border,
                  shadowColor: p.shadow,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: BandraColors.coral,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.border, width: 1.6),
                      ),
                      child: const Icon(
                        Icons.code_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isToday
                                ? 'Today\'s DSA Focus: ${template.dsaTopic}'
                                : 'DSA Focus (${DateFormat('d MMM').format(selectedDate)}): ${template.dsaTopic}',
                            style: bricolageStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Practise coding, solve problems, and revise previously solved questions rather than only watching tutorials.',
                            style: jakartaStyle(
                              fontSize: 12.5,
                              color: p.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],

            // Task list
            DayTaskList(
              store: store,
              date: selectedDate,
              onAddTaskPressed: onAddTaskPressed,
              onJumpToCourseStart: () => onDateChanged(courseStartDate),
            ),

            if (progress.completedTasks > 0) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Reset day progress?'),
                        content: Text(
                          'This will untick all completed tasks for ${DateFormat('d MMM yyyy').format(selectedDate)}.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await store.resetDayProgress(selectedDate);
                    }
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset day ticks'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InkIconButton extends StatelessWidget {
  const _InkIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: bandraBox(
            color: p.surface,
            radius: 12,
            borderWidth: 2,
            shadowOffset: 2,
            borderColor: p.border,
            shadowColor: p.shadow,
          ),
          child: Icon(icon, color: p.text),
        ),
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({required this.label, required this.bg});

  final String label;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: BandraColors.ink, width: 1.5),
      ),
      child: Text(
        label,
        style: jakartaStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: BandraColors.ink,
        ),
      ),
    );
  }
}
