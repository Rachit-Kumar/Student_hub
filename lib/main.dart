import 'package:flutter/material.dart';

import 'models/student_profile.dart';
import 'models/task_item.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/task_form_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/timetable_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/premium_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudentPlannerApp());
}

class StudentPlannerApp extends StatelessWidget {
  const StudentPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const PlannerShell(),
    );
  }
}

class PlannerShell extends StatefulWidget {
  const PlannerShell({super.key});

  @override
  State<PlannerShell> createState() => _PlannerShellState();
}

class _PlannerShellState extends State<PlannerShell> {
  final StorageService _storage = StorageService();
  int _selectedIndex = 0;
  int _filterRequestId = 0;
  TaskPriority? _requestedPriorityFilter;
  bool _isLoading = true;
  List<TaskItem> _tasks = [];
  StudentProfile _profile = StudentProfile.defaultProfile;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final tasks = await _storage.loadTasks();
    final profile = await _storage.loadProfile();
    if (!mounted) return;
    setState(() {
      _tasks = tasks;
      _profile = profile;
      _isLoading = false;
    });
  }

  Future<void> _persistTasks() async {
    await _storage.saveTasks(_tasks);
  }

  void _showMessage(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _openTaskForm({TaskItem? existing}) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(existingTask: existing),
      ),
    );
    if (result == null) return;

    if (result.deleted) {
      _deleteTask(result.task);
      return;
    }

    setState(() {
      final index = _tasks.indexWhere((t) => t.id == result.task.id);
      if (index >= 0) {
        _tasks[index] = result.task;
      } else {
        _tasks.insert(0, result.task);
      }
    });
    await _persistTasks();
    _showMessage(existing == null ? 'Task added' : 'Task updated');
  }

  Future<void> _toggleComplete(TaskItem task) async {
    final nextCompleted = !task.isCompleted;
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index >= 0) {
        _tasks[index] = task.copyWith(isCompleted: nextCompleted);
      }
    });
    await _persistTasks();
    _showMessage(nextCompleted ? 'Marked as completed' : 'Marked as pending');
  }

  Future<void> _deleteTask(TaskItem task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index < 0) return;

    setState(() => _tasks.removeAt(index));
    await _persistTasks();

    _showMessage(
      'Deleted "${task.title}"',
      action: SnackBarAction(
        label: 'Undo',
        textColor: AppColors.accentMint,
        onPressed: () {
          if (!mounted) return;
          setState(() {
            _tasks.insert(index.clamp(0, _tasks.length), task);
          });
          _persistTasks();
        },
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<StudentProfile>(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: _profile),
      ),
    );
    if (updated == null) return;

    setState(() => _profile = updated);
    await _storage.saveProfile(updated);
    _showMessage('Profile updated');
  }

  Future<void> _resetDemoData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset sample data?'),
        content: const Text(
          'This restores the starter assignments and default student profile.',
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

    final restored = await _storage.resetDemoData();
    if (!mounted) return;
    setState(() {
      _tasks = restored.tasks;
      _profile = restored.profile;
    });
    _showMessage('Sample data restored');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screens = [
      HomeScreen(
        profile: _profile,
        tasks: _tasks,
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
      const TimetableScreen(),
      ProfileScreen(
        profile: _profile,
        tasks: _tasks,
        onEditProfile: _openEditProfile,
        onResetDemoData: _resetDemoData,
      ),
    ];

    final showFab = _selectedIndex == 0 || _selectedIndex == 1;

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
                  colors: [AppColors.primaryLight, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: AppColors.primaryGlow,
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
