import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weekly_timetable.dart';
import '../models/study_task.dart';
import '../state/study_store.dart';
import '../theme/bandra_theme.dart';
import 'add_task_sheet.dart';
import 'task_tile.dart';

enum _DeleteScope { thisDayOnly, entireSeries }

class DayTaskList extends StatelessWidget {
  const DayTaskList({
    super.key,
    required this.store,
    required this.date,
    required this.onAddTaskPressed,
    this.onJumpToCourseStart,
  });

  final StudyStore store;
  final DateTime date;
  final VoidCallback onAddTaskPressed;
  final VoidCallback? onJumpToCourseStart;

  Future<void> _editTask(BuildContext context, StudyTask task) async {
    final result = await showAddTaskSheet(
      context,
      initialDate: date,
      existingTask: task,
    );
    if (result == null) return;
    await store.updateCustomTask(
      task.copyWith(
        title: result.title,
        subject: result.subject,
        durationMinutes: result.durationMinutes,
        category: result.category,
        subtitle: result.subtitle,
        startDate: result.startDate,
        endDate: result.endDate,
      ),
    );
  }

  Future<void> _deleteTask(BuildContext context, StudyTask task) async {
    if (!task.isMultiDay) {
      await store.deleteCustomTask(task.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed "${task.title}"'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final fmt = DateFormat('d MMM yyyy');
    final scope = await showDialog<_DeleteScope>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete repeating task?'),
        content: Text(
          '"${task.title}" runs from ${fmt.format(task.startDate!)} to ${fmt.format(task.endDate!)}. '
          'Would you like to remove it just for ${fmt.format(date)}, or delete it from every day?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, _DeleteScope.thisDayOnly),
            child: const Text('This day only'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _DeleteScope.entireSeries),
            style: FilledButton.styleFrom(
              backgroundColor: BandraColors.rose,
              foregroundColor: Colors.white,
            ),
            child: const Text('All days'),
          ),
        ],
      ),
    );

    if (scope == null) return;
    if (scope == _DeleteScope.thisDayOnly) {
      await store.excludeCustomTaskForDate(task.id, date);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Removed "${task.title}" for ${DateFormat('d MMM').format(date)}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      await store.deleteCustomTask(task.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted "${task.title}" across all days'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final courseActive = isCourseActiveOn(date);
    final tasks = store.tasksForDate(date);
    final gateTasks = tasks
        .where((t) => t.isFromTimetable && t.category == TaskCategory.gate)
        .toList();
    final dsaTasks = tasks
        .where((t) => t.isFromTimetable && t.category == TaskCategory.dsa)
        .toList();
    final customTasks = tasks.where((t) => !t.isFromTimetable).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!courseActive) ...[
          BandraDashedCard(
            color: p.surfaceWarm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: BandraColors.marigold,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: BandraColors.ink, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.event_note_rounded,
                        size: 18,
                        color: BandraColors.ink,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Courses start on 31 December 2026',
                        style: bricolageStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Scheduled GATE and DSA timetable tasks appear from 31 Dec 2026 onwards. No course tasks are scheduled for this date.',
                  style: jakartaStyle(
                    fontSize: 13,
                    color: p.muted,
                  ),
                ),
                if (onJumpToCourseStart != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: onJumpToCourseStart,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('Go to 31 Dec 2026'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ] else ...[
          _SectionHeader(
            title: 'GATE Lectures',
            icon: Icons.school_rounded,
            badgeColor: BandraColors.cobaltBg,
            countLabel:
                '${gateTasks.where((t) => t.isCompleted).length}/${gateTasks.length}',
          ),
          const SizedBox(height: 10),
          for (final task in gateTasks)
            TaskTile(
              task: task,
              onToggle: () => store.toggleTask(date, task.id),
            ),
          const SizedBox(height: 18),
          _SectionHeader(
            title: 'Placement DSA',
            icon: Icons.code_rounded,
            badgeColor: BandraColors.peachBg,
            countLabel:
                '${dsaTasks.where((t) => t.isCompleted).length}/${dsaTasks.length}',
          ),
          const SizedBox(height: 10),
          for (final task in dsaTasks)
            TaskTile(
              task: task,
              onToggle: () => store.toggleTask(date, task.id),
            ),
          const SizedBox(height: 18),
        ],
        Row(
          children: [
            Expanded(
              child: _SectionHeader(
                title: 'Extra Tasks',
                icon: Icons.checklist_rounded,
                badgeColor: BandraColors.marigold,
                countLabel: customTasks.isEmpty
                    ? '0'
                    : '${customTasks.where((t) => t.isCompleted).length}/${customTasks.length}',
              ),
            ),
            OutlinedButton.icon(
              onPressed: onAddTaskPressed,
              icon: const Icon(Icons.add_rounded, size: 18, color: BandraColors.ink),
              label: Text(
                'Add',
                style: bricolageStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: BandraColors.ink,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: BandraColors.marigold,
                side: BorderSide(color: p.border, width: 1.8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (customTasks.isEmpty)
          BandraDashedCard(
            color: p.surfaceWarm,
            child: Text(
              'No extra tasks for this day. Tap "Add" to schedule single-day or multi-day repeating tasks.',
              style: jakartaStyle(
                fontSize: 13,
                color: p.muted,
              ),
            ),
          )
        else
          for (final task in customTasks)
            TaskTile(
              task: task,
              onToggle: () => store.toggleTask(date, task.id),
              onEdit: () => _editTask(context, task),
              onDelete: () => _deleteTask(context, task),
            ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.countLabel,
    required this.badgeColor,
  });

  final String title;
  final IconData icon;
  final String countLabel;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.border, width: 1.6),
          ),
          child: Icon(icon, size: 16, color: BandraColors.ink),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: bricolageStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: p.text,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: BoxDecoration(
            color: BandraColors.marigold,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.border, width: 1.5),
          ),
          child: Text(
            countLabel,
            style: jakartaStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: BandraColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
