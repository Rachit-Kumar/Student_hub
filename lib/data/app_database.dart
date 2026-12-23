import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/class_session.dart';
import '../models/student_profile.dart';
import '../models/task_item.dart';

part 'app_database.g.dart';

class TasksTable extends Table {
  @override
  String get tableName => 'tasks';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get subject => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get priority => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get reminderAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ClassSessionsTable extends Table {
  @override
  String get tableName => 'class_sessions';

  TextColumn get id => text()();
  IntColumn get dayOfWeek => integer()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
  TextColumn get courseCode => text()();
  TextColumn get subject => text()();
  TextColumn get room => text()();
  TextColumn get instructor => text()();
  BoolColumn get isLab => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ProfilesTable extends Table {
  @override
  String get tableName => 'profiles';

  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get registerNumber => text()();
  TextColumn get department => text()();
  TextColumn get yearOfStudy => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [TasksTable, ClassSessionsTable, ProfilesTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'student_planner',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }

  // ---- Tasks ----

  Future<List<TaskItem>> getAllTasks() async {
    final rows = await select(tasksTable).get();
    return rows.map(_rowToTask).toList();
  }

  Future<void> upsertTask(TaskItem task) async {
    await into(tasksTable).insertOnConflictUpdate(_taskToCompanion(task));
  }

  Future<void> setTaskCompleted(String id, bool completed) async {
    await (update(tasksTable)..where((t) => t.id.equals(id))).write(
      TasksTableCompanion(isCompleted: Value(completed)),
    );
  }

  Future<void> deleteTaskById(String id) async {
    await (delete(tasksTable)..where((t) => t.id.equals(id))).go();
  }

  // ---- Class Sessions (editable timetable) ----

  Future<List<ClassSession>> getAllClassSessions() async {
    final rows = await (select(classSessionsTable)
          ..orderBy([
            (c) => OrderingTerm.asc(c.dayOfWeek),
            (c) => OrderingTerm.asc(c.startTime),
          ]))
        .get();
    return rows.map(_rowToSession).toList();
  }

  Future<void> upsertClassSession(ClassSession session) async {
    await into(classSessionsTable)
        .insertOnConflictUpdate(_sessionToCompanion(session));
  }

  Future<void> deleteClassSessionById(String id) async {
    await (delete(classSessionsTable)..where((c) => c.id.equals(id))).go();
  }

  // ---- Profile ----

  Future<StudentProfile?> getProfile() async {
    final row = await (select(profilesTable)..where((p) => p.id.equals(1)))
        .getSingleOrNull();
    if (row == null) return null;
    return StudentProfile(
      name: row.name,
      registerNumber: row.registerNumber,
      department: row.department,
      yearOfStudy: row.yearOfStudy,
    );
  }

  Future<void> saveProfile(StudentProfile profile) async {
    await into(profilesTable).insertOnConflictUpdate(
      ProfilesTableCompanion.insert(
        id: const Value(1),
        name: profile.name,
        registerNumber: profile.registerNumber,
        department: profile.department,
        yearOfStudy: profile.yearOfStudy,
      ),
    );
  }

  // ---- Atomic bulk replace (migration, import, reset) ----

  Future<void> replaceAllData({
    required List<TaskItem> tasks,
    required List<ClassSession> timetable,
    required StudentProfile profile,
  }) async {
    await transaction(() async {
      await delete(tasksTable).go();
      await delete(classSessionsTable).go();
      await batch((b) {
        if (tasks.isNotEmpty) {
          b.insertAllOnConflictUpdate(
            tasksTable,
            tasks.map(_taskToCompanion).toList(),
          );
        }
        if (timetable.isNotEmpty) {
          b.insertAllOnConflictUpdate(
            classSessionsTable,
            timetable.map(_sessionToCompanion).toList(),
          );
        }
      });
      await saveProfile(profile);
    });
  }

  TaskItem _rowToTask(TasksTableData row) => TaskItem(
        id: row.id,
        title: row.title,
        subject: row.subject,
        notes: row.notes,
        dueDate: row.dueDate,
        priority: TaskPriority.fromName(row.priority),
        isCompleted: row.isCompleted,
        reminderAt: row.reminderAt,
      );

  TasksTableCompanion _taskToCompanion(TaskItem task) =>
      TasksTableCompanion.insert(
        id: task.id,
        title: task.title,
        subject: task.subject,
        notes: Value(task.notes),
        dueDate: task.dueDate,
        priority: task.priority.name,
        isCompleted: Value(task.isCompleted),
        reminderAt: Value(task.reminderAt),
      );

  ClassSession _rowToSession(ClassSessionsTableData row) => ClassSession(
        id: row.id,
        dayOfWeek: row.dayOfWeek,
        startTime: row.startTime,
        endTime: row.endTime,
        courseCode: row.courseCode,
        subject: row.subject,
        room: row.room,
        instructor: row.instructor,
        isLab: row.isLab,
      );

  ClassSessionsTableCompanion _sessionToCompanion(ClassSession s) =>
      ClassSessionsTableCompanion.insert(
        id: s.id,
        dayOfWeek: s.dayOfWeek,
        startTime: s.startTime,
        endTime: s.endTime,
        courseCode: s.courseCode,
        subject: s.subject,
        room: s.room,
        instructor: s.instructor,
        isLab: Value(s.isLab),
      );
}
