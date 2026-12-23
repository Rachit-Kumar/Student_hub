import 'package:flutter/material.dart';

import '../models/class_session.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/premium_ui.dart';

class TaskFormResult {
  const TaskFormResult.saved(this.task) : deleted = false;
  const TaskFormResult.deleted(this.task) : deleted = true;

  final TaskItem task;
  final bool deleted;
}

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.existingTask});

  final TaskItem? existingTask;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subjectController;
  late final TextEditingController _notesController;
  late DateTime _dueDate;
  late TaskPriority _priority;
  late bool _isCompleted;
  DateTime? _reminderAt;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTask;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _subjectController = TextEditingController(text: existing?.subject ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _dueDate = dateOnly(existing?.dueDate ?? DateTime.now());
    _priority = existing?.priority ?? TaskPriority.medium;
    _isCompleted = existing?.isCompleted ?? false;
    _reminderAt = existing?.reminderAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() => _dueDate = dateOnly(picked));
    }
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final initial = _reminderAt != null && _reminderAt!.isAfter(now)
        ? _reminderAt!
        : now.add(const Duration(hours: 1));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: dateOnly(initial),
      firstDate: dateOnly(now),
      lastDate: DateTime(now.year + 3),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    setState(() => _reminderAt = combined);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final subjectText = _subjectController.text.trim();
    final task = TaskItem(
      id: widget.existingTask?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      subject: subjectText.isEmpty ? 'General' : subjectText,
      notes: _notesController.text.trim(),
      dueDate: _dueDate,
      priority: _priority,
      isCompleted: _isCompleted,
      reminderAt: _reminderAt,
    );
    Navigator.of(context).pop(TaskFormResult.saved(task));
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingTask;
    if (existing == null) return;
    final p = AppPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${existing.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: p.highSolid),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(TaskFormResult.deleted(existing));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final now = DateTime.now();
    final today = dateOnly(now);
    final tomorrow9am = today.add(const Duration(days: 1, hours: 9));
    final today6pm = DateTime(today.year, today.month, today.day, 18, 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'New task'),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton.filledTonal(
                onPressed: _confirmDelete,
                tooltip: 'Delete task',
                style: IconButton.styleFrom(
                  backgroundColor: p.highBg,
                  foregroundColor: p.highSolid,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
          children: [
            _FormCard(
              children: [
                const _FieldLabel('Task title'),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    hintText: 'e.g., Operating Systems Assignment 3',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a task title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                const _FieldLabel('Subject'),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _subjectController,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    hintText: 'e.g., Data Structures',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: commonSubjects.map((subject) {
                    final selected =
                        _subjectController.text.trim().toLowerCase() ==
                            subject.toLowerCase();
                    final accent = p.subjectColor(subject);
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _subjectController.text = subject),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? accent.withValues(alpha: 0.16)
                              : p.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? accent : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              subject,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: selected ? accent : p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _FormCard(
              children: [
                const _FieldLabel('Priority'),
                const SizedBox(height: 6),
                Row(
                  children: TaskPriority.values.map((priority) {
                    final selected = _priority == priority;
                    final dot = p.prioritySolid(priority);
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: priority == TaskPriority.low ? 0 : 8,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _priority = priority),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? p.priorityBg(priority)
                                  : p.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected ? dot : Colors.transparent,
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: dot,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  priority.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: selected
                                        ? p.priorityText(priority)
                                        : p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const _FieldLabel('Due date'),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: p.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            size: 16, color: p.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            formatFullDate(_dueDate),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          'Change',
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ('Today', today),
                    ('Tomorrow', today.add(const Duration(days: 1))),
                    ('In 3 days', today.add(const Duration(days: 3))),
                  ].map((entry) {
                    final selected = isSameDay(_dueDate, entry.$2);
                    return GestureDetector(
                      onTap: () => setState(() => _dueDate = entry.$2),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? p.primaryContainer : p.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          entry.$1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected ? p.primary : p.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _FormCard(
              children: [
                Row(
                  children: [
                    const _FieldLabel('Reminder notification'),
                    const Spacer(),
                    if (_reminderAt != null)
                      GestureDetector(
                        onTap: () => setState(() => _reminderAt = null),
                        child: Text(
                          'Clear',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.highText,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickReminder,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: p.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _reminderAt != null
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_none_rounded,
                          size: 18,
                          color: _reminderAt != null ? p.primary : p.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _reminderAt != null
                                ? formatDateTimeShort(_reminderAt!)
                                : 'No reminder set',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _reminderAt != null
                                  ? p.textPrimary
                                  : p.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          _reminderAt != null ? 'Edit' : 'Set time',
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (today6pm.isAfter(now)) ('Today 6 PM', today6pm),
                    ('Tomorrow 9 AM', tomorrow9am),
                  ].map((preset) {
                    return GestureDetector(
                      onTap: () => setState(() => _reminderAt = preset.$2),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          preset.$1,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _FormCard(
              children: [
                const _FieldLabel('Notes'),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    hintText: 'Submission link, syllabus chapters, or reminders',
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 10),
                  Material(
                    color: p.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      dense: true,
                      value: _isCompleted,
                      onChanged: (value) => setState(() => _isCompleted = value),
                      title: const Text(
                        'Mark as completed',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: PrimaryGradientButton(
            label: _isEditing ? 'Save changes' : 'Add task',
            icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
            onPressed: _save,
          ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: p.subtleBorder,
        boxShadow: p.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: p.textSecondary,
      ),
    );
  }
}
