import 'package:flutter/material.dart';

import '../models/class_session.dart';
import '../models/student_profile.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_ui.dart';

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
    final pendingTasks = tasks.where((t) => !t.isCompleted).toList();
    final pendingCount = pendingTasks.length;
    final completedCount = tasks.where((t) => t.isCompleted).length;
    final highCount =
        pendingTasks.where((t) => t.priority == TaskPriority.high).length;
    final mediumCount =
        pendingTasks.where((t) => t.priority == TaskPriority.medium).length;
    final lowCount =
        pendingTasks.where((t) => t.priority == TaskPriority.low).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              onPressed: onEditProfile,
              tooltip: 'Edit profile',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
              ),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
        children: [
          // Digital Campus ID Card
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.softShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppColors.heroGradient,
                  ),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(painter: HeroPatternPainter(opacity: 0.10)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.school_rounded,
                                        color: AppColors.accentMint,
                                        size: 13,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'STUDENT ID',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  profile.yearOfStudy,
                                  style: const TextStyle(
                                    color: AppColors.accentMint,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.accentMint.withValues(alpha: 0.7),
                                      width: 2,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 26,
                                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                                    child: Text(
                                      profile.initials,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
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
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        profile.registerNumber,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.85),
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Column(
                    children: [
                      _ProfileInfoRow(
                        icon: Icons.badge_outlined,
                        label: 'Register number',
                        value: profile.registerNumber,
                      ),
                      const Divider(height: 18),
                      _ProfileInfoRow(
                        icon: Icons.account_balance_outlined,
                        label: 'Department',
                        value: profile.department,
                      ),
                      const Divider(height: 18),
                      _ProfileInfoRow(
                        icon: Icons.calendar_month_outlined,
                        label: 'Year of study',
                        value: profile.yearOfStudy,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Bento 2x2 stats
          Row(
            children: [
              Expanded(
                child: _BentoStatTile(
                  label: 'Pending tasks',
                  value: '$pendingCount',
                  icon: Icons.pending_actions_rounded,
                  accent: AppColors.secondary,
                  bg: AppColors.secondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoStatTile(
                  label: 'Completed',
                  value: '$completedCount',
                  icon: Icons.check_circle_rounded,
                  accent: AppColors.primary,
                  bg: AppColors.primaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BentoStatTile(
                  label: 'High priority',
                  value: '$highCount',
                  icon: Icons.bolt_rounded,
                  accent: AppColors.highSolid,
                  bg: AppColors.highBg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoStatTile(
                  label: 'Weekly classes',
                  value: '${predefinedTimetable.length}',
                  icon: Icons.calendar_view_week_rounded,
                  accent: AppColors.mediumSolid,
                  bg: AppColors.mediumBg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Pending priority breakdown bar
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Pending priority mix',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'H $highCount · M $mediumCount · L $lowCount',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 8,
                    child: pendingCount == 0
                        ? Container(color: AppColors.surfaceMuted)
                        : Row(
                            children: [
                              if (highCount > 0)
                                Expanded(
                                  flex: highCount,
                                  child: Container(color: AppColors.highSolid),
                                ),
                              if (mediumCount > 0)
                                Expanded(
                                  flex: mediumCount,
                                  child:
                                      Container(color: AppColors.mediumSolid),
                                ),
                              if (lowCount > 0)
                                Expanded(
                                  flex: lowCount,
                                  child: Container(color: AppColors.lowSolid),
                                ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Settings group
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppColors.cardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.edit_outlined,
                  iconColor: AppColors.primary,
                  iconBg: AppColors.primaryContainer,
                  title: 'Edit profile details',
                  subtitle: 'Update name, register number, or department',
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted),
                  onTap: onEditProfile,
                ),
                const Divider(indent: 62),
                _ActionTile(
                  icon: Icons.restore_rounded,
                  iconColor: AppColors.mediumText,
                  iconBg: AppColors.mediumBg,
                  title: 'Reset sample data',
                  subtitle: 'Restore starter assignments and profile',
                  onTap: onResetDemoData,
                ),
                const Divider(indent: 62),
                const _ActionTile(
                  icon: Icons.storage_rounded,
                  iconColor: AppColors.secondary,
                  iconBg: AppColors.secondaryContainer,
                  title: 'Local storage enabled',
                  subtitle: 'Persisted offline with SharedPreferences',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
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
        Icon(icon, size: 19, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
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

class _BentoStatTile extends StatelessWidget {
  const _BentoStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.bg,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    color: AppColors.textPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
