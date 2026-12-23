import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_profile.dart';
import '../models/task_item.dart';

class StorageService {
  static const _tasksKey = 'student_planner_tasks_v1';
  static const _profileKey = 'student_planner_profile_v1';

  Future<List<TaskItem>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey);
    if (raw == null) {
      final seeded = seedSampleTasks();
      await saveTasks(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(TaskItem.fromJson)
            .toList();
      }
    } catch (_) {
      // shortcut: fall back to empty list on corrupt JSON instead of wiping silently
    }
    return [];
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, encoded);
  }

  Future<StudentProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return StudentProfile.defaultProfile;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return StudentProfile.fromJson(decoded);
      }
    } catch (_) {
      // Keep default profile if stored value is unreadable.
    }
    return StudentProfile.defaultProfile;
  }

  Future<void> saveProfile(StudentProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<({List<TaskItem> tasks, StudentProfile profile})> resetDemoData() async {
    final tasks = seedSampleTasks();
    const profile = StudentProfile.defaultProfile;
    await saveTasks(tasks);
    await saveProfile(profile);
    return (tasks: tasks, profile: profile);
  }
}
