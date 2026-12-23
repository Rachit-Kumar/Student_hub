import '../utils/date_formatters.dart';

enum TaskPriority {
  high,
  medium,
  low;

  String get label => switch (this) {
        TaskPriority.high => 'High',
        TaskPriority.medium => 'Medium',
        TaskPriority.low => 'Low',
      };

  int get sortWeight => switch (this) {
        TaskPriority.high => 0,
        TaskPriority.medium => 1,
        TaskPriority.low => 2,
      };

  static TaskPriority fromName(String? value) {
    return TaskPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.priority,
    this.notes = '',
    this.isCompleted = false,
    this.reminderAt,
  });

  final String id;
  final String title;
  final String subject;
  final String notes;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime? reminderAt;

  bool isDueToday({DateTime? now}) =>
      isSameDay(dueDate, now ?? DateTime.now());

  bool isOverdue({DateTime? now}) {
    if (isCompleted) return false;
    return dateOnly(dueDate).isBefore(dateOnly(now ?? DateTime.now()));
  }

  bool hasActiveReminder({DateTime? now}) {
    final reminder = reminderAt;
    if (isCompleted || reminder == null) return false;
    return reminder.isAfter(now ?? DateTime.now());
  }

  TaskItem copyWith({
    String? id,
    String? title,
    String? subject,
    String? notes,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? reminderAt,
    bool clearReminder = false,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      reminderAt: clearReminder ? null : (reminderAt ?? this.reminderAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'notes': notes,
        'dueDate': dateOnly(dueDate).toIso8601String(),
        'priority': priority.name,
        'isCompleted': isCompleted,
        'reminderAt': reminderAt?.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse(json['dueDate'] as String? ?? '');
    final parsedReminder = json['reminderAt'] is String
        ? DateTime.tryParse(json['reminderAt'] as String)
        : null;
    return TaskItem(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? 'Untitled task',
      subject: json['subject'] as String? ?? 'General',
      notes: json['notes'] as String? ?? '',
      dueDate: dateOnly(parsedDate ?? DateTime.now()),
      priority: TaskPriority.fromName(json['priority'] as String?),
      isCompleted: json['isCompleted'] as bool? ?? false,
      reminderAt: parsedReminder,
    );
  }
}

List<TaskItem> seedSampleTasks({DateTime? now}) {
  final base = now ?? DateTime.now();
  final today = dateOnly(base);
  return [
    TaskItem(
      id: 'task-1',
      title: 'Binary Tree Traversal Lab Report',
      subject: 'Data Structures',
      notes: 'Include inorder, preorder, and postorder complexity notes.',
      dueDate: today,
      priority: TaskPriority.high,
      reminderAt: DateTime(today.year, today.month, today.day, 20, 0)
              .isAfter(base)
          ? DateTime(today.year, today.month, today.day, 20, 0)
          : today.add(const Duration(days: 1, hours: 9)),
    ),
    TaskItem(
      id: 'task-2',
      title: 'ER Diagram Normalization Sheet',
      subject: 'Database Systems',
      notes: 'Convert the library schema up to 3NF.',
      dueDate: today,
      priority: TaskPriority.medium,
    ),
    TaskItem(
      id: 'task-3',
      title: 'Read Chapter 4: Process Scheduling',
      subject: 'Operating Systems',
      notes: 'Focus on Round Robin and MLFQ examples.',
      dueDate: today,
      priority: TaskPriority.low,
      isCompleted: true,
    ),
    TaskItem(
      id: 'task-4',
      title: 'TCP vs UDP Presentation Slides',
      subject: 'Computer Networks',
      notes: 'Prepare 8 slides with packet header comparison.',
      dueDate: today.add(const Duration(days: 1)),
      priority: TaskPriority.high,
    ),
    TaskItem(
      id: 'task-5',
      title: 'UI Wireframe Revision for Sprint 2',
      subject: 'Software Engineering',
      notes: 'Add error and empty state screens.',
      dueDate: today.add(const Duration(days: 3)),
      priority: TaskPriority.medium,
    ),
    TaskItem(
      id: 'task-6',
      title: 'Flutter Navigation Quiz Review',
      subject: 'Mobile App Dev',
      notes: 'Revise MaterialPageRoute and passing data back.',
      dueDate: today.subtract(const Duration(days: 1)),
      priority: TaskPriority.low,
      isCompleted: true,
    ),
  ];
}
