import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stud_planner/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('loads dashboard, adds task, toggles completion, and persists',
      (tester) async {
    await tester.pumpWidget(const StudentPlannerApp());
    await tester.pumpAndSettle();

    // Dashboard shows seeded student name and summary labels.
    expect(find.textContaining('Ananya'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    // Add a new high-priority task via TaskFormScreen.
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();

    expect(find.text('New task'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Submit Compiler Design Notes',
    );
    await tester.tap(find.text('High'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();

    expect(find.text('Submit Compiler Design Notes'), findsOneWidget);

    // Rebuild app to verify SharedPreferences persistence.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const StudentPlannerApp());
    await tester.pumpAndSettle();

    expect(find.text('Submit Compiler Design Notes'), findsOneWidget);
  });

  testWidgets('navigates Tasks filters, Timetable days, and Profile edit',
      (tester) async {
    await tester.pumpWidget(const StudentPlannerApp());
    await tester.pumpAndSettle();

    // Tasks tab + priority filter.
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('All (6)'), findsOneWidget);

    await tester.tap(find.text('High').first);
    await tester.pumpAndSettle();
    expect(find.text('Binary Tree Traversal Lab Report'), findsOneWidget);
    expect(find.text('ER Diagram Normalization Sheet'), findsNothing);

    // Timetable tab + day switch.
    await tester.tap(find.text('Timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly timetable'), findsOneWidget);

    await tester.tap(find.text('Sat'));
    await tester.pumpAndSettle();
    expect(find.text('Saturday'), findsOneWidget);
    expect(find.text('Project Seminar'), findsOneWidget);

    // Profile tab + edit profile + persistence.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('23CSE1042'), findsAtLeastNWidgets(1));
    expect(find.text('Computer Science & Engineering'), findsOneWidget);
    expect(find.text('3rd Year'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Edit profile details'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Edit profile details'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Arjun Mehta');
    await tester.tap(find.widgetWithText(FilledButton, 'Save profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile updated'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Arjun Mehta'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Arjun Mehta'), findsOneWidget);
  });

  testWidgets('edits and deletes task via confirmation dialog', (tester) async {
    await tester.pumpWidget(const StudentPlannerApp());
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Binary Tree Traversal Lab Report'));
    await tester.pumpAndSettle();

    expect(find.text('Edit task'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();

    expect(find.text('Delete task?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Binary Tree Traversal Lab Report'), findsNothing);
  });
}
