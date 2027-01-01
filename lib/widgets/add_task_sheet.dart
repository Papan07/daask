import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weekly_timetable.dart';
import '../models/study_task.dart';
import '../theme/bandra_theme.dart';

class AddTaskResult {
  const AddTaskResult({
    required this.startDate,
    required this.endDate,
    required this.title,
    required this.subject,
    required this.durationMinutes,
    required this.category,
    required this.subtitle,
  });

  final DateTime startDate;
  final DateTime endDate;
  final String title;
  final String subject;
  final int durationMinutes;
  final TaskCategory category;
  final String subtitle;
}

Future<AddTaskResult?> showAddTaskSheet(
  BuildContext context, {
  required DateTime initialDate,
  StudyTask? existingTask,
}) {
  return showModalBottomSheet<AddTaskResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => _AddTaskSheetBody(
      initialDate: initialDate,
      existingTask: existingTask,
    ),
  );
}

class _AddTaskSheetBody extends StatefulWidget {
  const _AddTaskSheetBody({
    required this.initialDate,
    this.existingTask,
  });

  final DateTime initialDate;
  final StudyTask? existingTask;

  @override
  State<_AddTaskSheetBody> createState() => _AddTaskSheetBodyState();
}

class _AddTaskSheetBodyState extends State<_AddTaskSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late DateTime _startDate;
  late DateTime _endDate;
  late TaskCategory _category;
  late String _subject;
  late int _durationMinutes;

  static const _durationPresets = [30, 45, 60, 90, 120, 180];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTask;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _subtitleController = TextEditingController(text: existing?.subtitle ?? '');
    final baseDate = normalizeDate(widget.initialDate);
    _startDate = existing?.startDate != null
        ? normalizeDate(existing!.startDate!)
        : baseDate;
    _endDate = existing?.endDate != null
        ? normalizeDate(existing!.endDate!)
        : _startDate;
    _category = existing?.category ?? TaskCategory.gate;
    _subject = existing?.subject ?? 'OS';
    _durationMinutes = existing?.durationMinutes ?? 60;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  int get _rangeDays => _endDate.difference(_startDate).inDays + 1;

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
      helpText: 'Select start date',
    );
    if (picked != null) {
      setState(() {
        _startDate = normalizeDate(picked);
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: _startDate,
      lastDate: DateTime(2032),
      helpText: 'Select end date',
    );
    if (picked != null) {
      setState(() {
        _endDate = normalizeDate(picked);
      });
    }
  }

  void _applyRangeDays(int days) {
    setState(() {
      _endDate = _startDate.add(Duration(days: days - 1));
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      AddTaskResult(
        startDate: _startDate,
        endDate: _endDate,
        title: _titleController.text.trim(),
        subject: _subject,
        durationMinutes: _durationMinutes,
        category: _category,
        subtitle: _subtitleController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    final isEditing = widget.existingTask != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomSafe = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset + bottomSafe),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEditing ? 'Edit Study Task' : 'Add Study Task',
                style: frauncesStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  hintText: 'e.g. Solve 5 Array medium problems',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitleController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'e.g. Revise previously solved questions',
                ),
              ),
              const SizedBox(height: 16),

              // Date range picker
              Row(
                children: [
                  Text(
                    'Schedule Range',
                    style: bricolageStyle(fontSize: 14, color: p.text),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: BandraColors.marigold,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.border, width: 1.5),
                    ),
                    child: Text(
                      _rangeDays == 1
                          ? 'Single day'
                          : 'Repeats $_rangeDays days',
                      style: jakartaStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: BandraColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DateFieldButton(
                      label: 'Start date',
                      value: DateFormat('d MMM yyyy').format(_startDate),
                      onTap: _pickStartDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DateFieldButton(
                      label: 'End date',
                      value: DateFormat('d MMM yyyy').format(_endDate),
                      onTap: _pickEndDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: const Text('1 day'),
                    selected: _rangeDays == 1,
                    onSelected: (_) => _applyRangeDays(1),
                  ),
                  ChoiceChip(
                    label: const Text('7 days'),
                    selected: _rangeDays == 7,
                    onSelected: (_) => _applyRangeDays(7),
                  ),
                  ChoiceChip(
                    label: const Text('14 days'),
                    selected: _rangeDays == 14,
                    onSelected: (_) => _applyRangeDays(14),
                  ),
                  ChoiceChip(
                    label: const Text('30 days'),
                    selected: _rangeDays == 30,
                    onSelected: (_) => _applyRangeDays(30),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text('Category', style: bricolageStyle(fontSize: 14, color: p.text)),
              const SizedBox(height: 8),
              SegmentedButton<TaskCategory>(
                segments: const [
                  ButtonSegment(
                    value: TaskCategory.gate,
                    label: Text('GATE'),
                    icon: Icon(Icons.school_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: TaskCategory.dsa,
                    label: Text('DSA'),
                    icon: Icon(Icons.code_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: TaskCategory.custom,
                    label: Text('Other'),
                    icon: Icon(Icons.task_alt_rounded, size: 18),
                  ),
                ],
                selected: {_category},
                onSelectionChanged: (selection) {
                  setState(() {
                    _category = selection.first;
                    if (_category == TaskCategory.dsa) {
                      _subject = 'DSA';
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              Text('Subject', style: bricolageStyle(fontSize: 14, color: p.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final subject in availableSubjects)
                    ChoiceChip(
                      label: Text(subject),
                      selected: _subject == subject,
                      onSelected: (_) => setState(() => _subject = subject),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Duration (per day)',
                    style: bricolageStyle(fontSize: 14, color: p.text),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: BandraColors.peachBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.border, width: 1.4),
                    ),
                    child: Text(
                      formatMinutesAsHours(_durationMinutes),
                      style: jakartaStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: BandraColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in _durationPresets)
                    ChoiceChip(
                      label: Text(
                        preset >= 60
                            ? formatMinutesAsHours(preset)
                            : '${preset}m',
                      ),
                      selected: _durationMinutes == preset,
                      onSelected: (_) =>
                          setState(() => _durationMinutes = preset),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                decoration: bandraBox(
                  color: BandraColors.coral,
                  radius: 14,
                  shadowOffset: 4,
                  borderColor: p.border,
                  shadowColor: p.shadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isEditing
                                ? Icons.save_outlined
                                : Icons.add_task_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isEditing
                                ? 'Save Changes'
                                : (_rangeDays == 1
                                    ? 'Add Task'
                                    : 'Add Task for $_rangeDays Days'),
                            style: bricolageStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateFieldButton extends StatelessWidget {
  const _DateFieldButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: bandraBox(
          color: p.surface,
          radius: 14,
          borderWidth: 1.8,
          shadowOffset: 2,
          borderColor: p.border,
          shadowColor: p.shadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: jakartaStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: p.muted,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: BandraColors.coral,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    style: jakartaStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
