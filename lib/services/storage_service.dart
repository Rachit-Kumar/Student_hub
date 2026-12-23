import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_database.dart';
import '../models/class_session.dart';
import '../models/student_profile.dart';
import '../models/task_item.dart';

class PlannerSnapshot {
  const PlannerSnapshot({
    required this.tasks,
    required this.timetable,
    required this.profile,
    required this.themeMode,
  });

  final List<TaskItem> tasks;
  final List<ClassSession> timetable;
  final StudentProfile profile;
  final ThemeMode themeMode;
}

class StorageService {
  StorageService({AppDatabase? database}) : _db = database ?? AppDatabase();

  static const _legacyTasksKey = 'student_planner_tasks_v1';
  static const _legacyProfileKey = 'student_planner_profile_v1';
  static const _migratedKey = 'student_planner_drift_migrated_v1';
  static const _themeModeKey = 'student_planner_theme_mode_v1';
  static const int backupVersion = 1;

  final AppDatabase _db;

  // Serialized write queue so rapid UI mutations never race each other.
  Future<void> _writeTail = Future<void>.value();

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _writeTail = _writeTail.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<PlannerSnapshot> initializeAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final migrated = prefs.getBool(_migratedKey) ?? false;

    if (!migrated) {
      await _migrateOrSeed(prefs);
      await prefs.setBool(_migratedKey, true);
    }

    final tasks = await _db.getAllTasks();
    final timetable = await _db.getAllClassSessions();
    final profile = await _db.getProfile() ?? StudentProfile.defaultProfile;
    final themeMode = _decodeThemeMode(prefs.getString(_themeModeKey));

    return PlannerSnapshot(
      tasks: tasks,
      timetable: timetable,
      profile: profile,
      themeMode: themeMode,
    );
  }

  Future<void> _migrateOrSeed(SharedPreferences prefs) async {
    final legacyTasksRaw = prefs.getString(_legacyTasksKey);
    final legacyProfileRaw = prefs.getString(_legacyProfileKey);

    List<TaskItem> initialTasks;
    if (legacyTasksRaw == null) {
      initialTasks = seedSampleTasks();
    } else {
      initialTasks = [];
      try {
        final decoded = jsonDecode(legacyTasksRaw);
        if (decoded is List) {
          initialTasks = decoded
              .whereType<Map<String, dynamic>>()
              .map(TaskItem.fromJson)
              .toList();
        }
      } catch (_) {
        // Fall back to empty list if legacy JSON was unreadable.
      }
    }

    StudentProfile initialProfile = StudentProfile.defaultProfile;
    if (legacyProfileRaw != null) {
      try {
        final decoded = jsonDecode(legacyProfileRaw);
        if (decoded is Map<String, dynamic>) {
          initialProfile = StudentProfile.fromJson(decoded);
        }
      } catch (_) {
        // Keep default profile.
      }
    }

    await _enqueue(
      () => _db.replaceAllData(
        tasks: initialTasks,
        timetable: predefinedTimetable,
        profile: initialProfile,
      ),
    );
  }

  // ---- Task CRUD (single-row Drift operations, serialized) ----

  Future<void> saveTask(TaskItem task) =>
      _enqueue(() => _db.upsertTask(task));

  Future<void> setTaskCompleted(String taskId, bool completed) =>
      _enqueue(() => _db.setTaskCompleted(taskId, completed));

  Future<void> deleteTask(String taskId) =>
      _enqueue(() => _db.deleteTaskById(taskId));

  // ---- Timetable CRUD ----

  Future<void> saveClassSession(ClassSession session) =>
      _enqueue(() => _db.upsertClassSession(session));

  Future<void> deleteClassSession(String sessionId) =>
      _enqueue(() => _db.deleteClassSessionById(sessionId));

  // ---- Profile ----

  Future<void> saveProfile(StudentProfile profile) =>
      _enqueue(() => _db.saveProfile(profile));

  // ---- Theme preference (lightweight key-value) ----

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  ThemeMode _decodeThemeMode(String? raw) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  // ---- Backup Export / Import ----

  String exportBackupJson({
    required List<TaskItem> tasks,
    required List<ClassSession> timetable,
    required StudentProfile profile,
  }) {
    final payload = {
      'version': backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': profile.toJson(),
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'timetable': timetable.map((c) => c.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates backup JSON strictly before replacing all records atomically.
  Future<({
    List<TaskItem> tasks,
    List<ClassSession> timetable,
    StudentProfile profile,
  })> importBackupJson(String raw) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw.trim());
    } catch (_) {
      throw const FormatException('Invalid JSON format. Check the pasted backup.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup must be a JSON object.');
    }

    final tasksRaw = decoded['tasks'];
    final timetableRaw = decoded['timetable'];
    final profileRaw = decoded['profile'];

    if (tasksRaw is! List) {
      throw const FormatException('Backup is missing a valid "tasks" list.');
    }
    if (timetableRaw is! List) {
      throw const FormatException('Backup is missing a valid "timetable" list.');
    }
    if (profileRaw is! Map<String, dynamic>) {
      throw const FormatException('Backup is missing a valid "profile" object.');
    }

    final tasks = <TaskItem>[];
    for (final entry in tasksRaw) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Each task entry must be a JSON object.');
      }
      final title = (entry['title'] as String? ?? '').trim();
      if (title.isEmpty) {
        throw const FormatException('Every task must include a non-empty title.');
      }
      tasks.add(TaskItem.fromJson(entry));
    }

    final timetable = <ClassSession>[];
    for (final entry in timetableRaw) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Each class entry must be a JSON object.');
      }
      final day = entry['dayOfWeek'];
      if (day is! num || day < 1 || day > 7) {
        throw const FormatException('Class "dayOfWeek" must be between 1 and 7.');
      }
      final subject = (entry['subject'] as String? ?? '').trim();
      if (subject.isEmpty) {
        throw const FormatException('Every class must include a subject name.');
      }
      timetable.add(ClassSession.fromJson(entry));
    }

    final profile = StudentProfile.fromJson(profileRaw);

    await _enqueue(
      () => _db.replaceAllData(
        tasks: tasks,
        timetable: timetable,
        profile: profile,
      ),
    );

    return (tasks: tasks, timetable: timetable, profile: profile);
  }

  Future<({
    List<TaskItem> tasks,
    List<ClassSession> timetable,
    StudentProfile profile,
  })> resetDemoData() async {
    final tasks = seedSampleTasks();
    final timetable = List<ClassSession>.from(predefinedTimetable);
    const profile = StudentProfile.defaultProfile;
    await _enqueue(
      () => _db.replaceAllData(
        tasks: tasks,
        timetable: timetable,
        profile: profile,
      ),
    );
    return (tasks: tasks, timetable: timetable, profile: profile);
  }

  Future<void> dispose() async {
    await _writeTail;
    await _db.close();
  }
}
