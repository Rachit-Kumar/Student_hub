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
        textColor: const Color(0xFFA8E0CB),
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
        onOpenTimetable: () => setState(() => _selectedIndex = 2),
        onOpenProfile: () => setState(() => _selectedIndex = 3),
      ),
      TasksScreen(
        tasks: _tasks,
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
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () => _openTaskForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add task'),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.check_box_outlined),
              selectedIcon: Icon(Icons.check_box_rounded),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today_rounded),
              label: 'Timetable',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
