import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/class_session.dart';
import 'models/student_profile.dart';
import 'models/task_item.dart';
import 'screens/class_session_form_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/task_form_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/timetable_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/premium_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudentPlannerApp());
}

class StudentPlannerApp extends StatefulWidget {
  const StudentPlannerApp({
    super.key,
    this.storageService,
    this.notificationService,
    this.initialThemeMode = ThemeMode.system,
  });

  final StorageService? storageService;
  final NotificationService? notificationService;
  final ThemeMode initialThemeMode;

  @override
  State<StudentPlannerApp> createState() => _StudentPlannerAppState();
}

class _StudentPlannerAppState extends State<StudentPlannerApp> {
  late final StorageService _storage = widget.storageService ?? StorageService();
  late final NotificationService _notifications =
      widget.notificationService ?? NotificationService();
  late ThemeMode _themeMode = widget.initialThemeMode;

  Future<void> _setThemeMode(ThemeMode mode) async {
    final previous = _themeMode;
    setState(() => _themeMode = mode);
    try {
      await _storage.saveThemeMode(mode);
    } catch (_) {
      if (!mounted) return;
      setState(() => _themeMode = previous);
    }
  }

  @override
  void dispose() {
    if (widget.storageService == null) {
      _storage.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: PlannerShell(
        storage: _storage,
        notifications: _notifications,
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

class PlannerShell extends StatefulWidget {
  const PlannerShell({
    super.key,
    required this.storage,
    required this.notifications,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final StorageService storage;
  final NotificationService notifications;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<PlannerShell> createState() => _PlannerShellState();
}

class _PlannerShellState extends State<PlannerShell> {
  int _selectedIndex = 0;
  int _filterRequestId = 0;
  TaskPriority? _requestedPriorityFilter;
  bool _isLoading = true;
  String? _loadError;

  List<TaskItem> _tasks = [];
  List<ClassSession> _timetable = [];
  StudentProfile _profile = StudentProfile.defaultProfile;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      await widget.notifications.init();
      final snapshot = await widget.storage.initializeAndLoad();
      if (!mounted) return;
      setState(() {
        _tasks = snapshot.tasks;
        _timetable = snapshot.timetable;
        _profile = snapshot.profile;
        _isLoading = false;
        _loadError = null;
      });
      widget.onThemeModeChanged(snapshot.themeMode);
      await widget.notifications.rescheduleAll(snapshot.tasks);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not open local database: $error';
      });
    }
  }

  void _showMessage(String text, {SnackBarAction? action, bool isError = false}) {
    if (!mounted) return;
    final p = AppPalette.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? p.highSolid : null,
          content: Text(text),
          action: action,
        ),
      );
  }

  Future<void> _openTaskForm({TaskItem? existing}) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(existingTask: existing),
      ),
    );
    if (result == null) return;

    if (result.deleted) {
      await _deleteTask(result.task);
      return;
    }

    final previous = List<TaskItem>.from(_tasks);
    final task = result.task;
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index >= 0) {
        _tasks[index] = task;
      } else {
        _tasks.insert(0, task);
      }
    });

    try {
      await widget.storage.saveTask(task);
      if (task.reminderAt != null && !task.isCompleted) {
        await widget.notifications.requestPermission();
      }
      await widget.notifications.syncTaskReminder(task);
      _showMessage(existing == null ? 'Task added' : 'Task updated');
    } catch (_) {
      if (!mounted) return;
      setState(() => _tasks = previous);
      _showMessage('Failed to save task. Changes reverted.', isError: true);
    }
  }

  Future<void> _toggleComplete(TaskItem task) async {
    final previous = List<TaskItem>.from(_tasks);
    final nextCompleted = !task.isCompleted;
    final updated = task.copyWith(isCompleted: nextCompleted);
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index >= 0) _tasks[index] = updated;
    });

    try {
      await widget.storage.setTaskCompleted(task.id, nextCompleted);
      await widget.notifications.syncTaskReminder(updated);
      _showMessage(nextCompleted ? 'Marked as completed' : 'Marked as pending');
    } catch (_) {
      if (!mounted) return;
      setState(() => _tasks = previous);
      _showMessage('Could not update task status.', isError: true);
    }
  }

  Future<void> _deleteTask(TaskItem task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index < 0) return;

    final previous = List<TaskItem>.from(_tasks);
    setState(() => _tasks.removeAt(index));

    try {
      await widget.storage.deleteTask(task.id);
      await widget.notifications.cancelTaskReminder(task.id);
      _showMessage(
        'Deleted "${task.title}"',
        action: SnackBarAction(
          label: 'Undo',
          textColor: const Color(0xFF6EE7B7),
          onPressed: () async {
            if (!mounted) return;
            setState(() {
              _tasks.insert(index.clamp(0, _tasks.length), task);
            });
            try {
              await widget.storage.saveTask(task);
              await widget.notifications.syncTaskReminder(task);
            } catch (_) {
              if (!mounted) return;
              setState(() => _tasks.removeWhere((t) => t.id == task.id));
              _showMessage('Failed to restore task.', isError: true);
            }
          },
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _tasks = previous);
      _showMessage('Failed to delete task.', isError: true);
    }
  }

  Future<void> _openClassForm({ClassSession? existing, int day = 1}) async {
    final result = await Navigator.of(context).push<ClassSessionFormResult>(
      MaterialPageRoute(
        builder: (_) => ClassSessionFormScreen(
          existing: existing,
          initialDay: day,
        ),
      ),
    );
    if (result == null) return;

    final previous = List<ClassSession>.from(_timetable);
    if (result.deleted) {
      setState(() => _timetable.removeWhere((c) => c.id == result.session.id));
      try {
        await widget.storage.deleteClassSession(result.session.id);
        _showMessage('Class removed');
      } catch (_) {
        if (!mounted) return;
        setState(() => _timetable = previous);
        _showMessage('Failed to remove class.', isError: true);
      }
      return;
    }

    final session = result.session;
    setState(() {
      final index = _timetable.indexWhere((c) => c.id == session.id);
      if (index >= 0) {
        _timetable[index] = session;
      } else {
        _timetable.add(session);
      }
    });

    try {
      await widget.storage.saveClassSession(session);
      _showMessage(existing == null ? 'Class added' : 'Class updated');
    } catch (_) {
      if (!mounted) return;
      setState(() => _timetable = previous);
      _showMessage('Failed to save class.', isError: true);
    }
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<StudentProfile>(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: _profile),
      ),
    );
    if (updated == null) return;

    final previous = _profile;
    setState(() => _profile = updated);
    try {
      await widget.storage.saveProfile(updated);
      _showMessage('Profile updated');
    } catch (_) {
      if (!mounted) return;
      setState(() => _profile = previous);
      _showMessage('Failed to save profile.', isError: true);
    }
  }

  Future<void> _exportBackup() async {
    final json = widget.storage.exportBackupJson(
      tasks: _tasks,
      timetable: _timetable,
      profile: _profile,
    );
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup copied'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your full JSON backup has been copied to the clipboard.',
                style: TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: SelectableText(
                    json,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _importBackup() async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import JSON backup'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            maxLines: 7,
            style: const TextStyle(fontSize: 12),
            decoration: const InputDecoration(
              hintText: 'Paste exported Student Hub JSON here…',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final restored = await widget.storage.importBackupJson(raw);
      if (!mounted) return;
      setState(() {
        _tasks = restored.tasks;
        _timetable = restored.timetable;
        _profile = restored.profile;
      });
      await widget.notifications.rescheduleAll(restored.tasks);
      _showMessage(
        'Restored ${restored.tasks.length} tasks and ${restored.timetable.length} classes',
      );
    } on FormatException catch (e) {
      _showMessage(e.message, isError: true);
    } catch (_) {
      _showMessage('Failed to import backup.', isError: true);
    }
  }

  Future<void> _resetDemoData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset sample data?'),
        content: const Text(
          'This restores the starter assignments, timetable, and default student profile.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final restored = await widget.storage.resetDemoData();
      if (!mounted) return;
      setState(() {
        _tasks = restored.tasks;
        _timetable = restored.timetable;
        _profile = restored.profile;
      });
      await widget.notifications.rescheduleAll(restored.tasks);
      _showMessage('Sample data restored');
    } catch (_) {
      _showMessage('Failed to reset sample data.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _loadError = null;
                    });
                    _loadData();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final screens = [
      HomeScreen(
        profile: _profile,
        tasks: _tasks,
        timetable: _timetable,
        onToggleComplete: _toggleComplete,
        onEditTask: (task) => _openTaskForm(existing: task),
        onOpenTasks: () => setState(() => _selectedIndex = 1),
        onOpenHighPriorityTasks: () => setState(() {
          _requestedPriorityFilter = TaskPriority.high;
          _filterRequestId++;
          _selectedIndex = 1;
        }),
        onOpenTimetable: () => setState(() => _selectedIndex = 2),
        onOpenProfile: () => setState(() => _selectedIndex = 3),
      ),
      TasksScreen(
        tasks: _tasks,
        initialPriorityFilter: _requestedPriorityFilter,
        filterRequestId: _filterRequestId,
        onToggleComplete: _toggleComplete,
        onEditTask: (task) => _openTaskForm(existing: task),
        onDeleteTask: _deleteTask,
      ),
      TimetableScreen(
        timetable: _timetable,
        onAddClass: (day) => _openClassForm(day: day),
        onEditClass: (session) => _openClassForm(existing: session),
      ),
      ProfileScreen(
        profile: _profile,
        tasks: _tasks,
        timetable: _timetable,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        onEditProfile: _openEditProfile,
        onExportBackup: _exportBackup,
        onImportBackup: _importBackup,
        onResetDemoData: _resetDemoData,
      ),
    ];

    final showFab = _selectedIndex == 0 || _selectedIndex == 1;
    final p = AppPalette.of(context);

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      floatingActionButton: showFab
          ? Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF166B56), Color(0xFF09342A)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: p.primaryGlow,
              ),
              child: FloatingActionButton(
                onPressed: () => _openTaskForm(),
                tooltip: 'Add task',
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                highlightElevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            )
          : null,
      bottomNavigationBar: FloatingNavDock(
        selectedIndex: _selectedIndex,
        onSelect: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
