import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stud_planner/main.dart';
import 'package:stud_planner/theme/app_theme.dart';

const _fontDir =
    '/home/ubuntu/toolchains/flutter/bin/cache/artifacts/material_fonts';

Future<void> _loadRealFonts() async {
  final roboto = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]) {
    final bytes = File('$_fontDir/$name').readAsBytesSync();
    roboto.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await roboto.load();

  final icons = FontLoader('MaterialIcons');
  final iconBytes = File('$_fontDir/MaterialIcons-Regular.otf').readAsBytesSync();
  icons.addFont(Future.value(ByteData.sublistView(iconBytes)));
  await icons.load();
}

Future<void> _saveBoundary(
  WidgetTester tester,
  GlobalKey key,
  String filename,
) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final outFile = File('screenshots/$filename');
    outFile.parent.createSync(recursive: true);
    outFile.writeAsBytesSync(byteData!.buffer.asUint8List());
  });
}

Widget _wrapWithRoboto(GlobalKey key) {
  final base = AppTheme.light();
  return RepaintBoundary(
    key: key,
    child: MaterialApp(
      title: 'Student Planner',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
        primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
        appBarTheme: base.appBarTheme.copyWith(
          titleTextStyle:
              base.appBarTheme.titleTextStyle?.copyWith(fontFamily: 'Roboto'),
        ),
        navigationBarTheme: base.navigationBarTheme.copyWith(
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final s = base.navigationBarTheme.labelTextStyle?.resolve(states);
            return s?.copyWith(fontFamily: 'Roboto');
          }),
        ),
      ),
      home: const PlannerShell(),
    ),
  );
}

void main() {
  setUpAll(() async {
    await _loadRealFonts();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('capture all Student Planner screens', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(_wrapWithRoboto(boundaryKey));
    await tester.pumpAndSettle();

    // 1. Home dashboard
    await _saveBoundary(tester, boundaryKey, '01_home_dashboard.png');

    // 2. Tasks tab (All)
    await tester.tap(find.text('Tasks'));
    await _saveBoundary(tester, boundaryKey, '02_tasks_list.png');

    // 3. Tasks filtered by High priority
    await tester.tap(find.widgetWithText(FilterChip, 'High'));
    await _saveBoundary(tester, boundaryKey, '03_tasks_high_filter.png');

    // Clear filter before opening add form
    await tester.tap(find.widgetWithText(FilterChip, 'All priorities'));
    await tester.pumpAndSettle();

    // 4. Add Task screen
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Submit Compiler Design Notes',
    );
    await tester.tap(find.text('Data Structures'));
    await tester.tap(find.text('High'));
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    await _saveBoundary(tester, boundaryKey, '04_add_task_form.png');

    // Pop back without saving to keep clean state or save it
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 5. Edit Task screen
    await tester.tap(find.text('Binary Tree Traversal Lab Report'));
    await _saveBoundary(tester, boundaryKey, '05_edit_task_form.png');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 6. Weekly Timetable - Monday
    await tester.tap(find.text('Timetable'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mon'));
    await _saveBoundary(tester, boundaryKey, '06_timetable_monday.png');

    // 7. Weekly Timetable - Thursday
    await tester.tap(find.text('Thu'));
    await _saveBoundary(tester, boundaryKey, '07_timetable_thursday.png');

    // 8. Student Profile
    await tester.tap(find.text('Profile'));
    await _saveBoundary(tester, boundaryKey, '08_profile_screen.png');

    // 9. Edit Profile screen
    await tester.tap(find.text('Edit profile details'));
    await _saveBoundary(tester, boundaryKey, '09_edit_profile_screen.png');
  });
}
