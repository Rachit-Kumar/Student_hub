import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.priorityBg(priority),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: p.prioritySolid(priority),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            priority.label,
            style: TextStyle(
              color: p.priorityText(priority),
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
    final p = AppPalette.of(context);
    final overdue = task.isOverdue();
    final dueToday = task.isDueToday();
    final dueLabel = formatRelativeDue(task.dueDate);
    final subjectAccent = p.subjectColor(task.subject);
    final edgeColor =
        task.isCompleted ? p.border : p.prioritySolid(task.priority);

    final Color dueColor = task.isCompleted
        ? p.textMuted
        : overdue
            ? p.highText
            : dueToday
                ? p.primary
                : p.textSecondary;

    final reminder = task.reminderAt;
    final showReminder = reminder != null && !task.isCompleted;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: task.isCompleted ? null : p.cardShadow,
        border: p.isDark || task.isCompleted
            ? Border.all(
                color: p.border.withValues(alpha: task.isCompleted ? 0.65 : 1.0),
              )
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
                                      ? p.primary
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: task.isCompleted
                                        ? p.primary
                                        : p.textMuted.withValues(alpha: 0.55),
                                    width: 2,
                                  ),
                                ),
                                child: task.isCompleted
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 15,
                                        color: p.isDark
                                            ? const Color(0xFF042219)
                                            : Colors.white,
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
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      task.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                        color: task.isCompleted
                                            ? p.textMuted
                                            : p.textPrimary,
                                        decoration: task.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        decorationColor: p.textMuted,
                                      ),
                                    ),
                                  ),
                                  if (showReminder) ...[
                                    const SizedBox(width: 6),
                                    Tooltip(
                                      message:
                                          'Reminder: ${formatDateTimeShort(reminder)}',
                                      child: Icon(
                                        Icons.notifications_active_rounded,
                                        size: 15,
                                        color: p.primary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (showNotesPreview &&
                                  task.notes.trim().isNotEmpty &&
                                  !task.isCompleted) ...[
                                const SizedBox(height: 3),
                                Text(
                                  task.notes.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: p.textMuted,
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
                                      color: p.subjectTint(task.subject),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      task.subject,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: task.isCompleted
                                            ? p.textMuted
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
