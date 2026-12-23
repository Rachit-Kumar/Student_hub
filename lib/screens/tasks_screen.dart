import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_ui.dart';
import '../widgets/task_card.dart';

enum _StatusFilter { all, pending, completed }

enum _SortMode { dueDate, priority }

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onToggleComplete,
    required this.onEditTask,
    required this.onDeleteTask,
    this.initialPriorityFilter,
    this.filterRequestId = 0,
  });

  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onToggleComplete;
  final ValueChanged<TaskItem> onEditTask;
  final ValueChanged<TaskItem> onDeleteTask;
  final TaskPriority? initialPriorityFilter;
  final int filterRequestId;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  _StatusFilter _statusFilter = _StatusFilter.all;
  TaskPriority? _priorityFilter;
  _SortMode _sortMode = _SortMode.dueDate;

  @override
  void didUpdateWidget(covariant TasksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterRequestId != oldWidget.filterRequestId) {
      _priorityFilter = widget.initialPriorityFilter;
      _statusFilter = _StatusFilter.pending;
    }
  }

  List<TaskItem> get _filteredTasks {
    final list = widget.tasks.where((task) {
      if (_statusFilter == _StatusFilter.pending && task.isCompleted) {
        return false;
      }
      if (_statusFilter == _StatusFilter.completed && !task.isCompleted) {
        return false;
      }
      if (_priorityFilter != null && task.priority != _priorityFilter) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (_sortMode == _SortMode.priority) {
        final p = a.priority.sortWeight.compareTo(b.priority.sortWeight);
        if (p != 0) return p;
        return a.dueDate.compareTo(b.dueDate);
      } else {
        final d = a.dueDate.compareTo(b.dueDate);
        if (d != 0) return d;
        return a.priority.sortWeight.compareTo(b.priority.sortWeight);
      }
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = widget.tasks.where((t) => !t.isCompleted).length;
    final completedCount = widget.tasks.where((t) => t.isCompleted).length;
    final filtered = _filteredTasks;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tasks'),
            Text(
              '$pendingCount pending · $completedCount completed',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<_SortMode>(
              tooltip: 'Sort tasks',
              initialValue: _sortMode,
              onSelected: (mode) => setState(() => _sortMode = mode),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.swap_vert_rounded,
                        size: 17, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      _sortMode == _SortMode.dueDate ? 'Date' : 'Priority',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              itemBuilder: (context) => [
                CheckedPopupMenuItem(
                  value: _SortMode.dueDate,
                  checked: _sortMode == _SortMode.dueDate,
                  child: const Text('Sort by due date'),
                ),
                CheckedPopupMenuItem(
                  value: _SortMode.priority,
                  checked: _sortMode == _SortMode.priority,
                  child: const Text('Sort by priority'),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: PillSegmentedControl<_StatusFilter>(
              selected: _statusFilter,
              onChanged: (value) => setState(() => _statusFilter = value),
              items: [
                (_StatusFilter.all, 'All (${widget.tasks.length})'),
                (_StatusFilter.pending, 'Pending ($pendingCount)'),
                (_StatusFilter.completed, 'Done ($completedCount)'),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _PriorityPillChip(
                  label: 'All priorities',
                  selected: _priorityFilter == null,
                  accent: AppColors.primary,
                  selectedBg: AppColors.primaryContainer,
                  onTap: () => setState(() => _priorityFilter = null),
                ),
                const SizedBox(width: 8),
                ...TaskPriority.values.map((priority) {
                  final dot = switch (priority) {
                    TaskPriority.high => AppColors.highSolid,
                    TaskPriority.medium => AppColors.mediumSolid,
                    TaskPriority.low => AppColors.lowSolid,
                  };
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PriorityPillChip(
                      label: priority.label,
                      selected: _priorityFilter == priority,
                      accent: priority.textColor,
                      dotColor: dot,
                      selectedBg: priority.backgroundColor,
                      onTap: () => setState(() {
                        _priorityFilter =
                            _priorityFilter == priority ? null : priority;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 0, 32, 120),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.inbox_outlined,
                              size: 30,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            widget.tasks.isEmpty
                                ? 'No assignments yet'
                                : 'No tasks match these filters',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.tasks.isEmpty
                                ? 'Tap Add task to create your first assignment.'
                                : 'Try clearing a filter to see more tasks.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 160),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = filtered[index];
                      return Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 22),
                          decoration: BoxDecoration(
                            color: AppColors.highSolid,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.delete_outline_rounded,
                                  color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        onDismissed: (_) => widget.onDeleteTask(task),
                        child: TaskCard(
                          task: task,
                          showNotesPreview: true,
                          onToggleComplete: () => widget.onToggleComplete(task),
                          onTap: () => widget.onEditTask(task),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PriorityPillChip extends StatelessWidget {
  const _PriorityPillChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.selectedBg,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final Color accent;
  final Color selectedBg;
  final Color? dotColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? selectedBg : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected ? null : AppColors.cardShadow,
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? accent : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
