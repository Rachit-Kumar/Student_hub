import 'package:flutter/material.dart';

import '../models/class_session.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({
    super.key,
    required this.timetable,
    required this.onAddClass,
    required this.onEditClass,
  });

  final List<ClassSession> timetable;
  final ValueChanged<int> onAddClass;
  final ValueChanged<ClassSession> onEditClass;

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  static const List<int> _days = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
  ];

  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now().weekday;
    _selectedDay = _days.contains(today) ? today : DateTime.monday;
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final todayWeekday = DateTime.now().weekday;
    final sessions = classesForDay(widget.timetable, _selectedDay);
    final labCount = sessions.where((s) => s.isLab).length;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Weekly timetable'),
            Text(
              'Tap any class to edit · stored in SQLite',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: p.textSecondary,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              onPressed: () => widget.onAddClass(_selectedDay),
              tooltip: 'Add class',
              style: IconButton.styleFrom(
                backgroundColor: p.primaryContainer,
                foregroundColor: p.primary,
              ),
              icon: const Icon(Icons.add_rounded, size: 22),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: _days.map((day) {
                final selected = day == _selectedDay;
                final isToday = day == todayWeekday;
                final count = classesForDay(widget.timetable, day).length;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: day == _days.last ? 0 : 7),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDay = day),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: selected ? p.heroGradient : null,
                          color: selected ? null : p.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: selected ? null : p.subtleBorder,
                          boxShadow: selected ? p.primaryGlow : p.cardShadow,
                        ),
                        child: Column(
                          children: [
                            Text(
                              weekdayShort(day),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: selected ? Colors.white : p.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isToday
                                    ? (selected ? p.accentMint : p.primary)
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    weekdayFull(_selectedDay),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                if (_selectedDay == todayWeekday) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: p.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.surfaceMuted,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    labCount > 0
                        ? '${sessions.length} classes · $labCount lab'
                        : '${sessions.length} classes',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: p.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Expanded(
            child: sessions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'No classes scheduled for ${weekdayFull(_selectedDay)}.',
                          style: TextStyle(color: p.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: () => widget.onAddClass(_selectedDay),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add class'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    itemCount: sessions.length,
                    itemBuilder: (context, index) => _TimelineSessionRow(
                      session: sessions[index],
                      isFirst: index == 0,
                      isLast: index == sessions.length - 1,
                      onTap: () => widget.onEditClass(sessions[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TimelineSessionRow extends StatelessWidget {
  const _TimelineSessionRow({
    required this.session,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final ClassSession session;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final accent = p.subjectColor(session.subject);
    final tint = p.subjectTint(session.subject);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 50,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    session.startTime,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    session.endTime,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: p.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          SizedBox(
            width: 18,
            child: Column(
              children: [
                SizedBox(
                  height: 20,
                  child: isFirst
                      ? null
                      : Center(child: Container(width: 2, color: p.border)),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                    border: Border.all(color: p.background, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: isLast
                      ? const SizedBox.shrink()
                      : Center(child: Container(width: 2, color: p.border)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: p.cardShadow,
                  border: Border.all(
                    color: session.isLab
                        ? accent.withValues(alpha: 0.4)
                        : (p.isDark ? p.border : Colors.transparent),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: tint,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  session.courseCode,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (session.isLab)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.primaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Practical Lab',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              Icon(
                                Icons.edit_outlined,
                                size: 15,
                                color: p.textMuted.withValues(alpha: 0.7),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            session.subject,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 14, color: accent),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  session.room,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: p.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.person_outline_rounded,
                                  size: 14, color: p.textMuted),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  session.instructor,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
