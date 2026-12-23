import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stud_planner/data/app_database.dart';
import 'package:stud_planner/main.dart';
import 'package:stud_planner/models/student_profile.dart';
import 'package:stud_planner/models/task_item.dart';
import 'package:stud_planner/services/notification_service.dart';
import 'package:stud_planner/services/storage_service.dart';

StorageService _inMemoryStorage() =>
    StorageService(database: AppDatabase(NativeDatabase.memory()));

void main() {
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
  });

  test('migrates legacy SharedPreferences data into Drift and supports backup',
      () async {
    final legacyTasks = [
      TaskItem(
        id: 'legacy-1',
        title: 'Migrated Assignment',
        subject: 'Operating Systems',
        dueDate: DateTime(2026, 12, 23),
        priority: TaskPriority.high,
      ).toJson(),
    ];
    final legacyProfile = const StudentProfile(
      name: 'Riya Nair',
      registerNumber: '22CSE0099',
      department: 'Computer Science',
      yearOfStudy: '4th Year',
    ).toJson();

    SharedPreferences.setMockInitialValues({
      'student_planner_tasks_v1': jsonEncode(legacyTasks),
      'student_planner_profile_v1': jsonEncode(legacyProfile),
    });

    final storage = _inMemoryStorage();
    final snapshot = await storage.initializeAndLoad();

    expect(snapshot.tasks.length, 1);
    expect(snapshot.tasks.first.title, 'Migrated Assignment');
    expect(snapshot.profile.name, 'Riya Nair');
    expect(snapshot.timetable.isNotEmpty, true);

    // Export -> Import round-trip
    final json = storage.exportBackupJson(
      tasks: snapshot.tasks,
      timetable: snapshot.timetable,
      profile: snapshot.profile,
    );
    final restored = await storage.importBackupJson(json);
    expect(restored.tasks.first.title, 'Migrated Assignment');
    expect(restored.timetable.length, snapshot.timetable.length);

    // Invalid JSON throws FormatException cleanly
    expect(
      () => storage.importBackupJson('{"tasks": "not-a-list"}'),
      throwsA(isA<FormatException>()),
    );

    await storage.dispose();
  });

  testWidgets('adds task, persists in Drift, toggles dark theme, and edits timetable',
      (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = _inMemoryStorage();
    final notifications = NotificationService(enabled: false);

    await tester.pumpWidget(
      StudentPlannerApp(
        storageService: storage,
        notificationService: notifications,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ananya'), findsOneWidget);

    // Add task with reminder option visible.
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Submit Compiler Design Notes',
    );
    await tester.tap(find.text('High'));
    await tester.pump();
    expect(find.text('Reminder notification'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();

    // Verify saved in Drift database directly.
    final reloaded = await storage.initializeAndLoad();
    expect(
      reloaded.tasks.any((t) => t.title == 'Submit Compiler Design Notes'),
      true,
    );

    // Timetable add class flow.
    await tester.tap(find.text('Timetable').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add class'));
    await tester.pumpAndSettle();
    expect(find.text('Add class'), findsAtLeastNWidgets(1));
    await tester.enterText(find.byType(TextFormField).first, 'AI Ethics');
    await tester.tap(find.widgetWithText(FilledButton, 'Add class'));
    await tester.pumpAndSettle();
    expect(find.text('AI Ethics'), findsOneWidget);

    // Profile tab -> switch to Dark theme mode & verify persistence.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dark'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('student_planner_theme_mode_v1'), 'dark');

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);

    await tester.pumpWidget(const SizedBox.shrink());
    await storage.dispose();
  });

  testWidgets('filters High priority tasks and edits/deletes a task',
      (tester) async {
    final storage = _inMemoryStorage();
    final notifications = NotificationService(enabled: false);

    await tester.pumpWidget(
      StudentPlannerApp(
        storageService: storage,
        notificationService: notifications,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').first);
    await tester.pumpAndSettle();
    expect(find.text('Binary Tree Traversal Lab Report'), findsOneWidget);
    expect(find.text('ER Diagram Normalization Sheet'), findsNothing);

    await tester.tap(find.text('Binary Tree Traversal Lab Report'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Binary Tree Traversal Lab Report'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await storage.dispose();
  });
}
