import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final dotColor = switch (priority) {
      TaskPriority.high => AppColors.highSolid,
      TaskPriority.medium => AppColors.mediumSolid,
      TaskPriority.low => AppColors.lowSolid,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: priority.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            priority.label,
            style: TextStyle(
              color: priority.textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onTap,
    this.showNotesPreview = false,
  });

  final TaskItem task;
  final VoidCallback onToggleComplete;
  final VoidCallback onTap;
  final bool showNotesPreview;

  @override
  Widget build(BuildContext context) {
    final overdue = task.isOverdue();
    final dueToday = task.isDueToday();
    final dueLabel = formatRelativeDue(task.dueDate);
    final subjectAccent = AppColors.subjectColor(task.subject);
    final edgeColor = task.isCompleted
        ? AppColors.border
        : switch (task.priority) {
            TaskPriority.high => AppColors.highSolid,
            TaskPriority.medium => AppColors.mediumSolid,
            TaskPriority.low => AppColors.lowSolid,
          };

    final Color dueColor = task.isCompleted
        ? AppColors.textMuted
        : overdue
            ? AppColors.highText
            : dueToday
                ? AppColors.primary
                : AppColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: task.isCompleted ? null : AppColors.cardShadow,
        border: task.isCompleted
            ? Border.all(color: AppColors.border.withValues(alpha: 0.7))
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: edgeColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 12, 14, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          button: true,
                          label: task.isCompleted
                              ? 'Mark pending'
                              : 'Mark completed',
                          child: InkWell(
                            onTap: onToggleComplete,
                            customBorder: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: task.isCompleted
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: task.isCompleted
                                        ? AppColors.primary
                                        : AppColors.textMuted.withValues(alpha: 0.55),
                                    width: 2,
                                  ),
                                ),
                                child: task.isCompleted
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: task.isCompleted
                                      ? AppColors.textMuted
                                      : AppColors.textPrimary,
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  decorationColor: AppColors.textMuted,
                                ),
                              ),
                              if (showNotesPreview &&
                                  task.notes.trim().isNotEmpty &&
                                  !task.isCompleted) ...[
                                const SizedBox(height: 3),
                                Text(
                                  task.notes.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 5,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  PriorityBadge(priority: task.priority),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: subjectAccent.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      task.subject,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: task.isCompleted
                                            ? AppColors.textMuted
                                            : subjectAccent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        overdue && !task.isCompleted
                                            ? Icons.error_outline_rounded
                                            : Icons.schedule_rounded,
                                        size: 13,
                                        color: dueColor,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        dueLabel,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: dueColor,
                                          fontWeight: (overdue || dueToday) &&
                                                  !task.isCompleted
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
