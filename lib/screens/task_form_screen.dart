import 'package:flutter/material.dart';

import '../models/class_session.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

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
    );
    Navigator.of(context).pop(TaskFormResult.saved(task));
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingTask;
    if (existing == null) return;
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
            style: FilledButton.styleFrom(backgroundColor: AppColors.highText),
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
    final today = dateOnly(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'New task'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _confirmDelete,
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.highText),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            const Text(
              'Task title',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'e.g., Operating Systems Assignment 3',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a task title';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Subject',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g., Data Structures',
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: commonSubjects.map((subject) {
                final selected =
                    _subjectController.text.trim().toLowerCase() ==
                    subject.toLowerCase();
                return ChoiceChip(
                  label: Text(subject, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _subjectController.text = subject),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Priority',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            SegmentedButton<TaskPriority>(
              showSelectedIcon: false,
              segments: TaskPriority.values
                  .map((p) => ButtonSegment(value: p, label: Text(p.label)))
                  .toList(),
              selected: {_priority},
              onSelectionChanged: (sel) => setState(() => _priority = sel.first),
            ),
            const SizedBox(height: 12),
            const Text(
              'Due date',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDueDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        formatFullDate(_dueDate),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Text(
                      'Change',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ('Today', today),
                ('Tomorrow', today.add(const Duration(days: 1))),
                ('In 3 days', today.add(const Duration(days: 3))),
              ].map((entry) {
                final selected = isSameDay(_dueDate, entry.$2);
                return ChoiceChip(
                  label: Text(entry.$1, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _dueDate = entry.$2),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Notes',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Submission link, syllabus chapters, or reminders',
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 10),
              Card(
                child: SwitchListTile(
                  dense: true,
                  value: _isCompleted,
                  onChanged: (value) => setState(() => _isCompleted = value),
                  title: const Text(
                    'Mark as completed',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _isEditing ? 'Save changes' : 'Add task',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
