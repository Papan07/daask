import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weekly_timetable.dart';
import '../models/study_task.dart';
import '../theme/bandra_theme.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  final StudyTask task;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String _rangeLabel() {
    final s = task.startDate;
    final e = task.endDate;
    if (s == null || e == null) return '';
    final fmt = DateFormat('d MMM');
    return '${fmt.format(s)} – ${fmt.format(e)}';
  }

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final accent = subjectColor(task.subject);
    final pastel = subjectPastelColor(task.subject);
    final done = task.isCompleted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: bandraBox(
        color: done ? p.surfaceAlt : p.surface,
        radius: 18,
        borderWidth: 2,
        shadowOffset: done ? 1 : 4,
        borderColor: p.border,
        shadowColor: p.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Transform.scale(
                  scale: 1.08,
                  child: Checkbox(
                    value: done,
                    onChanged: (_) => onToggle(),
                    activeColor: accent,
                    checkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    side: BorderSide(color: p.border, width: 2),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: bricolageStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: done ? p.muted : p.text,
                        ).copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationThickness: 2,
                        ),
                      ),
                      if (task.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          task.subtitle,
                          style: jakartaStyle(
                            fontSize: 12.5,
                            color: p.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _StickerPill(
                            label: task.subject,
                            background: pastel,
                            foreground: BandraColors.ink,
                          ),
                          _StickerPill(
                            label: task.formattedDuration,
                            background: BandraColors.butterLight,
                            foreground: BandraColors.ink,
                            icon: Icons.schedule_rounded,
                          ),
                          if (!task.isFromTimetable && task.isMultiDay)
                            _StickerPill(
                              label: _rangeLabel(),
                              background: BandraColors.marigold,
                              foreground: BandraColors.ink,
                              icon: Icons.date_range_rounded,
                            )
                          else if (!task.isFromTimetable)
                            const _StickerPill(
                              label: 'Custom',
                              background: BandraColors.peachBg,
                              foreground: BandraColors.ink,
                              icon: Icons.push_pin_rounded,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!task.isFromTimetable) ...[
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    tooltip: 'Task options',
                    color: p.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: p.border, width: 2),
                    ),
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: p.text,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit?.call();
                      } else if (value == 'delete') {
                        onDelete?.call();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18, color: p.text),
                            const SizedBox(width: 8),
                            Text('Edit', style: TextStyle(color: p.text)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: p.text,
                            ),
                            const SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: p.text)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StickerPill extends StatelessWidget {
  const _StickerPill({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: BandraColors.ink, width: 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: jakartaStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
