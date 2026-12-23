import 'package:flutter/material.dart';

import '../models/student_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_ui.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final StudentProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const List<String> _yearOptions = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    'Postgraduate',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _regController;
  late final TextEditingController _deptController;
  late String _yearOfStudy;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _regController = TextEditingController(text: widget.profile.registerNumber);
    _deptController = TextEditingController(text: widget.profile.department);
    _yearOfStudy = _yearOptions.contains(widget.profile.yearOfStudy)
        ? widget.profile.yearOfStudy
        : _yearOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = StudentProfile(
      name: _nameController.text.trim(),
      registerNumber: _regController.text.trim(),
      department: _deptController.text.trim(),
      yearOfStudy: _yearOfStudy,
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: p.subtleBorder,
                boxShadow: p.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('Student name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter student name' : null,
                  ),
                  const SizedBox(height: 16),
                  _Label('Register number'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _regController,
                    textCapitalization: TextCapitalization.characters,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter register number'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _Label('Department'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _deptController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter department' : null,
                  ),
                  const SizedBox(height: 16),
                  _Label('Year of study'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _yearOfStudy,
                    dropdownColor: p.surface,
                    items: _yearOptions
                        .map((year) =>
                            DropdownMenuItem(value: year, child: Text(year)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _yearOfStudy = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            PrimaryGradientButton(
              label: 'Save profile',
              icon: Icons.check_rounded,
              onPressed: _save,
            ),
          ],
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
