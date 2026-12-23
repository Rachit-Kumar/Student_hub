import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme/app_theme.dart';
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
  });

  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onToggleComplete;
  final ValueChanged<TaskItem> onEditTask;
  final ValueChanged<TaskItem> onDeleteTask;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  _StatusFilter _statusFilter = _StatusFilter.all;
  TaskPriority? _priorityFilter;
  _SortMode _sortMode = _SortMode.dueDate;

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
        title: const Text('Tasks'),
        actions: [
          PopupMenuButton<_SortMode>(
            tooltip: 'Sort tasks',
            initialValue: _sortMode,
            onSelected: (mode) => setState(() => _sortMode = mode),
            icon: const Icon(Icons.sort_rounded),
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_StatusFilter>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _StatusFilter.all,
                    label: Text('All (${widget.tasks.length})'),
                  ),
                  ButtonSegment(
                    value: _StatusFilter.pending,
                    label: Text('Pending ($pendingCount)'),
                  ),
                  ButtonSegment(
                    value: _StatusFilter.completed,
                    label: Text('Done ($completedCount)'),
                  ),
                ],
                selected: {_statusFilter},
                onSelectionChanged: (sel) {
                  setState(() => _statusFilter = sel.first);
                },
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  textStyle: WidgetStatePropertyAll(
                    Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('All priorities'),
                  selected: _priorityFilter == null,
                  onSelected: (_) => setState(() => _priorityFilter = null),
                  showCheckmark: false,
                ),
                const SizedBox(width: 8),
                ...TaskPriority.values.map(
                  (priority) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(priority.label),
                      selected: _priorityFilter == priority,
                      selectedColor: priority.backgroundColor,
                      side: BorderSide(
                        color: _priorityFilter == priority
                            ? priority.borderColor
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: _priorityFilter == priority
                            ? priority.textColor
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _priorityFilter = selected ? priority : null;
                        });
                      },
                      showCheckmark: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inbox_outlined,
                            size: 46,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.tasks.isEmpty
                                ? 'No assignments yet'
                                : 'No tasks match these filters',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.tasks.isEmpty
                                ? 'Tap the + button to add your first task.'
                                : 'Try clearing a filter to view more tasks.',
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
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = filtered[index];
                      return Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.highText,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.delete_outline_rounded, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        onDismissed: (_) => widget.onDeleteTask(task),
                        child: TaskCard(
                          task: task,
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
