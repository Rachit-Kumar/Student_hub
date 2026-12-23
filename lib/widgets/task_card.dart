import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: priority.backgroundColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: priority.borderColor),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: priority.textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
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
  });

  final TaskItem task;
  final VoidCallback onToggleComplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final overdue = task.isOverdue();
    final dueToday = task.isDueToday();
    final dueLabel = formatRelativeDue(task.dueDate);

    final Color dueColor = task.isCompleted
        ? AppColors.textMuted
        : overdue
            ? AppColors.highText
            : dueToday
                ? AppColors.primary
                : AppColors.textSecondary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: onToggleComplete,
                tooltip: task.isCompleted ? 'Mark pending' : 'Mark completed',
                icon: Icon(
                  task.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: task.isCompleted ? AppColors.primary : AppColors.textMuted,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: task.isCompleted
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                        decoration:
                            task.isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PriorityBadge(priority: task.priority),
                        Text(
                          task.subject,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              overdue && !task.isCompleted
                                  ? Icons.error_outline_rounded
                                  : Icons.schedule_rounded,
                              size: 13.5,
                              color: dueColor,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              dueLabel,
                              style: TextStyle(
                                fontSize: 12,
                                color: dueColor,
                                fontWeight: (overdue || dueToday) && !task.isCompleted
                                    ? FontWeight.w600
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
    );
  }
}
