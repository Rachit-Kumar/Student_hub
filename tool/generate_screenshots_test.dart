import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stud_planner/data/app_database.dart';
import 'package:stud_planner/main.dart';
import 'package:stud_planner/services/notification_service.dart';
import 'package:stud_planner/services/storage_service.dart';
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

ThemeData _withRoboto(ThemeData base) {
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle:
          base.appBarTheme.titleTextStyle?.copyWith(fontFamily: 'Roboto'),
    ),
  );
}

Widget _appShell(
  GlobalKey key,
  StorageService storage,
  NotificationService notifications,
  ThemeMode mode,
  ValueChanged<ThemeMode> onMode,
) {
  return RepaintBoundary(
    key: key,
    child: MaterialApp(
      title: 'Student Planner',
      debugShowCheckedModeBanner: false,
      theme: _withRoboto(AppTheme.light()),
      darkTheme: _withRoboto(AppTheme.dark()),
      themeMode: mode,
      home: PlannerShell(
        storage: storage,
        notifications: notifications,
        themeMode: mode,
        onThemeModeChanged: onMode,
      ),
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

  testWidgets('capture light and dark Student Planner screens', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage =
        StorageService(database: AppDatabase(NativeDatabase.memory()));
    final notifications = NotificationService(enabled: false);
    final boundaryKey = GlobalKey();
    ThemeMode currentMode = ThemeMode.light;

    Widget buildHost() => StatefulBuilder(
          builder: (context, setState) => _appShell(
            boundaryKey,
            storage,
            notifications,
            currentMode,
            (next) => setState(() => currentMode = next),
          ),
        );

    await tester.pumpWidget(buildHost());
    await tester.pumpAndSettle();

    // Light screenshots
    await _saveBoundary(tester, boundaryKey, '01_home_dashboard.png');

    await tester.tap(find.text('Tasks'));
    await _saveBoundary(tester, boundaryKey, '02_tasks_list.png');

    await tester.tap(find.text('High').first);
    await _saveBoundary(tester, boundaryKey, '03_tasks_high_filter.png');

    await tester.tap(find.text('All priorities'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Submit Compiler Design Notes',
    );
    await tester.tap(find.text('Data Structures'));
    await tester.tap(find.text('High'));
    await tester.tap(find.text('Tomorrow'));
    await tester.tap(find.text('Tomorrow 9 AM'));
    await _saveBoundary(tester, boundaryKey, '04_add_task_form.png');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Binary Tree Traversal Lab Report'));
    await _saveBoundary(tester, boundaryKey, '05_edit_task_form.png');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Timetable'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mon'));
    await _saveBoundary(tester, boundaryKey, '06_timetable_monday.png');

    await tester.tap(find.byTooltip('Add class'));
    await _saveBoundary(tester, boundaryKey, '13_add_class_form.png');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thu'));
    await _saveBoundary(tester, boundaryKey, '07_timetable_thursday.png');

    await tester.tap(find.text('Profile'));
    await _saveBoundary(tester, boundaryKey, '08_profile_screen.png');

    // Switch to Dark theme right inside Profile and capture dark screens
    await tester.tap(find.text('Dark'));
    await _saveBoundary(tester, boundaryKey, '12_dark_profile.png');

    await tester.tap(find.text('Home'));
    await _saveBoundary(tester, boundaryKey, '10_dark_home_dashboard.png');

    await tester.tap(find.text('Timetable').last);
    await _saveBoundary(tester, boundaryKey, '11_dark_timetable.png');

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile details'));
    await _saveBoundary(tester, boundaryKey, '09_edit_profile_screen.png');

    await tester.pumpWidget(const SizedBox.shrink());
    await storage.dispose();
  });
}
