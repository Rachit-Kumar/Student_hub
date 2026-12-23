import 'package:flutter/material.dart';

import '../models/class_session.dart';
import '../models/student_profile.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.tasks,
    required this.onEditProfile,
    required this.onResetDemoData,
  });

  final StudentProfile profile;
  final List<TaskItem> tasks;
  final VoidCallback onEditProfile;
  final VoidCallback onResetDemoData;

  @override
  Widget build(BuildContext context) {
    final pendingCount = tasks.where((t) => !t.isCompleted).length;
    final completedCount = tasks.where((t) => t.isCompleted).length;
    final highPriorityPending = tasks
        .where((t) => !t.isCompleted && t.priority == TaskPriority.high)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student profile'),
        actions: [
          IconButton(
            onPressed: onEditProfile,
            tooltip: 'Edit profile',
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          // Academic ID style card
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: AppColors.primary,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(
                          profile.initials,
                          style: const TextStyle(
                            color: AppColors.onPrimaryContainer,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.registerNumber,
                              style: const TextStyle(
                                color: Color(0xFFD6ECE4),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      _ProfileDetailRow(
                        icon: Icons.badge_outlined,
                        label: 'Register number',
                        value: profile.registerNumber,
                      ),
                      const Divider(height: 18),
                      _ProfileDetailRow(
                        icon: Icons.account_balance_outlined,
                        label: 'Department',
                        value: profile.department,
                      ),
                      const Divider(height: 18),
                      _ProfileDetailRow(
                        icon: Icons.school_outlined,
                        label: 'Year of study',
                        value: profile.yearOfStudy,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Pending tasks',
                  value: '$pendingCount',
                  icon: Icons.pending_actions_rounded,
                  accent: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Completed',
                  value: '$completedCount',
                  icon: Icons.check_circle_outline_rounded,
                  accent: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'High priority left',
                  value: '$highPriorityPending',
                  icon: Icons.priority_high_rounded,
                  accent: AppColors.highText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Classes per week',
                  value: '${predefinedTimetable.length}',
                  icon: Icons.calendar_view_week_rounded,
                  accent: AppColors.mediumText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  title: const Text(
                    'Edit profile details',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                  subtitle: const Text('Update name, register number, or department'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onEditProfile,
                ),
                const Divider(),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.restore_rounded, color: AppColors.textSecondary),
                  title: const Text(
                    'Reset sample data',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                  subtitle: const Text('Restore default tasks and student profile'),
                  onTap: onResetDemoData,
                ),
                const Divider(),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.storage_outlined, color: AppColors.textSecondary),
                  title: Text(
                    'Local storage enabled',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                  subtitle: Text('Saved on this device using SharedPreferences'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 19),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
