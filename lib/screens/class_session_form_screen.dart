import 'package:flutter/material.dart';

import '../models/class_session.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/premium_ui.dart';

class ClassSessionFormResult {
  const ClassSessionFormResult.saved(this.session) : deleted = false;
  const ClassSessionFormResult.deleted(this.session) : deleted = true;

  final ClassSession session;
  final bool deleted;
}

class ClassSessionFormScreen extends StatefulWidget {
  const ClassSessionFormScreen({
    super.key,
    this.existing,
    this.initialDay = DateTime.monday,
  });

  final ClassSession? existing;
  final int initialDay;

  @override
  State<ClassSessionFormScreen> createState() => _ClassSessionFormScreenState();
}

class _ClassSessionFormScreenState extends State<ClassSessionFormScreen> {
  static const _days = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _subjectController;
  late final TextEditingController _roomController;
  late final TextEditingController _instructorController;
  late int _dayOfWeek;
  late String _startTime;
  late String _endTime;
  late bool _isLab;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _codeController = TextEditingController(text: e?.courseCode ?? '');
    _subjectController = TextEditingController(text: e?.subject ?? '');
    _roomController = TextEditingController(text: e?.room ?? '');
    _instructorController = TextEditingController(text: e?.instructor ?? '');
    _dayOfWeek = e?.dayOfWeek ?? widget.initialDay;
    if (!_days.contains(_dayOfWeek)) _dayOfWeek = DateTime.monday;
    _startTime = e?.startTime ?? '09:00';
    _endTime = e?.endTime ?? '09:50';
    _isLab = e?.isLab ?? false;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _subjectController.dispose();
    _roomController.dispose();
    _instructorController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.first) ?? 9;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(isStart ? _startTime : _endTime),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = _formatTime(picked);
      } else {
        _endTime = _formatTime(picked);
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final session = ClassSession(
      id: widget.existing?.id ??
          'cls-${DateTime.now().microsecondsSinceEpoch}',
      dayOfWeek: _dayOfWeek,
      startTime: _startTime,
      endTime: _endTime,
      courseCode: _codeController.text.trim().isEmpty
          ? 'GEN'
          : _codeController.text.trim().toUpperCase(),
      subject: _subjectController.text.trim(),
      room: _roomController.text.trim().isEmpty
          ? 'TBD'
          : _roomController.text.trim(),
      instructor: _instructorController.text.trim().isEmpty
          ? 'Faculty'
          : _instructorController.text.trim(),
      isLab: _isLab,
    );
    Navigator.of(context).pop(ClassSessionFormResult.saved(session));
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final p = AppPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text('"${existing.subject}" will be removed from the timetable.'),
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
      Navigator.of(context).pop(ClassSessionFormResult.deleted(existing));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit class' : 'Add class'),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton.filledTonal(
                onPressed: _confirmDelete,
                tooltip: 'Delete class',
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
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: p.subtleBorder,
                boxShadow: p.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('Day'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _days.map((day) {
                      final selected = _dayOfWeek == day;
                      return GestureDetector(
                        onTap: () => setState(() => _dayOfWeek = day),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? p.primaryContainer
                                : p.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? p.primary : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            weekdayShort(day),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? p.primary : p.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _TimeTile(
                          label: 'Start time',
                          value: _startTime,
                          onTap: () => _pickTime(isStart: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TimeTile(
                          label: 'End time',
                          value: _endTime,
                          onTap: () => _pickTime(isStart: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: p.subtleBorder,
                boxShadow: p.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('Subject name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _subjectController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'e.g., Operating Systems',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter a subject name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _Label('Course code'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(hintText: 'e.g., CS303'),
                  ),
                  const SizedBox(height: 12),
                  _Label('Room / Lab'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _roomController,
                    textCapitalization: TextCapitalization.words,
                    decoration:
                        const InputDecoration(hintText: 'e.g., Block B · 108'),
                  ),
                  const SizedBox(height: 12),
                  _Label('Instructor'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _instructorController,
                    textCapitalization: TextCapitalization.words,
                    decoration:
                        const InputDecoration(hintText: 'e.g., Dr. S. Prakash'),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: p.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      dense: true,
                      value: _isLab,
                      onChanged: (v) => setState(() => _isLab = v),
                      title: const Text(
                        'Practical Lab session',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: PrimaryGradientButton(
            label: _isEditing ? 'Save class' : 'Add class',
            icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
            onPressed: _save,
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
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

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: p.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: p.textMuted),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.access_time_rounded, size: 15, color: p.primary),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
